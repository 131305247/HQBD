#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv
index f280a0e8357a1..59c90b75a2b3e 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl_counter.sv
@@ -17,8 +17,9 @@
 // done, it will signal done_o. The surrounding (hardened) design should check that done_o never has
 // a high -> low transition.
 //
-// The rom_addr_o signal should be connected to the stateful mux that controls access to ROM. This
-// mux gives access to the rom_ctrl_counter until done_o is asserted.
+// The read_addr_o signal should be connected to the stateful mux that controls access to ROM. This
+// mux gives access to the rom_ctrl_counter until done_o is asserted. The data_addr_o signal gives
+// the address of the ROM word that was just read.
 //
 // The data_* signals are used to handshake with KMAC, although the surrounding FSM will step in
 // once we've got to the top of memory. The counter uses the output buffer on the ROM instance to
@@ -40,7 +41,8 @@ module rom_ctrl_counter
 
   output                       done_o,
 
-  output [vbits(RomDepth)-1:0] rom_addr_o,
+  output [vbits(RomDepth)-1:0] read_addr_o,
+  output [vbits(RomDepth)-1:0] data_addr_o,
 
   input                        data_rdy_i,
   output                       data_vld_o,
@@ -99,7 +101,8 @@ module rom_ctrl_counter
   end
 
   assign done_o             = done_q;
-  assign rom_addr_o         = addr_q;
+  assign read_addr_o        = go ? addr_d : addr_q;
+  assign data_addr_o        = addr_q;
   assign data_vld_o         = vld_q;
   assign data_last_nontop_o = last_nontop_q;
 
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
index e743d3b73bc4c..c25419325fe46 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
@@ -61,7 +61,7 @@ module rom_ctrl_fsm
 
   // The counter / address generator
   logic          counter_done;
-  logic [AW-1:0] counter_addr;
+  logic [AW-1:0] counter_read_addr, counter_data_addr;
   logic          counter_data_rdy, counter_data_vld;
   logic          counter_lnt;
   rom_ctrl_counter #(
@@ -71,7 +71,8 @@ module rom_ctrl_fsm
     .clk_i              (clk_i),
     .rst_ni             (rst_ni),
     .done_o             (counter_done),
-    .rom_addr_o         (counter_addr),
+    .read_addr_o        (counter_read_addr),
+    .data_addr_o        (counter_data_addr),
     .data_rdy_i         (counter_data_rdy),
     .data_vld_o         (counter_data_vld),
     .data_last_nontop_o (counter_lnt)
@@ -211,11 +212,11 @@ module rom_ctrl_fsm
   logic [TAW-1:0] rel_addr;
 
   assign reading_top = (state_q == ReadingHigh || state_q == KmacAhead) & ~counter_done;
-  assign rel_addr_wide = counter_addr - TopStartAddr;
+  assign rel_addr_wide = counter_data_addr - TopStartAddr;
   assign rel_addr = rel_addr_wide[TAW-1:0];
 
   // The top bits of rel_addr_wide should always be zero if we're reading the top bits (because TAW
-  // bits should be enough to encode the difference between counter_addr and TopStartAddr)
+  // bits should be enough to encode the difference between counter_data_addr and TopStartAddr)
   `ASSERT(RelAddrWide_A, exp_digest_vld_o |-> ~|rel_addr_wide[AW-1:TAW])
   logic unused_top_rel_addr_wide;
   assign unused_top_rel_addr_wide = |rel_addr_wide[AW-1:TAW];
@@ -250,7 +251,7 @@ module rom_ctrl_fsm
 
   // We keep control of the ROM mux from reset until we're done
   assign rom_select_o = (state_q != Done);
-  assign rom_addr_o = counter_addr;
+  assign rom_addr_o = counter_read_addr;
 
   // TODO: There are lots more checks that we could do here (things like spotting vld signals that
   //       occur when we're in an FSM state that doesn't expect them)

PATCH_EOF
