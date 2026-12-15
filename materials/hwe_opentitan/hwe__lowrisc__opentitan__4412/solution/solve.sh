#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/kmac/lint/kmac.waiver b/hw/ip/kmac/lint/kmac.waiver
index 45e39610af454..92829cde86aab 100644
--- a/hw/ip/kmac/lint/kmac.waiver
+++ b/hw/ip/kmac/lint/kmac.waiver
@@ -18,3 +18,7 @@ waive -rules {HIER_NET_NOT_READ NOT_READ INPUT_NOT_READ} \
 waive -rules {TWO_STATE_TYPE} -location {kmac.sv} \
     -regexp {'tl_window_e' is of two state type} \
     -comment "Window enum is used to select, not synthesized"
+
+waive -rules {TAG_OVERLAP} -location {kmac_keymgr.sv} \
+    -regexp {Case tag expression '2'b1.* overlaps with previous tag} \
+    -comment "priority casez makes the condition check explicitly"
diff --git a/hw/ip/kmac/rtl/kmac_keymgr.sv b/hw/ip/kmac/rtl/kmac_keymgr.sv
index 9679e1329483c..51561bb533921 100644
--- a/hw/ip/kmac/rtl/kmac_keymgr.sv
+++ b/hw/ip/kmac/rtl/kmac_keymgr.sv
@@ -189,6 +189,10 @@ module kmac_keymgr
   // Mux selection signal
   mux_sel_e mux_sel;
 
+  // Error checking logic
+
+  kmac_pkg::err_t fsm_err, mux_err;
+
   /////////
   // FSM //
   /////////
@@ -212,7 +216,7 @@ module kmac_keymgr
     absorbed_o = 1'b 0;
 
     // Error
-    error_o = '{valid: 1'b 0, code: ErrNone, info: '0};
+    fsm_err = '{valid: 1'b 0, code: ErrNone, info: '0};
 
     unique case (st)
       StIdle: begin
@@ -223,9 +227,9 @@ module kmac_keymgr
         end else if (keymgr_data_i.valid && !keymgr_key_i.valid) begin
           st_d = StKeyMgrErrKeyNotValid;
 
-          error_o.valid = 1'b 1;
-          error_o.code = ErrKeyNotValid;
-          error_o.info = '0;
+          fsm_err.valid = 1'b 1;
+          fsm_err.code = ErrKeyNotValid;
+          fsm_err.info = '0;
         end else if (sw_cmd_i == CmdStart) begin
           st_d = StSw;
           // Software initiates the sequence
@@ -311,7 +315,7 @@ module kmac_keymgr
   // to OutLen. OutLen is pre-defined values. See `EncodeOutLen` parameter above.
   always_comb begin
     keymgr_data_ready = 1'b 0;
-    sw_ready_o = 1'b 0;
+    sw_ready_o = 1'b 1;
 
     kmac_valid_o = 1'b 0;
     kmac_data_o = '0;
@@ -351,6 +355,29 @@ module kmac_keymgr
     endcase
   end
 
+  // Error checking for Mux
+  always_comb begin
+    mux_err = '{valid: 1'b 0, code: ErrNone, info: '0};
+
+    if (mux_sel != SelSw) begin
+      if (sw_valid_i) begin
+        // If SW writes message into FIFO
+        mux_err = '{
+          valid: 1'b 1,
+          code: ErrSwPushedMsgFifo,
+          info: 24'({8'h 00, 8'(st), 8'(mux_sel)})
+        };
+      end else if (!(sw_cmd_i inside {CmdNone, CmdStart})) begin
+        // If SW issues command except start
+        mux_err = '{
+          valid: 1'b 1,
+          code: ErrSwPushedWrongCmd,
+          info: 24'(sw_cmd_i)
+        };
+      end
+    end
+  end
+
   // Keccak state Demux
   // Keccak state --> Register output is enabled when state is in StSw
   always_comb begin
@@ -409,6 +436,15 @@ module kmac_keymgr
                          : reg_key_data_i[i] ;
   end
 
+  // Error Reporting ==========================================================
+  always_comb begin
+    priority casez ({fsm_err.valid, mux_err.valid})
+      2'b ?1: error_o = mux_err;
+      2'b 1?: error_o = fsm_err;
+      default: error_o = '{valid: 1'b0, code: ErrNone, info: '0};
+    endcase
+  end
+
   ////////////////
   // Assertions //
   ////////////////
diff --git a/hw/ip/kmac/rtl/kmac_pkg.sv b/hw/ip/kmac/rtl/kmac_pkg.sv
index ba7dfc70694f4..6bec04990efd1 100644
--- a/hw/ip/kmac/rtl/kmac_pkg.sv
+++ b/hw/ip/kmac/rtl/kmac_pkg.sv
@@ -97,7 +97,18 @@ package kmac_pkg;
 
     // ErrKeyNotValid: KeyMgr interface raises an error if the secret key is
     // not valid when KeyMgr initiates KDF.
-    ErrKeyNotValid = 8'h 01
+    ErrKeyNotValid = 8'h 01,
+
+    // ErrSwPushMsgFifo: Sw writes data into Msg FIFO abruptly.
+    // This error occurs in below scenario:
+    //   - Sw does not send "Start" command to KMAC then writes data into
+    //     Msg FIFO
+    //   - Sw writes data into Msg FIFO when KeyMgr is in operating
+    ErrSwPushedMsgFifo = 8'h 02,
+
+    // ErrSwPushWrongCmd
+    //  - Sw writes any command except CmdStart when Idle.
+    ErrSwPushedWrongCmd = 8'h 03
   } err_code_e;
 
   typedef struct packed {

PATCH_EOF
