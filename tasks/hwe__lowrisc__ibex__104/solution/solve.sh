#!/bin/bash
set -euo pipefail
cd /home/ibex
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/doc/cs_registers.rst b/doc/cs_registers.rst
index c4edb280b0..8fae96d6c8 100644
--- a/doc/cs_registers.rst
+++ b/doc/cs_registers.rst
@@ -3,7 +3,7 @@
 Control and Status Registers
 ============================
 
-Ibex implements all the Control and Status Registers (CSRs) listed in the following table according to the RISC-V Privileged Specification, draft version 1.11.
+Ibex implements all the Control and Status Registers (CSRs) listed in the following table according to the RISC-V Privileged Specification, version 1.11.
 
 +---------+--------------------+--------+-----------------------------------------------+
 | Address |   Name             | Access | Description                                   |
@@ -12,7 +12,7 @@ Ibex implements all the Control and Status Registers (CSRs) listed in the follow
 +---------+--------------------+--------+-----------------------------------------------+
 |  0x301  | ``misa``           | WARL   | Machine ISA and Extensions                    |
 +---------+--------------------+--------+-----------------------------------------------+
-|  0x305  | ``mtvec``          | WARL   | Machine Trap-Handler Base Address             |
+|  0x305  | ``mtvec``          | R      | Machine Trap-Vector Base Address              |
 +---------+--------------------+--------+-----------------------------------------------+
 |  0x320  | ``mcountinhibit``  | RW     | Machine Counter-Inhibit Register              |
 +---------+--------------------+--------+-----------------------------------------------+
@@ -22,9 +22,13 @@ Ibex implements all the Control and Status Registers (CSRs) listed in the follow
 +---------+--------------------+--------+-----------------------------------------------+
 |  0x33F  | ``mhpmevent31``    | WARL   | Machine performance-monitoring event selector |
 +---------+--------------------+--------+-----------------------------------------------+
-|  0x341  | ``mepc``           | RW     | Machine Exception Program Counter             |
+|  0x340  | ``mscratch``       | RW     | Machine Scratch Register                      |
 +---------+--------------------+--------+-----------------------------------------------+
-|  0x342  | ``mcause``         | RW     | Machine Trap Cause                            |
+|  0x341  | ``mepc``           | WARL   | Machine Exception Program Counter             |
++---------+--------------------+--------+-----------------------------------------------+
+|  0x342  | ``mcause``         | WLRL   | Machine Cause Register                        |
++---------+--------------------+--------+-----------------------------------------------+
+|  0x343  | ``mtval``          | WARL   | Machine Trap Value Register                   |
 +---------+--------------------+--------+-----------------------------------------------+
 |  0x7B0  | ``dcsr``           | RW     | Debug Control and Status Register             |
 +---------+--------------------+--------+-----------------------------------------------+
@@ -75,10 +79,10 @@ Reset Value: ``0x0000_1800``
 | 3     | RW  | **Interrupt Enable (MIE):** If set to 1'b1, interrupts are globally enabled.    |
 +-------+-----+---------------------------------------------------------------------------------+
 
-When an exception is encountered, MPIE will be set to MIE.
-When the ``mret`` instruction is executed, the value of MPIE will be stored back to IE.
+When an exception is encountered, ``mstatus``.MPIE will be set to ``mstatus``.MIE.
+When the MRET instruction is executed, the value of MPIE will be stored back to ``mstatus``.MIE.
 
-If you want to enable interrupt handling in your exception handler, set MIE to 1'b1 inside your handler code.
+If you want to enable interrupt handling in your exception handler, set ``mstatus``.MIE to 1'b1 inside your handler code.
 
 
 Machine Trap-Vector Base Address (mtvec)
@@ -88,6 +92,7 @@ CSR Address: ``0x305``
 
 When an exception is encountered, the core jumps to the corresponding handler using the content of ``mtvec`` as base address.
 It is a read-only register which contains the boot address.
+``mtvec``.MODE is set to 2'b01 to indicate vectored interrupt handling.
 
 
 Machine Exception PC (mepc)
@@ -117,6 +122,24 @@ Reset Value: ``0x0000_0000``
 | 4:0   | R   | **Exception Code**                                               |
 +-------+-----+------------------------------------------------------------------+
 
+When an exception is encountered, the corresponding exception code is stored in this register.
+
+
+Machine Trap Value (mtval)
+--------------------------
+
+CSR Address: ``0x343``
+
+Reset Value: ``0x0000_0000``
+
+When an exception is encountered, this register can hold exception-specific information to assist software in handling the trap.
+
+ * In the case of errors in the load-store unit ``mtval`` holds the address of the transaction causing the error.
+ * If this transaction is misaligned, ``mtval`` holds the address of the missing transaction part.
+ * In the case of illegal instruction exceptions, ``mtval`` holds the actual faulting instruction.
+
+For all other exceptions, ``mtval`` is 0.
+
 
 .. _csr-mhartid:
 
diff --git a/doc/exception_interrupts.rst b/doc/exception_interrupts.rst
index b97a9f076c..87fb84069e 100644
--- a/doc/exception_interrupts.rst
+++ b/doc/exception_interrupts.rst
@@ -3,28 +3,17 @@
 Exceptions and Interrupts
 =========================
 
-Ibex currently implements a free-form vectored trap handler mechanism for interrupts and exceptions.
-The base address of the interrupt vector table is given by the boot address (must be aligned to 256 bytes, i.e., its least significant byte must be 0x00).
+Ibex implements trap handling for interrupts and exceptions according to the RISC-V Privileged Specification, version 1.11.
+
+All exceptions cause the core to jump to the base address of the vector table in the ``mtvec`` CSR.
+Interrupts are handled in vectored mode, i.e., the core jumps to the base address plus four times the interrupt cause number.
+
+The base address of the vector table is given by the boot address (must be aligned to 256 bytes, i.e., its least significant byte must be 0x00).
 The most significant 3 bytes of the boot address given to the core are used for the first instruction fetch of the core and as the basis of the interrupt vector table.
 The core starts fetching at the address made by concatenating the most significant 3 bytes of the boot address and the reset value (0x80) as the least significant byte.
 The boot address can be changed after the first instruction was fetched to change the interrupt vector table address.
 It is assumed that the boot address is supplied via a register to avoid long paths to the instruction fetch unit.
-The table below lists the supported interrupts and exceptions and the corresponding address offset in the interrupt vector table.
-
-+------------+-----------------------------+
-| Address    | Description                 |
-+============+=============================+
-| **0x00** - | Interrupts 0 – 31           |
-| **0x7C**   |                             |
-+------------+-----------------------------+
-| **0x80**   | Reset                       |
-+------------+-----------------------------+
-| **0x84**   | Illegal Instruction         |
-+------------+-----------------------------+
-| **0x88**   | ECALL Instruction Executed  |
-+------------+-----------------------------+
-| **0x8C**   | LSU Error                   |
-+------------+-----------------------------+
+
 
 Interrupts
 ----------
@@ -36,9 +25,26 @@ It is assumed that there is a separate event/interrupt controller outside of the
 When an interrupt is taken, the core gives an acknowledge signal to the external event/interrupt controller as well as the interrupt ID taken.
 Check :ref:`interrupts` for more details.
 
+
 Exceptions
 ----------
 
+Ibex can trigger an exception due to the following exception causes:
+
++----------------+---------------------------------------------------------------+
+| Exception Code | Description                                                   |
++----------------+---------------------------------------------------------------+
+|              2 | Illegal instruction                                           |
++----------------+---------------------------------------------------------------+
+|              3 | Breakpoint                                                    |
++----------------+---------------------------------------------------------------+
+|              5 | Load access fault                                             |
++----------------+---------------------------------------------------------------+
+|              7 | Store access fault                                            |
++----------------+---------------------------------------------------------------+
+|             11 | Environment call from M-mode (ECALL)                          |
++----------------+---------------------------------------------------------------+
+
 The illegal instruction exception, LSU error exceptions and ECALL instruction exceptions cannot be disabled and are always active.
 
 
@@ -47,8 +53,8 @@ Handling
 
 Ibex does support nested interrupt/exception handling.
 Exceptions inside interrupt/exception handlers cause another exception.
-Thus, exceptions during the critical part of your exception handlers, i.e. before having saved the ``mepc`` and ``mstatus``, will cause those CSRs to be overwritten.
-Interrupts during interrupt/exception handlers are disabled by default, but can be explicitly enabled if desired.
+However, exceptions during the critical part of your exception handlers, i.e. before having saved the ``mepc`` and ``mstatus``, will cause those CSRs to be overwritten.
+Interrupts during interrupt/exception handlers are thus disabled by default, but can be explicitly enabled if desired.
 
-Upon executing an MRET instruction, the core jumps to the program counter saved in the ``mepc`` CSR and restores the MPIE value of the ``mstatus`` CSR to IE.
-When entering an interrupt/exception handler, the core sets ``mepc`` to the current program counter and saves the current value of MIE in MPIE of the ``mstatus``.
+When entering an interrupt/exception handler, the core sets ``mepc`` to the current program counter and saves ``mstatus``.MIE to ``mstatus``.MPIE.
+Upon executing an MRET instruction, the core jumps to the program counter saved in the ``mepc`` CSR and restores ``mstatus``.MPIE to ``mstatus``.MIE.
diff --git a/doc/performance_counters.rst b/doc/performance_counters.rst
index 4aec4b8e53..5c17148e45 100644
--- a/doc/performance_counters.rst
+++ b/doc/performance_counters.rst
@@ -3,7 +3,7 @@
 Performance Counters
 ====================
 
-Ibex implements performance counters according to the RISC-V Privileged Specification, draft version 1.11 (see Hardware Performance Monitor, Section 3.1.11).
+Ibex implements performance counters according to the RISC-V Privileged Specification, version 1.11 (see Hardware Performance Monitor, Section 3.1.11).
 The performance counters are placed inside the Control and Status Registers (CSRs) and can be accessed with the ``CSRRW(I)`` and ``CSRRS/C(I)`` instructions.
 
 Ibex implements the clock cycle counter ``mcycle(h)``, the retired instruction counter ``minstret(h)``, as well as the 29 event counters ``mhpmcounter3(h)`` - ``mhpmcounter31(h)`` and the corresponding event selector CSRs ``mhpmevent3`` - ``mhpmevent31``, and the ``mcountinhibit`` CSR to individually enable/disable the counters.
@@ -50,7 +50,7 @@ Controlling the counters from software
 --------------------------------------
 
 By default, all available counters are enabled after reset.
-They can be individually enabled/disabled by overwriting the corresponding bit in the ``mcountinhibit`` CSR at address ``0x320`` as described in the RISC-V Privileged Specification, draft version 1.11 (see Machine Counter-Inhibit CSR, Section 3.1.13).
+They can be individually enabled/disabled by overwriting the corresponding bit in the ``mcountinhibit`` CSR at address ``0x320`` as described in the RISC-V Privileged Specification, version 1.11 (see Machine Counter-Inhibit CSR, Section 3.1.13).
 In particular, to enable/disable ``mcycle(h)``, bit 0 must be written. For ``minstret(h)``, it is bit 2. For event counter ``mhpmcounterX(h)``, it is bit X.
 
 The lower 32 bits of all counters can be accessed through the base register, whereas the upper 32 bits are accessed through the ``h``-register.
