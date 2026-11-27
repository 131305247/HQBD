#!/bin/bash
set -euo pipefail
cd /home/ibex
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/doc/03_reference/exception_interrupts.rst b/doc/03_reference/exception_interrupts.rst
index 3a010e78de..4e629919a5 100644
--- a/doc/03_reference/exception_interrupts.rst
+++ b/doc/03_reference/exception_interrupts.rst
@@ -63,6 +63,32 @@ It is assumed that the interrupt handler signals completion of the handling rout
 
 In Debug Mode, all interrupts including the NMI are ignored independent of ``mstatus``.MIE and the content of the ``mie`` CSR.
 
+.. _internal-interrupts:
+
+Internal Interrupts
+-------------------
+
+Some events produce an 'internal interrupt'.
+An internal interrupt produces an NMI (using the same vector as the external NMI) with ``mcause`` and ``mtval`` being set to indicate the cause of the internal interrupt.
+The external NMI takes priority over all internal interrupts.
+Entering the handler for an internal interrupt automatically clears the internal interrupt.
+Internal interrupts are considered to be non-recoverable in general.
+Specific details of how an internal interrupt relates to the event that triggers it are listed below.
+Given these details it may be possible for software to recover from an internal interrupt under specific circumstances.
+
+The possible ``mcause`` values for an internal interrupt as listed below:
+
++-------------+-------------------------------------------------------------------------------------------------------------+
+| ``mcause``  | Description                                                                                                 |
++-------------+-------------------------------------------------------------------------------------------------------------+
+| 0xFFFFFFFE0 | Load integrity error internal interrupt.                                                                    |
+|             | Only generated when SecureIbex == 0.                                                                        |
+|             | ``mtval`` gives the faulting address.                                                                       |
+|             | The interrupt will be taken at most one instruction after the faulting load.                                |
+|             | In particular a load or store immediately after a faulting load may execute before the interrupt is taken.  |
++-------------+-------------------------------------------------------------------------------------------------------------+
+| 0x80000001F | External NMI                                                                                                |
++-------------+-------------------------------------------------------------------------------------------------------------+
 
 Recoverable Non-Maskable Interrupt
 ----------------------------------
diff --git a/doc/03_reference/load_store_unit.rst b/doc/03_reference/load_store_unit.rst
index 0898fc1146..b8c374396f 100644
--- a/doc/03_reference/load_store_unit.rst
+++ b/doc/03_reference/load_store_unit.rst
@@ -59,7 +59,8 @@ Bus Integrity Checking
 
 The core can optionally generate and verify check bits sent alongside the data for memory accesses.
 Checkbits are generated and checked using an inverted 39/32 Hsaio code (see :file:`vendor/lowrisc_ip/ip/prim/rtl/prim_secded_inv_39_32_enc.sv`).
-When this feature is used, any mismatch in checkbits will generate a major alert.
+An :ref:`internal interrupt<internal-interrupts>` will be generated and a bus major alert signalled if there is a mismatch.
+Where load data has bad checkbits the write to the load's destination register will be suppressed.
 
 This feature is only used if the core is configured with the SecureIbex parameter set.
 For all other configurations, the integrity signals can be ignored.
diff --git a/doc/03_reference/security.rst b/doc/03_reference/security.rst
index 866ccc60a8..b32d42c951 100644
--- a/doc/03_reference/security.rst
+++ b/doc/03_reference/security.rst
@@ -71,7 +71,9 @@ Bus integrity checking
 ----------------------
 
 Extra signals are available alongside the instruction and data side memory channels to support bus integrity checking.
-When the SecureIbex parameter is set, incoming data will be checked against the supplied checkbits, and a bus major alert signalled if there is a mismatch.
+When the SecureIbex parameter is set, incoming data will be checked against the supplied checkbits.
+An :ref:`internal interrupt<internal-interrupts>` will be generated and a bus major alert signalled if there is a mismatch.
+Where load data has bad checkbits the write to the load's destination register will be suppressed.
 Write data can be checked against the supplied checkbits at its destination to confirm integrity.
 
 Register file ECC
