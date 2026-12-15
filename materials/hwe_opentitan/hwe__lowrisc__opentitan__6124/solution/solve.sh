#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/csrng/rtl/csrng_block_encrypt.sv b/hw/ip/csrng/rtl/csrng_block_encrypt.sv
index ac1d32998d468..5291409a41bee 100644
--- a/hw/ip/csrng/rtl/csrng_block_encrypt.sv
+++ b/hw/ip/csrng/rtl/csrng_block_encrypt.sv
@@ -165,7 +165,9 @@ module csrng_block_encrypt #(
   assign block_encrypt_cmd_o = sfifo_blkenc_cmd;
   assign block_encrypt_id_o = sfifo_blkenc_id;
   assign block_encrypt_v_o = !aes_cipher_core_enable ? sfifo_blkenc_v : cipher_data_out;
-  assign cipher_out_ready = block_encrypt_rdy_i ? aes_pkg::SP2V_HIGH : aes_pkg::SP2V_LOW;
+  assign cipher_out_ready =
+         block_encrypt_rdy_i ? aes_pkg::SP2V_HIGH :
+         aes_pkg::SP2V_LOW;
 
   assign block_encrypt_sfifo_blkenc_err_o =
          {(sfifo_blkenc_push && sfifo_blkenc_full),
diff --git a/hw/ip/csrng/rtl/csrng_cmd_stage.sv b/hw/ip/csrng/rtl/csrng_cmd_stage.sv
index d899b0e286968..21f31fdf1f98c 100644
--- a/hw/ip/csrng/rtl/csrng_cmd_stage.sv
+++ b/hw/ip/csrng/rtl/csrng_cmd_stage.sv
@@ -155,19 +155,26 @@ module csrng_cmd_stage import csrng_pkg::*; #(
   assign cmd_len = sfifo_cmd_rdata[7:4];
 
   // capture the length of csrng command
-  assign cmd_len_d = cmd_arb_sop_o ? cmd_len :
+  assign cmd_len_d =
+         (!cs_enable_i) ? '0 :
+         cmd_arb_sop_o ? cmd_len :
          cmd_len_dec ? (cmd_len_q-1) :
          cmd_len_q;
 
   // for gen commands, capture information from the orignal command for use later
-  assign cmd_gen_flag_d = cmd_gen_1st_req ? (sfifo_cmd_rdata[2:0] == GEN) :
+  assign cmd_gen_flag_d =
+         (!cs_enable_i) ? '0 :
+         cmd_gen_1st_req ? (sfifo_cmd_rdata[2:0] == GEN) :
          cmd_gen_flag_q;
 
-  assign cmd_gen_cnt_d = cmd_gen_1st_req ? sfifo_cmd_rdata[30:12] :
+  assign cmd_gen_cnt_d =
+         (!cs_enable_i) ? '0 :
+         cmd_gen_1st_req ? sfifo_cmd_rdata[30:12] :
          cmd_gen_cnt_dec ? (cmd_gen_cnt_q-1) :
          cmd_gen_cnt_q;
 
   assign cmd_gen_cmd_d =
+         (!cs_enable_i) ? '0 :
          cmd_gen_1st_req ? {sfifo_cmd_rdata[11:0]} :
          cmd_gen_cmd_q;
 
@@ -357,10 +364,17 @@ module csrng_cmd_stage import csrng_pkg::*; #(
   // ack logic
   //---------------------------------------------------------
 
-  assign cmd_ack_d = cmd_final_ack;
+  assign cmd_ack_d =
+         (!cs_enable_i) ? '0 :
+         cmd_final_ack;
+
   assign cmd_stage_ack_o = cmd_ack_q;
 
-  assign cmd_ack_sts_d = cmd_final_ack ? cmd_ack_sts_i : cmd_ack_sts_q;
+  assign cmd_ack_sts_d =
+         (!cs_enable_i) ? '0 :
+         cmd_final_ack ? cmd_ack_sts_i :
+         cmd_ack_sts_q;
+
   assign cmd_stage_ack_sts_o = cmd_ack_sts_q;
 
 endmodule
diff --git a/hw/ip/csrng/rtl/csrng_core.sv b/hw/ip/csrng/rtl/csrng_core.sv
index dae50ebda8a36..9d73239d5c900 100644
--- a/hw/ip/csrng/rtl/csrng_core.sv
+++ b/hw/ip/csrng/rtl/csrng_core.sv
@@ -725,7 +725,8 @@ module csrng_core import csrng_pkg::*; #(
   );
 
   // flops for SW fips status
