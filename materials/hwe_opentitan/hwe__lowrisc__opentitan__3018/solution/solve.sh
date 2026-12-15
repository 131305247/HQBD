#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/aes/data/aes.hjson b/hw/ip/aes/data/aes.hjson
index 01d5dddd2a139..cbc735fbb7662 100644
--- a/hw/ip/aes/data/aes.hjson
+++ b/hw/ip/aes/data/aes.hjson
@@ -151,6 +151,9 @@
       AES unit is non-idle, writes to this register are ignored.
       This register is shadowed, meaning two subsequent write operations are required to change its content.
       If the two write operations try to set a different value, a ctrl_err alert is triggered.
+      Any write operation to this register will clear the status tracking required for automatic mode (See MANUAL_OPERATION field).
+      A write to the Control Register is considered the start of a new message.
+      Hence, software needs to provide new key, IV and input data afterwards.
     '''
     swaccess: "rw",
     hwaccess: "hrw",
@@ -236,6 +239,7 @@
           Controls whether the AES unit is operated in normal/automatic mode (0) or fully manual mode (1).
           In automatic mode (0), the AES unit automatically i) starts to encrypt/decrypt when it receives new input data, and ii) stalls during the last encryption/decryption cycle if the previous output data has not yet been read.
           This is the most efficient mode to operate in.
+          Note that the corresponding status tracking is automatically cleared upon a write to the Control Register.
           In manual mode (1), the AES unit i) only starts to encrypt/decrypt after receiving a start trigger (see Trigger Register), and ii) overwrites previous output data irrespective of whether it has been read out or not.
           This mode is useful if software needs full control over the AES unit.
         '''
diff --git a/hw/ip/aes/doc/_index.md b/hw/ip/aes/doc/_index.md
index 116b145e84691..13db1d06090b9 100644
--- a/hw/ip/aes/doc/_index.md
+++ b/hw/ip/aes/doc/_index.md
@@ -138,7 +138,9 @@ The following description explains how the AES unit operates, i.e., how the oper
 Phrases in italics apply to peculiarities of different block cipher modes.
 For a general introduction into these cipher modes, refer to [Recommendation for Block Cipher Modes of Operation](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-38a.pdf).
 
-1. The initial key and configuration is provided to the AES unit via a set of control and status registers (CSRs) accessible by the processor via TL-UL bus interface.
+1. The configuration and initial key is provided to the AES unit via a set of control and status registers (CSRs) accessible by the processor via TL-UL bus interface.
+   The processor must first provide the configuration to the {{< regref "CTRL_SHADOWED" >}} register.
+   Then follows the initial key.
    Each key register must be written at least once.
    The order in which the registers are written does not matter.
 1. _The processor provides the initialization vector (IV) or initial counter value to the four IV registers via TL-UL bus interface in CBC or CTR mode, respectively.
