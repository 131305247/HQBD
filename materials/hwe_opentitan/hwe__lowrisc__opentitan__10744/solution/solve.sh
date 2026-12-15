#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/kmac/rtl/kmac.sv b/hw/ip/kmac/rtl/kmac.sv
index 433449c32b3bb..7ab0b793e83cd 100644
--- a/hw/ip/kmac/rtl/kmac.sv
+++ b/hw/ip/kmac/rtl/kmac.sv
@@ -182,7 +182,7 @@ module kmac
 
   // state is de-muxed in keymgr interface logic.
   // the output from keymgr logic goes into staterd module to be visible to SW
-  logic unused_reg_state_valid;
+  logic reg_state_valid;
   logic [sha3_pkg::StateW-1:0] reg_state [Share];
 
   // SHA3 Entropy interface
@@ -954,7 +954,7 @@ module kmac
     .keccak_state_i       (state),
 
     // to STATE TL Window
-    .reg_state_valid_o    (unused_reg_state_valid),
+    .reg_state_valid_o    (reg_state_valid),
     .reg_state_o          (reg_state),
 
     // Configuration: Sideloaded Key
@@ -1009,6 +1009,13 @@ module kmac
     .process_o (msgfifo2kmac_process)
   );
 
+  logic [sha3_pkg::StateW-1:0] reg_state_tl [Share];
+  always_comb begin
+    for (int i = 0 ; i < Share; i++) begin
+      reg_state_tl[i] = reg_state_valid ? reg_state[i] : 'b0;
+    end
+  end
+
   // State (Digest) reader
   kmac_staterd #(
     .AddrW     (9), // 512B
@@ -1020,7 +1027,7 @@ module kmac
     .tl_i (tl_win_h2d[WinState]),
     .tl_o (tl_win_d2h[WinState]),
 
-    .state_i (reg_state),
+    .state_i (reg_state_tl),
 
     .endian_swap_i (reg2hw.cfg_shadowed.state_endianness.q)
   );
diff --git a/hw/ip/kmac/rtl/kmac_app.sv b/hw/ip/kmac/rtl/kmac_app.sv
index 59ef2c89bcc41..992f3773d12a3 100644
--- a/hw/ip/kmac/rtl/kmac_app.sv
+++ b/hw/ip/kmac/rtl/kmac_app.sv
@@ -255,6 +255,10 @@ module kmac_app
   // state output
   // Mux selection signal
   app_mux_sel_e mux_sel;
+  app_mux_sel_e mux_sel_buf_output;
+  app_mux_sel_e mux_sel_buf_err_check;
+  app_mux_sel_e mux_sel_buf_key;
+  app_mux_sel_e mux_sel_buf_kmac;
 
   // Error checking logic
 
@@ -554,7 +558,7 @@ module kmac_app
     kmac_data_o = '0;
     kmac_mask_o = '0;
 
-    unique case (mux_sel)
+    unique case (mux_sel_buf_kmac)
       SelApp: begin
         // app_id is valid at this time
         kmac_valid_o = app_i[app_id].valid;
@@ -593,12 +597,12 @@ module kmac_app
   always_comb begin
     mux_err = '{valid: 1'b 0, code: ErrNone, info: '0};
 
-    if (mux_sel != SelSw && sw_valid_i) begin
+    if (mux_sel_buf_err_check != SelSw && sw_valid_i) begin
       // If SW writes message into FIFO
       mux_err = '{
         valid: 1'b 1,
         code: ErrSwPushedMsgFifo,
-        info: 24'({8'h 00, 8'(st), 8'(mux_sel)})
+        info: 24'({8'h 00, 8'(st), 8'(mux_sel_buf_err_check)})
       };
     end else if (app_active_o && sw_cmd_i != CmdNone) begin
       // If SW issues command except start
@@ -610,14 +614,50 @@ module kmac_app
     end
   end
 
