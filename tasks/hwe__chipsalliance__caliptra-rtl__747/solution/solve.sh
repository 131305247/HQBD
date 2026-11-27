#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index e58c46476..0e84328d9 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-418174b2a3bbb60823d79316cfc7840c006392ce83ad8f0b79b10868c985f33b4d198e76ac541a2d10aba556ac99dc61
\ No newline at end of file
+ff445f76ea95e24d1ef8b737140cd1f70462a71123e4738f0efb0ad1500eed13847aa07681ee1301b710e900ed18e62a
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index 11485b2d2..f18b6ad54 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1740171611
\ No newline at end of file
+1740312732
\ No newline at end of file
diff --git a/src/axi/rtl/axi_dma_ctrl.sv b/src/axi/rtl/axi_dma_ctrl.sv
index 4686ca861..f01ebcf17 100644
--- a/src/axi/rtl/axi_dma_ctrl.sv
+++ b/src/axi/rtl/axi_dma_ctrl.sv
@@ -109,6 +109,7 @@ import soc_ifc_pkg::*;
         DMA_ERROR
     } ctrl_fsm_ns,ctrl_fsm_ps;
 
+    logic [SOC_IFC_DATA_W-1:0] reg_biten;
     logic reg_rd_err, reg_wr_err;
     logic reg_rd_stall, reg_wr_stall;
     logic reg_rd_ack_nc, reg_wr_ack_nc;
@@ -176,6 +177,12 @@ import soc_ifc_pkg::*;
     // --------------------------------------- //
     // Control Register Block                  //
     // --------------------------------------- //