diff --git a/rtl/ibex_controller.sv b/rtl/ibex_controller.sv
index d99366d677..84e047aa50 100644
--- a/rtl/ibex_controller.sv
+++ b/rtl/ibex_controller.sv
@@ -45,8 +45,10 @@ module ibex_controller (
     input  logic                      csr_status_i,          // decoder has CSR status instr
 
     // from IF/ID pipeline
-    input  logic                      instr_valid_i,         // instruction coming from IF/ID stage
-                                                             // is valid
+    input  logic                      instr_valid_i,         // instr from IF-ID reg is valid
+    input  logic [31:0]               instr_i,               // instr from IF-ID reg, for mtval
+    input  logic [15:0]               instr_compressed_i,    // instr from IF-ID reg, for mtval
+    input  logic                      instr_is_compressed_i, // instr from IF-ID reg is compressed
 
     // from prefetcher
     output logic                      instr_req_o,           // start fetching instructions
@@ -58,7 +60,7 @@ module ibex_controller (
     output ibex_defines::exc_pc_sel_e exc_pc_mux_o,          // IF stage selector for exception PC
 
     // LSU
-    input  logic                      data_misaligned_i,
+    input  logic [31:0]               lsu_addr_last_i,       // for mtval
     input  logic                      load_err_i,
     input  logic                      store_err_i,
 
@@ -93,13 +95,10 @@ module ibex_controller (
 
     output logic                      csr_save_if_o,
     output logic                      csr_save_id_o,
-    output ibex_defines::exc_cause_e  csr_cause_o,
     output logic                      csr_restore_mret_id_o,
     output logic                      csr_restore_dret_id_o,
     output logic                      csr_save_cause_o,
-
-    // forwarding signals
-    output ibex_defines::op_fw_sel_e  operand_a_fw_mux_sel_o, // regfile ra selector for ID stage
+    output logic [31:0]               csr_mtval_o,
 
     // stall signals
     output logic                      halt_if_o,
@@ -158,19 +157,16 @@ module ibex_controller (
     csr_save_if_o          = 1'b0;
     csr_save_id_o          = 1'b0;
     csr_restore_mret_id_o  = 1'b0;
-
     csr_restore_dret_id_o  = 1'b0;
-
     csr_save_cause_o       = 1'b0;
-
-    exc_cause_o            = EXC_CAUSE_INSN_ADDR_MISA; // = 6'h00
-    exc_pc_mux_o           = EXC_PC_IRQ;
-
-    csr_cause_o            = EXC_CAUSE_INSN_ADDR_MISA; // = 6'h00
+    csr_mtval_o            = '0;
 
     pc_mux_o               = PC_BOOT;
     pc_set_o               = 1'b0;
 
+    exc_pc_mux_o           = EXC_PC_IRQ;
+    exc_cause_o            = EXC_CAUSE_INSN_ADDR_MISA; // = 6'h00
+
     ctrl_fsm_ns            = ctrl_fsm_cs;
 
     ctrl_busy_o            = 1'b1;
@@ -321,15 +317,13 @@ module ibex_controller (
       end
 
       IRQ_TAKEN: begin
-        pc_mux_o          = PC_EXCEPTION;
+        pc_mux_o          = PC_EXC;
         pc_set_o          = 1'b1;
 
         exc_pc_mux_o      = EXC_PC_IRQ;
-        exc_cause_o       = exc_cause_e'({1'b0, irq_id_ctrl_i});
+        exc_cause_o       = exc_cause_e'({1'b1, irq_id_ctrl_i});
 
         csr_save_cause_o  = 1'b1;
-        csr_cause_o       = exc_cause_e'({1'b1, irq_id_ctrl_i});
-
         csr_save_if_o     = 1'b1;
 
         irq_ack_o         = 1'b1;
