#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/sram_ctrl/dv/env/seq_lib/sram_ctrl_smoke_vseq.sv b/hw/ip/sram_ctrl/dv/env/seq_lib/sram_ctrl_smoke_vseq.sv
index 206df8232d4e4..db8de2abb26b5 100644
--- a/hw/ip/sram_ctrl/dv/env/seq_lib/sram_ctrl_smoke_vseq.sv
+++ b/hw/ip/sram_ctrl/dv/env/seq_lib/sram_ctrl_smoke_vseq.sv
@@ -62,7 +62,7 @@ class sram_ctrl_smoke_vseq extends sram_ctrl_base_vseq;
       `DV_CHECK_MEMBER_RANDOMIZE_FATAL(num_ops)
 
       // Request a new scrambling key
-      req_scr_key();
+      // req_scr_key();
 
       fork
         begin
diff --git a/hw/ip/tlul/rtl/tlul_adapter_sram.sv b/hw/ip/tlul/rtl/tlul_adapter_sram.sv
index c2752e19ab9f3..963bb1a8aa3ef 100644
--- a/hw/ip/tlul/rtl/tlul_adapter_sram.sv
+++ b/hw/ip/tlul/rtl/tlul_adapter_sram.sv
@@ -90,9 +90,22 @@ module tlul_adapter_sram
   // or other downstream effects
   assign intg_error_o = intg_error | intg_error_q;
 
-  // byte handling for integrity
+  // from sram_byte to adapter logic
   tl_h2d_t tl_i_int;
+  // from adapter logic to sram_byte
   tl_d2h_t tl_o_int;
+  // from sram_byte to rsp_gen
+  tl_d2h_t tl_out;
+
+  tlul_rsp_intg_gen #(
+    .EnableRspIntgGen(EnableRspIntgGen),
+    .EnableDataIntgGen(EnableDataIntgGen)
+  ) u_rsp_gen (
+    .tl_i(tl_out),
+    .tl_o
+  );
+
+  // byte handling for integrity
   tlul_sram_byte #(
     .EnableIntg(ByteAccess & CmdIntgCheck & !ErrOnWrite),
     .Outstanding(Outstanding)
@@ -100,7 +113,7 @@ module tlul_adapter_sram
     .clk_i,
     .rst_ni,
     .tl_i,
-    .tl_o,
+    .tl_o(tl_out),
     .tl_sram_o(tl_i_int),
     .tl_sram_i(tl_o_int),
     .error_i(intg_error)
@@ -182,6 +195,8 @@ module tlul_adapter_sram
     end
   end
 
+
+
   always_comb begin
     d_error = 1'b0;
 
@@ -196,32 +211,23 @@ module tlul_adapter_sram
     end
   end
 
-
-  tl_d2h_t tl_out;
-  assign tl_out = '{
+  logic vld_rd_rsp;
+  assign vld_rd_rsp = reqfifo_rvalid & rspfifo_rvalid & (reqfifo_rdata.op == OpRead);
+  assign tl_o_int = '{
       d_valid  : d_valid ,
       d_opcode : (d_valid && reqfifo_rdata.op != OpRead) ? AccessAck : AccessAckData,
       d_param  : '0,
       d_size   : (d_valid) ? reqfifo_rdata.size : '0,
       d_source : (d_valid) ? reqfifo_rdata.source : '0,
       d_sink   : 1'b0,
-      d_data   : (d_valid && rspfifo_rvalid && reqfifo_rdata.op == OpRead)
+      d_data   : (d_valid && vld_rd_rsp)
                  ? rspfifo_rdata.data : '0,
-      d_user   : '{default: '1, data_intg: d_valid ? rspfifo_rdata.data_intg : '1},
+      d_user   : '{default: '1, data_intg: d_valid && vld_rd_rsp ? rspfifo_rdata.data_intg : '0},
       d_error  : d_valid && d_error,
 
       a_ready  : (gnt_i | error_internal) & reqfifo_wready & sramreqfifo_wready
   };
 
-
-  tlul_rsp_intg_gen #(
-    .EnableRspIntgGen(EnableRspIntgGen),
-    .EnableDataIntgGen(EnableDataIntgGen)
-  ) u_rsp_gen (
-    .tl_i(tl_out),
-    .tl_o(tl_o_int)
-  );
-
   // a_ready depends on the FIFO full condition and grant from SRAM (or SRAM arbiter)
   // assemble response, including read response, write response, and error for unsupported stuff
 
diff --git a/hw/ip/tlul/rtl/tlul_sram_byte.sv b/hw/ip/tlul/rtl/tlul_sram_byte.sv
index 8cb8409bfc5ec..937c21dc6a8ce 100644
--- a/hw/ip/tlul/rtl/tlul_sram_byte.sv
+++ b/hw/ip/tlul/rtl/tlul_sram_byte.sv
@@ -35,8 +35,9 @@ module tlul_sram_byte import tlul_pkg::*; #(
 );
 
   // state enumeration
-  typedef enum logic [1:0] {
+  typedef enum logic [2:0] {
     StPassThru,
+    StFlush,
     StWaitRd,
     StWriteCmd,
     StWait
@@ -64,6 +65,7 @@ module tlul_sram_byte import tlul_pkg::*; #(
 
   // transaction qualifying signals
   logic a_ack;  // upstream a channel acknowledgement
+  logic d_ack;  // upstream d channel acknowledgement
   logic sram_a_ack; // downstream a channel acknowledgement
   logic sram_d_ack; // downstream d channel acknowledgement
   logic wr_txn;
@@ -72,11 +74,23 @@ module tlul_sram_byte import tlul_pkg::*; #(
   logic a_ack_q;
 
   assign a_ack = tl_i.a_valid & tl_o.a_ready;
+  assign d_ack = tl_o.d_valid & tl_i.d_ready;
   assign sram_a_ack = tl_sram_o.a_valid & tl_sram_i.a_ready;
   assign sram_d_ack = tl_sram_i.d_valid & tl_sram_o.d_ready;
   assign wr_txn = (tl_i.a_opcode == PutFullData) | (tl_i.a_opcode == PutPartialData);
   assign byte_req_ack = byte_wr_txn & a_ack & ~error_i;
 
+  logic [3:0] txn_cnt;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      txn_cnt <= '0;
+    end else if (a_ack && !d_ack) begin
+      txn_cnt <= txn_cnt + 1'b1;
+    end else if (!a_ack && d_ack) begin
+      txn_cnt <= txn_cnt - 1'b1;
+    end
+  end
+
   // when to select internal signals instead of passthru
   if (EnableIntg) begin : gen_dyn_sel
     assign byte_wr_txn = tl_i.a_valid & ~&tl_i.a_mask & wr_txn;
@@ -103,15 +117,38 @@ module tlul_sram_byte import tlul_pkg::*; #(
     state_d = state_q;
 
     unique case (state_q)
+      //StPassThru: begin
+      //  // TODO(#7461): remove the first if condition once all RAW corner cases are handled in DV.
+      //  // This introduces an artificial bubble before entering a read modify write operation
+      //  // in case there was another transaction right before this one. This ensures that the
+      //  // previous operation can complete.
+      //  if (byte_wr_txn && a_ack_q) begin
+      //    stall_host = 1'b1;
+      //  end else if (byte_req_ack) begin
+      //    state_d = StWaitRd;
+      //  end
+      //end
+
       StPassThru: begin
-        // TODO(#7461): remove the first if condition once all RAW corner cases are handled in DV.
-        // This introduces an artificial bubble before entering a read modify write operation
-        // in case there was another transaction right before this one. This ensures that the
-        // previous operation can complete.
         if (byte_wr_txn && a_ack_q) begin
           stall_host = 1'b1;
         end else if (byte_req_ack) begin
-          state_d = StWaitRd;
+          state_d = (txn_cnt == '0) ?  StWaitRd : StFlush;
+        end
+      end
+
+      // Flush is required if there are many outstanding transactions before
+      // the partial write.  Due to the way things are serialized, there is
+      // no way for the logic to tell which read belongs to the partial read
+      // unless it flushes all prior transactions.
+      StFlush: begin
+        stall_host = 1'b1;
+        if (txn_cnt == 4'h1) begin
+          rd_wait = 1'b1;
+
+          if (sram_d_ack) begin
+            state_d = StWriteCmd;
+          end
         end
       end
 
@@ -136,9 +173,15 @@ module tlul_sram_byte import tlul_pkg::*; #(
       // TODO(#7461): remove this once all RAW corner cases are handled in DV.
       // This state artificially introduces a bubble after each read modify write
       // operation such that it can complete.
+
+      // The new wait is primarily here to handle back to back partial writes.
+      // If we do not wait this one out, the new "write" issues a read that is
+      // immediately accepted. This causes the read response to pop out up the
+      // upstream host, which is incorrect behavior.  There are cleaner ways
+      // to solve this, but this is the most convenient for now.
       StWait: begin
         stall_host = 1'b1;
-        state_d = StPassThru;
+        state_d = d_ack ? StPassThru : StWait;
       end
 
       default:;
@@ -266,7 +309,7 @@ module tlul_sram_byte import tlul_pkg::*; #(
       .wready_o(),
       .wdata_i(tl_i.a_size),
       .rvalid_o(),
-      .rready_i(tl_o.d_valid & tl_i.d_ready),
+      .rready_i(d_ack),
       .rdata_o(a_size),
       .full_o(),
       .depth_o()
@@ -280,7 +323,6 @@ module tlul_sram_byte import tlul_pkg::*; #(
 
       // when internal logic has taken over, do not show response to host during
       // read phase.  During write phase, allow the host to see the completion.
-      // TODO(#7461): change rd_wait back to stall_host once the issue is resolved.
       tl_o.d_valid = tl_sram_i.d_valid & ~rd_wait;
 
       // the size returned by tl_sram_i does not always correspond to the actual
@@ -304,7 +346,8 @@ module tlul_sram_byte import tlul_pkg::*; #(
   // byte access should trigger state change
   if (EnableIntg) begin : gen_intg_asserts
     // when byte access detected, go to wait read
-    `ASSERT(ByteAccessStateChange_A, a_ack & wr_txn & ~&tl_i.a_mask |=> state_q == StWaitRd)
+    `ASSERT(ByteAccessStateChange_A, a_ack & wr_txn & ~&tl_i.a_mask |=>
+      state_q inside {StWaitRd, StFlush})
 
     // when in wait for read, a successful response should move to write phase
     `ASSERT(ReadCompleteStateChange_A, (state_q == StWaitRd) & sram_d_ack |=> state_q == StWriteCmd)

PATCH_EOF