diff --git a/rtl/ibex_controller.sv b/rtl/ibex_controller.sv
index 8641253aff..d472983f6f 100644
--- a/rtl/ibex_controller.sv
+++ b/rtl/ibex_controller.sv
@@ -11,8 +11,9 @@
 `include "dv_fcov_macros.svh"
 
 module ibex_controller #(
-  parameter bit WritebackStage  = 0,
-  parameter bit BranchPredictor = 0
+  parameter bit WritebackStage  = 1'b0,
+  parameter bit BranchPredictor = 1'b0,
+  parameter bit MemECC          = 1'b0
  ) (
   input  logic                  clk_i,
   input  logic                  rst_ni,
@@ -52,11 +53,12 @@ module ibex_controller #(
   output logic                  nt_branch_mispredict_o,  // Not-taken branch in ID/EX was
                                                          // mispredicted (predicted taken)
   output ibex_pkg::exc_pc_sel_e exc_pc_mux_o,            // IF stage selector for exception PC
-  output ibex_pkg::exc_cause_e  exc_cause_o,             // for IF stage, CSRs
+  output ibex_pkg::exc_cause_t  exc_cause_o,             // for IF stage, CSRs
 
   // LSU
   input  logic [31:0]           lsu_addr_last_i,         // for mtval
   input  logic                  load_err_i,
+  input  logic                  load_intg_err_i,
   input  logic                  store_err_i,
   output logic                  wb_exception_o,          // Instruction in WB taking an exception
   output logic                  id_exception_o,          // Instruction in ID taking an exception
@@ -72,7 +74,7 @@ module ibex_controller #(
   input  logic                  irq_pending_i,           // interrupt request pending
   input  ibex_pkg::irqs_t       irqs_i,                  // interrupt requests qualified with
                                                          // mie CSR
-  input  logic                  irq_nm_i,                // non-maskeable interrupt
+  input  logic                  irq_nm_ext_i,            // non-maskeable interrupt
   output logic                  nmi_mode_o,              // core executing NMI handler
 
   // debug signals
@@ -152,6 +154,12 @@ module ibex_controller #(
   logic handle_irq;
   logic id_wb_pending;
 
+  logic                     irq_nm;
+  logic                     irq_nm_int;
+  logic [31:0]              irq_nm_int_mtval;
+  ibex_pkg::nmi_int_cause_e irq_nm_int_cause;
+
+
   logic [3:0] mfip_id;
   logic       unused_irq_timer;
 
@@ -308,6 +316,68 @@ module ibex_controller #(
   // Interrupts //
   ////////////////
 
+  // Internal interrupt control
+  // All internal interrupts act as an NMI and go to the NMI vector. mcause is set based upon
+  // irq_nm_int_cause.
+
+  if (MemECC) begin : g_intg_irq_int
+    logic        load_intg_err_irq_pending_q, load_intg_err_irq_pending_d;
+    logic [31:0] load_intg_err_addr_q, load_intg_err_addr_d;
+    logic        load_intg_err_irq_set, load_intg_err_irq_clear;
+    logic        entering_nmi;
+
+    assign entering_nmi = nmi_mode_d & ~nmi_mode_q;
+
+    // Load integerity error internal interrupt
+    always_comb begin
+      load_intg_err_addr_d        = load_intg_err_addr_q;
+      load_intg_err_irq_set       = 1'b0;
+      load_intg_err_irq_clear     = 1'b0;
+
+      if (load_intg_err_irq_pending_q) begin
+        // Clear ECC error interrupt when it is handled. External NMI takes a higher priority so don't
+        // clear the ECC error interrupt if an external NMI is present.
+        if (entering_nmi & !irq_nm_ext_i) begin
+          load_intg_err_irq_clear = 1'b1;
+        end
+      end else if (load_intg_err_i) begin
+        // When an ECC error is seen set the ECC error interrupt and capture the address that saw the
+        // error. If there is already an ecc error IRQ pending ignore any ECC errors coming in.
+        load_intg_err_addr_d        = lsu_addr_last_i;
+        load_intg_err_irq_set       = 1'b1;
+      end
+    end
+
+    assign load_intg_err_irq_pending_d =
+      (load_intg_err_irq_pending_q & ~load_intg_err_irq_clear) | load_intg_err_irq_set;
+
+    always_ff @(posedge clk_i or negedge rst_ni) begin
+      if (!rst_ni) begin
+        load_intg_err_irq_pending_q <= 1'b0;
+        load_intg_err_addr_q        <= '0;
+      end else begin
+        load_intg_err_irq_pending_q <= load_intg_err_irq_pending_d;
+        load_intg_err_addr_q        <= load_intg_err_addr_d;
+      end
+    end
+
+    // As integrity error is the only internal interrupt implement, set irq_nm_* signals directly
+    // within this generate block.
+    assign irq_nm_int = load_intg_err_irq_set | load_intg_err_irq_pending_q;
+    assign irq_nm_int_cause = NMI_INT_CAUSE_ECC;
+    assign irq_nm_int_mtval = load_intg_err_addr_q;
+  end else begin : g_no_intg_irq_int
+    logic unused_load_intg_err_i;
+
+    assign unused_load_intg_err_i = load_intg_err_i;
+
+    // No integrity checking on incoming load data so no internal interrupts
+    assign irq_nm_int       = 1'b0;
+    assign irq_nm_int_cause = '0;
+    assign irq_nm_int_mtval = '0;
+  end
+
+
   // Enter debug mode due to an external debug_req_i or because the core is in
   // single step mode (dcsr.step == 1). Single step must be qualified with
   // instruction valid otherwise the core will immediately enter debug mode
@@ -339,12 +409,16 @@ module ibex_controller #(
                              priv_mode_i == PRIV_LVL_U ? debug_ebreaku_i :
                                                          1'b0;
 
+  // NMI can be produced from an external (irq_nm_i top level input) or an internal (within
+  // ibex_core) source. For internal sources the cause is specified via irq_nm_int_cause.
+  assign irq_nm = irq_nm_ext_i | irq_nm_int;
+
   // Interrupts including NMI are ignored,
   // - while in debug mode [Debug Spec v0.13.2, p.39],
   // - while in NMI mode (nested NMIs are not supported, NMI has highest priority and
   //   cannot be interrupted by regular interrupts).
   assign handle_irq = ~debug_mode_q & ~nmi_mode_q &
-      (irq_nm_i | (irq_pending_i & csr_mstatus_mie_i));
+      (irq_nm | (irq_pending_i & csr_mstatus_mie_i));
 
   // generate ID of fast interrupts, highest priority to lowest ID
   always_comb begin : gen_mfip_id
@@ -384,7 +458,7 @@ module ibex_controller #(
     nt_branch_mispredict_o = 1'b0;
 
     exc_pc_mux_o           = EXC_PC_IRQ;
-    exc_cause_o            = EXC_CAUSE_INSN_ADDR_MISA; // = 6'h00
+    exc_cause_o            = ExcCauseInsnAddrMisa; // = 6'h00
 
     ctrl_fsm_ns            = ctrl_fsm_cs;
 
@@ -438,7 +512,7 @@ module ibex_controller #(
 
         // normal execution flow
         // in debug mode or single step mode we leave immediately (wfi=nop)
-        if (irq_nm_i || irq_pending_i || debug_req_i || debug_mode_q || debug_single_step_i) begin
+        if (irq_nm || irq_pending_i || debug_req_i || debug_mode_q || debug_single_step_i) begin
           ctrl_fsm_ns = FIRST_FETCH;
         end else begin
           // Make sure clock remains disabled.
@@ -558,21 +632,28 @@ module ibex_controller #(
           csr_save_cause_o = 1'b1;
 
           // interrupt priorities according to Privileged Spec v1.11 p.31
-          if (irq_nm_i && !nmi_mode_q) begin
-            exc_cause_o = EXC_CAUSE_IRQ_NM;
+          if (irq_nm && !nmi_mode_q) begin
+            exc_cause_o =
+              irq_nm_ext_i ? ExcCauseIrqNm :
+                             '{irq_ext: 1'b0, irq_int: 1'b1, lower_cause: irq_nm_int_cause};
+
+            if (irq_nm_int & !irq_nm_ext_i) begin
+              csr_mtval_o = irq_nm_int_mtval;
+            end
+
             nmi_mode_d  = 1'b1; // enter NMI mode
           end else if (irqs_i.irq_fast != 15'b0) begin
             // generate exception cause ID from fast interrupt ID:
             // - first bit distinguishes interrupts from exceptions,
             // - second bit adds 16 to fast interrupt ID
-            // for example EXC_CAUSE_IRQ_FAST_0 = {1'b1, 5'd16}
-            exc_cause_o = exc_cause_e'({2'b11, mfip_id});
+            // for example ExcCauseIrqFast0 = {1'b1, 5'd16}
+            exc_cause_o = '{irq_ext: 1'b1, irq_int: 1'b0, lower_cause: {1'b1, mfip_id}};
           end else if (irqs_i.irq_external) begin
-            exc_cause_o = EXC_CAUSE_IRQ_EXTERNAL_M;
+            exc_cause_o = ExcCauseIrqExternalM;
           end else if (irqs_i.irq_software) begin
-            exc_cause_o = EXC_CAUSE_IRQ_SOFTWARE_M;
+            exc_cause_o = ExcCauseIrqSoftwareM;
           end else begin // irqs_i.irq_timer
-            exc_cause_o = EXC_CAUSE_IRQ_TIMER_M;
+            exc_cause_o = ExcCauseIrqTimerM;
           end
         end
 
@@ -668,16 +749,16 @@ module ibex_controller #(
           // Exception/fault prioritisation logic will have set exactly 1 X_prio signal
           unique case (1'b1)
             instr_fetch_err_prio: begin
-              exc_cause_o = EXC_CAUSE_INSTR_ACCESS_FAULT;
+              exc_cause_o = ExcCauseInstrAccessFault;
               csr_mtval_o = instr_fetch_err_plus2_i ? (pc_id_i + 32'd2) : pc_id_i;
             end
             illegal_insn_prio: begin
-              exc_cause_o = EXC_CAUSE_ILLEGAL_INSN;
+              exc_cause_o = ExcCauseIllegalInsn;
               csr_mtval_o = instr_is_compressed_i ? {16'b0, instr_compressed_i} : instr_i;
             end
             ecall_insn_prio: begin
-              exc_cause_o = (priv_mode_i == PRIV_LVL_M) ? EXC_CAUSE_ECALL_MMODE :
-                                                          EXC_CAUSE_ECALL_UMODE;
+              exc_cause_o = (priv_mode_i == PRIV_LVL_M) ? ExcCauseEcallMMode :
+                                                          ExcCauseEcallUMode;
             end
             ebrk_insn_prio: begin
               if (debug_mode_q | ebreak_into_debug) begin
@@ -709,15 +790,15 @@ module ibex_controller #(
                  * ECALL or EBREAK instruction itself, not the address of the
                  * following instruction." [Privileged Spec v1.11, p.40]
                  */
-                exc_cause_o      = EXC_CAUSE_BREAKPOINT;
+                exc_cause_o      = ExcCauseBreakpoint;
               end
             end
             store_err_prio: begin
-              exc_cause_o = EXC_CAUSE_STORE_ACCESS_FAULT;
+              exc_cause_o = ExcCauseStoreAccessFault;
               csr_mtval_o = lsu_addr_last_i;
             end
             load_err_prio: begin
-              exc_cause_o = EXC_CAUSE_LOAD_ACCESS_FAULT;
+              exc_cause_o = ExcCauseLoadAccessFault;
               csr_mtval_o = lsu_addr_last_i;
             end
             default: ;
diff --git a/rtl/ibex_core.sv b/rtl/ibex_core.sv
index d6065fbea9..a21e08e097 100644
--- a/rtl/ibex_core.sv
+++ b/rtl/ibex_core.sv
@@ -195,7 +195,7 @@ module ibex_core import ibex_pkg::*; #(
   logic [31:0] nt_branch_addr;
   pc_sel_e     pc_mux_id;                      // Mux selector for next PC
   exc_pc_sel_e exc_pc_mux_id;                  // Mux selector for exception PC
-  exc_cause_e  exc_cause;                      // Exception cause
+  exc_cause_t  exc_cause;                      // Exception cause
 
   logic        instr_intg_err;
   logic        lsu_load_err;
@@ -496,7 +496,8 @@ module ibex_core import ibex_pkg::*; #(
     .BranchTargetALU(BranchTargetALU),
     .DataIndTiming  (DataIndTiming),
     .WritebackStage (WritebackStage),
-    .BranchPredictor(BranchPredictor)
+    .BranchPredictor(BranchPredictor),
+    .MemECC         (MemECC)
   ) id_stage_i (
     .clk_i (clk_i),
     .rst_ni(rst_ni),
@@ -587,8 +588,9 @@ module ibex_core import ibex_pkg::*; #(
     .lsu_addr_incr_req_i(lsu_addr_incr_req),
     .lsu_addr_last_i    (lsu_addr_last),
 
-    .lsu_load_err_i (lsu_load_err),
-    .lsu_store_err_i(lsu_store_err),
+    .lsu_load_err_i     (lsu_load_err),
+    .lsu_load_intg_err_i(lsu_load_intg_err),
+    .lsu_store_err_i    (lsu_store_err),
 
     // Interrupt Signals
     .csr_mstatus_mie_i(csr_mstatus_mie),
diff --git a/rtl/ibex_cs_registers.sv b/rtl/ibex_cs_registers.sv
index aa32820516..b3b497cf5d 100644
--- a/rtl/ibex_cs_registers.sv
+++ b/rtl/ibex_cs_registers.sv
@@ -99,7 +99,7 @@ module ibex_cs_registers #(
   input  logic                 csr_restore_mret_i,
   input  logic                 csr_restore_dret_i,
   input  logic                 csr_save_cause_i,
-  input  ibex_pkg::exc_cause_e csr_mcause_i,
+  input  ibex_pkg::exc_cause_t csr_mcause_i,
   input  logic [31:0]          csr_mtval_i,
   output logic                 illegal_csr_insn_o,     // access to non-existent CSR,
                                                         // with wrong priviledge level, or
@@ -198,7 +198,7 @@ module ibex_cs_registers #(
   logic        mscratch_en;
   logic [31:0] mepc_q, mepc_d;
   logic        mepc_en;
-  logic  [5:0] mcause_q, mcause_d;
+  exc_cause_t  mcause_q, mcause_d;
   logic        mcause_en;
   logic [31:0] mtval_q, mtval_d;
   logic        mtval_en;
@@ -219,7 +219,7 @@ module ibex_cs_registers #(
   status_stk_t mstack_q, mstack_d;
   logic        mstack_en;
   logic [31:0] mstack_epc_q, mstack_epc_d;
-  logic  [5:0] mstack_cause_q, mstack_cause_d;
+  exc_cause_t  mstack_cause_q, mstack_cause_d;
 
   // PMP Signals
   logic [31:0]                 pmp_addr_rdata  [PMP_MAX_REGIONS];
@@ -345,7 +345,9 @@ module ibex_cs_registers #(
       CSR_MEPC: csr_rdata_int = mepc_q;
 
       // mcause: exception cause
-      CSR_MCAUSE: csr_rdata_int = {mcause_q[5], 26'b0, mcause_q[4:0]};
+      CSR_MCAUSE: csr_rdata_int = {mcause_q.irq_ext | mcause_q.irq_int,
+                                   mcause_q.irq_int ? {26{1'b1}} : 26'b0,
+                                   mcause_q.lower_cause[4:0]};
 
       // mtval: trap value
       CSR_MTVAL: csr_rdata_int = mtval_q;
@@ -514,7 +516,9 @@ module ibex_cs_registers #(
     mepc_en      = 1'b0;
     mepc_d       = {csr_wdata_int[31:1], 1'b0};
     mcause_en    = 1'b0;
-    mcause_d     = {csr_wdata_int[31], csr_wdata_int[4:0]};
+    mcause_d     = '{irq_ext :    csr_wdata_int[31:30] == 2'b10,
+                     irq_int :    csr_wdata_int[31:30] == 2'b11,
+                     lower_cause: csr_wdata_int[4:0]};
     mtval_en     = 1'b0;
     mtval_d      = csr_wdata_int;
     mtvec_en     = csr_mtvec_init_i;
@@ -691,11 +695,11 @@ module ibex_cs_registers #(
           mepc_en        = 1'b1;
           mepc_d         = exception_pc;
           mcause_en      = 1'b1;
-          mcause_d       = {csr_mcause_i};
+          mcause_d       = csr_mcause_i;
           // save previous status for recoverable NMI
           mstack_en      = 1'b1;
 
-          if (!mcause_d[5]) begin
+          if (!(mcause_d.irq_ext || mcause_d.irq_int)) begin
             // SEC_CM: EXCEPTION.CTRL_FLOW.LOCAL_ESC
             // SEC_CM: EXCEPTION.CTRL_FLOW.GLOBAL_ESC
             cpuctrl_we = 1'b1;
@@ -862,13 +866,13 @@ module ibex_cs_registers #(
 
   // MCAUSE
   ibex_csr #(
-    .Width     (6),
+    .Width     ($bits(exc_cause_t)),
     .ShadowCopy(1'b0),
     .ResetValue('0)
   ) u_mcause_csr (
     .clk_i     (clk_i),
     .rst_ni    (rst_ni),
-    .wr_data_i (mcause_d),
+    .wr_data_i ({mcause_d}),
     .wr_en_i   (mcause_en),
     .rd_data_o (mcause_q),
     .rd_error_o()
@@ -995,7 +999,7 @@ module ibex_cs_registers #(
 
   // MSTACK_CAUSE
   ibex_csr #(
-    .Width     (6),
+    .Width     ($bits(exc_cause_t)),
     .ShadowCopy(1'b0),
     .ResetValue('0)
   ) u_mstack_cause_csr (
diff --git a/rtl/ibex_id_stage.sv b/rtl/ibex_id_stage.sv
index a00f6bf617..3c8a8e9d00 100644
--- a/rtl/ibex_id_stage.sv
+++ b/rtl/ibex_id_stage.sv
@@ -24,7 +24,8 @@ module ibex_id_stage #(
   parameter bit               DataIndTiming   = 1'b0,
   parameter bit               BranchTargetALU = 0,
   parameter bit               WritebackStage  = 0,
-  parameter bit               BranchPredictor = 0
+  parameter bit               BranchPredictor = 0,
+  parameter bit               MemECC          = 1'b0
 ) (
   input  logic                      clk_i,
   input  logic                      rst_ni,
@@ -54,7 +55,7 @@ module ibex_id_stage #(
   output logic                      nt_branch_mispredict_o,
   output logic [31:0]               nt_branch_addr_o,
   output ibex_pkg::exc_pc_sel_e     exc_pc_mux_o,
-  output ibex_pkg::exc_cause_e      exc_cause_o,
+  output ibex_pkg::exc_cause_t      exc_cause_o,
 
   input  logic                      illegal_c_insn_i,
   input  logic                      instr_fetch_err_i,
@@ -130,6 +131,7 @@ module ibex_id_stage #(
 
   input  logic                      lsu_load_err_i,
   input  logic                      lsu_store_err_i,
+  input  logic                      lsu_load_intg_err_i,
 
   // Debug Signal
   output logic                      debug_mode_o,
@@ -531,7 +533,8 @@ module ibex_id_stage #(
 
   ibex_controller #(
     .WritebackStage (WritebackStage),
-    .BranchPredictor(BranchPredictor)
+    .BranchPredictor(BranchPredictor),
+    .MemECC(MemECC)
   ) controller_i (
     .clk_i (clk_i),
     .rst_ni(rst_ni),
@@ -573,6 +576,7 @@ module ibex_id_stage #(
     // LSU
     .lsu_addr_last_i(lsu_addr_last_i),
     .load_err_i     (lsu_load_err_i),
+    .load_intg_err_i(lsu_load_intg_err_i),
     .store_err_i    (lsu_store_err_i),
     .wb_exception_o (wb_exception),
     .id_exception_o (id_exception),
@@ -586,7 +590,7 @@ module ibex_id_stage #(
     .csr_mstatus_mie_i(csr_mstatus_mie_i),
     .irq_pending_i    (irq_pending_i),
     .irqs_i           (irqs_i),
-    .irq_nm_i         (irq_nm_i),
+    .irq_nm_ext_i     (irq_nm_i),
     .nmi_mode_o       (nmi_mode_o),
 
     // CSR Controller Signals
diff --git a/rtl/ibex_if_stage.sv b/rtl/ibex_if_stage.sv
index a7f9f56c07..26a353afc0 100644
--- a/rtl/ibex_if_stage.sv
+++ b/rtl/ibex_if_stage.sv
@@ -88,7 +88,7 @@ module ibex_if_stage import ibex_pkg::*; #(
                                                                 // mispredicted (predicted taken)
   input  logic [31:0]                 nt_branch_addr_i,         // Not-taken branch address in ID/EX
   input  exc_pc_sel_e                 exc_pc_mux_i,             // selects ISR address
-  input  exc_cause_e                  exc_cause,                // selects ISR address for
+  input  exc_cause_t                  exc_cause,                // selects ISR address for
                                                                 // vectorized interrupt lines
   input  logic                        dummy_instr_en_i,
   input  logic [2:0]                  dummy_instr_mask_i,
@@ -149,9 +149,6 @@ module ibex_if_stage import ibex_pkg::*; #(
 
   logic       [31:0] exc_pc;
 
-  logic        [5:0] irq_id;
-  logic              unused_irq_bit;
-
   logic              if_id_pipe_reg_we; // IF-ID pipeline reg write enable
 
   // Dummy instruction signals
@@ -164,26 +161,34 @@ module ibex_if_stage import ibex_pkg::*; #(
   logic              predict_branch_taken;
   logic       [31:0] predict_branch_pc;
 
+  logic        [4:0] irq_vec;
+
   ibex_pkg::pc_sel_e pc_mux_internal;
 
   logic        [7:0] unused_boot_addr;
   logic        [7:0] unused_csr_mtvec;
+  logic              unused_exc_cause;
 
   assign unused_boot_addr = boot_addr_i[7:0];
   assign unused_csr_mtvec = csr_mtvec_i[7:0];
 
-  // extract interrupt ID from exception cause
-  assign irq_id         = {exc_cause};
-  assign unused_irq_bit = irq_id[5];   // MSB distinguishes interrupts from exceptions
+  assign unused_exc_cause = |{exc_cause.irq_ext, exc_cause.irq_int};
 
   // exception PC selection mux
   always_comb begin : exc_pc_mux
+    irq_vec = exc_cause.lower_cause;
+
+    if (exc_cause.irq_int) begin
+      // All internal interrupts go to the NMI vector
+      irq_vec = ExcCauseIrqNm.lower_cause;
+    end
+
     unique case (exc_pc_mux_i)
-      EXC_PC_EXC:     exc_pc = { csr_mtvec_i[31:8], 8'h00                    };
-      EXC_PC_IRQ:     exc_pc = { csr_mtvec_i[31:8], 1'b0, irq_id[4:0], 2'b00 };
+      EXC_PC_EXC:     exc_pc = { csr_mtvec_i[31:8], 8'h00                };
+      EXC_PC_IRQ:     exc_pc = { csr_mtvec_i[31:8], 1'b0, irq_vec, 2'b00 };
       EXC_PC_DBD:     exc_pc = DmHaltAddr;
       EXC_PC_DBG_EXC: exc_pc = DmExceptionAddr;
-      default:        exc_pc = { csr_mtvec_i[31:8], 8'h00                    };
+      default:        exc_pc = { csr_mtvec_i[31:8], 8'h00                };
     endcase
   end
 
diff --git a/rtl/ibex_load_store_unit.sv b/rtl/ibex_load_store_unit.sv
index 325e89e778..4369d4e2b7 100644
--- a/rtl/ibex_load_store_unit.sv
+++ b/rtl/ibex_load_store_unit.sv
@@ -98,7 +98,7 @@ module ibex_load_store_unit #(
                                                           // part of a misaligned access
   logic         pmp_err_q, pmp_err_d;
   logic         lsu_err_q, lsu_err_d;
-  logic         data_err, data_intg_err, data_or_pmp_err;
+  logic         data_intg_err, data_or_pmp_err;
 
   typedef enum logic [2:0]  {
     IDLE, WAIT_GNT_MIS, WAIT_RVALID_MIS, WAIT_GNT,
@@ -353,8 +353,6 @@ module ibex_load_store_unit #(
     assign data_intg_err = 1'b0;
   end
 
-  assign data_err = data_intg_err | data_bus_err_i;
-
   /////////////
   // LSU FSM //
   /////////////
@@ -428,13 +426,13 @@ module ibex_load_store_unit #(
           // Update the PMP error for the second part
           pmp_err_d = data_pmp_err_i;
           // Record the error status of the first part
-          lsu_err_d = data_err | pmp_err_q;
+          lsu_err_d = data_bus_err_i | pmp_err_q;
           // Capture the first rdata for loads
           rdata_update = ~data_we_q;
           // If already granted, wait for second rvalid
           ls_fsm_ns = data_gnt_i ? IDLE : WAIT_GNT;
           // Update the address for the second part, if no error
-          addr_update = data_gnt_i & ~(data_err | pmp_err_q);
+          addr_update = data_gnt_i & ~(data_bus_err_i | pmp_err_q);
           // clear handle_misaligned if second request is granted
           handle_misaligned_d = ~data_gnt_i;
         end else begin
@@ -469,9 +467,9 @@ module ibex_load_store_unit #(
           // Update the pmp error for the second part
           pmp_err_d = data_pmp_err_i;
           // The first part cannot see a PMP error in this state
-          lsu_err_d = data_err;
+          lsu_err_d = data_bus_err_i;
           // Now we can update the address for the second part if no error
-          addr_update = ~data_err;
+          addr_update = ~data_bus_err_i;
           // Capture the first rdata for loads
           rdata_update = ~data_we_q;
           // Wait for second rvalid
@@ -506,9 +504,10 @@ module ibex_load_store_unit #(
   // Outputs //
   /////////////
 
-  assign data_or_pmp_err    = lsu_err_q | data_err | pmp_err_q;
+  assign data_or_pmp_err    = lsu_err_q | data_bus_err_i | pmp_err_q;
   assign lsu_resp_valid_o   = (data_rvalid_i | pmp_err_q) & (ls_fsm_cs == IDLE);
-  assign lsu_rdata_valid_o  = (ls_fsm_cs == IDLE) & data_rvalid_i & ~data_or_pmp_err & ~data_we_q;
+  assign lsu_rdata_valid_o  =
+    (ls_fsm_cs == IDLE) & data_rvalid_i & ~data_or_pmp_err & ~data_we_q & ~data_intg_err;
 
   // output to register file
   assign lsu_rdata_o = data_rdata_ext;
@@ -541,6 +540,14 @@ module ibex_load_store_unit #(
   // Signal a load or store error depending on the transaction type outstanding
   assign load_err_o      = data_or_pmp_err & ~data_we_q & lsu_resp_valid_o;
   assign store_err_o     = data_or_pmp_err &  data_we_q & lsu_resp_valid_o;
+  // Integrity errors are their own category for timing reasons. load_err_o is factored directly
+  // into data_req_o to enable synchronous exception on load errors without performance loss (An
+  // upcoming load cannot request until the current load has seen its response, so the earliest
+  // point the new request can be sent is the same cycle the response is seen). If load_err_o isn't
+  // factored into data_req_o there would have to be a stall cycle between all back to back loads.
+  // The data_intg_err signal is generated combinatorially from the incoming data_rdata_i. Were it
+  // to be factored into load_err_o there would be a feedthrough path from data_rdata_i to
+  // data_req_o which is undesirable.
   assign load_intg_err_o = data_intg_err & data_rvalid_i;
 
   assign busy_o = (ls_fsm_cs != IDLE);
diff --git a/rtl/ibex_pkg.sv b/rtl/ibex_pkg.sv
index fec80fdf77..2e39012682 100644
--- a/rtl/ibex_pkg.sv
+++ b/rtl/ibex_pkg.sv
@@ -302,23 +302,42 @@ package ibex_pkg;
                           // one interrupt is reserved for NMI (not visible through mip/mie)
   } irqs_t;
 
-  // Exception cause
-  typedef enum logic [5:0] {
-    EXC_CAUSE_IRQ_SOFTWARE_M     = {1'b1, 5'd03},
-    EXC_CAUSE_IRQ_TIMER_M        = {1'b1, 5'd07},
-    EXC_CAUSE_IRQ_EXTERNAL_M     = {1'b1, 5'd11},
-    // EXC_CAUSE_IRQ_FAST_0      = {1'b1, 5'd16},
-    // EXC_CAUSE_IRQ_FAST_14     = {1'b1, 5'd30},
-    EXC_CAUSE_IRQ_NM             = {1'b1, 5'd31}, // == EXC_CAUSE_IRQ_FAST_15
-    EXC_CAUSE_INSN_ADDR_MISA     = {1'b0, 5'd00},
-    EXC_CAUSE_INSTR_ACCESS_FAULT = {1'b0, 5'd01},
-    EXC_CAUSE_ILLEGAL_INSN       = {1'b0, 5'd02},
-    EXC_CAUSE_BREAKPOINT         = {1'b0, 5'd03},
-    EXC_CAUSE_LOAD_ACCESS_FAULT  = {1'b0, 5'd05},
-    EXC_CAUSE_STORE_ACCESS_FAULT = {1'b0, 5'd07},
-    EXC_CAUSE_ECALL_UMODE        = {1'b0, 5'd08},
-    EXC_CAUSE_ECALL_MMODE        = {1'b0, 5'd11}
-  } exc_cause_e;
+  typedef struct packed {
+    logic       irq_int;
+    logic       irq_ext;
+    logic [4:0] lower_cause;
+  } exc_cause_t;
+
+  localparam exc_cause_t ExcCauseIrqSoftwareM =
+    '{irq_ext: 1'b1, irq_int: 1'b0, lower_cause: 5'd03};
+  localparam exc_cause_t ExcCauseIrqTimerM =
+    '{irq_ext: 1'b1, irq_int: 1'b0, lower_cause: 5'd07};
+  localparam exc_cause_t ExcCauseIrqExternalM =
+    '{irq_ext: 1'b1, irq_int: 1'b0, lower_cause: 5'd11};
+  localparam exc_cause_t ExcCauseIrqNm =
+    '{irq_ext: 1'b1, irq_int: 1'b0, lower_cause: 5'd31};
+
+  localparam exc_cause_t ExcCauseInsnAddrMisa =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd00};
+  localparam exc_cause_t ExcCauseInstrAccessFault =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd01};
+  localparam exc_cause_t ExcCauseIllegalInsn =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd02};
+  localparam exc_cause_t ExcCauseBreakpoint =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd03};
+  localparam exc_cause_t ExcCauseLoadAccessFault  =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd05};
+  localparam exc_cause_t ExcCauseStoreAccessFault =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd07};
+  localparam exc_cause_t ExcCauseEcallUMode =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd08};
+  localparam exc_cause_t ExcCauseEcallMMode =
+    '{irq_ext: 1'b0, irq_int: 1'b0, lower_cause: 5'd11};
+
+  // Internal NMI cause
+  typedef enum logic [4:0] {
+    NMI_INT_CAUSE_ECC = 5'b0
+  } nmi_int_cause_e;
 
   // Debug cause
   typedef enum logic [2:0] {

PATCH_EOF