-  assign genbits_stage_fips_sw_d = !cs_enable ? 1'b0 :
+  assign genbits_stage_fips_sw_d =
+         (!cs_enable) ? 1'b0 :
          (genbits_stage_rdy[NApps-1] && genbits_stage_vld[NApps-1]) ? genbits_stage_fips[NApps-1] :
          genbits_stage_fips_sw_q;
 
@@ -806,16 +807,27 @@ module csrng_core import csrng_pkg::*; #(
   assign flag0 = acmd_bus[8];
   assign shid = acmd_bus[15:12];
 
-  assign acmd_d = acmd_sop ? acmd_bus[2:0] : acmd_q;
-  assign shid_d = acmd_sop ? shid :
+  assign acmd_d =
+         (!cs_enable) ? '0 :
+         acmd_sop ? acmd_bus[2:0] :
+         acmd_q;
+
+  assign shid_d =
+         (!cs_enable) ? '0 :
+         acmd_sop ? shid :
          state_db_reg_rd_id_pulse ? state_db_reg_rd_id :
          shid_q;
-  assign flag0_d = acmd_sop ? flag0 : flag0_q;
+
+  assign flag0_d =
+         (!cs_enable) ? '0 :
+         acmd_sop ? flag0 :
+         flag0_q;
 
   // sm to process all instantiation requests
   csrng_main_sm u_csrng_main_sm (
     .clk_i(clk_i),
     .rst_ni(rst_ni),
+    .enable_i(cs_enable),
     .acmd_avail_i(acmd_avail),
     .acmd_accept_o(acmd_accept),
     .acmd_hdr_capt_o(acmd_hdr_capt),
@@ -937,7 +949,10 @@ module csrng_core import csrng_pkg::*; #(
     .state_db_sts_id_o(state_db_sts_id)
   );
 
-  assign statedb_wr_select_d = !statedb_wr_select_q;
+  assign statedb_wr_select_d =
+         (!cs_enable) ? '0 :
+         !statedb_wr_select_q;
+
   assign cmd_blk_select = !statedb_wr_select_q;
   assign gen_blk_select =  statedb_wr_select_q;
 
@@ -998,11 +1013,16 @@ module csrng_core import csrng_pkg::*; #(
 
 
 
-  assign cmd_req_ccmd_dly_d = acmd_hold;
+  assign cmd_req_ccmd_dly_d =
+         (!cs_enable) ? '0 :
+         acmd_hold;
+
   assign ctr_drbg_cmd_ccmd = cmd_req_ccmd_dly_q;
 
+
   assign cmd_req_dly_d =
-         instant_req || reseed_req || generate_req || update_req || uninstant_req;
+         (!cs_enable) ? '0 :
+         (instant_req || reseed_req || generate_req || update_req || uninstant_req);
 
   assign ctr_drbg_cmd_req = cmd_req_dly_q;
 
@@ -1178,8 +1198,13 @@ module csrng_core import csrng_pkg::*; #(
   assign      lc_hw_debug_on = (lc_hw_debug_en_out[1] == lc_ctrl_pkg::On);
 
   // flop for better timing
-  assign      lc_hw_debug_not_on_d = lc_hw_debug_not_on;
-  assign      lc_hw_debug_on_d = lc_hw_debug_on;
+  assign      lc_hw_debug_not_on_d =
+              (!cs_enable) ? '0 :
+              lc_hw_debug_not_on;
+
+  assign      lc_hw_debug_on_d =
+              (!cs_enable) ? '0 :
+              lc_hw_debug_on;
 
   //-------------------------------------
   // csrng_block_encrypt instantiation
@@ -1333,7 +1358,9 @@ module csrng_core import csrng_pkg::*; #(
 
 
   // es to cs halt request to reduce power spikes
-  assign cs_aes_halt_d = ctr_drbg_upd_es_ack && ctr_drbg_gen_es_ack && block_encrypt_quiet;
+  assign cs_aes_halt_d =
+         (ctr_drbg_upd_es_ack && ctr_drbg_gen_es_ack && block_encrypt_quiet);
+
   assign cs_aes_halt_o.cs_aes_halt_ack = cs_aes_halt_q;
 
   //--------------------------------------------