+  prim_sec_anchor_buf #(
+   .Width(AppMuxWidth)
+  ) u_prim_buf_state_output_sel (
+    .in_i(mux_sel),
+    .out_o(mux_sel_buf_output)
+  );
+
+  prim_sec_anchor_buf #(
+   .Width(AppMuxWidth)
+  ) u_prim_buf_state_err_check (
+    .in_i(mux_sel),
+    .out_o(mux_sel_buf_err_check)
+  );
+
+  prim_sec_anchor_buf #(
+   .Width(AppMuxWidth)
+  ) u_prim_buf_state_kmac_sel (
+    .in_i(mux_sel),
+    .out_o(mux_sel_buf_kmac)
+  );
+
+  prim_sec_anchor_buf #(
+   .Width(AppMuxWidth)
+  ) u_prim_buf_state_key_sel (
+    .in_i(mux_sel),
+    .out_o(mux_sel_buf_key)
+  );
+
+  logic reg_state_valid;
+  prim_sec_anchor_buf #(
+   .Width(1)
+  ) u_prim_buf_state_output_valid (
+    .in_i(reg_state_valid),
+    .out_o(reg_state_valid_o)
+  );
+
   // Keccak state Demux
   // Keccak state --> Register output is enabled when state is in StSw
   always_comb begin
-    if (mux_sel == SelSw) begin
-      reg_state_valid_o = keccak_state_valid_i;
+    if ((mux_sel_buf_output == SelSw) && (lc_escalate_en_i == lc_ctrl_pkg::Off)) begin
+      reg_state_valid = keccak_state_valid_i;
       reg_state_o = keccak_state_i;
     end else begin
-      reg_state_valid_o = 1'b 0;
+      reg_state_valid = 1'b 0;
       reg_state_o = '{default:'0};
     end
   end
@@ -626,7 +666,8 @@ module kmac_app
   always_comb begin
     app_digest_done = 1'b 0;
     app_digest = '{default:'0};
-    if (st == StAppWait && absorbed_i) begin
+    if (st == StAppWait && absorbed_i &&
+        lc_escalate_en_i == lc_ctrl_pkg::Off) begin
       // SHA3 engine has calculated the hash. Return the data to KeyMgr
       app_digest_done = 1'b 1;
 
@@ -659,7 +700,7 @@ module kmac_app
 
   // Sideloaded key is used when KeyMgr KDF is active or !!CFG.sideload is set
   always_comb begin
-    if (keymgr_key_en_i || (mux_sel == SelApp)) begin
+    if (keymgr_key_en_i || (mux_sel_buf_key == SelApp)) begin
       // KeyLen is fixed to the $bits(sideloaded_key)
       key_len_o = SideloadedKey;
     end else begin
@@ -668,7 +709,7 @@ module kmac_app
   end
 
   for (genvar i = 0 ; i < Share ; i++) begin : g_key_assign
-    assign key_data_o[i] = (keymgr_key_en_i || (mux_sel == SelApp))
+    assign key_data_o[i] = (keymgr_key_en_i || (mux_sel_buf_key == SelApp))
                          ? keymgr_key[i]
                          : reg_key_data_i[i] ;
   end
diff --git a/hw/ip/kmac/rtl/kmac_pkg.sv b/hw/ip/kmac/rtl/kmac_pkg.sv
index 93a1ed81019d6..52634ea76143b 100644
--- a/hw/ip/kmac/rtl/kmac_pkg.sv
+++ b/hw/ip/kmac/rtl/kmac_pkg.sv
@@ -177,11 +177,30 @@ package kmac_pkg;
 
   // Exporting the app internal mux selection enum into the package. So that DV
   // can use this enum in its scoreboard.
-  typedef enum logic [2:0] {
-    SelNone   = 3'b 000,
-    SelApp    = 3'b 101,
-    SelOutLen = 3'b 110,
-    SelSw     = 3'b 010
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 3 -m 4 -n 5 \
+  //      -s 713832113 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: |||||||||||||||||||| (66.67%)
+  //  4: |||||||||| (33.33%)
+  //  5: --
+  //
+  // Minimum Hamming distance: 3
+  // Maximum Hamming distance: 4
+  // Minimum Hamming weight: 1
+  // Maximum Hamming weight: 4
+  //
+  localparam int AppMuxWidth = 5;
+  typedef enum logic [AppMuxWidth-1:0] {
+    SelNone   = 5'b10100,
+    SelApp    = 5'b11001,
+    SelOutLen = 5'b00010,
+    SelSw     = 5'b01111
   } app_mux_sel_e ;
 
 

PATCH_EOF
