#!/bin/bash
set -euo pipefail
cd /home/ibex
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/lint/verilator_waiver.vlt b/lint/verilator_waiver.vlt
index 4f578760c7..32b22251cf 100644
--- a/lint/verilator_waiver.vlt
+++ b/lint/verilator_waiver.vlt
@@ -57,9 +57,9 @@ lint_off -msg UNUSED -file "*/rtl/ibex_pmp.sv" -lines 16
 // Signal unoptimizable: Feedback to clock or circular logic:
 // ibex_core.id_stage_i.controller_i.ctrl_fsm_cs
 // Issue lowrisc/ibex#211
-lint_off -msg UNOPTFLAT -file "*/rtl/ibex_controller.sv" -lines 101
+lint_off -msg UNOPTFLAT -file "*/rtl/ibex_controller.sv" -lines 102
 
 // Signal unoptimizable: Feedback to clock or circular logic:
 // ibex_core.cs_registers_i.mie_q
 // Issue lowrisc/ibex#212
-lint_off -msg UNOPTFLAT -file "*/rtl/ibex_cs_registers.sv" -lines 163
+lint_off -msg UNOPTFLAT -file "*/rtl/ibex_cs_registers.sv" -lines 164
diff --git a/rtl/ibex_controller.sv b/rtl/ibex_controller.sv
index 07b64e35ef..46cd8c444e 100644
--- a/rtl/ibex_controller.sv
+++ b/rtl/ibex_controller.sv
@@ -73,6 +73,7 @@ module ibex_controller (
     output logic                  csr_save_if_o,
     output logic                  csr_save_id_o,
     output logic                  csr_restore_mret_id_o,
+    output logic                  csr_restore_dret_id_o,
     output logic                  csr_save_cause_o,
     output logic [31:0]           csr_mtval_o,
     input  ibex_pkg::priv_lvl_e   priv_mode_i,
@@ -242,6 +243,7 @@ module ibex_controller (
     csr_save_if_o         = 1'b0;
     csr_save_id_o         = 1'b0;
     csr_restore_mret_id_o = 1'b0;
+    csr_restore_dret_id_o = 1'b0;
     csr_save_cause_o      = 1'b0;
     csr_mtval_o           = '0;
 
@@ -558,6 +560,7 @@ module ibex_controller (
             pc_mux_o              = PC_DRET;
             pc_set_o              = 1'b1;
             debug_mode_d          = 1'b0;
+            csr_restore_dret_id_o = 1'b1;
           end else if (wfi_insn) begin
             ctrl_fsm_ns           = WAIT_SLEEP;
           end else if (csr_pipe_flush && handle_irq) begin
diff --git a/rtl/ibex_core.sv b/rtl/ibex_core.sv
index ddcf9df945..b5ecb7bda6 100644
--- a/rtl/ibex_core.sv
+++ b/rtl/ibex_core.sv
@@ -193,6 +193,7 @@ module ibex_core #(
   logic        csr_save_if;
   logic        csr_save_id;
   logic        csr_restore_mret_id;
+  logic        csr_restore_dret_id;
   logic        csr_save_cause;
   logic        csr_mtvec_init;
   logic [31:0] csr_mtvec;
@@ -414,7 +415,8 @@ module ibex_core #(
       .csr_op_o                     ( csr_op                 ),
       .csr_save_if_o                ( csr_save_if            ), // control signal to save PC
       .csr_save_id_o                ( csr_save_id            ), // control signal to save PC
-      .csr_restore_mret_id_o        ( csr_restore_mret_id    ), // restore mstatus upon MRET
+      .csr_restore_mret_id_o        ( csr_restore_mret_id    ), // restore mstatus upon DRET
+      .csr_restore_dret_id_o        ( csr_restore_dret_id    ), // restore mstatus upon MRET
       .csr_save_cause_o             ( csr_save_cause         ),
       .csr_mtval_o                  ( csr_mtval              ),
       .priv_mode_i                  ( priv_mode_id           ),
@@ -630,6 +632,7 @@ module ibex_core #(
       .csr_save_if_i           ( csr_save_if            ),
       .csr_save_id_i           ( csr_save_id            ),
       .csr_restore_mret_i      ( csr_restore_mret_id    ),
+      .csr_restore_dret_i      ( csr_restore_dret_id    ),
       .csr_save_cause_i        ( csr_save_cause         ),
       .csr_mcause_i            ( exc_cause              ),
       .csr_mtval_i             ( csr_mtval              ),
diff --git a/rtl/ibex_cs_registers.sv b/rtl/ibex_cs_registers.sv
index caecdc756f..8fc60eeae1 100644
--- a/rtl/ibex_cs_registers.sv
+++ b/rtl/ibex_cs_registers.sv
@@ -75,6 +75,7 @@ module ibex_cs_registers #(
     input  logic                 csr_save_if_i,
     input  logic                 csr_save_id_i,
     input  logic                 csr_restore_mret_i,
+    input  logic                 csr_restore_dret_i,
     input  logic                 csr_save_cause_i,
     input  ibex_pkg::exc_cause_e csr_mcause_i,
     input  logic [31:0]          csr_mtval_i,
@@ -516,6 +517,9 @@ module ibex_cs_registers #(
           default:;
         endcase
 
+        // Any exception, including debug mode, causes a switch to M-mode
+        priv_lvl_d = PRIV_LVL_M;
+
         if (debug_csr_save_i) begin
           // all interrupts are masked
           // do not update cause, epc, tval, epc and status
@@ -523,7 +527,6 @@ module ibex_cs_registers #(
           dcsr_d.cause = debug_cause_i;
           depc_d       = exception_pc;
         end else begin
-          priv_lvl_d     = PRIV_LVL_M;
           mtval_d        = csr_mtval_i;
           mstatus_d.mie  = 1'b0; // disable interrupts
           // save current status
@@ -539,6 +542,10 @@ module ibex_cs_registers #(
         end
       end // csr_save_cause_i
 
+      csr_restore_dret_i: begin // DRET
+        priv_lvl_d = dcsr_q.prv;
+      end // csr_restore_dret_i
+
       csr_restore_mret_i: begin // MRET
         priv_lvl_d     = mstatus_q.mpp;
         mstatus_d.mie  = mstatus_q.mpie; // re-enable interrupts
diff --git a/rtl/ibex_id_stage.sv b/rtl/ibex_id_stage.sv
index 66ee5114c7..2cc838d489 100644
--- a/rtl/ibex_id_stage.sv
+++ b/rtl/ibex_id_stage.sv
@@ -73,6 +73,7 @@ module ibex_id_stage #(
     output logic                  csr_save_if_o,
     output logic                  csr_save_id_o,
     output logic                  csr_restore_mret_id_o,
+    output logic                  csr_restore_dret_id_o,
     output logic                  csr_save_cause_o,
     output logic [31:0]           csr_mtval_o,
     input  ibex_pkg::priv_lvl_e   priv_mode_i,
@@ -439,6 +440,7 @@ module ibex_id_stage #(
       .csr_save_if_o                  ( csr_save_if_o          ),
       .csr_save_id_o                  ( csr_save_id_o          ),
       .csr_restore_mret_id_o          ( csr_restore_mret_id_o  ),
+      .csr_restore_dret_id_o          ( csr_restore_dret_id_o  ),
       .csr_save_cause_o               ( csr_save_cause_o       ),
       .csr_mtval_o                    ( csr_mtval_o            ),
       .priv_mode_i                    ( priv_mode_i            ),

PATCH_EOF