diff --git a/hw/ip/csrng/rtl/csrng_ctr_drbg_gen.sv b/hw/ip/csrng/rtl/csrng_ctr_drbg_gen.sv
index 4e03032f52c82..690beff1fa622 100644
--- a/hw/ip/csrng/rtl/csrng_ctr_drbg_gen.sv
+++ b/hw/ip/csrng/rtl/csrng_ctr_drbg_gen.sv
@@ -284,14 +284,17 @@ module csrng_ctr_drbg_gen import csrng_pkg::*; #(
     assign v_first = genreq_v + 1;
   end
 
-  assign v_ctr_d = v_ctr_load ? v_first[CtrLen-1:0] :
-                   v_ctr_inc  ? (v_ctr_q + 1) :
-                   v_ctr_q;
+  assign v_ctr_d =
+                  (!ctr_drbg_gen_enable_i) ? '0 :
+                  v_ctr_load ? v_first[CtrLen-1:0] :
+                  v_ctr_inc  ? (v_ctr_q + 1) :
+                  v_ctr_q;
 
   assign v_sized = {v_first[BlkLen-1:CtrLen],v_ctr_q};
 
   // interation counter
   assign interate_ctr_d =
+         (!ctr_drbg_gen_enable_i) ? '0 :
          interate_ctr_done ? '0 :
          interate_ctr_inc ? (interate_ctr_q + 1) :
          interate_ctr_q;
diff --git a/hw/ip/csrng/rtl/csrng_ctr_drbg_upd.sv b/hw/ip/csrng/rtl/csrng_ctr_drbg_upd.sv
index 2610db95b9f28..b29033bc5046c 100644
--- a/hw/ip/csrng/rtl/csrng_ctr_drbg_upd.sv
+++ b/hw/ip/csrng/rtl/csrng_ctr_drbg_upd.sv
@@ -310,14 +310,17 @@ module csrng_ctr_drbg_upd #(
     assign v_first = sfifo_updreq_v + 1;
   end
 
-  assign v_ctr_d = v_ctr_load ? v_first[CtrLen-1:0] :
-                   v_ctr_inc  ? (v_ctr_q + 1) :
-                   v_ctr_q;
+  assign v_ctr_d =
+                  (!ctr_drbg_upd_enable_i) ? '0 :
+                  v_ctr_load ? v_first[CtrLen-1:0] :
+                  v_ctr_inc  ? (v_ctr_q + 1) :
+                  v_ctr_q;
 
   assign     v_sized = {v_first[BlkLen-1:CtrLen],v_ctr_q};
 
   // interation counter
   assign     interate_ctr_d =
+             (!ctr_drbg_upd_enable_i) ? '0 :
              interate_ctr_done ? '0 :
              interate_ctr_inc ? (interate_ctr_q + 1) :
              interate_ctr_q;
