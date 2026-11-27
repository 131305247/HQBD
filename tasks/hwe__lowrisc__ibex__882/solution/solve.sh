#!/bin/bash
set -euo pipefail
cd /home/ibex
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_driver.sv b/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_driver.sv
index d6e0d8ea19..87474e2488 100644
--- a/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_driver.sv
+++ b/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_driver.sv
@@ -112,15 +112,9 @@ class ibex_icache_core_driver
   virtual task automatic read_insn();
     int unsigned delay;
 
-    // TODO: The icache sometimes currently requires the ready signal before it asserts valid. This
-    //       is tracked by issue #850.
-    if (0) begin
-
-      // Maybe (1 time in 10) wait for a valid signal before even considering asserting ready.
-      if ($urandom_range(9) == 0)
-        wait (cfg.vif.driver_cb.valid);
-
-    end
+    // Maybe (1 time in 10) wait for a valid signal before even considering asserting ready.
+    if ($urandom_range(9) == 0)
+      wait (cfg.vif.driver_cb.valid);
 
     // Then pick how long we wait before asserting that we are ready.
     //
diff --git a/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_protocol_checker.sv b/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_protocol_checker.sv
index cc153e101b..12bc976743 100644
--- a/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_protocol_checker.sv
+++ b/dv/uvm/icache/dv/ibex_icache_core_agent/ibex_icache_core_protocol_checker.sv
@@ -91,10 +91,10 @@ interface ibex_icache_core_protocol_checker (
   `ASSERT(Err2Stable,      unfinished_valid |=> $stable(err_plus2),   clk, !rst_n);
 
   `ASSERT(LoRDataStable,
-          unfinished_valid |=> $stable(rdata[15:0]),
+          unfinished_valid & ~err |=> $stable(rdata[15:0]),
           clk, !rst_n);
   `ASSERT(HiRDataStable,
-          unfinished_valid & (rdata[1:0] == 2'b11) |=> $stable(rdata[31:16]),
+          unfinished_valid & ~err & (rdata[1:0] == 2'b11) |=> $stable(rdata[31:16]),
           clk, !rst_n);
 
   // The err_plus2 signal means "this error was caused by the upper two bytes" and is only read when
diff --git a/rtl/ibex_icache.sv b/rtl/ibex_icache.sv
index e1d4bfc625..3fb6aa83fa 100644
--- a/rtl/ibex_icache.sv
+++ b/rtl/ibex_icache.sv
@@ -125,7 +125,8 @@ module ibex_icache #(
   logic                                gnt_or_pmp_err, gnt_not_pmp_err;
   logic [$clog2(NUM_FB)-1:0]           fb_fill_level;
   logic                                fill_cache_new;
-  logic                                fill_new_alloc, fill_spec_done, fill_spec_hold;
+  logic                                fill_new_alloc;
+  logic                                fill_spec_req, fill_spec_done, fill_spec_hold;
   logic [NUM_FB-1:0][NUM_FB-1:0]       fill_older_d, fill_older_q;
   logic [NUM_FB-1:0]                   fill_alloc_sel, fill_alloc;
   logic [NUM_FB-1:0]                   fill_busy_d, fill_busy_q;
@@ -169,6 +170,7 @@ module ibex_icache #(
   logic [ADDR_W-1:BUS_W]               instr_addr;
   // Data output signals
   logic                                skid_complete_instr;
+  logic                                skid_ready;
   logic                                output_compressed;
   logic                                skid_valid_d, skid_valid_q, skid_en;
   logic [15:0]                         skid_data_d, skid_data_q;
@@ -237,7 +239,7 @@ module ibex_icache #(
   assign lookup_grant_ic0  = lookup_req_ic0;
   assign fill_grant_ic0    = fill_req_ic0 & ~lookup_req_ic0 & ~inval_prog_q & ~ecc_write_req;
   // Qualified lookup grant to mask ram signals in IC1 if access was not made
-  assign lookup_actual_ic0 = lookup_grant_ic0 & icache_enable_i & ~inval_prog_q;
+  assign lookup_actual_ic0 = lookup_grant_ic0 & icache_enable_i & ~inval_prog_q & ~start_inval;
 
   // Tagram
   assign tag_req_ic0   = lookup_req_ic0 | fill_req_ic0 | inval_prog_q | ecc_write_req;
@@ -489,7 +491,7 @@ module ibex_icache #(
   end else begin : gen_cache_all
 
     // Cache all missing fetches
-    assign fill_cache_new = icache_enable_i & ~icache_inval_i & ~inval_prog_q;
+    assign fill_cache_new = icache_enable_i & ~start_inval & ~inval_prog_q;
   end
 
   //////////////////////////
@@ -511,8 +513,9 @@ module ibex_icache #(
   // Allocate a new buffer for every granted lookup
   assign fill_new_alloc = lookup_grant_ic0;
   // Track whether a speculative external request was made from IC0, and whether it was granted
-  assign fill_spec_done = (SpecRequest | branch_i) & ~|fill_ext_req & gnt_not_pmp_err;
-  assign fill_spec_hold = (SpecRequest | branch_i) & ~|fill_ext_req & ~gnt_or_pmp_err;
+  assign fill_spec_req  = (SpecRequest | branch_i) & ~|fill_ext_req;
+  assign fill_spec_done = fill_spec_req & gnt_not_pmp_err;
+  assign fill_spec_hold = fill_spec_req & ~gnt_or_pmp_err;
 
   for (genvar fb = 0; fb < NUM_FB; fb++) begin : gen_fbs
 
@@ -550,8 +553,10 @@ module ibex_icache #(
     // Track staleness (requests become stale when a branch intervenes)
     assign fill_stale_d[fb]    = fill_busy_q[fb] & (branch_i | fill_stale_q[fb]);
     // Track whether or not this request should allocate to the cache
+    // Any invalidation or disabling of the cache while the buffer is busy will stop allocation
     assign fill_cache_d[fb]    = (fill_alloc[fb] & fill_cache_new) |
-                                 (fill_cache_q[fb] & fill_busy_q[fb]);
+                                 (fill_cache_q[fb] & fill_busy_q[fb] &
+                                  icache_enable_i & ~icache_inval_i);
     // Record whether the request hit in the cache
     assign fill_hit_ic1[fb]    = lookup_valid_ic1 & fill_in_ic1[fb] & tag_hit_ic1;
     assign fill_hit_d[fb]      = (fill_hit_ic1[fb] & ~ecc_err_ic1) |
@@ -674,7 +679,7 @@ module ibex_icache #(
     assign fill_data_hit[fb]   = fill_busy_q[fb] & fill_hit_ic1[fb] & fill_data_sel[fb];
     // 3. Select incoming instr_rdata_i
     assign fill_data_rvd[fb]   = fill_busy_q[fb] & fill_rvd_arb[fb] & ~fill_hit_q[fb] &
-                                 ~fill_stale_q[fb] & ~fill_out_done[fb] &
+                                 ~fill_hit_ic1[fb] & ~fill_stale_q[fb] & ~fill_out_done[fb] &
     //                           The incoming data lines up with the output count
                                  (fill_rvd_beat[fb] == fill_out_cnt_q[fb]) & fill_data_sel[fb];
 
@@ -738,8 +743,11 @@ module ibex_icache #(
 
     for (genvar b = 0; b < LINE_BEATS; b++) begin : gen_data_buf
       // Error tracking (per beat)
-      //                           Either a PMP error at grant,
-      assign fill_err_d[fb][b]   = (fill_ext_arb[fb] & instr_pmp_err_i &
+      //                           Either a PMP error on a speculative request,
+      assign fill_err_d[fb][b]   = (instr_pmp_err_i & fill_alloc[fb] & fill_spec_req &
+                                    (lookup_addr_ic0[LINE_W-1:BUS_W] == b[LINE_BEATS_W-1:0])) |
+      //                           a PMP error on a fill buffer ext req
+                                   (instr_pmp_err_i & fill_ext_arb[fb] &
                                     (fill_ext_off[fb] == b[LINE_BEATS_W-1:0])) |
       //                           Or a data error with instr_rvalid_i
                                    (fill_rvd_arb[fb] & instr_err_i &
@@ -756,8 +764,10 @@ module ibex_icache #(
       end
 
       // Enable the relevant part of the data register (or all for cache hits)
+      // Ignore incoming rvalid data when we already have cache hit data
       assign fill_data_en[fb][b] = fill_hit_ic1[fb] |
-                                   (fill_rvd_arb[fb] & (fill_rvd_off[fb] == b[LINE_BEATS_W-1:0]));
+                                   (fill_rvd_arb[fb] & ~fill_hit_q[fb] &
+                                    (fill_rvd_off[fb] == b[LINE_BEATS_W-1:0]));
 
       always_ff @(posedge clk_i) begin
         if (fill_data_en[fb][b]) begin
@@ -803,7 +813,8 @@ module ibex_icache #(
     for (int i = 0; i < NUM_FB; i++) begin
       if (fill_data_reg[i]) begin
         fill_out_data |= fill_data_q[i];
-        fill_out_err  |= fill_err_q[i];
+        // Ignore any speculative errors accumulated on cache hits
+        fill_out_err  |= (fill_err_q[i] & ~{LINE_BEATS{fill_hit_q[i]}});
       end
     end
   end
@@ -856,7 +867,7 @@ module ibex_icache #(
   // Skid buffer data
   assign skid_data_d = output_data[31:16];
 
-  assign skid_en     = data_valid & ready_i;
+  assign skid_en     = data_valid & (ready_i | skid_ready);
 
   always_ff @(posedge clk_i) begin
     if (skid_en) begin
@@ -865,10 +876,14 @@ module ibex_icache #(
     end
   end
 
-  // The data in the skid buffer is a complete compressed instruction
-  assign skid_complete_instr = skid_valid_q & (skid_data_q[1:0] != 2'b11);
+  // The data in the skid buffer is ready if it's a complete compressed instruction or if there's
+  // an error (no need to wait for the second half)
+  assign skid_complete_instr = skid_valid_q & ((skid_data_q[1:0] != 2'b11) | skid_err_q);
 
-  assign output_ready = ready_i & ~skid_complete_instr;
+  // Data can be loaded into the skid buffer for an unaligned uncompressed instruction
+  assign skid_ready = output_addr_q[1] & ~skid_valid_q & (~output_compressed | output_err);
+
+  assign output_ready = (ready_i | skid_ready) & ~skid_complete_instr;
 
   assign output_compressed = (rdata_o[1:0] != 2'b11);
 
@@ -876,9 +891,12 @@ module ibex_icache #(
       // Branches invalidate the skid buffer
       branch_i      ? 1'b0 :
       // Once valid, the skid buffer stays valid until a compressed instruction realigns the stream
-      (skid_valid_q ? ~(ready_i & (skid_data_q[1:0] != 2'b11)) :
-      // The skid buffer becomes valid when a compressed instruction misaligns the stream
-                      ((output_addr_q[1] ^ output_compressed) & data_valid & ready_i));
+      (skid_valid_q ? ~(ready_i & ((skid_data_q[1:0] != 2'b11) | skid_err_q)) :
+      // The skid buffer becomes valid when:
+                        // - we branch to an unaligned uncompressed instruction
+                      (((output_addr_q[1] & (~output_compressed | output_err)) |
+                        // - a compressed instruction misaligns the stream
+                        (~output_addr_q[1] & output_compressed & ~output_err & ready_i)) & data_valid));
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
@@ -902,7 +920,7 @@ module ibex_icache #(
   assign output_addr_en = branch_i | (ready_i & valid_o);
 
   // Increment the address by two every time a compressed instruction is popped
-  assign addr_incr_two = output_compressed;
+  assign addr_incr_two = output_compressed & ~err_o;
 
   assign output_addr_d = branch_i ? addr_i[31:1] :
                                     (output_addr_q[31:1] +

PATCH_EOF
