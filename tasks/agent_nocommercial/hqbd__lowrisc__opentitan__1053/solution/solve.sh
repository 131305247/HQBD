#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/aes/data/aes.hjson b/hw/ip/aes/data/aes.hjson
index 2fae9e92445c5..94b43cd5fa91e 100644
--- a/hw/ip/aes/data/aes.hjson
+++ b/hw/ip/aes/data/aes.hjson
@@ -30,13 +30,15 @@
       desc: '''
         Initial Key Registers. Loaded into the internal Full Key register upon
         starting encryption/decryption of the next block. Can only be updated
-        when the AES unit is idle. All keys registers must be updated when the
+        when the AES unit is idle. If the AES unit is non-idle, writes to these
+        registers are ignored. All key registers must be updated when the
         key is changed, regardless of key length (write 0 for unusued bits).
       '''
       count: "NumRegsKey",
       cname: "KEY",
       swaccess: "wo",
-      hwaccess: "hro",
+      hwaccess: "hrw",
+      hqbdxt:    "true",
       hwqe:     "true",
       fields: [
         { bits: "31:0", name: "key", desc: "Initial Key" }
@@ -55,7 +57,7 @@
       count: "NumRegsData",
       cname: "DATA_IN",
       swaccess: "wo",
-      hwaccess: "hro",
+      hwaccess: "hrw",
       hwqe:     "true",
       fields: [
         { bits: "31:0", name: "data_in", desc: "Input Data" }
@@ -86,10 +88,14 @@
 ##############################################################################
 # control and status registers
   { name: "CTRL",
-    desc: "Control Register",
+    desc: '''
+      Control Register. Can only be updated when the AES unit is idle. If the
+      AES unit is non-idle, writes to this register are ignored.
+    '''
     swaccess: "rw",
     hwaccess: "hro",
-    hwqe: "true",
+    hqbdxt:    "true",
+    hwqe:     "true",
     fields: [
       { bits: "0",
         name: "MODE",
@@ -128,7 +134,7 @@
   },
   { name: "TRIGGER",
     desc: "Trigger Register",
-    swaccess: "rw",
+    swaccess: "wo",
     hwaccess: "hrw",
     fields: [
       { bits: "0",
@@ -140,11 +146,17 @@
       { bits: "1",
         name: "KEY_CLEAR",
         desc:  '''
-          Keep current values in internal Full Key and Decryption Key registers (0) or clear
-          those registers (1).
+          Keep current values in Initial Key, internal Full Key and Decryption Key registers (0)
+          or clear those registers (1).
         '''
       }
       { bits: "2",
+        name: "DATA_IN_CLEAR",
+        desc:  '''
+          Keep current values in input registers (0) or clear those registers (1).
+        '''
+      }
+      { bits: "3",
         name: "DATA_OUT_CLEAR",
         desc:  '''
           Keep current values in output registers (0) or clear those registers (1).
diff --git a/hw/ip/aes/doc/_index.md b/hw/ip/aes/doc/_index.md
index 8d9987f4ee38f..40b283d6811cd 100644
--- a/hw/ip/aes/doc/_index.md
+++ b/hw/ip/aes/doc/_index.md
@@ -336,9 +336,7 @@ The code snippet below shows how to perform block operation.
 
 After finishing operation, software must:
 1. Disable the AES unit to no longer automatically start encryption/decryption by setting the MANUAL_START_TRIGGER bit in {{< regref "CTRL" >}} to `1`.
-2. Clear the configured initial key by overwriting the Initial Key registers {{< regref "KEY0" >}} - {{< regref "KEY7" >}}.
-3. Clear the previous input data by overwriting the Input Data registers {{< regref "DATA_IN0" >}} - {{< regref "DATA_IN3" >}}.
-4. Clear the internal key registers and the Output Data register by setting the KEY_CLEAR and DATA_OUT_CLEAR bits in {{< regref "TRIGGER" >}} to `1`.
+1. Clear all key registers as well as the Input Data and the Output Data registers by setting the KEY_CLEAR, DATA_IN_CLEAR and DATA_OUT_CLEAR bits in {{< regref "TRIGGER" >}} to `1`.
 
 The code snippet below shows how to perform this task.
 
@@ -346,23 +344,13 @@ The code snippet below shows how to perform this task.
   // Disable autostart
   REG32(AES_CTRL(0)) = 0x1 << AES_CTRL_MANUAL_START_TRIGGER;
 
-  // Clear Initial Key registers
-  for (int i = 0; i < 8; i++) {
-    REG32(AES_KEY0(0) + i * 4) = 0x0;
-  }
-
-  // Clear Input Data registers
-  for (int i = 0; i < 4; i++) {
-    REG32(AES_DATA_IN0(0) + i * 4) = 0x0;
-  }
-
-  // Clear internal key and Output Data registers
+  // Clear all key register, Input Data and Output Data registers
   REG32(AES_TRIGGER(0)) =
-      (0x1 << AES_TRIGGER_KEY_CLEAR) | (0x1 << AES_TRIGGER_DATA_OUT_CLEAR);
+      (0x1 << AES_TRIGGER_KEY_CLEAR) |
+      (0x1 << AES_TRIGGER_DATA_IN_CLEAR) |
+      (0x1 << AES_TRIGGER_DATA_OUT_CLEAR);
 ```
 
-Note that in future versions of the AES unit, also the Initial Key registers {{< regref "KEY0" >}} - {{< regref "KEY7" >}} and the Input Data registers {{< regref "DATA_IN0" >}} - {{< regref "DATA_IN3" >}} can be cleared using {{< regref "TRIGGER" >}}.
-
 
 ## Register Table
 
diff --git a/hw/ip/aes/rtl/aes_control.sv b/hw/ip/aes/rtl/aes_control.sv
index 7957982c621b4..a05acdbb87764 100644
--- a/hw/ip/aes/rtl/aes_control.sv
+++ b/hw/ip/aes/rtl/aes_control.sv
@@ -13,10 +13,11 @@ module aes_control #(
   // Main control inputs
   input  aes_pkg::mode_e          mode_i,
   input  aes_pkg::key_len_e       key_len_i,
-  input  logic                    force_data_overwrite_i,
   input  logic                    manual_start_trigger_i,
+  input  logic                    force_data_overwrite_i,
   input  logic                    start_i,
   input  logic                    key_clear_i,
+  input  logic                    data_in_clear_i,
   input  logic                    data_out_clear_i,
 
   // I/O register read/write enables
@@ -24,13 +25,15 @@ module aes_control #(
   input  logic [7:0]              key_init_qe_i,
   input  logic [3:0]              data_out_re_i,
 
-  // Control ouptuts cipher data path
+  // Control outputs cipher data path
   output aes_pkg::state_sel_e     state_sel_o,
   output logic                    state_we_o,
   output aes_pkg::add_rk_sel_e    add_rk_sel_o,
 
   // Control outputs key expand data path
   output aes_pkg::mode_e          key_expand_mode_o,
+  output aes_pkg::key_init_sel_e  key_init_sel_o,
+  output logic [7:0]              key_init_we_o,
   output aes_pkg::key_full_sel_e  key_full_sel_o,
   output logic                    key_full_we_o,
   output aes_pkg::key_dec_sel_e   key_dec_sel_o,
@@ -41,16 +44,21 @@ module aes_control #(
   output aes_pkg::key_words_sel_e key_words_sel_o,
   output aes_pkg::round_key_sel_e round_key_sel_o,
 
-  // Output registers control
+  // Key/data registers
+  output logic                    data_in_we_o,
   output logic                    data_out_we_o,
 
-  // To I/O registers
+  // Trigger register
   output logic                    start_o,
   output logic                    start_we_o,
   output logic                    key_clear_o,
   output logic                    key_clear_we_o,
+  output logic                    data_in_clear_o,
+  output logic                    data_in_clear_we_o,
   output logic                    data_out_clear_o,
   output logic                    data_out_clear_we_o,
+
+  // Status register
   output logic                    output_valid_o,
   output logic                    output_valid_we_o,
   output logic                    input_ready_o,
@@ -64,8 +72,8 @@ module aes_control #(
   import aes_pkg::*;
 
   // Types
-  typedef enum logic [1:0] {
-    IDLE, INIT, ROUND, FINISH
+  typedef enum logic [2:0] {
+    IDLE, INIT, ROUND, FINISH, CLEAR
   } aes_ctrl_e;
 
   aes_ctrl_e aes_ctrl_ns, aes_ctrl_cs;
@@ -75,6 +83,7 @@ module aes_control #(
   logic       data_in_new;
   logic       data_in_load;
 
+  logic       key_init_clear;
   logic [7:0] key_init_new_d, key_init_new_q;
   logic       key_init_new;
   logic       dec_key_gen;
@@ -105,6 +114,8 @@ module aes_control #(
     add_rk_sel_o = ADD_RK_ROUND;
 
     // Key expand data path
+    key_init_sel_o     = KEY_INIT_INPUT;
+    key_init_we_o      = 8'h00;
     key_full_sel_o     = KEY_FULL_ROUND;
     key_full_we_o      = 1'b0;
     key_dec_sel_o      = KEY_DEC_EXPAND;
@@ -117,6 +128,7 @@ module aes_control #(
     // Trigger register control
     start_we_o          = 1'b0;
     key_clear_we_o      = 1'b0;
+    data_in_clear_we_o  = 1'b0;
     data_out_clear_we_o = 1'b0;
 
     // Status register
@@ -128,6 +140,7 @@ module aes_control #(
     // Key, data I/O register control
     dec_key_gen   = 1'b0;
     data_in_load  = 1'b0;
+    data_in_we_o  = 1'b0;
     data_out_we_o = 1'b0;
 
     // FSM
@@ -175,22 +188,14 @@ module aes_control #(
           start_we_o  = 1'b1;
 
           aes_ctrl_ns = INIT;
-        end else begin
-          if (key_clear_i) begin
-            key_full_sel_o = KEY_FULL_CLEAR;
-            key_full_we_o  = 1'b1;
-            key_dec_sel_o  = KEY_DEC_CLEAR;
-            key_dec_we_o   = 1'b1;
-            key_clear_we_o = 1'b1;
-          end
-          if (data_out_clear_i) begin
-            add_rk_sel_o        = ADD_RK_INIT;
-            key_words_sel_o     = KEY_WORDS_ZERO;
-            round_key_sel_o     = ROUND_KEY_DIRECT;
-            data_out_we_o       = 1'b1;
-            data_out_clear_we_o = 1'b1;
-          end
+        end else if (key_clear_i || data_in_clear_i || data_out_clear_i) begin
+          idle_o      = 1'b0;
+          idle_we_o   = 1'b1;
+
+          aes_ctrl_ns = CLEAR;
         end
+
+        key_init_we_o = idle_o ? key_init_qe_i : 8'h00;
       end
 
       INIT: begin
@@ -351,6 +356,31 @@ module aes_control #(
         end
       end
 
+      CLEAR: begin
+        if (key_clear_i) begin
+          key_init_sel_o = KEY_INIT_CLEAR;
+          key_init_we_o  = 8'hFF;
+          key_full_sel_o = KEY_FULL_CLEAR;
+          key_full_we_o  = 1'b1;
+          key_dec_sel_o  = KEY_DEC_CLEAR;
+          key_dec_we_o   = 1'b1;
+          key_clear_we_o = 1'b1;
+        end
+        if (data_in_clear_i) begin
+          data_in_we_o       = 1'b1;
+          data_in_clear_we_o = 1'b1;
+        end
+        if (data_out_clear_i) begin
+          add_rk_sel_o        = ADD_RK_INIT;
+          key_words_sel_o     = KEY_WORDS_ZERO;
+          round_key_sel_o     = ROUND_KEY_DIRECT;
+          data_out_we_o       = 1'b1;
+          data_out_clear_we_o = 1'b1;
+        end
+
+        aes_ctrl_ns = IDLE;
+      end
+
       default: aes_ctrl_ns = aes_ctrl_e'(1'bX);
     endcase
   end
@@ -374,10 +404,11 @@ module aes_control #(
 
   // Detect new key, new input, output read
   // Edge detectors are cleared by the FSM
-  assign key_init_new_d = dec_key_gen ? '0 : key_init_new_q | key_init_qe_i;
+  assign key_init_clear = (key_init_sel_o == KEY_INIT_CLEAR) & (&key_init_we_o);
+  assign key_init_new_d = (dec_key_gen | key_init_clear) ? '0 : (key_init_new_q | key_init_qe_i);
   assign key_init_new   = &key_init_new_d;
 
-  assign data_in_new_d = data_in_load ? '0 : data_in_new_q | data_in_qe_i;
+  assign data_in_new_d = (data_in_load | data_in_we_o) ? '0 : (data_in_new_q | data_in_qe_i);
   assign data_in_new   = &data_in_new_d;
 
   assign data_out_read_d = data_out_we_o ? '0 : data_out_read_q | data_out_re_i;
@@ -407,9 +438,9 @@ module aes_control #(
     end
   end
 
-  // Clear once all input regs have been written
+  // Clear once all input regs have been written, or when input clear is requested
   assign input_ready_o     = ~data_in_new;
-  assign input_ready_we_o  =  data_in_new | data_in_load;
+  assign input_ready_we_o  =  data_in_new | data_in_load | data_in_we_o;
 
   assign key_expand_mode_o  = (dec_key_gen_d || dec_key_gen_q) ? AES_ENC : mode_i;
   assign key_expand_round_o = round_d;
@@ -417,6 +448,7 @@ module aes_control #(
   // Trigger register, the control only ever clears these
   assign start_o             = 1'b0;
   assign key_clear_o         = 1'b0;
+  assign data_in_clear_o     = 1'b0;
   assign data_out_clear_o    = 1'b0;
 
 endmodule
diff --git a/hw/ip/aes/rtl/aes_core.sv b/hw/ip/aes/rtl/aes_core.sv
index 7ebe92ddf1f29..b4afff317e085 100644
--- a/hw/ip/aes/rtl/aes_core.sv
+++ b/hw/ip/aes/rtl/aes_core.sv
@@ -21,11 +21,17 @@ module aes_core #(
   // Signals
   logic     [3:0][31:0] data_in;
   logic     [3:0]       data_in_qe;
+  logic                 data_in_we;
   logic     [7:0][31:0] key_init;
   logic     [7:0]       key_init_qe;
 
-  mode_e                mode, key_expand_mode;
-  key_len_e             key_len_q, key_len;
+  logic                 ctrl_qe;
+  logic                 ctrl_we;
+  mode_e                mode_d, mode_q;
+  key_len_e             key_len;
+  key_len_e             key_len_d, key_len_q;
+  logic                 manual_start_trigger_q;
+  logic                 force_data_overwrite_q;
 
   logic [3:0][3:0][7:0] state_init;
   logic [3:0][3:0][7:0] state_d;
@@ -40,6 +46,10 @@ module aes_core #(
   logic [3:0][3:0][7:0] add_round_key_out;
   add_rk_sel_e          add_round_key_in_sel;
 
+  logic     [7:0][31:0] key_init_d;
+  logic     [7:0][31:0] key_init_q;
+  logic     [7:0]       key_init_we;
+  key_init_sel_e        key_init_sel;
   logic     [7:0][31:0] key_full_d;
   logic     [7:0][31:0] key_full_q;
   logic                 key_full_we;
@@ -49,6 +59,7 @@ module aes_core #(
   logic                 key_dec_we;
   key_dec_sel_e         key_dec_sel;
   logic     [7:0][31:0] key_expand_out;
+  mode_e                key_expand_mode;
   logic                 key_expand_step;
   logic                 key_expand_clear;
   logic           [3:0] key_expand_round;
@@ -66,62 +77,55 @@ module aes_core #(
 
   // Unused signals
   logic     [3:0][31:0] unused_data_out_q;
-  logic                 unused_mode_qe;
-  logic                 unused_manual_start_trigger_qe;
-  logic                 unused_force_data_overwrite_qe;
+
+  ////////////
+  // Inputs //
+  ////////////
 
   // Inputs
-  assign key_init[0] = reg2hw.key[0].q;
-  assign key_init[1] = reg2hw.key[1].q;
-  assign key_init[2] = reg2hw.key[2].q;
-  assign key_init[3] = reg2hw.key[3].q;
-  assign key_init[4] = reg2hw.key[4].q;
-  assign key_init[5] = reg2hw.key[5].q;
-  assign key_init[6] = reg2hw.key[6].q;
-  assign key_init[7] = reg2hw.key[7].q;
-
-  assign key_init_qe = {reg2hw.key[7].qe, reg2hw.key[6].qe, reg2hw.key[5].qe, reg2hw.key[4].qe,
-                        reg2hw.key[3].qe, reg2hw.key[2].qe, reg2hw.key[1].qe, reg2hw.key[0].qe};
-
-  assign data_in[0] = reg2hw.data_in[0].q;
-  assign data_in[1] = reg2hw.data_in[1].q;
-  assign data_in[2] = reg2hw.data_in[2].q;
-  assign data_in[3] = reg2hw.data_in[3].q;
-
-  assign data_in_qe = {reg2hw.data_in[3].qe, reg2hw.data_in[2].qe,
-                       reg2hw.data_in[1].qe, reg2hw.data_in[0].qe};
+  always_comb begin : key_init_get
+    for (int i=0; i<8; i++) begin
+      key_init[i]    = reg2hw.key[i].q;
+      key_init_qe[i] = reg2hw.key[i].qe;
+    end
+  end
 
-  // Convert input data to state (every input data word contains one state column)
-  assign state_init = aes_transpose(data_in);
+  always_comb begin : data_in_get
+    for (int i=0; i<4; i++) begin
+      data_in[i]    = reg2hw.data_in[i].q;
+      data_in_qe[i] = reg2hw.data_in[i].qe;
+    end
+  end
 
-  assign mode = mode_e'(reg2hw.ctrl.mode.q);
+  always_comb begin : data_out_get
+    for (int i=0; i<4; i++) begin
+      // data_out is actually hwo, but we need hrw for hwre
+      unused_data_out_q[i] = reg2hw.data_out[i].q;
+      data_out_re[i]       = reg2hw.data_out[i].re;
+    end
+  end
+
+  assign mode_d = mode_e'(reg2hw.ctrl.mode.q);
 
-  assign key_len_q = key_len_e'(reg2hw.ctrl.key_len.q);
+  assign key_len = key_len_e'(reg2hw.ctrl.key_len.q);
   always_comb begin : get_key_len
-    unique case (key_len_q)
-      AES_128: key_len = AES_128;
-      AES_256: key_len = AES_256;
-      AES_192: begin
-        key_len = AES192Enable ? AES_192 : AES_128;
-      end
-      default: key_len = AES_128; // unsupported values are mapped to AES_128
+    unique case (key_len)
+      AES_128: key_len_d = AES_128;
+      AES_256: key_len_d = AES_256;
+      AES_192: key_len_d = AES192Enable ? AES_192 : AES_128;
+      default: key_len_d = AES_128; // unsupported values are mapped to AES_128
     endcase
   end
 
-  assign data_out_re = {reg2hw.data_out[3].re, reg2hw.data_out[2].re,
-                        reg2hw.data_out[1].re, reg2hw.data_out[0].re};
+  assign ctrl_qe = reg2hw.ctrl.mode.qe & reg2hw.ctrl.key_len.qe &
+      reg2hw.ctrl.manual_start_trigger.qe & reg2hw.ctrl.force_data_overwrite.qe;
 
-  // Unused inputs
-  // data_out is actually hwo, but we need hrw for hwre
-  assign unused_data_out_q[0] = reg2hw.data_out[0].q;
-  assign unused_data_out_q[1] = reg2hw.data_out[1].q;
-  assign unused_data_out_q[2] = reg2hw.data_out[2].q;
-  assign unused_data_out_q[3] = reg2hw.data_out[3].q;
+  //////////
+  // Data //
+  //////////
 
-  // key_len is hrw and hwqe, other fields of ctrl reg are hro and don't need hwqe
-  assign unused_mode_qe                 = reg2hw.ctrl.mode.qe;
-  assign unused_manual_start_trigger_qe = reg2hw.ctrl.manual_start_trigger.qe;
-  assign unused_force_data_overwrite_qe = reg2hw.ctrl.force_data_overwrite.qe;
+  // Convert input data to state (every input data word contains one state column)
+  assign state_init = aes_transpose(data_in);
 
   // State registers
   always_comb begin : state_mux
@@ -143,19 +147,19 @@ module aes_core #(
 
   // Cipher data path
   aes_sub_bytes aes_sub_bytes (
-    .mode_i ( mode          ),
+    .mode_i ( mode_q        ),
     .data_i ( state_q       ),
     .data_o ( sub_bytes_out )
   );
 
   aes_shift_rows aes_shift_rows (
-    .mode_i ( mode           ),
+    .mode_i ( mode_q         ),
     .data_i ( sub_bytes_out  ),
     .data_o ( shift_rows_out )
   );
 
   aes_mix_columns aes_mix_columns (
-    .mode_i ( mode            ),
+    .mode_i ( mode_q          ),
     .data_i ( shift_rows_out  ),
     .data_o ( mix_columns_out )
   );
@@ -171,10 +175,35 @@ module aes_core #(
 
   assign add_round_key_out = add_round_key_in ^ round_key;
 
+  /////////
+  // Key //
+  /////////
+
+  // Initial Key registers
+  always_comb begin : key_init_mux
+    unique case (key_init_sel)
+      KEY_INIT_INPUT: key_init_d = key_init;
+      KEY_INIT_CLEAR: key_init_d = '0;
+      default:        key_init_d = 'X;
+    endcase
+  end
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin : key_init_reg
+    if (!rst_ni) begin
+      key_init_q <= '0;
+    end else begin
+      for (int i=0; i<8; i++) begin
+        if (key_init_we[i]) begin
+          key_init_q[i] <= key_init_d[i];
+        end
+      end
+    end
+  end
+
   // Full Key registers
   always_comb begin : key_full_mux
     unique case (key_full_sel)
-      KEY_FULL_ENC_INIT: key_full_d = key_init;
+      KEY_FULL_ENC_INIT: key_full_d = key_init_q;
       KEY_FULL_DEC_INIT: key_full_d = key_dec_q;
       KEY_FULL_ROUND:    key_full_d = key_expand_out;
       KEY_FULL_CLEAR:    key_full_d = '0;
@@ -217,7 +246,7 @@ module aes_core #(
     .step_i    ( key_expand_step  ),
     .clear_i   ( key_expand_clear ),
     .round_i   ( key_expand_round ),
-    .key_len_i ( key_len          ),
+    .key_len_i ( key_len_q        ),
     .key_i     ( key_full_q       ),
     .key_o     ( key_expand_out   )
   );
@@ -249,20 +278,9 @@ module aes_core #(
     endcase
   end
 
-  // Output registers
-  always_comb begin : conv_add_rk_out_to_data_out
-    for (int i=0; i<4; i++) begin
-      data_out_d[i] = aes_col_get(add_round_key_out, i);
-    end
-  end
-
-  always_ff @(posedge clk_i or negedge rst_ni) begin : data_out_reg
-    if (!rst_ni) begin
-      data_out_q <= '0;
-    end else if (data_out_we) begin
-      data_out_q <= data_out_d;
-    end
-  end
+  /////////////
+  // Control //
+  /////////////
 
   // Control
   aes_control #(
@@ -271,12 +289,13 @@ module aes_core #(
     .clk_i                  ( clk_i                              ),
     .rst_ni                 ( rst_ni                             ),
 
-    .mode_i                 ( mode                               ),
-    .key_len_i              ( key_len                            ),
-    .force_data_overwrite_i ( reg2hw.ctrl.force_data_overwrite.q ),
-    .manual_start_trigger_i ( reg2hw.ctrl.manual_start_trigger.q ),
+    .mode_i                 ( mode_q                             ),
+    .key_len_i              ( key_len_q                          ),
+    .manual_start_trigger_i ( manual_start_trigger_q             ),
+    .force_data_overwrite_i ( force_data_overwrite_q             ),
     .start_i                ( reg2hw.trigger.start.q             ),
     .key_clear_i            ( reg2hw.trigger.key_clear.q         ),
+    .data_in_clear_i        ( reg2hw.trigger.data_in_clear.q     ),
     .data_out_clear_i       ( reg2hw.trigger.data_out_clear.q    ),
 
     .data_in_qe_i           ( data_in_qe                         ),
@@ -286,7 +305,10 @@ module aes_core #(
     .state_sel_o            ( state_sel                          ),
     .state_we_o             ( state_we                           ),
     .add_rk_sel_o           ( add_round_key_in_sel               ),
+
     .key_expand_mode_o      ( key_expand_mode                    ),
+    .key_init_sel_o         ( key_init_sel                       ),
+    .key_init_we_o          ( key_init_we                        ),
     .key_full_sel_o         ( key_full_sel                       ),
     .key_full_we_o          ( key_full_we                        ),
     .key_dec_sel_o          ( key_dec_sel                        ),
@@ -297,14 +319,18 @@ module aes_core #(
     .key_words_sel_o        ( key_words_sel                      ),
     .round_key_sel_o        ( round_key_sel                      ),
 
+    .data_in_we_o           ( data_in_we                         ),
     .data_out_we_o          ( data_out_we                        ),
 
     .start_o                ( hw2reg.trigger.start.d             ),
     .start_we_o             ( hw2reg.trigger.start.de            ),
     .key_clear_o            ( hw2reg.trigger.key_clear.d         ),
     .key_clear_we_o         ( hw2reg.trigger.key_clear.de        ),
+    .data_in_clear_o        ( hw2reg.trigger.data_in_clear.d     ),
+    .data_in_clear_we_o     ( hw2reg.trigger.data_in_clear.de    ),
     .data_out_clear_o       ( hw2reg.trigger.data_out_clear.d    ),
     .data_out_clear_we_o    ( hw2reg.trigger.data_out_clear.de   ),
+
     .output_valid_o         ( hw2reg.status.output_valid.d       ),
     .output_valid_we_o      ( hw2reg.status.output_valid.de      ),
     .input_ready_o          ( hw2reg.status.input_ready.d        ),
@@ -315,13 +341,59 @@ module aes_core #(
     .stall_we_o             ( hw2reg.status.stall.de             )
   );
 
+  // Input data register clear
+  always_comb begin : data_in_reg_clear
+    for (int i=0; i<4; i++) begin
+      hw2reg.data_in[i].d  = '0;
+      hw2reg.data_in[i].de = data_in_we;
+    end
+  end
+
+  // Control register
+  assign ctrl_we = ctrl_qe & hw2reg.status.idle.d;
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin : ctrl_reg
+    if (!rst_ni) begin
+      mode_q                 <= AES_ENC;
+      key_len_q              <= AES_128;
+      manual_start_trigger_q <= '0;
+      force_data_overwrite_q <= '0;
+    end else if (ctrl_we) begin
+      mode_q                 <= mode_d;
+      key_len_q              <= key_len_d;
+      manual_start_trigger_q <= reg2hw.ctrl.manual_start_trigger.q;
+      force_data_overwrite_q <= reg2hw.ctrl.force_data_overwrite.q;
+    end
+  end
+
+  /////////////
+  // Outputs //
+  /////////////
+
+  // Convert output state to output data (every state column corresponds to one output word)
+  assign data_out_d = aes_transpose(add_round_key_out);
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin : data_out_reg
+    if (!rst_ni) begin
+      data_out_q <= '0;
+    end else if (data_out_we) begin
+      data_out_q <= data_out_d;
+    end
+  end
+
   // Outputs
-  assign hw2reg.data_out[0].d = data_out_q[0];
-  assign hw2reg.data_out[1].d = data_out_q[1];
-  assign hw2reg.data_out[2].d = data_out_q[2];
-  assign hw2reg.data_out[3].d = data_out_q[3];
+  always_comb begin : key_reg_put
+    for (int i=0; i<8; i++) begin
+      hw2reg.key[i].d  = key_init_q[i];
+    end
+  end
+
+  always_comb begin : data_out_put
+    for (int i=0; i<4; i++) begin
+      hw2reg.data_out[i].d = data_out_q[i];
+    end
+  end
 
-  assign hw2reg.ctrl.key_len.d  = {key_len};
-  assign hw2reg.ctrl.key_len.de = reg2hw.ctrl.key_len.qe;
+  assign hw2reg.ctrl.key_len.d  = {key_len_q};
 
 endmodule
diff --git a/hw/ip/aes/rtl/aes_pkg.sv b/hw/ip/aes/rtl/aes_pkg.sv
index 004bb5d3fd242..ebaf949e47aae 100644
--- a/hw/ip/aes/rtl/aes_pkg.sv
+++ b/hw/ip/aes/rtl/aes_pkg.sv
@@ -29,6 +29,11 @@ typedef enum logic [1:0] {
   ADD_RK_FINAL
 } add_rk_sel_e;
 
+typedef enum logic {
+  KEY_INIT_INPUT,
+  KEY_INIT_CLEAR
+} key_init_sel_e;
+
 typedef enum logic [1:0] {
   KEY_FULL_ENC_INIT,
   KEY_FULL_DEC_INIT,
diff --git a/hw/ip/aes/rtl/aes_reg_pkg.sv b/hw/ip/aes/rtl/aes_reg_pkg.sv
index 1bd03a3cd8b7c..7a49cf1adab7a 100644
--- a/hw/ip/aes/rtl/aes_reg_pkg.sv
+++ b/hw/ip/aes/rtl/aes_reg_pkg.sv
@@ -10,111 +10,139 @@ package aes_reg_pkg;
   localparam int NumRegsKey = 8;
   localparam int NumRegsData = 4;
 
-/////////////////////////////////////////////////////////////////////
-// Typedefs for multiregs
-/////////////////////////////////////////////////////////////////////
-
-typedef struct packed {
-  logic [31:0] q;
-  logic qe;
-} aes_reg2hw_key_mreg_t;
-typedef struct packed {
-  logic [31:0] q;
-  logic qe;
-} aes_reg2hw_data_in_mreg_t;
-typedef struct packed {
-  logic [31:0] q;
-  logic re;
-} aes_reg2hw_data_out_mreg_t;
-
-typedef struct packed {
-  logic [31:0] d;
-} aes_hw2reg_data_out_mreg_t;
-
-/////////////////////////////////////////////////////////////////////
-// Register to internal design logic
-/////////////////////////////////////////////////////////////////////
-
-typedef struct packed {
-  aes_reg2hw_key_mreg_t [7:0] key; // [540:277]
-  aes_reg2hw_data_in_mreg_t [3:0] data_in; // [276:145]
-  aes_reg2hw_data_out_mreg_t [3:0] data_out; // [144:13]
-  struct packed {
-    struct packed {
-      logic q; // [12]
-      logic qe; // [11]
+  ////////////////////////////
+  // Typedefs for registers //
+  ////////////////////////////
+  typedef struct packed {
+    logic [31:0] q;
+    logic        qe;
+  } aes_reg2hw_key_mreg_t;
+
+  typedef struct packed {
+    logic [31:0] q;
+    logic        qe;
+  } aes_reg2hw_data_in_mreg_t;
+
+  typedef struct packed {
+    logic [31:0] q;
+    logic        re;
+  } aes_reg2hw_data_out_mreg_t;
+
+  typedef struct packed {
+    struct packed {
+      logic        q;
+      logic        qe;
     } mode;
     struct packed {
-      logic [2:0] q; // [10:8]
-      logic qe; // [7]
+      logic [2:0]  q;
+      logic        qe;
     } key_len;
     struct packed {
-      logic q; // [6]
-      logic qe; // [5]
+      logic        q;
+      logic        qe;
     } manual_start_trigger;
     struct packed {
-      logic q; // [4]
-      logic qe; // [3]
+      logic        q;
+      logic        qe;
     } force_data_overwrite;
-  } ctrl;
-  struct packed {
+  } aes_reg2hw_ctrl_reg_t;
+
+  typedef struct packed {
     struct packed {
-      logic q; // [2]
+      logic        q;
     } start;
     struct packed {
-      logic q; // [1]
+      logic        q;
     } key_clear;
     struct packed {
-      logic q; // [0]
+      logic        q;
+    } data_in_clear;
+    struct packed {
+      logic        q;
     } data_out_clear;
-  } trigger;
-} aes_reg2hw_t;
+  } aes_reg2hw_trigger_reg_t;
+
+
+  typedef struct packed {
+    logic [31:0] d;
+  } aes_hw2reg_key_mreg_t;
 
-/////////////////////////////////////////////////////////////////////
-// Internal design logic to register
-/////////////////////////////////////////////////////////////////////
+  typedef struct packed {
+    logic [31:0] d;
+    logic        de;
+  } aes_hw2reg_data_in_mreg_t;
 
-typedef struct packed {
-  aes_hw2reg_data_out_mreg_t [3:0] data_out; // [145:18]
-  struct packed {
+  typedef struct packed {
+    logic [31:0] d;
+  } aes_hw2reg_data_out_mreg_t;
+
+  typedef struct packed {
     struct packed {
-      logic [2:0] d; // [17:15]
-      logic de; // [14]
+      logic [2:0]  d;
     } key_len;
-  } ctrl;
-  struct packed {
+  } aes_hw2reg_ctrl_reg_t;
+
+  typedef struct packed {
     struct packed {
-      logic d; // [13]
-      logic de; // [12]
+      logic        d;
+      logic        de;
     } start;
     struct packed {
-      logic d; // [11]
-      logic de; // [10]
+      logic        d;
+      logic        de;
     } key_clear;
     struct packed {
-      logic d; // [9]
-      logic de; // [8]
+      logic        d;
+      logic        de;
+    } data_in_clear;
+    struct packed {
+      logic        d;
+      logic        de;
     } data_out_clear;
-  } trigger;
-  struct packed {
+  } aes_hw2reg_trigger_reg_t;
+
+  typedef struct packed {
     struct packed {
-      logic d; // [7]
-      logic de; // [6]
+      logic        d;
+      logic        de;
     } idle;
     struct packed {
-      logic d; // [5]
-      logic de; // [4]
+      logic        d;
+      logic        de;
     } stall;
     struct packed {
-      logic d; // [3]
-      logic de; // [2]
+      logic        d;
+      logic        de;
     } output_valid;
     struct packed {
-      logic d; // [1]
-      logic de; // [0]
+      logic        d;
+      logic        de;
     } input_ready;
-  } status;
-} aes_hw2reg_t;
+  } aes_hw2reg_status_reg_t;
+
+
+  ///////////////////////////////////////
+  // Register to internal design logic //
+  ///////////////////////////////////////
+  typedef struct packed {
+    aes_reg2hw_key_mreg_t [7:0] key; // [541:278]
+    aes_reg2hw_data_in_mreg_t [3:0] data_in; // [277:146]
+    aes_reg2hw_data_out_mreg_t [3:0] data_out; // [145:14]
+    aes_reg2hw_ctrl_reg_t ctrl; // [13:4]
+    aes_reg2hw_trigger_reg_t trigger; // [3:0]
+  } aes_reg2hw_t;
+
+  ///////////////////////////////////////
+  // Internal design logic to register //
+  ///////////////////////////////////////
+  typedef struct packed {
+    aes_hw2reg_key_mreg_t [7:0] key; // [534:279]
+    aes_hw2reg_data_in_mreg_t [3:0] data_in; // [278:147]
+    aes_hw2reg_data_out_mreg_t [3:0] data_out; // [146:19]
+    aes_hw2reg_ctrl_reg_t ctrl; // [18:9]
+    aes_hw2reg_trigger_reg_t trigger; // [8:5]
+    aes_hw2reg_status_reg_t status; // [4:5]
+  } aes_hw2reg_t;
 
   // Register Address
   parameter AES_KEY0_OFFSET = 7'h 0;
diff --git a/hw/ip/aes/rtl/aes_reg_top.sv b/hw/ip/aes/rtl/aes_reg_top.sv
index 70207d044fa41..dd6b96eb12f29 100644
--- a/hw/ip/aes/rtl/aes_reg_top.sv
+++ b/hw/ip/aes/rtl/aes_reg_top.sv
@@ -104,22 +104,25 @@ module aes_reg_top (
   logic ctrl_mode_qs;
   logic ctrl_mode_wd;
   logic ctrl_mode_we;
+  logic ctrl_mode_re;
   logic [2:0] ctrl_key_len_qs;
   logic [2:0] ctrl_key_len_wd;
   logic ctrl_key_len_we;
+  logic ctrl_key_len_re;
   logic ctrl_manual_start_trigger_qs;
   logic ctrl_manual_start_trigger_wd;
   logic ctrl_manual_start_trigger_we;
+  logic ctrl_manual_start_trigger_re;
   logic ctrl_force_data_overwrite_qs;
   logic ctrl_force_data_overwrite_wd;
   logic ctrl_force_data_overwrite_we;
-  logic trigger_start_qs;
+  logic ctrl_force_data_overwrite_re;
   logic trigger_start_wd;
   logic trigger_start_we;
-  logic trigger_key_clear_qs;
   logic trigger_key_clear_wd;
   logic trigger_key_clear_we;
-  logic trigger_data_out_clear_qs;
+  logic trigger_data_in_clear_wd;
+  logic trigger_data_in_clear_we;
   logic trigger_data_out_clear_wd;
   logic trigger_data_out_clear_we;
   logic status_idle_qs;
@@ -130,210 +133,130 @@ module aes_reg_top (
   // Register instances
 
   // Subregister 0 of Multireg key
-  // R[key0]: V(False)
+  // R[key0]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key0 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key0_we),
     .wd     (key0_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[0].d),
+    .qre    (),
     .qe     (reg2hw.key[0].qe),
     .q      (reg2hw.key[0].q ),
-
     .qs     ()
   );
 
   // Subregister 1 of Multireg key
-  // R[key1]: V(False)
+  // R[key1]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key1 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key1_we),
     .wd     (key1_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[1].d),
+    .qre    (),
     .qe     (reg2hw.key[1].qe),
     .q      (reg2hw.key[1].q ),
-
     .qs     ()
   );
 
   // Subregister 2 of Multireg key
-  // R[key2]: V(False)
+  // R[key2]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key2 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key2_we),
     .wd     (key2_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[2].d),
+    .qre    (),
     .qe     (reg2hw.key[2].qe),
     .q      (reg2hw.key[2].q ),
-
     .qs     ()
   );
 
   // Subregister 3 of Multireg key
-  // R[key3]: V(False)
+  // R[key3]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key3 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key3_we),
     .wd     (key3_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[3].d),
+    .qre    (),
     .qe     (reg2hw.key[3].qe),
     .q      (reg2hw.key[3].q ),
-
     .qs     ()
   );
 
   // Subregister 4 of Multireg key
-  // R[key4]: V(False)
+  // R[key4]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key4 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key4_we),
     .wd     (key4_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[4].d),
+    .qre    (),
     .qe     (reg2hw.key[4].qe),
     .q      (reg2hw.key[4].q ),
-
     .qs     ()
   );
 
   // Subregister 5 of Multireg key
-  // R[key5]: V(False)
+  // R[key5]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key5 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key5_we),
     .wd     (key5_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[5].d),
+    .qre    (),
     .qe     (reg2hw.key[5].qe),
     .q      (reg2hw.key[5].q ),
-
     .qs     ()
   );
 
   // Subregister 6 of Multireg key
-  // R[key6]: V(False)
+  // R[key6]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key6 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key6_we),
     .wd     (key6_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[6].d),
+    .qre    (),
     .qe     (reg2hw.key[6].qe),
     .q      (reg2hw.key[6].q ),
-
     .qs     ()
   );
 
   // Subregister 7 of Multireg key
-  // R[key7]: V(False)
+  // R[key7]: V(True)
 
-  prim_subreg #(
-    .DW      (32),
-    .SWACCESS("WO"),
-    .RESVAL  (32'h0)
+  prim_subreg_ext #(
+    .DW    (32)
   ) u_key7 (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (1'b0),
     .we     (key7_we),
     .wd     (key7_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      (hw2reg.key[7].d),
+    .qre    (),
     .qe     (reg2hw.key[7].qe),
     .q      (reg2hw.key[7].q ),
-
     .qs     ()
   );
 
@@ -355,8 +278,8 @@ module aes_reg_top (
     .wd     (data_in0_wd),
 
     // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
+    .de     (hw2reg.data_in[0].de),
+    .d      (hw2reg.data_in[0].d ),
 
     // to internal hardware
     .qe     (reg2hw.data_in[0].qe),
@@ -381,8 +304,8 @@ module aes_reg_top (
     .wd     (data_in1_wd),
 
     // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
+    .de     (hw2reg.data_in[1].de),
+    .d      (hw2reg.data_in[1].d ),
 
     // to internal hardware
     .qe     (reg2hw.data_in[1].qe),
@@ -407,8 +330,8 @@ module aes_reg_top (
     .wd     (data_in2_wd),
 
     // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
+    .de     (hw2reg.data_in[2].de),
+    .d      (hw2reg.data_in[2].d ),
 
     // to internal hardware
     .qe     (reg2hw.data_in[2].qe),
@@ -433,8 +356,8 @@ module aes_reg_top (
     .wd     (data_in3_wd),
 
     // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
+    .de     (hw2reg.data_in[3].de),
+    .d      (hw2reg.data_in[3].d ),
 
     // to internal hardware
     .qe     (reg2hw.data_in[3].qe),
@@ -510,108 +433,64 @@ module aes_reg_top (
   );
 
 
-  // R[ctrl]: V(False)
+  // R[ctrl]: V(True)
 
   //   F[mode]: 0:0
-  prim_subreg #(
-    .DW      (1),
-    .SWACCESS("RW"),
-    .RESVAL  (1'h0)
+  prim_subreg_ext #(
+    .DW    (1)
   ) u_ctrl_mode (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (ctrl_mode_re),
     .we     (ctrl_mode_we),
     .wd     (ctrl_mode_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      ('0),
+    .qre    (),
     .qe     (reg2hw.ctrl.mode.qe),
     .q      (reg2hw.ctrl.mode.q ),
-
-    // to register interface (read)
     .qs     (ctrl_mode_qs)
   );
 
 
   //   F[key_len]: 3:1
-  prim_subreg #(
-    .DW      (3),
-    .SWACCESS("RW"),
-    .RESVAL  (3'h1)
+  prim_subreg_ext #(
+    .DW    (3)
   ) u_ctrl_key_len (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (ctrl_key_len_re),
     .we     (ctrl_key_len_we),
     .wd     (ctrl_key_len_wd),
-
-    // from internal hardware
-    .de     (hw2reg.ctrl.key_len.de),
-    .d      (hw2reg.ctrl.key_len.d ),
-
-    // to internal hardware
+    .d      (hw2reg.ctrl.key_len.d),
+    .qre    (),
     .qe     (reg2hw.ctrl.key_len.qe),
     .q      (reg2hw.ctrl.key_len.q ),
-
-    // to register interface (read)
     .qs     (ctrl_key_len_qs)
   );
 
 
   //   F[manual_start_trigger]: 4:4
-  prim_subreg #(
-    .DW      (1),
-    .SWACCESS("RW"),
-    .RESVAL  (1'h0)
+  prim_subreg_ext #(
+    .DW    (1)
   ) u_ctrl_manual_start_trigger (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (ctrl_manual_start_trigger_re),
     .we     (ctrl_manual_start_trigger_we),
     .wd     (ctrl_manual_start_trigger_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      ('0),
+    .qre    (),
     .qe     (reg2hw.ctrl.manual_start_trigger.qe),
     .q      (reg2hw.ctrl.manual_start_trigger.q ),
-
-    // to register interface (read)
     .qs     (ctrl_manual_start_trigger_qs)
   );
 
 
   //   F[force_data_overwrite]: 5:5
-  prim_subreg #(
-    .DW      (1),
-    .SWACCESS("RW"),
-    .RESVAL  (1'h0)
+  prim_subreg_ext #(
+    .DW    (1)
   ) u_ctrl_force_data_overwrite (
-    .clk_i   (clk_i    ),
-    .rst_ni  (rst_ni  ),
-
-    // from register interface
+    .re     (ctrl_force_data_overwrite_re),
     .we     (ctrl_force_data_overwrite_we),
     .wd     (ctrl_force_data_overwrite_wd),
-
-    // from internal hardware
-    .de     (1'b0),
-    .d      ('0  ),
-
-    // to internal hardware
+    .d      ('0),
+    .qre    (),
     .qe     (reg2hw.ctrl.force_data_overwrite.qe),
     .q      (reg2hw.ctrl.force_data_overwrite.q ),
-
-    // to register interface (read)
     .qs     (ctrl_force_data_overwrite_qs)
   );
 
@@ -621,7 +500,7 @@ module aes_reg_top (
   //   F[start]: 0:0
   prim_subreg #(
     .DW      (1),
-    .SWACCESS("RW"),
+    .SWACCESS("WO"),
     .RESVAL  (1'h0)
   ) u_trigger_start (
     .clk_i   (clk_i    ),
@@ -639,15 +518,14 @@ module aes_reg_top (
     .qe     (),
     .q      (reg2hw.trigger.start.q ),
 
-    // to register interface (read)
-    .qs     (trigger_start_qs)
+    .qs     ()
   );
 
 
   //   F[key_clear]: 1:1
   prim_subreg #(
     .DW      (1),
-    .SWACCESS("RW"),
+    .SWACCESS("WO"),
     .RESVAL  (1'h0)
   ) u_trigger_key_clear (
     .clk_i   (clk_i    ),
@@ -665,15 +543,39 @@ module aes_reg_top (
     .qe     (),
     .q      (reg2hw.trigger.key_clear.q ),
 
-    // to register interface (read)
-    .qs     (trigger_key_clear_qs)
+    .qs     ()
   );
 
 
-  //   F[data_out_clear]: 2:2
+  //   F[data_in_clear]: 2:2
   prim_subreg #(
     .DW      (1),
-    .SWACCESS("RW"),
+    .SWACCESS("WO"),
+    .RESVAL  (1'h0)
+  ) u_trigger_data_in_clear (
+    .clk_i   (clk_i    ),
+    .rst_ni  (rst_ni  ),
+
+    // from register interface
+    .we     (trigger_data_in_clear_we),
+    .wd     (trigger_data_in_clear_wd),
+
+    // from internal hardware
+    .de     (hw2reg.trigger.data_in_clear.de),
+    .d      (hw2reg.trigger.data_in_clear.d ),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.trigger.data_in_clear.q ),
+
+    .qs     ()
+  );
+
+
+  //   F[data_out_clear]: 3:3
+  prim_subreg #(
+    .DW      (1),
+    .SWACCESS("WO"),
     .RESVAL  (1'h0)
   ) u_trigger_data_out_clear (
     .clk_i   (clk_i    ),
@@ -691,8 +593,7 @@ module aes_reg_top (
     .qe     (),
     .q      (reg2hw.trigger.data_out_clear.q ),
 
-    // to register interface (read)
-    .qs     (trigger_data_out_clear_qs)
+    .qs     ()
   );
 
 
@@ -896,15 +797,19 @@ module aes_reg_top (
 
   assign ctrl_mode_we = addr_hit[16] & reg_we & ~wr_err;
   assign ctrl_mode_wd = reg_wdata[0];
+  assign ctrl_mode_re = addr_hit[16] && reg_re;
 
   assign ctrl_key_len_we = addr_hit[16] & reg_we & ~wr_err;
   assign ctrl_key_len_wd = reg_wdata[3:1];
+  assign ctrl_key_len_re = addr_hit[16] && reg_re;
 
   assign ctrl_manual_start_trigger_we = addr_hit[16] & reg_we & ~wr_err;
   assign ctrl_manual_start_trigger_wd = reg_wdata[4];
+  assign ctrl_manual_start_trigger_re = addr_hit[16] && reg_re;
 
   assign ctrl_force_data_overwrite_we = addr_hit[16] & reg_we & ~wr_err;
   assign ctrl_force_data_overwrite_wd = reg_wdata[5];
+  assign ctrl_force_data_overwrite_re = addr_hit[16] && reg_re;
 
   assign trigger_start_we = addr_hit[17] & reg_we & ~wr_err;
   assign trigger_start_wd = reg_wdata[0];
@@ -912,8 +817,11 @@ module aes_reg_top (
   assign trigger_key_clear_we = addr_hit[17] & reg_we & ~wr_err;
   assign trigger_key_clear_wd = reg_wdata[1];
 
+  assign trigger_data_in_clear_we = addr_hit[17] & reg_we & ~wr_err;
+  assign trigger_data_in_clear_wd = reg_wdata[2];
+
   assign trigger_data_out_clear_we = addr_hit[17] & reg_we & ~wr_err;
-  assign trigger_data_out_clear_wd = reg_wdata[2];
+  assign trigger_data_out_clear_wd = reg_wdata[3];
 
 
 
@@ -995,9 +903,10 @@ module aes_reg_top (
       end
 
       addr_hit[17]: begin
-        reg_rdata_next[0] = trigger_start_qs;
-        reg_rdata_next[1] = trigger_key_clear_qs;
-        reg_rdata_next[2] = trigger_data_out_clear_qs;
+        reg_rdata_next[0] = '0;
+        reg_rdata_next[1] = '0;
+        reg_rdata_next[2] = '0;
+        reg_rdata_next[3] = '0;
       end
 
       addr_hit[18]: begin
@@ -1021,6 +930,8 @@ module aes_reg_top (
 
   `ASSERT(en2addrHit, (reg_we || reg_re) |-> $onehot0(addr_hit), clk_i, !rst_ni)
 
+  // this is formulated as an assumption such that the FPV testbenches do disprove this
+  // property by mistake
   `ASSUME(reqParity, tl_reg_h2d.a_valid |-> tl_reg_h2d.a_user.parity_en == 1'b0, clk_i, !rst_ni)
 
 endmodule

PATCH_EOF
