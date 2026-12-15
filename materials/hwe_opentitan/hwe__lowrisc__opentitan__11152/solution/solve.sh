#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv
index 1481f1a4dae4f..3b2dd45725084 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv
@@ -47,7 +47,6 @@ module rom_ctrl_counter
   output [vbits(RomDepth)-1:0] data_addr_o,
 
   input                        data_rdy_i,
-  output                       data_vld_o,
   output                       data_last_nontop_o
 );
 
@@ -97,8 +96,8 @@ module rom_ctrl_counter
       vld_q <= 1'b0;
     end else begin
       // The first ROM request goes out immediately after reset (once we reach the top of ROM, we
-      // signal done_o, after which data_vld_o is unused). We could clear it again when we are done,
-      // but there's no need: the mux will switch away from us anyway.
+      // signal done_o, after which the request signal is unused). We could clear it again when we
+      // are done, but there's no need: the mux will switch away from us anyway.
       req_q <= 1'b1;
 
       // ROM data is valid from one cycle after the request goes out.
@@ -106,7 +105,7 @@ module rom_ctrl_counter
     end
   end
 
-  assign go = data_rdy_i & data_vld_o & ~done_d;
+  assign go = data_rdy_i & vld_q & ~done_d;
 
   assign addr_d        = addr_q + {{AW-1{1'b0}}, 1'b1};
   assign last_nontop_d = addr_q == TNTAddr;
@@ -115,7 +114,6 @@ module rom_ctrl_counter
   assign read_addr_o        = go ? addr_d : addr_q;
   assign read_req_o         = req_q;
   assign data_addr_o        = addr_q;
-  assign data_vld_o         = vld_q;
   assign data_last_nontop_o = last_nontop_q;
 
 endmodule
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
index 6d6cc18d3bcec..f9013c9c3ee7a 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
@@ -6,6 +6,8 @@
 // The ROM checker FSM module
 //
 
+`include "prim_assert.sv"
+
 module rom_ctrl_fsm
   import prim_mubi_pkg::mubi4_t;
   import prim_util_pkg::vbits;
@@ -70,7 +72,7 @@ module rom_ctrl_fsm
   logic [AW-1:0] counter_read_addr;
   logic          counter_read_req;
   logic [AW-1:0] counter_data_addr;
-  logic          counter_data_rdy, counter_data_vld;
+  logic          counter_data_rdy;
   logic          counter_lnt;
   rom_ctrl_counter #(
     .RomDepth (RomDepth),
@@ -83,7 +85,6 @@ module rom_ctrl_fsm
     .read_req_o         (counter_read_req),
     .data_addr_o        (counter_data_addr),
     .data_rdy_i         (counter_data_rdy),
-    .data_vld_o         (counter_data_vld),
     .data_last_nontop_o (counter_lnt)
   );
 
@@ -251,14 +252,37 @@ module rom_ctrl_fsm
   assign keymgr_data_o = '{data: digest_i, valid: mubi4_test_true_loose(in_state_done)};
 
   // KMAC rom data interface
-  //
-  // This is almost handled by the counter, but we interpose ourselves once all but the top words
-  // have been sent, squashing the extra data beats that come out as the counter reads through the
-  // top words.
+  logic kmac_rom_vld_d, kmac_rom_vld_q;
+  always_comb begin
+    // There will be valid data to pass to KMAC on each cycle after a counter request has gone out
+    // when we were in state ReadingLow. That data goes out (causing us to drop the valid signal) if
+    // KMAC was ready. Note that this formulation allows kmac_rom_vld_q to be high even if we're not
+    // in the ReadingLow state: if something goes wrong and we get faulted into Invalid then we'll
+    // still correctly send the end of the KMAC transaction.
+    kmac_rom_vld_d = kmac_rom_vld_q;
+    if (kmac_rom_rdy_i) begin
+      kmac_rom_vld_d = 0;
+    end
+    if (counter_read_req && state_q == ReadingLow && !counter_lnt) begin
+      kmac_rom_vld_d = 1;
+    end
+  end
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      kmac_rom_vld_q <= 0;
+    end else begin
+      kmac_rom_vld_q <= kmac_rom_vld_d;
+    end
+  end
+
   assign counter_data_rdy = kmac_rom_rdy_i | (state_q != ReadingLow);
-  assign kmac_rom_vld_o = counter_data_vld & (state_q == ReadingLow);
+  assign kmac_rom_vld_o = kmac_rom_vld_q;
   assign kmac_rom_last_o = counter_lnt;
 
+  // The "last" flag is signalled when we're reading the last word in the first part of the ROM. As
+  // a quick consistency check, this should only happen when the "valid" flag is also high.
+  `ASSERT(LastImpliesValid_A, kmac_rom_last_o |-> kmac_rom_vld_o)
+
   // Start the checker when transitioning into the "Checking" state
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin

PATCH_EOF