@@ -489,6 +492,7 @@ module csrng_ctr_drbg_upd #(
   assign concat_outblk_shifted_value = {concat_outblk_q, {BlkLen{1'b0}}};
 
   assign concat_outblk_d =
+         (!ctr_drbg_upd_enable_i) ? '0 :
          sfifo_bencack_pop ? {concat_outblk_q[SeedLen-1:BlkLen],sfifo_bencack_v} :
          concat_outblk_shift ? concat_outblk_shifted_value[SeedLen-1:0] :
          concat_outblk_q;
@@ -499,14 +503,22 @@ module csrng_ctr_drbg_upd #(
 
   // concatination counter
   assign concat_ctr_d =
+         (!ctr_drbg_upd_enable_i) ? '0 :
          concat_ctr_done ? '0 :
          concat_ctr_inc ? (concat_ctr_q + 1) :
          concat_ctr_q;
 
   assign concat_ctr_done = (int'(concat_ctr_q) >= (SeedLen/BlkLen));
 
-  assign concat_inst_id_d = sfifo_bencack_pop ? sfifo_bencack_inst_id : concat_inst_id_q;
-  assign concat_ccmd_d = sfifo_bencack_pop ? sfifo_bencack_ccmd : concat_ccmd_q;
+  assign concat_inst_id_d =
+         (!ctr_drbg_upd_enable_i) ? '0 :
+         sfifo_bencack_pop ? sfifo_bencack_inst_id :
+         concat_inst_id_q;
+
+  assign concat_ccmd_d =
+         (!ctr_drbg_upd_enable_i) ? '0 :
+         sfifo_bencack_pop ? sfifo_bencack_ccmd :
+         concat_ccmd_q;
 
   //--------------------------------------------
   // state machine to receive values from block_encrypt
diff --git a/hw/ip/csrng/rtl/csrng_main_sm.sv b/hw/ip/csrng/rtl/csrng_main_sm.sv
index 18f3c172a6bcc..a129a03e7ee27 100644
--- a/hw/ip/csrng/rtl/csrng_main_sm.sv
+++ b/hw/ip/csrng/rtl/csrng_main_sm.sv
@@ -2,15 +2,15 @@
 // Licensed under the Apache License, Version 2.0, see LICENSE for details.
 // SPDX-License-Identifier: Apache-2.0
 //
-// Description: csrng instantiation request state machine module
+// Description: csrng app cmd request state machine module
 //
-//   handles instantiation requests from all requesting interfaces
+//  - handles all app cmd requests from all requesting interfaces
 
 module csrng_main_sm import csrng_pkg::*; (
   input logic                clk_i,
   input logic                rst_ni,
 
-   // ins req interface
+  input logic                enable_i,
   input logic                acmd_avail_i,
   output logic               acmd_accept_o,
   output logic               acmd_hdr_capt_o,
@@ -101,90 +101,132 @@ module csrng_main_sm import csrng_pkg::*; (
     main_sm_err_o = 1'b0;
     unique case (state_q)
       Idle: begin
-        if (halt_main_sm_i) begin
-          state_d = SMHalted;
-        end else begin
-          if (ctr_drbg_cmd_req_rdy_i) begin
-            if (acmd_avail_i) begin
-              acmd_accept_o = 1'b1;
-              if (acmd_i == INS) begin
-                if (acmd_eop_i) begin
+        if (enable_i) begin
+          if (halt_main_sm_i) begin
+            state_d = SMHalted;
+          end else begin
+            if (ctr_drbg_cmd_req_rdy_i) begin
+              if (acmd_avail_i) begin
+                acmd_accept_o = 1'b1;
+                if (acmd_i == INS) begin
+                  if (acmd_eop_i) begin
+                    acmd_hdr_capt_o = 1'b1;
+                    state_d = InstantPrep;
+                  end
+                end else if (acmd_i == RES) begin
+                  if (acmd_eop_i) begin
+                    acmd_hdr_capt_o = 1'b1;
+                    state_d = ReseedPrep;
+                  end
+                end else if (acmd_i == GEN) begin
                   acmd_hdr_capt_o = 1'b1;
-                  state_d = InstantPrep;
-                end
-              end else if (acmd_i == RES) begin
-                if (acmd_eop_i) begin
+                  state_d = GenerateReq;
+                end else if (acmd_i == UPD) begin
+                  if (acmd_eop_i) begin
+                    acmd_hdr_capt_o = 1'b1;
+                    state_d = UpdatePrep;
+                  end
+                end else if (acmd_i == UNI) begin
                   acmd_hdr_capt_o = 1'b1;
-                  state_d = ReseedPrep;
+                  state_d = UninstantReq;
                 end
-              end else if (acmd_i == GEN) begin
-                acmd_hdr_capt_o = 1'b1;
-                state_d = GenerateReq;
-              end else if (acmd_i == UPD) begin
-                if (acmd_eop_i) begin
-                  acmd_hdr_capt_o = 1'b1;
-                  state_d = UpdatePrep;
-                end
-              end else if (acmd_i == UNI) begin
-                acmd_hdr_capt_o = 1'b1;
-                state_d = UninstantReq;
               end
             end
           end
         end
       end
       InstantPrep: begin
-        if (flag0_i) begin
-          // assumes all adata is present now
-          state_d = InstantReq;
+        if (!enable_i) begin
+          state_d = Idle;
         end else begin
-          // delay one clock to fix timing issue
-          cmd_entropy_req_o = 1'b1;
-          if (cmd_entropy_avail_i) begin
+          if (flag0_i) begin
+            // assumes all adata is present now
             state_d = InstantReq;
+          end else begin
+          // delay one clock to fix timing issue
+            cmd_entropy_req_o = 1'b1;
+            if (cmd_entropy_avail_i) begin
+              state_d = InstantReq;
+            end
           end
         end
       end
       InstantReq: begin
-        instant_req_o = 1'b1;
-        state_d = CmdCompWait;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          instant_req_o = 1'b1;
+          state_d = CmdCompWait;
+        end
       end
       ReseedPrep: begin
-        cmd_entropy_req_o = 1'b1;
-        // assumes all adata is present now
-        if (cmd_entropy_avail_i) begin
-          state_d = ReseedReq;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          cmd_entropy_req_o = 1'b1;
+          // assumes all adata is present now
+          if (cmd_entropy_avail_i) begin
+            state_d = ReseedReq;
+          end
         end
       end
       ReseedReq: begin
-        reseed_req_o = 1'b1;
-        state_d = CmdCompWait;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          reseed_req_o = 1'b1;
+          state_d = CmdCompWait;
+        end
       end
       GenerateReq: begin
-        generate_req_o = 1'b1;
-        state_d = CmdCompWait;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          generate_req_o = 1'b1;
+          state_d = CmdCompWait;
+        end
       end
       UpdatePrep: begin
-        // assumes all adata is present now
-        state_d = UpdateReq;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          // assumes all adata is present now
+          state_d = UpdateReq;
+        end
       end
       UpdateReq: begin
-        update_req_o = 1'b1;
-        state_d = CmdCompWait;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          update_req_o = 1'b1;
+          state_d = CmdCompWait;
+        end
       end
       UninstantReq: begin
-        uninstant_req_o = 1'b1;
-        state_d = CmdCompWait;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          uninstant_req_o = 1'b1;
+          state_d = CmdCompWait;
+        end
       end
       CmdCompWait: begin
-        if (cmd_complete_i) begin
+        if (!enable_i) begin
           state_d = Idle;
+        end else begin
+          if (cmd_complete_i) begin
+            state_d = Idle;
+          end
         end
       end
       SMHalted: begin
-        main_sm_halted_o = 1'b1;
-        if (!halt_main_sm_i) begin
+        if (!enable_i) begin
           state_d = Idle;
+        end else begin
+          main_sm_halted_o = 1'b1;
+          if (!halt_main_sm_i) begin
+            state_d = Idle;
+          end
         end
       end
       Error: begin
diff --git a/hw/ip/csrng/rtl/csrng_state_db.sv b/hw/ip/csrng/rtl/csrng_state_db.sv
index 23d74a133faa9..30ec6a5589964 100644
--- a/hw/ip/csrng/rtl/csrng_state_db.sv
+++ b/hw/ip/csrng/rtl/csrng_state_db.sv
@@ -51,6 +51,7 @@ module csrng_state_db import csrng_pkg::*; #(
   localparam int InternalStateWidth = 2+KeyLen+BlkLen+CtrLen;
   localparam int RegInternalStateWidth = 30+InternalStateWidth;
   localparam int RegW = 32;
+  localparam int StateWidth = 1+1+KeyLen+BlkLen+CtrLen+StateId+1;
 
   logic [StateId-1:0]              state_db_id;
   logic [KeyLen-1:0]               state_db_key;
@@ -146,8 +147,8 @@ module csrng_state_db import csrng_pkg::*; #(
   assign reg_rd_ptr_inc = state_db_reg_rd_sel_i;
 
   assign reg_rd_ptr_d =
-         !state_db_enable_i ? 4'hf :
-         !state_db_lc_en_i ? 4'hf :
+         (!state_db_enable_i) ? 4'hf :
+         (!state_db_lc_en_i) ? 4'hf :
          (reg_rd_ptr_q == 4'he) ? '0 :
          state_db_reg_rd_id_pulse_i ? '0 :
          reg_rd_ptr_inc ? (reg_rd_ptr_q+1) :
@@ -170,7 +171,8 @@ module csrng_state_db import csrng_pkg::*; #(
   assign {state_db_fips,state_db_inst_st,
           state_db_key,
           state_db_v,state_db_rc,
-          state_db_id,state_db_sts} = {state_db_wr_fips_i,instance_status,
+          state_db_id,state_db_sts} = {StateWidth{state_db_enable_i}} &
+                                      {state_db_wr_fips_i,instance_status,
                                        state_db_wr_key_i,
                                        state_db_wr_v_i,state_db_wr_res_ctr_i,
                                        state_db_wr_inst_id_i,state_db_wr_sts_i};
@@ -183,9 +185,14 @@ module csrng_state_db import csrng_pkg::*; #(
 
   assign state_db_write = state_db_enable_i && state_db_wr_req_i;
 
-  assign state_db_sts_ack_d = state_db_write;
-  assign state_db_sts_sts_d = state_db_sts;
-  assign state_db_sts_id_d = state_db_id;
+  assign state_db_sts_ack_d =
+         state_db_write;
+
+  assign state_db_sts_sts_d =
+         state_db_sts;
+
+  assign state_db_sts_id_d =
+         state_db_id;
 
   assign state_db_sts_ack_o = state_db_sts_ack_q;
   assign state_db_sts_sts_o = state_db_sts_sts_q;
diff --git a/hw/ip/edn/rtl/edn_ack_sm.sv b/hw/ip/edn/rtl/edn_ack_sm.sv
index 8e5fc9e3209c8..a302d1862ed15 100644
--- a/hw/ip/edn/rtl/edn_ack_sm.sv
+++ b/hw/ip/edn/rtl/edn_ack_sm.sv
@@ -9,6 +9,7 @@ module edn_ack_sm (
   input logic                clk_i,
   input logic                rst_ni,
 
+  input logic                enable_i,
   input logic                req_i,
   output logic               ack_o,
   input logic                fifo_not_empty_i,
@@ -69,16 +70,22 @@ module edn_ack_sm (
     ack_sm_err_o = 1'b0;
     unique case (state_q)
       Idle: begin
-        if (req_i) begin
-          if (fifo_not_empty_i) begin
-            fifo_pop_o = 1'b1;
+        if (enable_i) begin
+          if (req_i) begin
+            if (fifo_not_empty_i) begin
+              fifo_pop_o = 1'b1;
+            end
+            state_d = DataWait;
           end
-          state_d = DataWait;
         end
       end
       DataWait: begin
-        if (fifo_not_empty_i) begin
-          state_d = AckPls;
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          if (fifo_not_empty_i) begin
+            state_d = AckPls;
+          end
         end
       end
       AckPls: begin
diff --git a/hw/ip/edn/rtl/edn_core.sv b/hw/ip/edn/rtl/edn_core.sv
index 645002a59e94b..87429aeece8a7 100644
--- a/hw/ip/edn/rtl/edn_core.sv
+++ b/hw/ip/edn/rtl/edn_core.sv
@@ -313,19 +313,25 @@ module edn_core import edn_pkg::*;
   assign generate_cmd_bus = reg2hw.generate_cmd.q;
 
   assign cs_cmd_req_d =
+         (!edn_enable) ? '0 :
          boot_wr_cmd_reg ? BootInsCmd :
          sw_cmd_req_load ? sw_cmd_req_bus :
          cs_cmd_req_q;
 
-  assign cs_cmd_req_vld_d = (sw_cmd_req_load || boot_wr_cmd_reg); // cmd reg write
+  assign cs_cmd_req_vld_d =
+         (!edn_enable) ? '0 :
+         (sw_cmd_req_load || boot_wr_cmd_reg); // cmd reg write
 
   assign cs_cmd_req_out_d =
+         (!edn_enable) ? '0 :
          (!seq_auto_req_mode) ? cs_cmd_req_q :
          send_rescmd ? sfifo_rescmd_rdata :
          send_gencmd ? sfifo_gencmd_rdata :
          cs_cmd_req_out_q;
 
-  assign cs_cmd_req_vld_out_d = seq_auto_req_mode ? (send_rescmd || send_gencmd) :
+  assign cs_cmd_req_vld_out_d =
+         (!edn_enable) ? '0 :
+         seq_auto_req_mode ? (send_rescmd || send_gencmd) :
          cs_cmd_req_vld_q;
 
   // drive outputs
@@ -360,7 +366,10 @@ module edn_core import edn_pkg::*;
   );
 
   // feedback cmd back into rescmd fifo
-  assign send_rescmd_d = send_rescmd;
+  assign send_rescmd_d =
+         (!edn_enable) ? '0 :
+         send_rescmd;
+
   assign sfifo_rescmd_push =
          seq_auto_req_mode ? send_rescmd_q :
          reseed_cmd_load;
@@ -369,7 +378,9 @@ module edn_core import edn_pkg::*;
 
   assign sfifo_rescmd_pop = send_rescmd;
 
-  assign sfifo_rescmd_clr = (cmd_fifo_rst || auto_req_mode_end);
+  assign sfifo_rescmd_clr =
+         (!edn_enable) ? '0 :
+         (cmd_fifo_rst || auto_req_mode_end);
 
   assign sfifo_rescmd_err =
          {(sfifo_rescmd_push && sfifo_rescmd_full),
@@ -396,20 +407,27 @@ module edn_core import edn_pkg::*;
   );
 
   // feedback cmd back into gencmd fifo
-  assign send_gencmd_d = send_gencmd;
+  assign send_gencmd_d =
+         (!edn_enable) ? '0 :
+         send_gencmd;
+
   assign sfifo_gencmd_push =
+         (!edn_enable) ? '0 :
          boot_wr_cmd_genfifo ? 1'b1 :
          seq_auto_req_mode ? send_gencmd_q :
          generate_cmd_load;
 
   assign sfifo_gencmd_wdata =
+         (!edn_enable) ? '0 :
          boot_wr_cmd_genfifo ? BootGenCmd :
          seq_auto_req_mode ? cs_cmd_req_out_q :
          generate_cmd_bus;
 
   assign sfifo_gencmd_pop = send_gencmd;
 
-  assign sfifo_gencmd_clr = (cmd_fifo_rst || auto_req_mode_end);
+  assign sfifo_gencmd_clr =
+         (!edn_enable) ? '0 :
+         (cmd_fifo_rst || auto_req_mode_end);
 
   assign sfifo_gencmd_err =
          {(sfifo_gencmd_push && sfifo_gencmd_full),
@@ -448,6 +466,7 @@ module edn_core import edn_pkg::*;
 
 
   assign cmd_fifo_cnt_d =
+         (!edn_enable) ? '0 :
          (cmd_fifo_rst || !seq_auto_req_mode) ? '0 :
          capt_gencmd_fifo_cnt ? (sfifo_gencmd_depth) :
          capt_rescmd_fifo_cnt ? (sfifo_rescmd_depth) :
@@ -465,7 +484,10 @@ module edn_core import edn_pkg::*;
          boot_request ? 1'b1 :
          boot_req_q[0];
 
-  assign boot_req_d[3:1] = boot_req_q[2:0];
+  assign boot_req_d[3:1] =
+         (!edn_enable) ? '0 :
+         boot_req_q[2:0];
+
   assign boot_wr_cmd_reg = !boot_req_q[1] && boot_req_q[0];
   assign boot_wr_cmd_genfifo =!boot_req_q[2] && boot_req_q[1];
   assign boot_auto_req = !boot_req_q[3] && boot_req_q[2];
@@ -534,7 +556,8 @@ module edn_core import edn_pkg::*;
   assign packer_cs_rready = packer_arb_valid;
   assign packer_arb_ready = packer_cs_rvalid;
 
-  assign csrng_fips_d = !edn_enable ? 1'b0 :
+  assign csrng_fips_d =
+         !edn_enable ? 1'b0 :
          (packer_cs_push && packer_cs_wready) ? csrng_cmd_i.genbits_fips :
          csrng_fips_q;
 
@@ -577,6 +600,7 @@ module edn_core import edn_pkg::*;
     edn_ack_sm u_edn_ack_sm_ep (
       .clk_i            (clk_i),
       .rst_ni           (rst_ni),
+      .enable_i         (edn_enable),
       .req_i            (edn_i[i].edn_req),
       .ack_o            (packer_ep_ack[i]),
       .fifo_not_empty_i (packer_ep_rvalid[i]),
diff --git a/hw/ip/entropy_src/data/entropy_src.hjson b/hw/ip/entropy_src/data/entropy_src.hjson
index 68fd86cf269be..090a924aec705 100644
--- a/hw/ip/entropy_src/data/entropy_src.hjson
+++ b/hw/ip/entropy_src/data/entropy_src.hjson
@@ -73,8 +73,7 @@
         {
             bits: "0",
             desc: ''' When true, all writeable registers can be modified.
-            When false, they become read-only. Defaults true, write one to clear. Note that this needs to be
-            cleared after initial configuration at boot in order to lock in the listed register settings.
+            When false, they become read-only.
             '''
             resval: 1
         }

PATCH_EOF