diff --git a/hw/ip/aes/rtl/aes_control.sv b/hw/ip/aes/rtl/aes_control.sv
index af7f6ef33ad1f..efc68a80738f0 100644
--- a/hw/ip/aes/rtl/aes_control.sv
+++ b/hw/ip/aes/rtl/aes_control.sv
@@ -12,12 +12,14 @@ module aes_control (
   input  logic                    clk_i,
   input  logic                    rst_ni,
 
-  // Main control inputs
+  // Main control signals
+  input  logic                    ctrl_qe_i,
+  output logic                    ctrl_we_o,
+  input  logic                    ctrl_err_i,
   input  aes_pkg::aes_op_e        op_i,
   input  aes_pkg::aes_mode_e      mode_i,
   input  aes_pkg::ciph_op_e       cipher_op_i,
   input  logic                    manual_operation_i,
-  input  logic                    ctrl_err_i,
   input  logic                    start_i,
   input  logic                    key_clear_i,
   input  logic                    iv_clear_i,
@@ -135,6 +137,8 @@ module aes_control (
   logic       cipher_crypt;
   logic       doing_cbc_enc, doing_cbc_dec;
   logic       doing_ctr;
+  logic       ctrl_we_q;
+  logic       clear_in_out_status;
 
   // Software updates IV in chunks of 32 bits, the counter updates 16 bits at a time.
   // Convert word write enable to internal half-word write enable.
@@ -193,8 +197,11 @@ module aes_control (
     key_init_we_o  = 8'h00;
 
     // IV registers
-    iv_sel_o    = IV_INPUT;
-    iv_we_o     = 8'h00;
+    iv_sel_o = IV_INPUT;
+    iv_we_o  = 8'h00;
+
+    // Control register
+    ctrl_we_o = 1'b0;
 
     // Pseudo-random number generator control
     prng_data_req_o   = 1'b0;
@@ -237,9 +244,18 @@ module aes_control (
                     data_in_clear_i || data_out_clear_i || prng_reseed_i) ? 1'b0 : 1'b1;
         idle_we_o = 1'b1;
 
-        // Initial key and IV updates are ignored if we are not idle.
-        key_init_we_o = idle_o ? key_init_qe_i : 8'h00;
-        iv_we_o       = idle_o ? iv_qe         : 8'h00;
+        if (idle_o) begin
+          // Initial key and IV updates are ignored if we are not idle.
+          key_init_we_o  = key_init_qe_i;
+          iv_we_o        = iv_qe;
+
+          // Control register updates are only allowed if we are idle.
+          ctrl_we_o      = ctrl_qe_i;
+
+          // Control register updates clear all register status trackers.
+          key_init_clear = ctrl_we_o;
+          iv_clear       = ctrl_we_o;
+        end
 
         if (prng_reseed_i) begin
           // Request a reseed of the PRNG, perform handshake.
@@ -464,14 +480,36 @@ module aes_control (
     .clean_o (          )
   );
 
-  // Detect new input and output read.
-  // Edge detectors are cleared by the FSM.
-  assign data_in_new_d = (data_in_load || data_in_we_o) ? '0 : (data_in_new_q | data_in_qe_i);
+  // Input and output data register status tracking detects if:
+  // - A complete new data input block is available, and
+  // - An output data block has been read completely.
+  // The status tracking needs to be cleared upon writes to the control register. The clearing is
+  // applied one cycle later here to avoid zero-latency loops. This additional delay is not
+  // relevant as if we are about to start encryption/decryption, we anyway don't allow writes
+  // to the control register.
+  always_ff @(posedge clk_i or negedge rst_ni) begin : reg_ctrl_we
+    if (!rst_ni) begin
+      ctrl_we_q <= 1'b0;
+    end else begin
+      ctrl_we_q <= ctrl_we_o;
+    end
+  end
+  assign clear_in_out_status = ctrl_we_q;
+
+  // Collect writes to data input registers. Cleared if:
+  // - data is loaded into cipher core,
+  // - clearing data input registers with random data,
+  // - clearing the status tracking.
+  assign data_in_new_d = data_in_load || data_in_we_o || clear_in_out_status ? '0 :
+      data_in_new_q | data_in_qe_i;
   assign data_in_new   = &data_in_new_d;
 
-  // data_out_read is high for one clock cycle only. It clears output_valid_q unless new output
-  // data is written in the exact same cycle.
-  assign data_out_read_d = &data_out_read_q ? '0 : data_out_read_q | data_out_re_i;
+  // Collect reads of data output registers. data_out_read is high for one clock cycle only and
+  // clears output_valid_q unless new output is written in the exact same cycle. Cleared if:
+  // - clearing data ouput registers with random data,
+  // - clearing the status tracking.
+  assign data_out_read_d = &data_out_read_q || clear_in_out_status ? '0 :
+      data_out_read_q | data_out_re_i;
   assign data_out_read   = &data_out_read_d;
 
   always_ff @(posedge clk_i or negedge rst_ni) begin : reg_edge_detection
@@ -484,9 +522,21 @@ module aes_control (
     end
   end
 
-  // Clear once all output regs have been read, or when output is cleared
+  // Status register bits for data input and output
+  // Cleared to 1 if:
+  // - data is loaded into cipher core,
+  // - clearing data input registers with random data,
+  // - clearing the status tracking.
+  assign input_ready_o    = ~data_in_new;
+  assign input_ready_we_o =  data_in_new | data_in_load | data_in_we_o | clear_in_out_status;
+
+  // Cleared if:
+  // - all data output registers have been read (unless new output is written in the same cycle),
+  // - clearing data ouput registers with random data,
+  // - clearing the status tracking.
   assign output_valid_o    = data_out_we_o & ~data_out_clear_we_o;
-  assign output_valid_we_o = data_out_we_o | data_out_read | data_out_clear_we_o;
+  assign output_valid_we_o = data_out_we_o | data_out_read | data_out_clear_we_o |
+      clear_in_out_status;
 
   always_ff @(posedge clk_i or negedge rst_ni) begin : reg_output_valid
     if (!rst_ni) begin
@@ -496,10 +546,6 @@ module aes_control (
     end
   end
 
-  // Clear once all input regs have been written, or when input clear is requested
-  assign input_ready_o    = ~data_in_new;
-  assign input_ready_we_o =  data_in_new | data_in_load | data_in_we_o;
-
   // Trigger register, the control only ever clears these
   assign start_o          = 1'b0;
   assign key_clear_o      = 1'b0;
diff --git a/hw/ip/aes/rtl/aes_core.sv b/hw/ip/aes/rtl/aes_core.sv
index ee2afd47f4ca6..a49bb72d82f21 100644
--- a/hw/ip/aes/rtl/aes_core.sv
+++ b/hw/ip/aes/rtl/aes_core.sv
@@ -321,7 +321,6 @@ module aes_core #(
       reg2hw.ctrl_shadowed.key_len.re & reg2hw.ctrl_shadowed.manual_operation.re;
   assign ctrl_qe = reg2hw.ctrl_shadowed.operation.qe & reg2hw.ctrl_shadowed.mode.qe &
       reg2hw.ctrl_shadowed.key_len.qe & reg2hw.ctrl_shadowed.manual_operation.qe;
-  assign ctrl_we = ctrl_qe & hw2reg.status.idle.d;
 
   // Shadowed register primitve
   prim_subreg_shadow #(
@@ -360,11 +359,13 @@ module aes_core #(
     .clk_i                   ( clk_i                            ),
     .rst_ni                  ( rst_ni                           ),
 
+    .ctrl_qe_i               ( ctrl_qe                          ),
+    .ctrl_we_o               ( ctrl_we                          ),
+    .ctrl_err_i              ( ctrl_err_storage                 ),
     .op_i                    ( aes_op_q                         ),
     .mode_i                  ( aes_mode_q                       ),
     .cipher_op_i             ( cipher_op                        ),
     .manual_operation_i      ( manual_operation_q               ),
-    .ctrl_err_i              ( ctrl_err_storage                 ),
     .start_i                 ( reg2hw.trigger.start.q           ),
     .key_clear_i             ( reg2hw.trigger.key_clear.q       ),
     .iv_clear_i              ( reg2hw.trigger.iv_clear.q        ),

PATCH_EOF