+    genvar i;
+    generate
+        for (i=0;i<SOC_IFC_DATA_W;i++) begin: assign_biten_from_wstrb
+            assign reg_biten[i] = req_data.wstrb[i/8];
+        end
+    endgenerate
     axi_dma_reg i_axi_dma_reg (
         .clk(clk ),
         .rst(1'b0),
@@ -184,7 +191,7 @@ import soc_ifc_pkg::*;
         .s_cpuif_req_is_wr   (req_data.write                                                ),
         .s_cpuif_addr        (req_data.addr[axi_dma_reg_pkg::AXI_DMA_REG_MIN_ADDR_WIDTH-1:0]),
         .s_cpuif_wr_data     (req_data.wdata                                                ),
-        .s_cpuif_wr_biten    ('1/*FIXME req_data.wstrb*/                                    ),
+        .s_cpuif_wr_biten    (reg_biten                                                     ),
         .s_cpuif_req_stall_wr(reg_wr_stall                                                  ),
         .s_cpuif_req_stall_rd(reg_rd_stall                                                  ),
         .s_cpuif_rd_ack      (reg_rd_ack_nc                                                 ),
diff --git a/src/libs/rtl/ahb_slv_sif.sv b/src/libs/rtl/ahb_slv_sif.sv
index d39028d58..83a95e1af 100644
--- a/src/libs/rtl/ahb_slv_sif.sv
+++ b/src/libs/rtl/ahb_slv_sif.sv
@@ -126,6 +126,11 @@ endgenerate
             if (hready_i) begin
                 dv <= hsel_i & htrans_i inside {2'b10, 2'b11};
             end
+            // Clear dv as soon as the component responds
+            // (in case of error, hready_i will still be 0 due to hreadyout_o == 0)
+            else if (dv && !hld) begin
+                dv <= 1'b0;
+            end
             if(hready_i & hsel_i) begin
                 addr <= haddr_i[CLIENT_ADDR_WIDTH-1:0];
                 write <= hwrite_i & |htrans_i;
diff --git a/src/soc_ifc/rtl/mbox.sv b/src/soc_ifc/rtl/mbox.sv
index f05e64b65..f4f5d297e 100644
--- a/src/soc_ifc/rtl/mbox.sv
+++ b/src/soc_ifc/rtl/mbox.sv
@@ -44,6 +44,7 @@ module mbox
     input logic                         dir_req_dv,
     input logic [MBOX_IFC_ADDR_W-1:0]   req_data_addr,
     input logic [MBOX_IFC_DATA_W-1:0]   req_data_wdata,
+    input logic [MBOX_IFC_DATA_W/8-1:0] req_data_wstrb,
     input logic [MBOX_IFC_USER_W-1:0]   req_data_user,
     input logic                         req_data_write,
     input logic                         req_data_soc_req,
@@ -670,11 +671,19 @@ always_comb dmi_reg.MBOX_STATUS = {6'd0,
                                    hwif_out.mbox_status.status.value            /* [3:0] */
                                    };
 
+logic [MBOX_IFC_DATA_W-1:0] s_cpuif_wr_biten;
 logic s_cpuif_req_stall_wr_nc;
 logic s_cpuif_req_stall_rd_nc;
 logic s_cpuif_rd_ack_nc;
 logic s_cpuif_wr_ack_nc;
 
+genvar i;
+generate
+    for (i=0;i<MBOX_IFC_DATA_W;i++) begin: assign_biten_from_wstrb
+        assign s_cpuif_wr_biten[i] = req_data_wstrb[i/8];
+    end
+endgenerate
+
 mbox_csr
 mbox_csr1(
     .clk(clk),
@@ -684,7 +693,7 @@ mbox_csr1(
     .s_cpuif_req_is_wr(req_data_write),
     .s_cpuif_addr(req_data_addr[MBOX_CSR_ADDR_WIDTH-1:0]),
     .s_cpuif_wr_data(req_data_wdata),
-    .s_cpuif_wr_biten('1), // FIXME
+    .s_cpuif_wr_biten(s_cpuif_wr_biten),
     .s_cpuif_req_stall_wr(s_cpuif_req_stall_wr_nc),
     .s_cpuif_req_stall_rd(s_cpuif_req_stall_rd_nc),
     .s_cpuif_rd_ack(s_cpuif_rd_ack_nc),
diff --git a/src/soc_ifc/rtl/sha512_acc_top.sv b/src/soc_ifc/rtl/sha512_acc_top.sv
index 444e28f4a..24593460a 100644
--- a/src/soc_ifc/rtl/sha512_acc_top.sv
+++ b/src/soc_ifc/rtl/sha512_acc_top.sv
@@ -110,6 +110,7 @@ module sha512_acc_top
   sha512_acc_csr__out_t hwif_out;
 
   logic read_error, write_error;
+  logic [DATA_WIDTH-1:0] reg_biten;
 
   logic              core_ready;
   logic              core_ready_q;
@@ -394,6 +395,13 @@ always_comb begin
   end
 end
 
+genvar i;
+generate
+    for (i=0;i<DATA_WIDTH;i++) begin: assign_biten_from_wstrb
+        assign reg_biten[i] = req_data.wstrb[i/8];
+    end
+endgenerate
+
 //Register Block
 sha512_acc_csr i_sha512_acc_csr (
     .clk(clk),
@@ -403,7 +411,7 @@ sha512_acc_csr i_sha512_acc_csr (
     .s_cpuif_req_is_wr   (req_data.write),
     .s_cpuif_addr        (req_data.addr[SHA512_ACC_CSR_ADDR_WIDTH-1:0]),
     .s_cpuif_wr_data     (req_data.wdata),
-    .s_cpuif_wr_biten    ('1),// FIXME
+    .s_cpuif_wr_biten    (reg_biten),
     .s_cpuif_req_stall_wr( ),
     .s_cpuif_req_stall_rd( ),
     .s_cpuif_rd_ack      ( ),
diff --git a/src/soc_ifc/rtl/soc_ifc_top.sv b/src/soc_ifc/rtl/soc_ifc_top.sv
index 5ba2ad541..7d06099ee 100644
--- a/src/soc_ifc/rtl/soc_ifc_top.sv
+++ b/src/soc_ifc/rtl/soc_ifc_top.sv
@@ -502,7 +502,7 @@ always_comb begin
         soc_ifc_reg_hwif_in.fuse_uds_seed[i].seed.hwclr = clear_obf_secrets;
         //Sample immediately after we leave warm reset.
         //Only if debug locked, not scan mode, and the fuse valid bit is set
-        soc_ifc_reg_hwif_in.fuse_uds_seed[i].seed.we = ~Warm_Reset_Capture_Flag && security_state.debug_locked && ~scan_mode_f && !clear_obf_secrets && cptra_obf_uds_seed_vld;
+        soc_ifc_reg_hwif_in.fuse_uds_seed[i].seed.we = ~Warm_Reset_Capture_Flag && security_state.debug_locked && ~scan_mode_f && !clear_obf_secrets && cptra_obf_uds_seed_vld && ~soc_ifc_reg_hwif_out.CPTRA_FUSE_WR_DONE.done.value;
         soc_ifc_reg_hwif_in.fuse_uds_seed[i].seed.next = cptra_obf_uds_seed[i];
         obf_uds_seed[i] = soc_ifc_reg_hwif_out.fuse_uds_seed[i].seed.value;
     end
@@ -510,7 +510,7 @@ always_comb begin
         soc_ifc_reg_hwif_in.fuse_field_entropy[i].seed.hwclr = clear_obf_secrets;
         //Sample immediately after we leave warm reset.
         //Only if debug locked, not scan mode, and the fuse valid bit is set
-        soc_ifc_reg_hwif_in.fuse_field_entropy[i].seed.we = ~Warm_Reset_Capture_Flag && security_state.debug_locked && ~scan_mode_f && !clear_obf_secrets && cptra_obf_field_entropy_vld;
+        soc_ifc_reg_hwif_in.fuse_field_entropy[i].seed.we = ~Warm_Reset_Capture_Flag && security_state.debug_locked && ~scan_mode_f && !clear_obf_secrets && cptra_obf_field_entropy_vld && ~soc_ifc_reg_hwif_out.CPTRA_FUSE_WR_DONE.done.value;
         soc_ifc_reg_hwif_in.fuse_field_entropy[i].seed.next = cptra_obf_field_entropy[i];
         obf_field_entropy[i] = soc_ifc_reg_hwif_out.fuse_field_entropy[i].seed.value;
     end
@@ -960,11 +960,18 @@ always_comb soc_ifc_reg_hwif_in.internal_iccm_lock.lock.hwclr    = iccm_unlock;
 
 
 
+logic [SOC_IFC_DATA_W-1:0] s_cpuif_wr_biten;
 logic s_cpuif_req_stall_wr_nc;
 logic s_cpuif_req_stall_rd_nc;
 logic s_cpuif_rd_ack_nc;
 logic s_cpuif_wr_ack_nc;
 
+always_comb begin
+    for (int i=0;i<SOC_IFC_DATA_W;i++) begin: assign_biten_from_wstrb
+        s_cpuif_wr_biten[i] = soc_ifc_reg_req_data.wstrb[i/8];
+    end
+end
+
 soc_ifc_reg i_soc_ifc_reg (
     .clk(rdc_clk_cg),
     .rst('0),
@@ -973,7 +980,7 @@ soc_ifc_reg i_soc_ifc_reg (
     .s_cpuif_req_is_wr(soc_ifc_reg_req_data.write),
     .s_cpuif_addr(soc_ifc_reg_req_data.addr[SOC_IFC_REG_ADDR_WIDTH-1:0]),
     .s_cpuif_wr_data(soc_ifc_reg_req_data.wdata),
-    .s_cpuif_wr_biten('1), // FIXME
+    .s_cpuif_wr_biten(s_cpuif_wr_biten),
     .s_cpuif_req_stall_wr(s_cpuif_req_stall_wr_nc),
     .s_cpuif_req_stall_rd(s_cpuif_req_stall_rd_nc),
     .s_cpuif_rd_ack(s_cpuif_rd_ack_nc),
@@ -1110,6 +1117,7 @@ i_mbox (
     .dir_req_dv(mbox_dir_req_dv),
     .req_data_addr(mbox_req_data.addr),
     .req_data_wdata(mbox_req_data.wdata),
+    .req_data_wstrb(mbox_req_data.wstrb),
     .req_data_user(mbox_req_data.user),
     .req_data_write(mbox_req_data.write),
     .req_data_soc_req(mbox_req_data.soc_req),
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh
index cf1e03883..78e189d77 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh
@@ -82,8 +82,9 @@ class soc_ifc_env_mbox_uc_reg_access_sequence extends soc_ifc_env_mbox_sequence_
                           foreach (reg_addr[i]) { 
                             out_of_bounds == 0 -> reg_addr[i] <= addr_max_temp[slave_sel[i]];
                             out_of_bounds == 0 -> reg_addr[i] >= addr_min_temp[slave_sel[i]];
-                            out_of_bounds == 1 -> reg_addr[i] >= 32'h7000_0000;
-                            out_of_bounds == 1 -> reg_addr[i] <= 32'hFFFF_FFFF;
+                           (out_of_bounds == 0) && (slave_sel[i] == `CALIPTRA_SLAVE_SEL_AES) -> !(reg_addr[i] inside {[`CLP_AES_REG_CTRL_GCM_SHADOWED+4:`CLP_AES_CLP_REG_BASE_ADDR]}); // These throw AHB errors and cause NMI
+                            out_of_bounds == 1 -> (reg_addr[i] >= 32'h7000_0000) || (reg_addr[i] inside {[`CLP_AES_REG_CTRL_GCM_SHADOWED+4:`CLP_AES_CLP_REG_BASE_ADDR]});
+                            out_of_bounds == 1 ->  reg_addr[i] <= 32'hFFFF_FFFF;
                             reg_addr[i][1:0] == '0;
                             reg_addr[i] != `CLP_MBOX_CSR_MBOX_LOCK;
                             reg_addr[i] != `CLP_SHA512_ACC_CSR_LOCK; }
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/soc_ifc_env_pkg.sv b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/soc_ifc_env_pkg.sv
index db26c7610..03cb94c04 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/soc_ifc_env_pkg.sv
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/soc_ifc_env_pkg.sv
@@ -99,6 +99,7 @@ package soc_ifc_env_pkg;
   import mbox_pkg::*;
   import soc_ifc_pkg::*;
   `include "caliptra_macros.svh"
+  `include "caliptra_reg_defines.svh"
   // pragma uvmf custom package_imports_additional end
 
   // Parameters defined as HVL parameters
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh
index 7f5a7befc..ab2360f45 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh
@@ -485,7 +485,7 @@ class soc_ifc_predictor #(
             // If we're running uvmf_soc_ifc, RDC modelling is not supported (TODO)
             // so the wires driving FE/UDS cause them to be latched immediately on assertion
             // of 'vld' signals while soft reset is asserted
-            if (!p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets && (configuration.cptra_ctrl_agent_config.active_passive == ACTIVE)) begin
+            if (!p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets && fuse_update_enabled && (configuration.cptra_ctrl_agent_config.active_passive == ACTIVE)) begin
                 if (cptra_obf_field_entropy_vld) begin
                     foreach (cptra_obf_field_entropy[dw]) begin
                         send_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[dw].seed.get_mirrored_value() != cptra_obf_field_entropy[dw]);
@@ -611,10 +611,18 @@ class soc_ifc_predictor #(
     end
     if (t.assert_clear_secrets) begin
         p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets = 1'b1;
-        foreach (p_soc_ifc_rm.soc_ifc_reg_rm.internal_obf_key[ii]) p_soc_ifc_rm.soc_ifc_reg_rm.internal_obf_key[ii].key.predict(32'h0); // No "reset" value, so manually clear each field to 0
-        foreach (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[ii]) p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[ii].seed.reset("HARD");
-        foreach (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[ii]) p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[ii].seed.reset("HARD");
-        send_cptra_sts_txn = 1'b1;
+        foreach (p_soc_ifc_rm.soc_ifc_reg_rm.internal_obf_key[ii]) begin
+            send_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.internal_obf_key[ii].key.get_mirrored_value() != 32'h0);
+            p_soc_ifc_rm.soc_ifc_reg_rm.internal_obf_key[ii].key.predict(32'h0); // No "reset" value, so manually clear each field to 0
+        end
+        foreach (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[ii]) begin
+            send_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[ii].seed.get_mirrored_value() != p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[ii].seed.get_reset("HARD"));
+            p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[ii].seed.reset("HARD");
+        end
+        foreach (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[ii]) begin
+            send_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[ii].seed.get_mirrored_value() != p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[ii].seed.get_reset("HARD"));
+            p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[ii].seed.reset("HARD");
+        end
         `uvm_info("PRED_CPTRA_CTRL", "Received transaction with clear secrets set! Resetting Caliptra model secrets", UVM_MEDIUM)
     end
     else begin
@@ -4114,7 +4122,7 @@ function void soc_ifc_predictor::predict_reset(input string kind = "HARD");
                 wait(cptra_pwrgood_asserted == 1'b1);
 
                 // Grab the values that were captured from soc_ifc_ctrl_transaction
-                if (cptra_obf_field_entropy_vld && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
+                if (cptra_obf_field_entropy_vld && fuse_update_enabled && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
                     foreach (cptra_obf_field_entropy[dw]) begin
                         send_local_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[dw].seed.get_mirrored_value() != cptra_obf_field_entropy[dw]);
                         p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[dw].seed.predict(cptra_obf_field_entropy[dw]);
@@ -4123,7 +4131,7 @@ function void soc_ifc_predictor::predict_reset(input string kind = "HARD");
                         end
                     end
                 end
-                if (cptra_obf_uds_seed_vld && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
+                if (cptra_obf_uds_seed_vld && fuse_update_enabled && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
                     foreach (cptra_obf_uds_seed[dw]) begin
                         send_local_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[dw].seed.get_mirrored_value() != cptra_obf_uds_seed[dw]);
                         p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[dw].seed.predict(cptra_obf_uds_seed[dw]);
@@ -4167,13 +4175,13 @@ function void soc_ifc_predictor::predict_reset(input string kind = "HARD");
                     wait(rdc_clk_gate_active == 1'b0);
 
                     // Grab the values that were captured from soc_ifc_ctrl_transaction
-                    if (cptra_obf_field_entropy_vld && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
+                    if (cptra_obf_field_entropy_vld && fuse_update_enabled && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
                         foreach (cptra_obf_field_entropy[dw]) begin
                             send_local_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[dw].seed.get_mirrored_value() != cptra_obf_field_entropy[dw]);
                             p_soc_ifc_rm.soc_ifc_reg_rm.fuse_field_entropy[dw].seed.predict(cptra_obf_field_entropy[dw]);
                         end
                     end
-                    if (cptra_obf_uds_seed_vld && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
+                    if (cptra_obf_uds_seed_vld && fuse_update_enabled && !p_soc_ifc_rm.soc_ifc_reg_rm.clear_obf_secrets) begin
                         foreach (cptra_obf_uds_seed[dw]) begin
                             send_local_cptra_sts_txn |= (p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[dw].seed.get_mirrored_value() != cptra_obf_uds_seed[dw]);
                             p_soc_ifc_rm.soc_ifc_reg_rm.fuse_uds_seed[dw].seed.predict(cptra_obf_uds_seed[dw]);

PATCH_EOF