@@ -342,11 +336,11 @@ module ibex_controller (
       DBG_TAKEN_IF:
       begin
         // Jump to debug exception handler in debug memory
-        pc_mux_o          = PC_EXCEPTION;
+        pc_mux_o          = PC_EXC;
         pc_set_o          = 1'b1;
         exc_pc_mux_o      = EXC_PC_DBD;
 
-        csr_save_if_o   = 1'b1;
+        csr_save_if_o     = 1'b1;
         debug_csr_save_o  = 1'b1;
 
         csr_save_cause_o  = 1'b1;
@@ -374,7 +368,7 @@ module ibex_controller (
       // not to the next instruction's (which is why we save the pc in id).
       DBG_TAKEN_ID: begin
         // Jump to debug exception handler in debug memory
-        pc_mux_o          = PC_EXCEPTION;
+        pc_mux_o          = PC_EXC;
         pc_set_o          = 1'b1;
         exc_pc_mux_o      = EXC_PC_DBD;
 
@@ -416,27 +410,26 @@ module ibex_controller (
         unique case(1'b1)
           ecall_insn_i: begin
             //ecall
-            pc_mux_o              = PC_EXCEPTION;
+            pc_mux_o              = PC_EXC;
             pc_set_o              = 1'b1;
+            exc_pc_mux_o          = EXC_PC_EXC;
+            exc_cause_o           = EXC_CAUSE_ECALL_MMODE;
             csr_save_id_o         = 1'b1;
             csr_save_cause_o      = 1'b1;
-            exc_pc_mux_o          = EXC_PC_ECALL;
-            exc_cause_o           = EXC_CAUSE_ECALL_MMODE;
-            csr_cause_o           = EXC_CAUSE_ECALL_MMODE;
           end
           illegal_insn_i: begin
             //exceptions
-            pc_mux_o              = PC_EXCEPTION;
+            pc_mux_o              = PC_EXC;
             pc_set_o              = 1'b1;
-            csr_save_id_o         = 1'b1;
-            csr_save_cause_o      = 1'b1;
             if (debug_mode_q) begin
-              exc_pc_mux_o          = EXC_PC_DBGEXC;
+              exc_pc_mux_o          = EXC_PC_DBG_EXC;
             end else begin
-              exc_pc_mux_o          = EXC_PC_ILLINSN;
+              exc_pc_mux_o          = EXC_PC_EXC;
             end
             exc_cause_o           = EXC_CAUSE_ILLEGAL_INSN;
-            csr_cause_o           = EXC_CAUSE_ILLEGAL_INSN;
+            csr_save_id_o         = 1'b1;
+            csr_save_cause_o      = 1'b1;
+            csr_mtval_o           = instr_is_compressed_i ? {16'b0, instr_compressed_i} : instr_i;
           end
           mret_insn_i: begin
             //mret
@@ -479,32 +472,31 @@ module ibex_controller (
                * ECALL or EBREAK instruction itself, not the address of the
                * following instruction." (Privileged Spec, p. 40)
                */
-              pc_mux_o              = PC_EXCEPTION;
+              pc_mux_o              = PC_EXC;
               pc_set_o              = 1'b1;
+              exc_pc_mux_o          = EXC_PC_EXC;
+              exc_cause_o           = EXC_CAUSE_BREAKPOINT;
               csr_save_id_o         = 1'b1;
               csr_save_cause_o      = 1'b1;
-              exc_pc_mux_o          = EXC_PC_BREAKPOINT;
-              exc_cause_o           = EXC_CAUSE_BREAKPOINT;
-              csr_cause_o           = EXC_CAUSE_BREAKPOINT;
             end
           end
           load_err_q: begin
-            pc_mux_o         = PC_EXCEPTION;
+            pc_mux_o         = PC_EXC;
             pc_set_o         = 1'b1;
+            exc_pc_mux_o     = EXC_PC_EXC;
+            exc_cause_o      = EXC_CAUSE_LOAD_ACCESS_FAULT;
             csr_save_id_o    = 1'b1;
             csr_save_cause_o = 1'b1;
-            exc_pc_mux_o     = EXC_PC_LOAD;
-            exc_cause_o      = EXC_CAUSE_LOAD_ACCESS_FAULT;
-            csr_cause_o      = EXC_CAUSE_LOAD_ACCESS_FAULT;
+            csr_mtval_o      = lsu_addr_last_i;
           end
           store_err_q: begin
-            pc_mux_o         = PC_EXCEPTION;
+            pc_mux_o         = PC_EXC;
             pc_set_o         = 1'b1;
+            exc_pc_mux_o     = EXC_PC_EXC;
+            exc_cause_o      = EXC_CAUSE_STORE_ACCESS_FAULT;
             csr_save_id_o    = 1'b1;
             csr_save_cause_o = 1'b1;
-            exc_pc_mux_o     = EXC_PC_STORE;
-            exc_cause_o      = EXC_CAUSE_STORE_ACCESS_FAULT;
-            csr_cause_o      = EXC_CAUSE_STORE_ACCESS_FAULT;
+            csr_mtval_o      = lsu_addr_last_i;
           end
 
           default:;
@@ -526,9 +518,6 @@ module ibex_controller (
   // or in case of illegal instruction
   assign deassert_we_o = ~is_decoding_o | illegal_insn_i;
 
-  // Forwarding control unit
-  assign operand_a_fw_mux_sel_o = data_misaligned_i ? SEL_MISALIGNED : SEL_REGFILE;
-
   // update registers
   always_ff @(posedge clk_i or negedge rst_ni) begin : update_regs
     if (!rst_ni) begin
diff --git a/rtl/ibex_core.sv b/rtl/ibex_core.sv
index 0b4c2e4fdf..c4a5acb925 100644
--- a/rtl/ibex_core.sv
+++ b/rtl/ibex_core.sv
@@ -109,18 +109,19 @@ module ibex_core #(
 
   // IF/ID signals
   logic        instr_valid_id;
-  logic [31:0] instr_rdata_id;    // Instruction sampled inside IF stage
-  logic        is_compressed_id;
-  logic        illegal_c_insn_id; // Illegal compressed instruction sent to ID stage
-  logic        illegal_insn_id;   // ID stage sees an illegal instruction
-  logic [31:0] pc_if;             // Program counter in IF stage
-  logic [31:0] pc_id;             // Program counter in ID stage
+  logic [31:0] instr_rdata_id;         // Instruction sampled inside IF stage
+  logic [15:0] instr_rdata_c_id;       // Compressed instruction sampled inside IF stage
+  logic        instr_is_compressed_id;
+  logic        illegal_c_insn_id;      // Illegal compressed instruction sent to ID stage
+  logic        illegal_insn_id;        // ID stage sees an illegal instruction
+  logic [31:0] pc_if;                  // Program counter in IF stage
+  logic [31:0] pc_id;                  // Program counter in ID stage
 
   logic        clear_instr_valid;
   logic        pc_set;
-  pc_sel_e     pc_mux_id;         // Mux selector for next PC
-  exc_pc_sel_e exc_pc_mux_id;     // Mux selector for exception PC
-  exc_cause_e  exc_cause;         // Exception cause + IRQ ID for vectorized interrupt lines
+  pc_sel_e     pc_mux_id;              // Mux selector for next PC
+  exc_pc_sel_e exc_pc_mux_id;          // Mux selector for exception PC
+  exc_cause_e  exc_cause;              // Exception cause
 
   logic        lsu_load_err;
   logic        lsu_store_err;
@@ -129,7 +130,7 @@ module ibex_core #(
   logic        is_decoding;
 
   logic        data_misaligned;
-  logic [31:0] misaligned_addr;
+  logic [31:0] lsu_addr_last;
 
   // Jump and branch target and decision (EX->IF)
   logic [31:0] jump_target_ex;
@@ -147,7 +148,7 @@ module ibex_core #(
   logic [31:0] alu_operand_a_ex;
   logic [31:0] alu_operand_b_ex;
 
-  logic [31:0] alu_adder_result_ex; // Used to forward computed address to LSU
+  logic [31:0] alu_adder_result_ex;    // Used to forward computed address to LSU
   logic [31:0] regfile_wdata_ex;
 
   // Multiplier Control
@@ -167,8 +168,9 @@ module ibex_core #(
   csr_num_e    csr_addr;
   logic [31:0] csr_rdata;
   logic [31:0] csr_wdata;
-  logic        illegal_csr_insn_id; // CSR access to non-existent register,
-                                    // with wrong priviledge level, or missing write permissions
+  logic        illegal_csr_insn_id;    // CSR access to non-existent register,
+                                       // with wrong priviledge level,
+                                       // or missing write permissions
 
   // Data Memory Control
   logic        data_we_ex;
@@ -190,18 +192,19 @@ module ibex_core #(
   logic        data_valid_lsu;
 
   // Signals between instruction core interface and pipe (if and id stages)
-  logic        instr_req_int;    // Id stage asserts a req to instruction core interface
+  logic        instr_req_int;          // Id stage asserts a req to instruction core interface
 
   // Interrupts
   logic        m_irq_enable;
-  logic [31:0] mepc, depc;
+  logic [31:0] csr_mepc, csr_depc;
 
-  logic        csr_save_cause;
   logic        csr_save_if;
   logic        csr_save_id;
-  exc_cause_e  csr_cause;
   logic        csr_restore_mret_id;
   logic        csr_restore_dret_id;
+  logic        csr_save_cause;
+  logic [31:0] csr_mtvec;
+  logic [31:0] csr_mtval;
 
   // debug mode and dcsr configuration
   dbg_cause_e  debug_cause;
@@ -221,7 +224,6 @@ module ibex_core #(
   // RISC-V Formal Interface signals
 `ifdef RVFI
   logic [31:0] rvfi_insn_opcode;
-  logic [15:0] compressed_instr;
   logic        rvfi_valid_int;
   logic [4:0]  rvfi_rs1_addr_id;
   logic [4:0]  rvfi_rs2_addr_id;
@@ -296,52 +298,50 @@ module ibex_core #(
       .DmHaltAddr       ( DmHaltAddr      ),
       .DmExceptionAddr  ( DmExceptionAddr )
   ) if_stage_i (
-      .clk_i                    ( clk               ),
-      .rst_ni                   ( rst_ni            ),
+      .clk_i                    ( clk                    ),
+      .rst_ni                   ( rst_ni                 ),
 
-      // boot address (trap vector location)
-      .boot_addr_i              ( boot_addr_i       ),
-
-      // instruction request control
-      .req_i                    ( instr_req_int     ),
+      .boot_addr_i              ( boot_addr_i            ),
+      .req_i                    ( instr_req_int          ), // instruction request control
 
       // instruction cache interface
-      .instr_req_o              ( instr_req_o       ),
-      .instr_addr_o             ( instr_addr_o      ),
-      .instr_gnt_i              ( instr_gnt_i       ),
-      .instr_rvalid_i           ( instr_rvalid_i    ),
-      .instr_rdata_i            ( instr_rdata_i     ),
+      .instr_req_o              ( instr_req_o            ),
+      .instr_addr_o             ( instr_addr_o           ),
+      .instr_gnt_i              ( instr_gnt_i            ),
+      .instr_rvalid_i           ( instr_rvalid_i         ),
+      .instr_rdata_i            ( instr_rdata_i          ),
 
       // outputs to ID stage
-      .instr_valid_id_o         ( instr_valid_id    ),
-      .instr_rdata_id_o         ( instr_rdata_id    ),
-      .is_compressed_id_o       ( is_compressed_id  ),
-`ifdef RVFI
-      .instr_rdata_compressed_o ( compressed_instr  ),
-`endif
-      .illegal_c_insn_id_o      ( illegal_c_insn_id ),
-      .pc_if_o                  ( pc_if             ),
-      .pc_id_o                  ( pc_id             ),
+      .instr_valid_id_o         ( instr_valid_id         ),
+      .instr_rdata_id_o         ( instr_rdata_id         ),
+      .instr_rdata_c_id_o       ( instr_rdata_c_id       ),
+      .instr_is_compressed_id_o ( instr_is_compressed_id ),
+      .illegal_c_insn_id_o      ( illegal_c_insn_id      ),
+      .pc_if_o                  ( pc_if                  ),
+      .pc_id_o                  ( pc_id                  ),
 
       // control signals
-      .clear_instr_valid_i      ( clear_instr_valid ),
-      .pc_set_i                 ( pc_set            ),
-      .exception_pc_reg_i       ( mepc              ), // exception return address
-      .depc_i                   ( depc              ), // debug return address
-      .pc_mux_i                 ( pc_mux_id         ), // sel for pc multiplexer
-      .exc_pc_mux_i             ( exc_pc_mux_id     ),
-      .exc_vec_pc_mux_i         ( exc_cause         ),
+      .clear_instr_valid_i      ( clear_instr_valid      ),
+      .pc_set_i                 ( pc_set                 ),
+      .pc_mux_i                 ( pc_mux_id              ),
+      .exc_pc_mux_i             ( exc_pc_mux_id          ),
+      .exc_cause                ( exc_cause              ),
+
+      // jump targets
+      .jump_target_ex_i         ( jump_target_ex         ),
 
-      // Jump targets
-      .jump_target_ex_i         ( jump_target_ex    ),
+      // CSRs
+      .csr_mepc_i               ( csr_mepc               ), // exception return address
+      .csr_depc_i               ( csr_depc               ), // debug return address
+      .csr_mtvec_o              ( csr_mtvec              ), // trap-vector base address
 
       // pipeline stalls
-      .halt_if_i                ( halt_if           ),
-      .id_ready_i               ( id_ready          ),
-      .if_valid_o               ( if_valid          ),
+      .halt_if_i                ( halt_if                ),
+      .id_ready_i               ( id_ready               ),
+      .if_valid_o               ( if_valid               ),
 
-      .if_busy_o                ( if_busy           ),
-      .perf_imiss_o             ( perf_imiss        )
+      .if_busy_o                ( if_busy                ),
+      .perf_imiss_o             ( perf_imiss             )
   );
 
 
@@ -353,49 +353,50 @@ module ibex_core #(
       .RV32E ( RV32E ),
       .RV32M ( RV32M )
   ) id_stage_i (
-      .clk_i                        ( clk                  ),
-      .rst_ni                       ( rst_ni               ),
+      .clk_i                        ( clk                    ),
+      .rst_ni                       ( rst_ni                 ),
 
-      .test_en_i                    ( test_en_i            ),
+      .test_en_i                    ( test_en_i              ),
 
       // Processor Enable
-      .fetch_enable_i               ( fetch_enable_i       ),
-      .ctrl_busy_o                  ( ctrl_busy            ),
-      .core_ctrl_firstfetch_o       ( core_ctrl_firstfetch ),
-      .is_decoding_o                ( is_decoding          ),
-      .illegal_insn_o               ( illegal_insn_id      ),
+      .fetch_enable_i               ( fetch_enable_i         ),
+      .ctrl_busy_o                  ( ctrl_busy              ),
+      .core_ctrl_firstfetch_o       ( core_ctrl_firstfetch   ),
+      .is_decoding_o                ( is_decoding            ),
+      .illegal_insn_o               ( illegal_insn_id        ),
 
       // Interface to instruction memory
-      .instr_valid_i                ( instr_valid_id       ),
-      .instr_rdata_i                ( instr_rdata_id       ),
-      .instr_req_o                  ( instr_req_int        ),
+      .instr_valid_i                ( instr_valid_id         ),
+      .instr_rdata_i                ( instr_rdata_id         ),
+      .instr_rdata_c_i              ( instr_rdata_c_id       ),
+      .instr_is_compressed_i        ( instr_is_compressed_id ),
+      .instr_req_o                  ( instr_req_int          ),
 
       // Jumps and branches
-      .branch_decision_i            ( branch_decision      ),
+      .branch_decision_i            ( branch_decision        ),
 
       // IF and ID control signals
-      .clear_instr_valid_o          ( clear_instr_valid    ),
-      .pc_set_o                     ( pc_set               ),
-      .pc_mux_o                     ( pc_mux_id            ),
-      .exc_pc_mux_o                 ( exc_pc_mux_id        ),
-      .exc_cause_o                  ( exc_cause            ),
+      .clear_instr_valid_o          ( clear_instr_valid      ),
+      .pc_set_o                     ( pc_set                 ),
+      .pc_mux_o                     ( pc_mux_id              ),
+      .exc_pc_mux_o                 ( exc_pc_mux_id          ),
+      .exc_cause_o                  ( exc_cause              ),
 
-      .illegal_c_insn_i             ( illegal_c_insn_id    ),
-      .is_compressed_i              ( is_compressed_id     ),
+      .illegal_c_insn_i             ( illegal_c_insn_id      ),
 
-      .pc_id_i                      ( pc_id                ),
+      .pc_id_i                      ( pc_id                  ),
 
       // Stalls
-      .halt_if_o                    ( halt_if              ),
+      .halt_if_o                    ( halt_if                ),
 
-      .id_ready_o                   ( id_ready             ),
-      .ex_ready_i                   ( ex_ready             ),
+      .id_ready_o                   ( id_ready               ),
+      .ex_ready_i                   ( ex_ready               ),
 
-      .id_valid_o                   ( id_valid             ),
+      .id_valid_o                   ( id_valid               ),
 
-      .alu_operator_ex_o            ( alu_operator_ex      ),
-      .alu_operand_a_ex_o           ( alu_operand_a_ex     ),
-      .alu_operand_b_ex_o           ( alu_operand_b_ex     ),
+      .alu_operator_ex_o            ( alu_operator_ex        ),
+      .alu_operand_a_ex_o           ( alu_operand_a_ex       ),
+      .alu_operand_b_ex_o           ( alu_operand_b_ex       ),
 
       .mult_en_ex_o                 ( mult_en_ex             ),
       .div_en_ex_o                  ( div_en_ex              ),
@@ -405,63 +406,63 @@ module ibex_core #(
       .multdiv_operand_b_ex_o       ( multdiv_operand_b_ex   ),
 
       // CSR ID/EX
-      .csr_access_ex_o              ( csr_access_ex        ),
-      .csr_op_ex_o                  ( csr_op_ex            ),
-      .csr_cause_o                  ( csr_cause            ),
-      .csr_save_if_o                ( csr_save_if          ), // control signal to save pc
-      .csr_save_id_o                ( csr_save_id          ), // control signal to save pc
-      .csr_restore_mret_id_o        ( csr_restore_mret_id  ), // control signal to restore pc
-      .csr_restore_dret_id_o        ( csr_restore_dret_id  ), // control signal to restore pc
-      .csr_save_cause_o             ( csr_save_cause       ),
-      .illegal_csr_insn_i           ( illegal_csr_insn_id  ),
+      .csr_access_ex_o              ( csr_access_ex          ),
+      .csr_op_ex_o                  ( csr_op_ex              ),
+      .csr_save_if_o                ( csr_save_if            ), // control signal to save pc
+      .csr_save_id_o                ( csr_save_id            ), // control signal to save pc
+      .csr_restore_mret_id_o        ( csr_restore_mret_id    ), // control signal to restore pc
+      .csr_restore_dret_id_o        ( csr_restore_dret_id    ), // control signal to restore pc
+      .csr_save_cause_o             ( csr_save_cause         ),
+      .csr_mtval_o                  ( csr_mtval              ),
+      .illegal_csr_insn_i           ( illegal_csr_insn_id    ),
 
       // LSU
-      .data_req_ex_o                ( data_req_ex          ), // to load store unit
-      .data_we_ex_o                 ( data_we_ex           ), // to load store unit
-      .data_type_ex_o               ( data_type_ex         ), // to load store unit
-      .data_sign_ext_ex_o           ( data_sign_ext_ex     ), // to load store unit
-      .data_reg_offset_ex_o         ( data_reg_offset_ex   ), // to load store unit
-      .data_wdata_ex_o              ( data_wdata_ex        ), // to load store unit
+      .data_req_ex_o                ( data_req_ex            ), // to load store unit
+      .data_we_ex_o                 ( data_we_ex             ), // to load store unit
+      .data_type_ex_o               ( data_type_ex           ), // to load store unit
+      .data_sign_ext_ex_o           ( data_sign_ext_ex       ), // to load store unit
+      .data_reg_offset_ex_o         ( data_reg_offset_ex     ), // to load store unit
+      .data_wdata_ex_o              ( data_wdata_ex          ), // to load store unit
 
-      .data_misaligned_i            ( data_misaligned      ),
-      .misaligned_addr_i            ( misaligned_addr      ),
+      .data_misaligned_i            ( data_misaligned        ),
+      .lsu_addr_last_i              ( lsu_addr_last          ),
 
-      .lsu_load_err_i               ( lsu_load_err         ),
-      .lsu_store_err_i              ( lsu_store_err        ),
+      .lsu_load_err_i               ( lsu_load_err           ),
+      .lsu_store_err_i              ( lsu_store_err          ),
 
       // Interrupt Signals
-      .irq_i                        ( irq_i                ), // incoming interrupts
-      .irq_id_i                     ( irq_id_i             ),
-      .m_irq_enable_i               ( m_irq_enable         ),
-      .irq_ack_o                    ( irq_ack_o            ),
-      .irq_id_o                     ( irq_id_o             ),
+      .irq_i                        ( irq_i                  ), // incoming interrupts
+      .irq_id_i                     ( irq_id_i               ),
+      .m_irq_enable_i               ( m_irq_enable           ),
+      .irq_ack_o                    ( irq_ack_o              ),
+      .irq_id_o                     ( irq_id_o               ),
 
       // Debug Signal
-      .debug_cause_o                ( debug_cause          ),
-      .debug_csr_save_o             ( debug_csr_save       ),
-      .debug_req_i                  ( debug_req_i          ),
-      .debug_single_step_i          ( debug_single_step    ),
-      .debug_ebreakm_i              ( debug_ebreakm        ),
+      .debug_cause_o                ( debug_cause            ),
+      .debug_csr_save_o             ( debug_csr_save         ),
+      .debug_req_i                  ( debug_req_i            ),
+      .debug_single_step_i          ( debug_single_step      ),
+      .debug_ebreakm_i              ( debug_ebreakm          ),
 
       // write data to commit in the register file
-      .regfile_wdata_lsu_i          ( regfile_wdata_lsu    ),
-      .regfile_wdata_ex_i           ( regfile_wdata_ex     ),
-      .csr_rdata_i                  ( csr_rdata            ),
+      .regfile_wdata_lsu_i          ( regfile_wdata_lsu      ),
+      .regfile_wdata_ex_i           ( regfile_wdata_ex       ),
+      .csr_rdata_i                  ( csr_rdata              ),
 
 `ifdef RVFI
-      .rfvi_reg_raddr_ra_o          ( rvfi_rs1_addr_id     ),
-      .rfvi_reg_rdata_ra_o          ( rvfi_rs1_data_id     ),
-      .rfvi_reg_raddr_rb_o          ( rvfi_rs2_addr_id     ),
-      .rfvi_reg_rdata_rb_o          ( rvfi_rs2_data_id     ),
-      .rfvi_reg_waddr_rd_o          ( rvfi_rd_addr_id      ),
-      .rfvi_reg_wdata_rd_o          ( rvfi_rd_wdata_id     ),
-      .rfvi_reg_we_o                ( rvfi_rd_we_id        ),
+      .rfvi_reg_raddr_ra_o          ( rvfi_rs1_addr_id       ),
+      .rfvi_reg_rdata_ra_o          ( rvfi_rs1_data_id       ),
+      .rfvi_reg_raddr_rb_o          ( rvfi_rs2_addr_id       ),
+      .rfvi_reg_rdata_rb_o          ( rvfi_rs2_data_id       ),
+      .rfvi_reg_waddr_rd_o          ( rvfi_rd_addr_id        ),
+      .rfvi_reg_wdata_rd_o          ( rvfi_rd_wdata_id       ),
+      .rfvi_reg_we_o                ( rvfi_rd_we_id          ),
 `endif
 
       // Performance Counters
-      .perf_jump_o                  ( perf_jump            ),
-      .perf_branch_o                ( perf_branch          ),
-      .perf_tbranch_o               ( perf_tbranch         )
+      .perf_jump_o                  ( perf_jump              ),
+      .perf_branch_o                ( perf_branch            ),
+      .perf_tbranch_o               ( perf_tbranch           )
   );
 
 
@@ -528,7 +529,7 @@ module ibex_core #(
       .adder_result_ex_i     ( alu_adder_result_ex),
 
       .data_misaligned_o     ( data_misaligned    ),
-      .misaligned_addr_o     ( misaligned_addr    ),
+      .addr_last_o           ( lsu_addr_last      ),
 
       // exception signals
       .load_err_o            ( lsu_load_err       ),
@@ -563,57 +564,59 @@ module ibex_core #(
       .RV32E            ( RV32E            ),
       .RV32M            ( RV32M            )
   ) cs_registers_i (
-      .clk_i                   ( clk                 ),
-      .rst_ni                  ( rst_ni              ),
+      .clk_i                   ( clk                    ),
+      .rst_ni                  ( rst_ni                 ),
 
       // Core and Cluster ID from outside
-      .core_id_i               ( core_id_i           ),
-      .cluster_id_i            ( cluster_id_i        ),
-      // boot address
-      .boot_addr_i             ( boot_addr_i         ),
+      .core_id_i               ( core_id_i              ),
+      .cluster_id_i            ( cluster_id_i           ),
+
+
       // Interface to CSRs (SRAM like)
-      .csr_access_i            ( csr_access          ),
-      .csr_addr_i              ( csr_addr            ),
-      .csr_wdata_i             ( csr_wdata           ),
-      .csr_op_i                ( csr_op              ),
-      .csr_rdata_o             ( csr_rdata           ),
+      .csr_access_i            ( csr_access             ),
+      .csr_addr_i              ( csr_addr               ),
+      .csr_wdata_i             ( csr_wdata              ),
+      .csr_op_i                ( csr_op                 ),
+      .csr_rdata_o             ( csr_rdata              ),
 
       // Interrupt related control signals
-      .m_irq_enable_o          ( m_irq_enable        ),
-      .mepc_o                  ( mepc                ),
+      .m_irq_enable_o          ( m_irq_enable           ),
+      .csr_mepc_o              ( csr_mepc               ),
 
       // debug
-      .debug_cause_i           ( debug_cause         ),
-      .debug_csr_save_i        ( debug_csr_save      ),
-      .depc_o                  ( depc                ),
-      .debug_single_step_o     ( debug_single_step   ),
-      .debug_ebreakm_o         ( debug_ebreakm       ),
-
-      .pc_if_i                 ( pc_if               ),
-      .pc_id_i                 ( pc_id               ),
-
-      .csr_save_if_i           ( csr_save_if         ),
-      .csr_save_id_i           ( csr_save_id         ),
-      .csr_restore_mret_i      ( csr_restore_mret_id ),
-      .csr_restore_dret_i      ( csr_restore_dret_id ),
-      .csr_cause_i             ( csr_cause           ),
-      .csr_save_cause_i        ( csr_save_cause      ),
-      .illegal_csr_insn_o      ( illegal_csr_insn_id ),
+      .csr_depc_o              ( csr_depc               ),
+      .debug_cause_i           ( debug_cause            ),
+      .debug_csr_save_i        ( debug_csr_save         ),
+      .debug_single_step_o     ( debug_single_step      ),
+      .debug_ebreakm_o         ( debug_ebreakm          ),
+
+      .pc_if_i                 ( pc_if                  ),
+      .pc_id_i                 ( pc_id                  ),
+
+      .csr_save_if_i           ( csr_save_if            ),
+      .csr_save_id_i           ( csr_save_id            ),
+      .csr_restore_mret_i      ( csr_restore_mret_id    ),
+      .csr_restore_dret_i      ( csr_restore_dret_id    ),
+      .csr_save_cause_i        ( csr_save_cause         ),
+      .csr_mtvec_i             ( csr_mtvec              ),
+      .csr_mcause_i            ( exc_cause              ),
+      .csr_mtval_i             ( csr_mtval              ),
+      .illegal_csr_insn_o      ( illegal_csr_insn_id    ),
 
       // performance counter related signals
-      .insn_ret_i              ( insn_ret            ),
-      .id_valid_i              ( id_valid            ),
-      .is_compressed_i         ( is_compressed_id    ),
-      .is_decoding_i           ( is_decoding         ),
-
-      .imiss_i                 ( perf_imiss          ),
-      .pc_set_i                ( pc_set              ),
-      .jump_i                  ( perf_jump           ),
-      .branch_i                ( perf_branch         ),
-      .branch_taken_i          ( perf_tbranch        ),
-      .mem_load_i              ( perf_load           ),
-      .mem_store_i             ( perf_store          ),
-      .lsu_busy_i              ( lsu_busy            )
+      .insn_ret_i              ( insn_ret               ),
+      .id_valid_i              ( id_valid               ),
+      .instr_is_compressed_i   ( instr_is_compressed_id ),
+      .is_decoding_i           ( is_decoding            ),
+
+      .imiss_i                 ( perf_imiss             ),
+      .pc_set_i                ( pc_set                 ),
+      .jump_i                  ( perf_jump              ),
+      .branch_i                ( perf_branch            ),
+      .branch_taken_i          ( perf_tbranch           ),
+      .mem_load_i              ( perf_load              ),
+      .mem_store_i             ( perf_store             ),
+      .lsu_busy_i              ( lsu_busy               )
   );
 
 `ifdef RVFI
@@ -672,7 +675,7 @@ module ibex_core #(
 
   always_comb begin
     if (is_compressed_id) begin
-      rvfi_insn_opcode = {16'b0, compressed_instr};
+      rvfi_insn_opcode = {16'b0, instr_rdata_c_id};
     end else begin
       rvfi_insn_opcode = instr_rdata_id;
     end
diff --git a/rtl/ibex_cs_registers.sv b/rtl/ibex_cs_registers.sv
index f20061f61b..60791b5b7e 100644
--- a/rtl/ibex_cs_registers.sv
+++ b/rtl/ibex_cs_registers.sv
@@ -39,8 +39,6 @@ module ibex_cs_registers #(
     input  logic  [3:0]               core_id_i,
     input  logic  [5:0]               cluster_id_i,
 
-    input  logic [31:0]               boot_addr_i,
-
     // Interface to registers (SRAM like)
     input  logic                      csr_access_i,
     input  ibex_defines::csr_num_e    csr_addr_i,
@@ -50,12 +48,12 @@ module ibex_cs_registers #(
 
     // Interrupts
     output logic                      m_irq_enable_o,
-    output logic [31:0]               mepc_o,
+    output logic [31:0]               csr_mepc_o,
 
     // debug
     input  ibex_defines::dbg_cause_e  debug_cause_i,
     input  logic                      debug_csr_save_i,
-    output logic [31:0]               depc_o,
+    output logic [31:0]               csr_depc_o,
     output logic                      debug_single_step_o,
     output logic                      debug_ebreakm_o,
 
@@ -66,26 +64,27 @@ module ibex_cs_registers #(
     input  logic                      csr_save_id_i,
     input  logic                      csr_restore_mret_i,
     input  logic                      csr_restore_dret_i,
-
-    input  ibex_defines::exc_cause_e  csr_cause_i,
     input  logic                      csr_save_cause_i,
+    input  logic [31:0]               csr_mtvec_i,
+    input  ibex_defines::exc_cause_e  csr_mcause_i,
+    input  logic [31:0]               csr_mtval_i,
 
-    output logic                      illegal_csr_insn_o, // access to non-existent CSR,
-                                                          // with wrong priviledge level, or
-                                                          // missing write permissions
+    output logic                      illegal_csr_insn_o,    // access to non-existent CSR,
+                                                             // with wrong priviledge level, or
+                                                             // missing write permissions
     // Performance Counters
-    input  logic                      insn_ret_i,         // instr retired in ID/EX stage
-    input  logic                      id_valid_i,         // ID stage is done
-    input  logic                      is_compressed_i,    // compressed instr in ID
-    input  logic                      is_decoding_i,      // controller is in DECODE state
-
-    input  logic                      imiss_i,            // instr fetch
-    input  logic                      pc_set_i,           // PC was set to a new value
-    input  logic                      jump_i,             // jump instr seen (j, jr, jal, jalr)
-    input  logic                      branch_i,           // branch instr seen (bf, bnf)
-    input  logic                      branch_taken_i,     // branch was taken
-    input  logic                      mem_load_i,         // load from memory in this cycle
-    input  logic                      mem_store_i,        // store to memory in this cycle
+    input  logic                      insn_ret_i,            // instr retired in ID/EX stage
+    input  logic                      id_valid_i,            // ID stage is done
+    input  logic                      instr_is_compressed_i, // compressed instr in ID
+    input  logic                      is_decoding_i,         // controller is in DECODE state
+
+    input  logic                      imiss_i,               // instr fetch
+    input  logic                      pc_set_i,              // PC was set to a new value
+    input  logic                      jump_i,                // jump instr seen (j, jr, jal, jalr)
+    input  logic                      branch_i,              // branch instr seen (bf, bnf)
+    input  logic                      branch_taken_i,        // branch was taken
+    input  logic                      mem_load_i,            // load from memory in this cycle
+    input  logic                      mem_store_i,           // store to memory in this cycle
     input  logic                      lsu_busy_i
 );
 
@@ -148,6 +147,20 @@ module ibex_cs_registers #(
       priv_lvl_e    prv;
   } Dcsr_t;
 
+  // Interrupt and exception control signals
+  logic [31:0] exception_pc;
+
+  // CSRs
+  Status_t     mstatus_q, mstatus_n;
+  logic [31:0] mscratch_q, mscratch_n;
+  logic [31:0] mepc_q, mepc_n;
+  logic  [5:0] mcause_q, mcause_n;
+  logic [31:0] mtval_q, mtval_n;
+  Dcsr_t       dcsr_q, dcsr_n;
+  logic [31:0] depc_q, depc_n;
+  logic [31:0] dscratch0_q, dscratch0_n;
+  logic [31:0] dscratch1_q, dscratch1_n;
+
   // Hardware performance monitor signals
   logic [31:0] mcountinhibit_n, mcountinhibit_q, mcountinhibit;
   logic [31:0] mcountinhibit_force;
@@ -167,16 +180,6 @@ module ibex_cs_registers #(
   logic        csr_we_int;
   logic        csr_wreq;
 
-  // Interrupt control signals
-  logic [31:0] mepc_q, mepc_n;
-  Dcsr_t       dcsr_q, dcsr_n;
-  logic [31:0] depc_q, depc_n;
-  logic [31:0] dscratch0_q, dscratch0_n;
-  logic [31:0] dscratch1_q, dscratch1_n;
-  logic [ 5:0] mcause_q, mcause_n;
-  Status_t     mstatus_q, mstatus_n;
-  logic [31:0] exception_pc;
-
   // Access violation signals
   logic        illegal_csr;
   logic        illegal_csr_priv;
@@ -200,6 +203,9 @@ module ibex_cs_registers #(
     illegal_csr   = 1'b0;
 
     unique case (csr_addr_i)
+      // mhartid: unique hardware thread id
+      CSR_MHARTID: csr_rdata_int = {21'b0, cluster_id_i[5:0], 1'b0, core_id_i[3:0]};
+
       // mstatus: always M-mode, contains IE bit
       CSR_MSTATUS: begin
         csr_rdata_int = {
@@ -213,8 +219,13 @@ module ibex_cs_registers #(
         };
       end
 
-      // mtvec: machine trap-handler base address
-      CSR_MTVEC: csr_rdata_int = boot_addr_i;
+      // misa
+      CSR_MISA: csr_rdata_int = MISA_VALUE;
+
+      CSR_MSCRATCH: csr_rdata_int = mscratch_q;
+
+      // mtvec: trap-vector base address
+      CSR_MTVEC: csr_rdata_int = csr_mtvec_i;
 
       // mepc: exception program counter
       CSR_MEPC: csr_rdata_int = mepc_q;
@@ -222,18 +233,15 @@ module ibex_cs_registers #(
       // mcause: exception cause
       CSR_MCAUSE: csr_rdata_int = {mcause_q[5], 26'b0, mcause_q[4:0]};
 
-      // mhartid: unique hardware thread id
-      CSR_MHARTID: csr_rdata_int = {21'b0, cluster_id_i[5:0], 1'b0, core_id_i[3:0]};
-
-      // misa
-      CSR_MISA: csr_rdata_int = MISA_VALUE;
+      // mtval: trap value
+      CSR_MTVAL: csr_rdata_int = mtval_q;
 
       CSR_DCSR:      csr_rdata_int = dcsr_q;
       CSR_DPC:       csr_rdata_int = depc_q;
       CSR_DSCRATCH0: csr_rdata_int = dscratch0_q;
       CSR_DSCRATCH1: csr_rdata_int = dscratch1_q;
 
-      // Machine Counter/Timers
+      // machine counter/timers
       CSR_MCOUNTINHIBIT: csr_rdata_int = mcountinhibit;
       CSR_MCYCLE:        csr_rdata_int = mhpmcounter_q[0][31: 0];
       CSR_MCYCLEH:       csr_rdata_int = mhpmcounter_q[0][63:32];
@@ -276,15 +284,17 @@ module ibex_cs_registers #(
 
   // write logic
   always_comb begin
+    exception_pc = pc_id_i;
+
+    mstatus_n    = mstatus_q;
+    mscratch_n   = mscratch_q;
     mepc_n       = mepc_q;
-    depc_n       = depc_q;
+    mcause_n     = mcause_q;
+    mtval_n      = mtval_q;
     dcsr_n       = dcsr_q;
+    depc_n       = depc_q;
     dscratch0_n  = dscratch0_q;
     dscratch1_n  = dscratch1_q;
-    mstatus_n    = mstatus_q;
-    mcause_n     = mcause_q;
-    exception_pc = pc_id_i;
-
     mcountinhibit_we = 1'b0;
     mhpmcounter_we   = '0;
     mhpmcounterh_we  = '0;
@@ -301,11 +311,17 @@ module ibex_cs_registers #(
         end
       end
 
+      CSR_MSCRATCH: if (csr_we_int) mscratch_n = csr_wdata_int;
+
       // mepc: exception program counter
-      CSR_MEPC: if (csr_we_int) mepc_n = csr_wdata_int;
+      CSR_MEPC: if (csr_we_int) mepc_n = {csr_wdata_int[31:1], 1'b0};
+
       // mcause
       CSR_MCAUSE: if (csr_we_int) mcause_n = {csr_wdata_int[31], csr_wdata_int[4:0]};
 
+      // mtval: trap value
+      CSR_MTVAL: if (csr_we_int) mtval_n = csr_wdata_int;
+
       CSR_DCSR: begin
         if (csr_we_int) begin
           dcsr_n = csr_wdata_int;
@@ -411,7 +427,8 @@ module ibex_cs_registers #(
           mstatus_n.mie  = 1'b0;
           mstatus_n.mpp  = PRIV_LVL_M;
           mepc_n         = exception_pc;
-          mcause_n       = csr_cause_i;
+          mcause_n       = {csr_mcause_i};
+          mtval_n        = csr_mtval_i;
         end
       end //csr_save_cause_i
 
@@ -454,9 +471,9 @@ module ibex_cs_registers #(
   assign csr_rdata_o = csr_rdata_int;
 
   // directly output some registers
-  assign m_irq_enable_o  = mstatus_q.mie;
-  assign mepc_o          = mepc_q;
-  assign depc_o          = depc_q;
+  assign m_irq_enable_o = mstatus_q.mie;
+  assign csr_mepc_o     = mepc_q;
+  assign csr_depc_o     = depc_q;
 
   assign debug_single_step_o  = dcsr_q.step;
   assign debug_ebreakm_o      = dcsr_q.ebreakm;
@@ -469,16 +486,17 @@ module ibex_cs_registers #(
           mpie: 1'b0,
           mpp:  PRIV_LVL_M
       };
+      mscratch_q <= '0;
       mepc_q     <= '0;
       mcause_q   <= '0;
-
-      depc_q     <= '0;
+      mtval_q    <= '0;
       dcsr_q     <= '{
           xdebugver: XDEBUGVER_NO,   // 4'h0
           cause:     DBG_CAUSE_NONE, // 3'h0
           prv:       PRIV_LVL_M,
           default:   '0
       };
+      depc_q     <= '0;
       dscratch0_q <= '0;
       dscratch1_q <= '0;
     end else begin
@@ -488,11 +506,12 @@ module ibex_cs_registers #(
           mpie: mstatus_n.mpie,
           mpp:  PRIV_LVL_M
       };
+      mscratch_q  <= mscratch_n;
       mepc_q      <= mepc_n;
       mcause_q    <= mcause_n;
-
-      depc_q      <= depc_n;
+      mtval_q     <= mtval_n;
       dcsr_q      <= dcsr_n;
+      depc_q      <= depc_n;
       dscratch0_q <= dscratch0_n;
       dscratch1_q <= dscratch1_n;
     end
@@ -531,8 +550,8 @@ module ibex_cs_registers #(
     mhpmcounter_incr[7]  = jump_i;              // num of jumps (unconditional)
     mhpmcounter_incr[8]  = branch_i;            // num of branches (conditional)
     mhpmcounter_incr[9]  = branch_taken_i;      // num of taken branches (conditional)
-    mhpmcounter_incr[10] = is_compressed_i      // num of compressed instr
-        & id_valid_i & is_decoding_i;
+    mhpmcounter_incr[10] = is_decoding_i        // num of compressed instr
+        & id_valid_i & instr_is_compressed_i;
 
     // inactive counters
     for (int unsigned i=3+MHPMCounterNum; i<32; i++) begin : gen_mhpmcounter_incr_inactive
diff --git a/rtl/ibex_decoder.sv b/rtl/ibex_decoder.sv
index c8d0df37b0..37e134e51f 100644
--- a/rtl/ibex_decoder.sv
+++ b/rtl/ibex_decoder.sv
@@ -30,8 +30,6 @@ module ibex_decoder #(
     // singals running to/from controller
     input  logic                     deassert_we_i,         // deassert we, we are stalled or
                                                             // not active
-    input  logic                     data_misaligned_i,     // misaligned data load/store in
-                                                            // progress
     input  logic                     branch_mux_i,
     input  logic                     jump_mux_i,
     output logic                     illegal_insn_o,        // illegal instr encountered
@@ -108,8 +106,8 @@ module ibex_decoder #(
     jump_in_id                  = 1'b0;
     branch_in_id                = 1'b0;
     alu_operator_o              = ALU_SLTU;
-    alu_op_a_mux_sel_o          = OP_A_REGA_OR_FWD;
-    alu_op_b_mux_sel_o          = OP_B_REGB_OR_FWD;
+    alu_op_a_mux_sel_o          = OP_A_REG_A;
+    alu_op_b_mux_sel_o          = OP_B_REG_B;
 
     imm_a_mux_sel_o             = IMM_A_ZERO;
     imm_b_mux_sel_o             = IMM_B_I;
@@ -160,7 +158,7 @@ module ibex_decoder #(
           // Calculate and store PC+4
           alu_op_a_mux_sel_o  = OP_A_CURRPC;
           alu_op_b_mux_sel_o  = OP_B_IMM;
-          imm_b_mux_sel_o     = IMM_B_PCINCR;
+          imm_b_mux_sel_o     = IMM_B_INCR_PC;
           alu_operator_o      = ALU_ADD;
           regfile_we          = 1'b1;
         end
@@ -170,7 +168,7 @@ module ibex_decoder #(
         jump_in_id            = 1'b1;
         if (jump_mux_i) begin
           // Calculate jump target
-          alu_op_a_mux_sel_o  = OP_A_REGA_OR_FWD;
+          alu_op_a_mux_sel_o  = OP_A_REG_A;
           alu_op_b_mux_sel_o  = OP_B_IMM;
           imm_b_mux_sel_o     = IMM_B_I;
           alu_operator_o      = ALU_ADD;
@@ -179,7 +177,7 @@ module ibex_decoder #(
           // Calculate and store PC+4
           alu_op_a_mux_sel_o  = OP_A_CURRPC;
           alu_op_b_mux_sel_o  = OP_B_IMM;
-          imm_b_mux_sel_o     = IMM_B_PCINCR;
+          imm_b_mux_sel_o     = IMM_B_INCR_PC;
           alu_operator_o      = ALU_ADD;
           regfile_we          = 1'b1;
         end
@@ -270,7 +268,7 @@ module ibex_decoder #(
         // reg-reg load (different encoding)
         if (instr_rdata_i[14:12] == 3'b111) begin
           // offset from RS2
-          alu_op_b_mux_sel_o = OP_B_REGB_OR_FWD;
+          alu_op_b_mux_sel_o = OP_B_REG_B;
 
           // sign/zero extension
           data_sign_extension_o = ~instr_rdata_i[30];
@@ -491,7 +489,7 @@ module ibex_decoder #(
             // rs1 field is used as immediate
             alu_op_a_mux_sel_o = OP_A_IMM;
           end else begin
-            alu_op_a_mux_sel_o = OP_A_REGA_OR_FWD;
+            alu_op_a_mux_sel_o = OP_A_REG_A;
           end
 
           unique case (instr_rdata_i[13:12])
@@ -525,21 +523,6 @@ module ibex_decoder #(
     if (illegal_c_insn_i) begin
       illegal_insn_o = 1'b1;
     end
-
-    // misaligned access was detected by the LSU
-    // TODO: this section should eventually be moved out of the decoder
-    if (data_misaligned_i) begin
-      // only part of the pipeline is unstalled, make sure that the
-      // correct operands are sent to the AGU
-      alu_op_a_mux_sel_o  = OP_A_REGA_OR_FWD;
-      alu_op_b_mux_sel_o  = OP_B_IMM;
-      imm_b_mux_sel_o     = IMM_B_PCINCR;
-
-      // if prepost increments are used, we do not write back the
-      // second address since the first calculated address was
-      // the correct one
-      regfile_we = 1'b0;
-    end
   end
 
   // deassert we signals (in case of stalls)
diff --git a/rtl/ibex_defines.sv b/rtl/ibex_defines.sv
index ec4943c290..1b00d92f10 100644
--- a/rtl/ibex_defines.sv
+++ b/rtl/ibex_defines.sv
@@ -122,15 +122,10 @@ typedef enum logic[3:0] {
 // ID stage //
 //////////////
 
-// Forwarding operand mux selection
-typedef enum logic {
-  SEL_REGFILE,
-  SEL_MISALIGNED
-} op_fw_sel_e;
-
 // Operand a selection
 typedef enum logic[1:0] {
-  OP_A_REGA_OR_FWD,
+  OP_A_REG_A,
+  OP_A_FWD,
   OP_A_CURRPC,
   OP_A_IMM
 } op_a_sel_e;
@@ -143,7 +138,7 @@ typedef enum logic {
 
 // Operand b selection
 typedef enum logic {
-  OP_B_REGB_OR_FWD,
+  OP_B_REG_B,
   OP_B_IMM
 } op_b_sel_e;
 
@@ -154,7 +149,8 @@ typedef enum logic [2:0] {
   IMM_B_B,
   IMM_B_U,
   IMM_B_J,
-  IMM_B_PCINCR
+  IMM_B_INCR_PC,
+  IMM_B_INCR_ADDR
 } imm_b_sel_e;
 
 
@@ -166,21 +162,17 @@ typedef enum logic [2:0] {
 typedef enum logic [2:0] {
   PC_BOOT,
   PC_JUMP,
-  PC_EXCEPTION,
+  PC_EXC,
   PC_ERET,
   PC_DRET
 } pc_sel_e;
 
 // Exception PC mux selection
-typedef enum logic [2:0] {
-  EXC_PC_ILLINSN,
-  EXC_PC_ECALL,
-  EXC_PC_LOAD,
-  EXC_PC_STORE,
+typedef enum logic [1:0] {
+  EXC_PC_EXC,
   EXC_PC_IRQ,
   EXC_PC_DBD,
-  EXC_PC_DBGEXC, // Exception while in debug mode
-  EXC_PC_BREAKPOINT
+  EXC_PC_DBG_EXC // Exception while in debug mode
 } exc_pc_sel_e;
 
 // Exception cause
@@ -193,21 +185,6 @@ typedef enum logic [5:0] {
   EXC_CAUSE_ECALL_MMODE        = 6'h0B
 } exc_cause_e;
 
-// Exceptions offsets
-// target address = {boot_addr[31:8], EXC_OFF} (boot_addr must be 32 BYTE aligned!)
-// offset 00 to 7e is used for external interrupts
-
-// TODO: The behavior below follows an outdated (pre-1.10) RISC-V Privileged
-// Spec to implement a "free-form" vectored trap handler.
-// We need to update this code and crt0.S to follow the new mtvec spec.
-typedef enum logic [7:0] {
-  EXC_OFF_RST        = 8'h80,
-  EXC_OFF_ILLINSN    = 8'h84,
-  EXC_OFF_ECALL      = 8'h88,
-  EXC_OFF_LSUERR     = 8'h8c,
-  EXC_OFF_BREAKPOINT = 8'h90
-} exc_off_e;
-
 // Debug cause
 typedef enum logic [2:0] {
   DBG_CAUSE_NONE    = 3'h0,
@@ -228,8 +205,10 @@ typedef enum logic[11:0] {
   CSR_MTVEC     = 12'h305,
 
   // Machine trap handling
+  CSR_MSCRATCH  = 12'h340,
   CSR_MEPC      = 12'h341,
   CSR_MCAUSE    = 12'h342,
+  CSR_MTVAL     = 12'h343,
 
   // Debug/trace
   CSR_DCSR      = 12'h7b0,
diff --git a/rtl/ibex_id_stage.sv b/rtl/ibex_id_stage.sv
index a435f0253a..5812608015 100644
--- a/rtl/ibex_id_stage.sv
+++ b/rtl/ibex_id_stage.sv
@@ -53,7 +53,9 @@ module ibex_id_stage #(
 
     // Interface to IF stage
     input  logic                      instr_valid_i,
-    input  logic [31:0]               instr_rdata_i, // comes from pipeline of IF stage
+    input  logic [31:0]               instr_rdata_i,         // from IF-ID pipeline registers
+    input  logic [15:0]               instr_rdata_c_i,       // from IF-ID pipeline registers
+    input  logic                      instr_is_compressed_i,
     output logic                      instr_req_o,
 
     // Jumps and branches
@@ -66,7 +68,6 @@ module ibex_id_stage #(
     output ibex_defines::exc_pc_sel_e exc_pc_mux_o,
 
     input  logic                      illegal_c_insn_i,
-    input  logic                      is_compressed_i,
 
     input  logic [31:0]               pc_id_i,
 
@@ -92,12 +93,12 @@ module ibex_id_stage #(
     // CSR
     output logic                      csr_access_ex_o,
     output ibex_defines::csr_op_e     csr_op_ex_o,
-    output ibex_defines::exc_cause_e  csr_cause_o,
     output logic                      csr_save_if_o,
     output logic                      csr_save_id_o,
     output logic                      csr_restore_mret_id_o,
     output logic                      csr_restore_dret_id_o,
     output logic                      csr_save_cause_o,
+    output logic [31:0]               csr_mtval_o,
     input  logic                      illegal_csr_insn_i,
 
     // Interface to load store unit
@@ -109,7 +110,7 @@ module ibex_id_stage #(
     output logic [31:0]               data_wdata_ex_o,
 
     input  logic                      data_misaligned_i,
-    input  logic [31:0]               misaligned_addr_i,
+    input  logic [31:0]               lsu_addr_last_i,
 
     // Interrupt signals
     input  logic                      irq_i,
@@ -207,18 +208,18 @@ module ibex_id_stage #(
   logic [4:0]  regfile_addr_rb_id;
 
   logic [4:0]  regfile_alu_waddr_id;
-  logic        regfile_we_id;
+  logic        regfile_we_id, regfile_we_dec;
 
   logic [31:0] regfile_data_ra_id;
   logic [31:0] regfile_data_rb_id;
 
   // ALU Control
   alu_op_e     alu_operator;
-  op_a_sel_e   alu_op_a_mux_sel;
-  op_b_sel_e   alu_op_b_mux_sel;
+  op_a_sel_e   alu_op_a_mux_sel, alu_op_a_mux_sel_dec;
+  op_b_sel_e   alu_op_b_mux_sel, alu_op_b_mux_sel_dec;
 
   imm_a_sel_e  imm_a_mux_sel;
-  imm_b_sel_e  imm_b_mux_sel;
+  imm_b_sel_e  imm_b_mux_sel, imm_b_mux_sel_dec;
 
   // Multiplier Control
   logic        mult_int_en;      // use integer multiplier
@@ -239,11 +240,9 @@ module ibex_id_stage #(
   csr_op_e     csr_op;
   logic        csr_status;
 
-  // Forwarding
-  op_fw_sel_e  operand_a_fw_mux_sel;
-
-  logic [31:0] operand_a_fw_id;
-  logic [31:0] operand_b_fw_id;
+  // For tracer
+  logic [31:0] operand_a_fw_id, unused_operand_a_fw_id;
+  logic [31:0] operand_b_fw_id, unused_operand_b_fw_id;
 
   logic [31:0] alu_operand_a;
   logic [31:0] alu_operand_b;
@@ -282,6 +281,18 @@ module ibex_id_stage #(
   // signal to 0 for instructions that are done
   assign clear_instr_valid_o = id_ready_o | halt_id;
 
+  /////////////
+  // LSU Mux //
+  /////////////
+
+  // Misaligned loads/stores result in two aligned loads/stores, compute second address
+  assign alu_op_a_mux_sel = data_misaligned_i ? OP_A_FWD        : alu_op_a_mux_sel_dec;
+  assign alu_op_b_mux_sel = data_misaligned_i ? OP_B_IMM        : alu_op_b_mux_sel_dec;
+  assign imm_b_mux_sel    = data_misaligned_i ? IMM_B_INCR_ADDR : imm_b_mux_sel_dec;
+
+  // do not write back the second address since the first calculated address was the correct one
+  assign regfile_we_id    = data_misaligned_i ? 1'b0            : regfile_we_dec;
+
   ///////////////
   // Operand A //
   ///////////////
@@ -289,7 +300,8 @@ module ibex_id_stage #(
   // ALU_Op_a Mux
   always_comb begin : alu_operand_a_mux
     unique case (alu_op_a_mux_sel)
-      OP_A_REGA_OR_FWD:  alu_operand_a = operand_a_fw_id;
+      OP_A_REG_A:        alu_operand_a = regfile_data_ra_id;
+      OP_A_FWD:          alu_operand_a = lsu_addr_last_i;
       OP_A_CURRPC:       alu_operand_a = pc_id_i;
       OP_A_IMM:          alu_operand_a = imm_a;
       default:           alu_operand_a = 'X;
@@ -298,10 +310,6 @@ module ibex_id_stage #(
 
   assign imm_a = (imm_a_mux_sel == IMM_A_Z) ? zimm_rs1_type : '0;
 
-  // Operand a forwarding mux used with LSU instructions
-  assign operand_a_fw_id
-      = (operand_a_fw_mux_sel == SEL_MISALIGNED) ? misaligned_addr_i : regfile_data_ra_id;
-
   ///////////////
   // Operand B //
   ///////////////
@@ -309,20 +317,27 @@ module ibex_id_stage #(
   // Immediate Mux for operand B
   always_comb begin : immediate_b_mux
     unique case (imm_b_mux_sel)
-      IMM_B_I:      imm_b = imm_i_type;
-      IMM_B_S:      imm_b = imm_s_type;
-      IMM_B_B:      imm_b = imm_b_type;
-      IMM_B_U:      imm_b = imm_u_type;
-      IMM_B_J:      imm_b = imm_j_type;
-      IMM_B_PCINCR: imm_b = (is_compressed_i && !data_misaligned_i) ? 32'h2 : 32'h4;
-      default:      imm_b = imm_i_type;
+      IMM_B_I:         imm_b = imm_i_type;
+      IMM_B_S:         imm_b = imm_s_type;
+      IMM_B_B:         imm_b = imm_b_type;
+      IMM_B_U:         imm_b = imm_u_type;
+      IMM_B_J:         imm_b = imm_j_type;
+      IMM_B_INCR_PC:   imm_b = instr_is_compressed_i ? 32'h2 : 32'h4;
+      IMM_B_INCR_ADDR: imm_b = 32'h4;
+      default:         imm_b = imm_i_type;
     endcase
   end
 
   // ALU_Op_b Mux
   assign alu_operand_b = (alu_op_b_mux_sel == OP_B_IMM) ? imm_b : regfile_data_rb_id;
+
+  // Signals used by tracer
+  assign operand_a_fw_id = data_misaligned_i ? lsu_addr_last_i : regfile_data_ra_id;
   assign operand_b_fw_id = regfile_data_rb_id;
 
+  assign unused_operand_a_fw_id = operand_a_fw_id;
+  assign unused_operand_b_fw_id = operand_b_fw_id;
+
   ///////////////
   // Registers //
   ///////////////
@@ -382,7 +397,6 @@ module ibex_id_stage #(
   ibex_decoder #( .RV32M ( RV32M ) ) decoder_i (
       // controller related signals
       .deassert_we_i                   ( deassert_we               ),
-      .data_misaligned_i               ( data_misaligned_i         ),
       .branch_mux_i                    ( branch_mux_dec            ),
       .jump_mux_i                      ( jump_mux_dec              ),
 
@@ -399,18 +413,18 @@ module ibex_id_stage #(
 
       // ALU signals
       .alu_operator_o                  ( alu_operator              ),
-      .alu_op_a_mux_sel_o              ( alu_op_a_mux_sel          ),
-      .alu_op_b_mux_sel_o              ( alu_op_b_mux_sel          ),
+      .alu_op_a_mux_sel_o              ( alu_op_a_mux_sel_dec      ),
+      .alu_op_b_mux_sel_o              ( alu_op_b_mux_sel_dec      ),
 
       .imm_a_mux_sel_o                 ( imm_a_mux_sel             ),
-      .imm_b_mux_sel_o                 ( imm_b_mux_sel             ),
+      .imm_b_mux_sel_o                 ( imm_b_mux_sel_dec         ),
 
       .mult_int_en_o                   ( mult_int_en               ),
       .div_int_en_o                    ( div_int_en                ),
       .multdiv_operator_o              ( multdiv_operator          ),
       .multdiv_signed_mode_o           ( multdiv_signed_mode       ),
       // Register file control signals
-      .regfile_we_o                    ( regfile_we_id             ),
+      .regfile_we_o                    ( regfile_we_dec            ),
 
       // CSR control signals
       .csr_access_o                    ( csr_access                ),
@@ -470,6 +484,9 @@ module ibex_id_stage #(
 
       // from IF/ID pipeline
       .instr_valid_i                  ( instr_valid_i          ),
+      .instr_i                        ( instr                  ),
+      .instr_compressed_i             ( instr_rdata_c_i        ),
+      .instr_is_compressed_i          ( instr_is_compressed_i  ),
 
       // from prefetcher
       .instr_req_o                    ( instr_req_o            ),
@@ -481,7 +498,7 @@ module ibex_id_stage #(
       .exc_cause_o                    ( exc_cause_o            ),
 
       // LSU
-      .data_misaligned_i              ( data_misaligned_i      ),
+      .lsu_addr_last_i                ( lsu_addr_last_i        ),
       .load_err_i                     ( lsu_load_err_i         ),
       .store_err_i                    ( lsu_store_err_i        ),
 
@@ -505,12 +522,12 @@ module ibex_id_stage #(
       .exc_kill_o                     ( exc_kill               ),
 
       // CSR Controller Signals
-      .csr_save_cause_o               ( csr_save_cause_o       ),
-      .csr_cause_o                    ( csr_cause_o            ),
       .csr_save_if_o                  ( csr_save_if_o          ),
       .csr_save_id_o                  ( csr_save_id_o          ),
       .csr_restore_mret_id_o          ( csr_restore_mret_id_o  ),
       .csr_restore_dret_id_o          ( csr_restore_dret_id_o  ),
+      .csr_save_cause_o               ( csr_save_cause_o       ),
+      .csr_mtval_o                    ( csr_mtval_o            ),
 
       // Debug Signal
       .debug_cause_o                  ( debug_cause_o          ),
@@ -519,9 +536,6 @@ module ibex_id_stage #(
       .debug_single_step_i            ( debug_single_step_i    ),
       .debug_ebreakm_i                ( debug_ebreakm_i        ),
 
-      // Forwarding signals
-      .operand_a_fw_mux_sel_o         ( operand_a_fw_mux_sel   ),
-
       // Stall signals
       .halt_if_o                      ( halt_if_o              ),
       .halt_id_o                      ( halt_id                ),
diff --git a/rtl/ibex_if_stage.sv b/rtl/ibex_if_stage.sv
index 2149b47955..825fece72c 100644
--- a/rtl/ibex_if_stage.sv
+++ b/rtl/ibex_if_stage.sv
@@ -36,52 +36,56 @@ module ibex_if_stage #(
 ) (
     input  logic                      clk_i,
     input  logic                      rst_ni,
-    // the boot address is used to calculate the exception offsets
-    input  logic [31:0]               boot_addr_i,
-    // instruction request control
-    input  logic                      req_i,
+
+    input  logic [31:0]               boot_addr_i,              // also used for mtvec
+    input  logic                      req_i,                    // instruction request control
+
     // instruction cache interface
     output logic                      instr_req_o,
     output logic [31:0]               instr_addr_o,
     input  logic                      instr_gnt_i,
     input  logic                      instr_rvalid_i,
     input  logic [31:0]               instr_rdata_i,
-    // Output of IF Pipeline stage
-    output logic                      instr_valid_id_o,      // instr in IF/ID is valid
-    output logic [31:0]               instr_rdata_id_o,      // read instr is sampled and sent
-                                                             // to ID stage for decoding
-    output logic                      is_compressed_id_o,    // compressed decoder thinks this is
-                                                             // a compressed instr
-`ifdef RVFI
-    output logic [15:0]               instr_rdata_compressed_o,
-`endif
 
-    output logic                      illegal_c_insn_id_o,   // compressed decoder thinks this is
-                                                             // an invalid instr
+    // Output of IF Pipeline stage
+    output logic                      instr_valid_id_o,         // instr in IF-ID is valid
+    output logic [31:0]               instr_rdata_id_o,         // instr for ID stage
+    output logic [15:0]               instr_rdata_c_id_o,       // compressed instr for ID stage
+                                                                // (mtval), meaningful only if
+                                                                // instr_is_compressed_id_o = 1'b1
+    output logic                      instr_is_compressed_id_o, // compressed decoder thinks this
+                                                                // is a compressed instr
+    output logic                      illegal_c_insn_id_o,      // compressed decoder thinks this
+                                                                // is an invalid instr
     output logic [31:0]               pc_if_o,
     output logic [31:0]               pc_id_o,
+
     // Forwarding ports - control signals
-    input  logic                      clear_instr_valid_i,   // clear instr valid bit in IF/ID
-    input  logic                      pc_set_i,              // set the PC to a new value
-    input  logic [31:0]               exception_pc_reg_i,    // address used to restore PC when
-                                                             // the interrupt/exception is served
-    input  logic [31:0]               depc_i,                // address used to restore PC when
-                                                             // the debug request is served
-    input  ibex_defines::pc_sel_e     pc_mux_i,              // selector for PC multiplexer
-    input  ibex_defines::exc_pc_sel_e exc_pc_mux_i,          // selects ISR address
-    input  ibex_defines::exc_cause_e  exc_vec_pc_mux_i,      // selects ISR address for vectorized
-                                                             // interrupt lines
+    input  logic                      clear_instr_valid_i,      // clear instr valid bit in IF-ID
+    input  logic                      pc_set_i,                 // set the PC to a new value
+    input  logic [31:0]               csr_mepc_i,               // PC to restore after handling
+                                                                // the interrupt/exception
+    input  logic [31:0]               csr_depc_i,               // PC to restore after handling
+                                                                // the debug request
+    input  ibex_defines::pc_sel_e     pc_mux_i,                 // selector for PC multiplexer
+    input  ibex_defines::exc_pc_sel_e exc_pc_mux_i,             // selects ISR address
+    input  ibex_defines::exc_cause_e  exc_cause,                // selects ISR address for
+                                                                // vectorized interrupt lines
 
     // jump and branch target and decision
-    input  logic [31:0]               jump_target_ex_i,      // jump target address
+    input  logic [31:0]               jump_target_ex_i,         // jump target address
+
+    // CSRs
+    output logic [31:0]               csr_mtvec_o,
 
     // pipeline stall
     input  logic                      halt_if_i,
     input  logic                      id_ready_i,
     output logic                      if_valid_o,
+
     // misc signals
-    output logic                      if_busy_o,             // IF stage is busy fetching instr
-    output logic                      perf_imiss_o           // instr fetch miss
+    output logic                      if_busy_o,                // IF stage is busy fetching instr
+    output logic                      perf_imiss_o              // instr fetch miss
 );
 
   import ibex_defines::*;
@@ -101,34 +105,36 @@ module ibex_if_stage #(
 
   logic       [31:0] exc_pc;
 
+  logic        [5:0] irq_id;
+  logic              unused_irq_bit;
+
+  // extract interrupt ID from exception cause
+  assign irq_id         = {exc_cause};
+  assign unused_irq_bit = irq_id[5];   // MSB distinguishes interrupts from exceptions
+
+  // trap-vector base address, mtvec.MODE set to vectored
+  assign csr_mtvec_o = {boot_addr_i[31:8], 6'b0, 2'b01};
+
   // exception PC selection mux
   always_comb begin : exc_pc_mux
-    // TODO: The behavior below follows an outdated (pre-1.10) RISC-V Privileged
-    // Spec to implement a "free-form" vectored trap handler.
-    // We need to update this code and crt0.S to follow the new mtvec spec.
     unique case (exc_pc_mux_i)
-      EXC_PC_ILLINSN:    exc_pc = { boot_addr_i[31:8], {EXC_OFF_ILLINSN} };
-      EXC_PC_ECALL:      exc_pc = { boot_addr_i[31:8], {EXC_OFF_ECALL} };
-      EXC_PC_LOAD:       exc_pc = { boot_addr_i[31:8], {EXC_OFF_LSUERR} };
-      EXC_PC_STORE:      exc_pc = { boot_addr_i[31:8], {EXC_OFF_LSUERR} };
-      EXC_PC_BREAKPOINT: exc_pc = { boot_addr_i[31:8], {EXC_OFF_BREAKPOINT} };
-      EXC_PC_IRQ:        exc_pc = { boot_addr_i[31:8], {exc_vec_pc_mux_i}, 2'b0 };
-      EXC_PC_DBD:        exc_pc = DmHaltAddr;
-      EXC_PC_DBGEXC:     exc_pc = DmExceptionAddr;
-      default:           exc_pc = 'X;
+      EXC_PC_EXC:     exc_pc = { boot_addr_i[31:8], 8'h00                    };
+      EXC_PC_IRQ:     exc_pc = { boot_addr_i[31:8], 1'b0, irq_id[4:0], 2'b00 };
+      EXC_PC_DBD:     exc_pc = DmHaltAddr;
+      EXC_PC_DBG_EXC: exc_pc = DmExceptionAddr;
+      default:        exc_pc = 'X;
     endcase
   end
 
   // fetch address selection mux
   always_comb begin : fetch_addr_mux
     unique case (pc_mux_i)
-      PC_BOOT:      fetch_addr_n = {boot_addr_i[31:8], {EXC_OFF_RST}};
-      PC_JUMP:      fetch_addr_n = jump_target_ex_i;
-      PC_EXCEPTION: fetch_addr_n = exc_pc;             // set PC to exception handler
-      PC_ERET:      fetch_addr_n = exception_pc_reg_i; // PC is restored when returning
-                                                       // from IRQ/exception
-      PC_DRET:      fetch_addr_n = depc_i;
-      default:      fetch_addr_n = 'X;
+      PC_BOOT: fetch_addr_n = { boot_addr_i[31:8], 8'h80 };
+      PC_JUMP: fetch_addr_n = jump_target_ex_i;
+      PC_EXC:  fetch_addr_n = exc_pc;                       // set PC to exception handler
+      PC_ERET: fetch_addr_n = csr_mepc_i;                   // restore PC when returning from EXC
+      PC_DRET: fetch_addr_n = csr_depc_i;
+      default: fetch_addr_n = 'X;
     endcase
   end
 
@@ -214,13 +220,13 @@ module ibex_if_stage #(
   // to ease timing closure
   logic [31:0] instr_decompressed;
   logic        illegal_c_insn;
-  logic        instr_compressed_int;
+  logic        instr_is_compressed_int;
 
   ibex_compressed_decoder compressed_decoder_i (
-      .instr_i         ( fetch_rdata          ),
-      .instr_o         ( instr_decompressed   ),
-      .is_compressed_o ( instr_compressed_int ),
-      .illegal_instr_o ( illegal_c_insn       )
+      .instr_i         ( fetch_rdata             ),
+      .instr_o         ( instr_decompressed      ),
+      .is_compressed_o ( instr_is_compressed_int ),
+      .illegal_instr_o ( illegal_c_insn          )
   );
 
   // IF-ID pipeline registers, frozen when the ID stage is stalled
@@ -228,21 +234,17 @@ module ibex_if_stage #(
     if (!rst_ni) begin
       instr_valid_id_o           <= 1'b0;
       instr_rdata_id_o           <= '0;
+      instr_rdata_c_id_o         <= '0;
+      instr_is_compressed_id_o   <= 1'b0;
       illegal_c_insn_id_o        <= 1'b0;
-      is_compressed_id_o         <= 1'b0;
-`ifdef RVFI
-      instr_rdata_compressed_o   <= '0;
-`endif
       pc_id_o                    <= '0;
     end else begin
       if (if_valid_o) begin
         instr_valid_id_o         <= 1'b1;
         instr_rdata_id_o         <= instr_decompressed;
+        instr_rdata_c_id_o       <= fetch_rdata[15:0];
+        instr_is_compressed_id_o <= instr_is_compressed_int;
         illegal_c_insn_id_o      <= illegal_c_insn;
-        is_compressed_id_o       <= instr_compressed_int;
-`ifdef RVFI
-        instr_rdata_compressed_o <= fetch_rdata[15:0];
-`endif
         pc_id_o                  <= pc_if_o;
       end else if (clear_instr_valid_i) begin
         instr_valid_id_o         <= 1'b0;
diff --git a/rtl/ibex_load_store_unit.sv b/rtl/ibex_load_store_unit.sv
index 35b6ae63e6..a0b95315f0 100644
--- a/rtl/ibex_load_store_unit.sv
+++ b/rtl/ibex_load_store_unit.sv
@@ -52,17 +52,19 @@ module ibex_load_store_unit (
     output logic [31:0]  data_rdata_ex_o,      // requested data                   -> to EX
     input  logic         data_req_ex_i,        // data request                     -> from EX
 
-    input  logic [31:0]  adder_result_ex_i,
+    input  logic [31:0]  adder_result_ex_i,    // address computed in ALU          -> from EX
 
     output logic         data_misaligned_o,    // misaligned access detected       -> to controller
-    output logic [31:0]  misaligned_addr_o,
+    output logic [31:0]  addr_last_o,          // address of last transaction      -> to controller
+                                               // -> mtval
+                                               // -> AGU for misaligned accesses
 
     // exception signals
     output logic         load_err_o,
     output logic         store_err_o,
 
     // stall signal
-    output logic         lsu_update_addr_o, // LSU ready for new data in EX stage
+    output logic         lsu_update_addr_o,    // LSU ready for new data in EX stage
     output logic         data_valid_o,
 
     output logic         busy_o
@@ -70,6 +72,7 @@ module ibex_load_store_unit (
 
   logic [31:0]  data_addr;
   logic [31:0]  data_addr_w_aligned;
+  logic [31:0]  addr_last_q, addr_last_n;
 
   // registers for data_rdata alignment and sign extension
   logic [1:0]   data_type_q;
@@ -85,7 +88,6 @@ module ibex_load_store_unit (
   logic         misaligned_st;   // high if we are currently performing the second part
                                  // of a misaligned store
   logic         data_misaligned, data_misaligned_q;
-  logic         increase_address;
 
   typedef enum logic [2:0]  {
     IDLE, WAIT_GNT_MIS, WAIT_RVALID_MIS, WAIT_GNT, WAIT_RVALID
@@ -289,19 +291,26 @@ module ibex_load_store_unit (
     endcase //~case(rdata_type_q)
   end
 
+  // store last output address for mtval + AGU for misaligned transactions
+  // do not update in case of errors, mtval needs the failing address
+  always_comb begin
+    addr_last_n = addr_last_q;
+    if (data_req_o & data_gnt_i & ~(load_err_o | store_err_o)) begin
+      addr_last_n = data_addr_o;
+    end
+  end
+
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
       ls_fsm_cs         <= IDLE;
+      addr_last_q       <= '0;
       rdata_q           <= '0;
       data_misaligned_q <= '0;
-      misaligned_addr_o <= 32'b0;
     end else begin
       ls_fsm_cs         <= ls_fsm_ns;
+      addr_last_q       <= addr_last_n;
       if (lsu_update_addr_o) begin
         data_misaligned_q <= data_misaligned;
-        if (increase_address) begin
-          misaligned_addr_o <= data_addr;
-        end
       end
       if (data_rvalid_i && !data_we_q) begin
         // if we have detected a misaligned access, and we are
@@ -333,6 +342,8 @@ module ibex_load_store_unit (
 
   assign misaligned_st = data_misaligned_q;
 
+  assign addr_last_o   = addr_last_q;
+
   // to know what kind of error to signal, we need to know the type of the transaction to which
   // the outsanding rvalid belongs.
   assign load_err_o    = data_err_i & data_rvalid_i & ~data_we_q;
@@ -347,17 +358,15 @@ module ibex_load_store_unit (
     lsu_update_addr_o = 1'b0;
 
     data_valid_o      = 1'b0;
-    increase_address  = 1'b0;
     data_misaligned_o = 1'b0;
 
     unique case(ls_fsm_cs)
       // starts from not active and stays in IDLE until request was granted
       IDLE: begin
         if (data_req_ex_i) begin
-          data_req_o     = data_req_ex_i;
+          data_req_o = data_req_ex_i;
           if (data_gnt_i) begin
-            lsu_update_addr_o   = 1'b1;
-            increase_address = data_misaligned;
+            lsu_update_addr_o = 1'b1;
             ls_fsm_ns = data_misaligned ? WAIT_RVALID_MIS : WAIT_RVALID;
           end else begin
             ls_fsm_ns = data_misaligned ? WAIT_GNT_MIS    : WAIT_GNT;
@@ -369,15 +378,12 @@ module ibex_load_store_unit (
         data_req_o = 1'b1;
         if (data_gnt_i) begin
           lsu_update_addr_o = 1'b1;
-          increase_address  = data_misaligned;
           ls_fsm_ns = WAIT_RVALID_MIS;
         end
       end // WAIT_GNT_MIS
 
       // wait for rvalid in WB stage and send a new request if there is any
       WAIT_RVALID_MIS: begin
-        //increase_address goes down, we already have the proper address
-        increase_address  = 1'b0;
         //tell the controller to update the address
         data_misaligned_o = 1'b1;
         data_req_o        = 1'b0;

PATCH_EOF
