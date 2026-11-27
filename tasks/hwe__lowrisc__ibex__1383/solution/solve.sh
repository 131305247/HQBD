#!/bin/bash
set -euo pipefail
cd /home/ibex
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/dv/uvm/core_ibex/Makefile b/dv/uvm/core_ibex/Makefile
index 9e7f4993b1..740f0638e8 100644
--- a/dv/uvm/core_ibex/Makefile
+++ b/dv/uvm/core_ibex/Makefile
@@ -318,6 +318,7 @@ $(metadata)/instr_gen.iss.stamp: \
      ${TEST_OPTS} \
      --iss="${ISS}" \
      --iss_opts="${ISS_OPTS}" \
+     --isa="${ISA}" \
      ${RISCV_DV_OPTS}
 	$(call dump-vars,$(metadata)/iss-vars.mk,iss,$(iss-var-deps))
 	@touch $@
diff --git a/dv/uvm/core_ibex/riscv_dv_extension/csr_description.yaml b/dv/uvm/core_ibex/riscv_dv_extension/csr_description.yaml
index 18d07c5a0e..2f00183f2d 100644
--- a/dv/uvm/core_ibex/riscv_dv_extension/csr_description.yaml
+++ b/dv/uvm/core_ibex/riscv_dv_extension/csr_description.yaml
@@ -300,7 +300,6 @@
 
 # CPUCTRL
 #
-# TODO : change fields to WARL type once SecureIbex parameter is enabled
 - csr: cpuctrl
   description: >
     CPU control register (custom)
@@ -310,21 +309,21 @@
     - field_name: dumm_instr_mask
       description: >
         Mask to control frequency of dummy instruction insertion
-      type: R
+      type: WARL
       reset_val: 0
       msb: 5
       lsb: 3
     - field_name: dummy_instr_en
       description: >
         Enable or disable dummy instruction insertion
-      type: R
+      type: WARL
       reset_val: 0
       msb: 2
       lsb: 2
     - field_name: data_ind_timing
       description: >
         Enable or disable data-independent timing features
-      type: R
+      type: WARL
       reset_val: 0
       msb: 1
       lsb: 1
diff --git a/rtl/ibex_decoder.sv b/rtl/ibex_decoder.sv
index 84a3a8a20d..0f10608b47 100644
--- a/rtl/ibex_decoder.sv
+++ b/rtl/ibex_decoder.sv
@@ -748,7 +748,7 @@ module ibex_decoder #(
           // First evaluate the branch condition
           alu_op_a_mux_sel_o  = OP_A_REG_A;
           alu_op_b_mux_sel_o  = OP_B_REG_B;
-        end else begin
+        end else if (!BranchTargetALU) begin
           // Then calculate jump target
           alu_op_a_mux_sel_o  = OP_A_CURRPC;
           alu_op_b_mux_sel_o  = OP_B_IMM;
diff --git a/rtl/ibex_lockstep.sv b/rtl/ibex_lockstep.sv
index c389fcbcd3..98fc30ebd1 100644
--- a/rtl/ibex_lockstep.sv
+++ b/rtl/ibex_lockstep.sv
@@ -170,15 +170,23 @@ module ibex_lockstep import ibex_pkg::*; #(
   assign shadow_inputs_in.debug_req      = debug_req_i;
 
   // Delay the inputs
-  always_ff @(posedge clk_i) begin
-    for (int unsigned i = 0; i < LockstepOffset-1; i++) begin
-      shadow_inputs_q[i]     <= shadow_inputs_q[i+1];
-      shadow_tag_rdata_q[i]  <= shadow_tag_rdata_q[i+1];
-      shadow_data_rdata_q[i] <= shadow_data_rdata_q[i+1];
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      for (int unsigned i = 0; i < LockstepOffset; i++) begin
+        shadow_inputs_q[i]     <= delayed_inputs_t'('0);
+        shadow_tag_rdata_q[i]  <= '{default:0};
+        shadow_data_rdata_q[i] <= '{default:0};
+      end
+    end else begin
+      for (int unsigned i = 0; i < LockstepOffset-1; i++) begin
+        shadow_inputs_q[i]     <= shadow_inputs_q[i+1];
+        shadow_tag_rdata_q[i]  <= shadow_tag_rdata_q[i+1];
+        shadow_data_rdata_q[i] <= shadow_data_rdata_q[i+1];
+      end
+      shadow_inputs_q[LockstepOffset-1]     <= shadow_inputs_in;
+      shadow_tag_rdata_q[LockstepOffset-1]  <= ic_tag_rdata_i;
+      shadow_data_rdata_q[LockstepOffset-1] <= ic_data_rdata_i;
     end
-    shadow_inputs_q[LockstepOffset-1]     <= shadow_inputs_in;
-    shadow_tag_rdata_q[LockstepOffset-1]  <= ic_tag_rdata_i;
-    shadow_data_rdata_q[LockstepOffset-1] <= ic_data_rdata_i;
   end
 
   ///////////////////

PATCH_EOF
