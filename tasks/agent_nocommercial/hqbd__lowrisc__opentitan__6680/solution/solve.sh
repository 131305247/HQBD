#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/hmac/rtl/hmac.sv b/hw/ip/hmac/rtl/hmac.sv
index dd949900323fa..e32a0ae2c1906 100644
--- a/hw/ip/hmac/rtl/hmac.sv
+++ b/hw/ip/hmac/rtl/hmac.sv
@@ -99,6 +99,9 @@ module hmac
   logic                 cfg_block;  // Prevent changing config
   logic                 msg_allowed; // MSG_FIFO from software is allowed
 
+  logic hmac_core_idle;
+  logic sha_core_idle;
+
   ///////////////////////
   // Connect registers //
   ///////////////////////
@@ -399,7 +402,9 @@ module hmac
     .fifo_wready,
 
     .message_length,
-    .sha_message_length
+    .sha_message_length,
+
+    .idle           (hmac_core_idle)
   );
 
   sha2 u_sha2 (
@@ -420,7 +425,9 @@ module hmac
 
     .message_length   (sha_message_length),
 
-    .digest
+    .digest,
+
+    .idle             (sha_core_idle)
   );
 
   hmac_reg_top u_reg (
@@ -511,7 +518,23 @@ module hmac
   // Idle output     //
   /////////////////////
   // TBD this should be connected later
-  assign idle_o = 1'b1;
+  // Idle: AND condition of:
+  //  - packer empty: Currently no way to guarantee the packer is empty.
+  //    temporary, the logic uses packer output (reg_fifo_wvalid)
+  //  - MSG_FIFO  --> fifo_rvalid
+  //  - HMAC_CORE --> hmac_core_idle
+  //  - SHA2_CORE --> sha_core_idle
+  //  - Clean interrupt status
+  logic idle;
+  assign idle = !reg_fifo_wvalid && !fifo_rvalid
+              && hmac_core_idle && sha_core_idle;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      idle_o <= 1'b 1;
+    end else begin
+      idle_o <= idle;
+    end
+  end
 
   //////////////////////////////////////////////
   // Assertions, Assumptions, and Coverpoints //
diff --git a/hw/ip/hmac/rtl/hmac_core.sv b/hw/ip/hmac/rtl/hmac_core.sv
index a23d213229621..d4f6d13290ed9 100644
--- a/hw/ip/hmac/rtl/hmac_core.sv
+++ b/hw/ip/hmac/rtl/hmac_core.sv
@@ -38,7 +38,9 @@ module hmac_core import hmac_pkg::*; (
   input              fifo_wready,
 
   input  [63:0] message_length,
-  output [63:0] sha_message_length
+  output [63:0] sha_message_length,
+
+  output logic idle
 );
 
   localparam int unsigned BlockSize = 512;
@@ -306,4 +308,8 @@ module hmac_core import hmac_pkg::*; (
 
     endcase
   end
+
+  // Idle: Idle in HMAC_CORE only represents the idle status when hmac mode is
+  // set. If hmac_en is 0, this logic sends the idle signal always.
+  assign idle = (st_q == StIdle) && !reg_hash_start;
 endmodule
diff --git a/hw/ip/hmac/rtl/sha2.sv b/hw/ip/hmac/rtl/sha2.sv
index 50d0d837515fa..120671444a4bf 100644
--- a/hw/ip/hmac/rtl/sha2.sv
+++ b/hw/ip/hmac/rtl/sha2.sv
@@ -24,7 +24,9 @@ module sha2 import hmac_pkg::*; (
   output logic hash_done,
 
   input        [63:0] message_length,   // bits but byte based
-  output sha_word_t [7:0] digest
+  output sha_word_t [7:0] digest,
+
+  output logic idle
 );
 
   localparam int unsigned RoundWidth = $clog2(NumRound);
@@ -315,5 +317,7 @@ module sha2 import hmac_pkg::*; (
     .msg_feed_complete
   );
 
+  // Idle
+  assign idle = (fifo_st_q == FifoIdle) && (sha_st_q == ShaIdle) && !hash_start;
 
 endmodule : sha2

PATCH_EOF
