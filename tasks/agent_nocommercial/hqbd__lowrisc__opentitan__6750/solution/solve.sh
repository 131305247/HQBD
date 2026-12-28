#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/alert_handler/data/alert_handler.hjson b/hw/ip/alert_handler/data/alert_handler.hjson
index 7d943f4c76c79..c4be715f2dbbf 100644
--- a/hw/ip/alert_handler/data/alert_handler.hjson
+++ b/hw/ip/alert_handler/data/alert_handler.hjson
@@ -21,7 +21,7 @@
     { protocol: "tlul", direction: "device" }
   ],
   regwidth: "32",
-  hier_path: "i_reg_wrap"
+  hier_path: "u_reg_wrap"
   param_list: [
     // Random netlist constants
     { name:      "RndCnstLfsrSeed",
@@ -666,6 +666,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
@@ -940,6 +941,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
@@ -1214,6 +1216,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
@@ -1488,6 +1491,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
diff --git a/hw/ip/alert_handler/data/alert_handler.hjson.tpl b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
index b0ca167bac12c..93bd6e01eeca6 100644
--- a/hw/ip/alert_handler/data/alert_handler.hjson.tpl
+++ b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
@@ -24,7 +24,7 @@ chars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
     { protocol: "tlul", direction: "device" }
   ],
   regwidth: "32",
-  hier_path: "i_reg_wrap"
+  hier_path: "u_reg_wrap"
 ##############################################################################
   param_list: [
     // Random netlist constants
@@ -621,6 +621,7 @@ chars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
diff --git a/hw/ip/alert_handler/doc/_index.md b/hw/ip/alert_handler/doc/_index.md
index e0bc4660de368..f8a6dc9c31804 100644
--- a/hw/ip/alert_handler/doc/_index.md
+++ b/hw/ip/alert_handler/doc/_index.md
@@ -803,6 +803,23 @@ An ongoing ping sequence will be aborted immediately.
 Another thing to note is that the ping and escalation response sequences have to start _exactly_ one cycle after either a ping or escalation event has been signalled.
 Otherwise the escalation sender will assert `integ_fail_o` immediately.
 
+
+### Hardening Against Glitch Attacks
+
+In addition to the differential alert and escalation signalling scheme, the internal state machines and counters are hardened against glitch attacks as described bellow:
+
+1. Ping Timer:
+  - The FSM is sparsely encoded.
+  - The LFSR counter is duplicated (**TODO**).
+  - If the FSM or counter are glitched into an invalid state, all internal ping fail alerts will be permanently asserted.
+
+2. Escalation Timers:
+  - The escalation timer FSMs are sparsely encoded.
+  - The escalation timer counters are duplicated (**TODO**).
+  - The escalation accumulators are duplicated (**TODO**).
+  - If one of these FSMs, counters or accumulators are glitched into an invalid state, all escalation actions will be triggered and the affected FSM goes into a terminal `FsmError` state.
+
+
 # Programmers Guide
 
 
diff --git a/hw/ip/alert_handler/rtl/alert_handler.sv b/hw/ip/alert_handler/rtl/alert_handler.sv
index 9e0ee12626c8a..3c650cab3bf66 100644
--- a/hw/ip/alert_handler/rtl/alert_handler.sv
+++ b/hw/ip/alert_handler/rtl/alert_handler.sv
@@ -58,7 +58,7 @@ module alert_handler
           intr_classb_o,
           intr_classa_o} = irq;
 
-  alert_handler_reg_wrap i_reg_wrap (
+  alert_handler_reg_wrap u_reg_wrap (
     .clk_i,
     .rst_ni,
     .tl_i,
@@ -102,7 +102,7 @@ module alert_handler
   alert_handler_ping_timer #(
     .RndCnstLfsrSeed(RndCnstLfsrSeed),
     .RndCnstLfsrPerm(RndCnstLfsrPerm)
-  ) i_ping_timer (
+  ) u_ping_timer (
     .clk_i,
     .rst_ni,
     .entropy_i(entropy),
@@ -133,7 +133,7 @@ module alert_handler
   for (genvar k = 0 ; k < NAlerts ; k++) begin : gen_alerts
     prim_alert_receiver #(
       .AsyncOn(AsyncOn[k])
-    ) i_alert_receiver (
+    ) u_alert_receiver (
       .clk_i                              ,
       .rst_ni                             ,
       .ping_req_i   ( alert_ping_req[k]   ),
@@ -151,7 +151,7 @@ module alert_handler
   // Set alert cause bits and classify //
   ///////////////////////////////////////
 
-  alert_handler_class i_class (
+  alert_handler_class u_class (
     .alert_trig_i      ( alert_trig                  ),
     .loc_alert_trig_i  ( loc_alert_trig              ),
     .alert_en_i        ( reg2hw_wrap.alert_en        ),
@@ -171,7 +171,7 @@ module alert_handler
   logic [N_CLASSES-1:0][N_ESC_SEV-1:0] class_esc_sig_req;
 
   for (genvar k = 0; k < N_CLASSES; k++) begin : gen_classes
-    alert_handler_accu i_accu (
+    alert_handler_accu u_accu (
       .clk_i,
       .rst_ni,
       .class_en_i   ( reg2hw_wrap.class_en[k]           ),
@@ -182,7 +182,7 @@ module alert_handler
       .accu_trig_o  ( class_accum_trig[k]               )
     );
 
-    alert_handler_esc_timer i_esc_timer (
+    alert_handler_esc_timer u_esc_timer (
       .clk_i,
       .rst_ni,
       .en_i             ( reg2hw_wrap.class_en[k]          ),
@@ -217,7 +217,7 @@ module alert_handler
 
     assign esc_sig_req[k] = |esc_sig_req_trsp[k];
 
-    prim_esc_sender i_esc_sender (
+    prim_esc_sender u_esc_sender (
       .clk_i,
       .rst_ni,
       .ping_req_i   ( esc_ping_req[k]  ),
diff --git a/hw/ip/alert_handler/rtl/alert_handler_esc_timer.sv b/hw/ip/alert_handler/rtl/alert_handler_esc_timer.sv
index e633892511e20..ed9f3422d8792 100644
--- a/hw/ip/alert_handler/rtl/alert_handler_esc_timer.sv
+++ b/hw/ip/alert_handler/rtl/alert_handler_esc_timer.sv
@@ -43,16 +43,13 @@ module alert_handler_esc_timer import alert_pkg::*; (
   // Counter //
   /////////////
 
-  cstate_e state_d, state_q;
-
   logic cnt_en, cnt_clr, cnt_ge;
   logic [EscCntDw-1:0] cnt_d, cnt_q;
 
   // escalation counter, used for all phases and the timeout
   assign cnt_d = cnt_q + 1'b1;
 
-  // current state output
-  assign esc_state_o = state_q;
+  // current counter output
   assign esc_cnt_o   = cnt_q;
 
   // threshold test, the thresholds are muxed further below
@@ -66,30 +63,71 @@ module alert_handler_esc_timer import alert_pkg::*; (
 
   logic [N_PHASES-1:0] phase_oh;
 
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 8 -n 10 \
+  //      -s 784905746 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: --
+  //  4: --
+  //  5: |||||||||||||||||||| (42.86%)
+  //  6: |||||||||||||||||||| (42.86%)
+  //  7: |||||| (14.29%)
+  //  8: --
+  //  9: --
+  // 10: --
+  //
+  // Minimum Hamming distance: 5
+  // Maximum Hamming distance: 7
+  // Minimum Hamming weight: 2
+  // Maximum Hamming weight: 7
+  //
+  localparam int StateWidth = 10;
+  typedef enum logic [StateWidth-1:0] {
+    IdleSt     = 10'b1101000111,
+    TimeoutSt  = 10'b0010011110,
+    Phase0St   = 10'b1111011001,
+    Phase1St   = 10'b0001110100,
+    Phase2St   = 10'b1110110010,
+    Phase3St   = 10'b0010000001,
+    TerminalSt = 10'b0101101010,
+    FsmErrorSt = 10'b1000101101
+  } state_e;
+
+  logic fsm_error;
+  state_e state_d, state_q;
+
   always_comb begin : p_fsm
     // default
-    state_d    = state_q;
-    cnt_en     = 1'b0;
-    cnt_clr    = 1'b0;
-    esc_trig_o = 1'b0;
-    phase_oh   = '0;
-    thresh     = timeout_cyc_i;
+    state_d     = state_q;
+    esc_state_o = Idle;
+    cnt_en      = 1'b0;
+    cnt_clr     = 1'b0;
+    esc_trig_o  = 1'b0;
+    phase_oh    = '0;
+    thresh      = timeout_cyc_i;
+    fsm_error   = 1'b0;
 
     unique case (state_q)
       // wait for an escalation trigger or an alert trigger
       // the latter will trigger an interrupt timeout
-      Idle: begin
+      IdleSt: begin
         cnt_clr = 1'b1;
+        esc_state_o = Idle;
 
         if (accum_trig_i && en_i && !clr_i) begin
-          state_d    = Phase0;
+          state_d    = Phase0St;
           cnt_en     = 1'b1;
           esc_trig_o = 1'b1;
         // the counter is zero in this state. so if the
         // timeout count is zero (==disabled), cnt_ge will be true.
         end else if (timeout_en_i && !cnt_ge && en_i) begin
           cnt_en  = 1'b1;
-          state_d = Timeout;
+          state_d = TimeoutSt;
         end
       end
       // we are in interrupt timeout state
@@ -98,9 +136,11 @@ module alert_handler_esc_timer import alert_pkg::*; (
       // in case the interrupt timeout hits it's cycle count, we
       // also enter escalation phase0.
       // ongoing timeouts can always be cleared.
-      Timeout: begin
+      TimeoutSt: begin
+        esc_state_o = Timeout;
+
         if ((accum_trig_i && en_i && !clr_i) || (cnt_ge && timeout_en_i)) begin
-          state_d    = Phase0;
+          state_d    = Phase0St;
           cnt_en     = 1'b1;
           cnt_clr    = 1'b1;
           esc_trig_o = 1'b1;
@@ -109,66 +149,70 @@ module alert_handler_esc_timer import alert_pkg::*; (
         end else if (timeout_en_i) begin
           cnt_en  = 1'b1;
         end else begin
-          state_d = Idle;
+          state_d = IdleSt;
           cnt_clr = 1'b1;
         end
       end
       // note: autolocking the clear signal is done in the regfile
-      Phase0: begin
+      Phase0St: begin
         cnt_en      = 1'b1;
         phase_oh[0] = 1'b1;
         thresh      = phase_cyc_i[0];
+        esc_state_o = Phase0;
 
         if (clr_i) begin
-          state_d = Idle;
+          state_d = IdleSt;
           cnt_clr = 1'b1;
           cnt_en  = 1'b0;
         end else if (cnt_ge) begin
-          state_d = Phase1;
+          state_d = Phase1St;
           cnt_clr = 1'b1;
           cnt_en  = 1'b1;
         end
       end
-      Phase1: begin
+      Phase1St: begin
         cnt_en      = 1'b1;
         phase_oh[1] = 1'b1;
         thresh      = phase_cyc_i[1];
+        esc_state_o = Phase1;
 
         if (clr_i) begin
-          state_d = Idle;
+          state_d = IdleSt;
           cnt_clr = 1'b1;
           cnt_en  = 1'b0;
         end else if (cnt_ge) begin
-          state_d = Phase2;
+          state_d = Phase2St;
           cnt_clr = 1'b1;
           cnt_en  = 1'b1;
         end
       end
-      Phase2: begin
+      Phase2St: begin
         cnt_en      = 1'b1;
         phase_oh[2] = 1'b1;
         thresh      = phase_cyc_i[2];
+        esc_state_o = Phase2;
 
         if (clr_i) begin
-          state_d = Idle;
+          state_d = IdleSt;
           cnt_clr = 1'b1;
           cnt_en  = 1'b0;
         end else if (cnt_ge) begin
-          state_d = Phase3;
+          state_d = Phase3St;
           cnt_clr = 1'b1;
         end
       end
-      Phase3: begin
+      Phase3St: begin
         cnt_en      = 1'b1;
         phase_oh[3] = 1'b1;
         thresh      = phase_cyc_i[3];
+        esc_state_o = Phase3;
 
         if (clr_i) begin
-          state_d = Idle;
+          state_d = IdleSt;
           cnt_clr = 1'b1;
           cnt_en  = 1'b0;
         end else if (cnt_ge) begin
-          state_d = Terminal;
+          state_d = TerminalSt;
           cnt_clr = 1'b1;
           cnt_en  = 1'b0;
         end
@@ -176,13 +220,25 @@ module alert_handler_esc_timer import alert_pkg::*; (
       // final, terminal state after escalation.
       // if clr is locked down, only a system reset
       // will get us out of this state
-      Terminal: begin
+      TerminalSt: begin
         cnt_clr = 1'b1;
+        esc_state_o = Terminal;
         if (clr_i) begin
-          state_d = Idle;
+          state_d = IdleSt;
         end
       end
-      default: state_d = Idle;
+      // error state, only reached if the FSM has been
+      // glitched. in this state, we trigger all escalation
+      // actions at once.
+      FsmErrorSt: begin
+        esc_state_o = FsmError;
+        fsm_error = 1'b1;
+      end
+      // catch glitches.
+      default: begin
+        state_d = FsmErrorSt;
+        esc_state_o = FsmError;
+      end
     endcase
   end
 
@@ -191,22 +247,32 @@ module alert_handler_esc_timer import alert_pkg::*; (
     // generate configuration mask for escalation enable signals
     assign esc_map_oh[k] = N_ESC_SEV'(esc_en_i[k]) << esc_map_i[k];
     // mask reduce current phase state vector
-    assign esc_sig_req_o[k] = |(esc_map_oh[k] & phase_oh);
+    assign esc_sig_req_o[k] = |(esc_map_oh[k] & phase_oh) | fsm_error;
   end
 
   ///////////////
   // Registers //
   ///////////////
 
+  // This primitive is used to place a size-only constraint on the
+  // flops in order to prevent FSM state encoding optimizations.
+  logic [StateWidth-1:0] state_raw_q;
+  assign state_q = state_e'(state_raw_q);
+  prim_flop #(
+    .Width(StateWidth),
+    .ResetValue(StateWidth'(IdleSt))
+  ) u_state_regs (
+    .clk_i,
+    .rst_ni,
+    .d_i ( state_d     ),
+    .q_o ( state_raw_q )
+  );
+
   // switch interrupt / escalation mode
   always_ff @(posedge clk_i or negedge rst_ni) begin : p_regs
     if (!rst_ni) begin
-      state_q <= Idle;
       cnt_q   <= '0;
     end else begin
-      state_q <= state_d;
-
-      // escalation counter
       if (cnt_en && cnt_clr) begin
         cnt_q <= EscCntDw'(1'b1);
       end else if (cnt_clr) begin
@@ -222,34 +288,34 @@ module alert_handler_esc_timer import alert_pkg::*; (
   ////////////////
 
   // a clear should always bring us back to idle
-  `ASSERT(CheckClr, clr_i && !(state_q inside {Idle, Timeout}) |=>
-      state_q == Idle)
+  `ASSERT(CheckClr, clr_i && !(state_q inside {IdleSt, TimeoutSt}) |=>
+      state_q == IdleSt)
   // if currently in idle and not enabled, must remain here
-  `ASSERT(CheckEn,  state_q == Idle && !en_i |=>
-      state_q == Idle)
+  `ASSERT(CheckEn,  state_q == IdleSt && !en_i |=>
+      state_q == IdleSt)
   // Check if accumulation trigger correctly captured
-  `ASSERT(CheckAccumTrig0,  accum_trig_i && state_q == Idle && en_i && !clr_i |=>
-      state_q == Phase0)
-  `ASSERT(CheckAccumTrig1,  accum_trig_i && state_q == Timeout && en_i && !clr_i |=>
-      state_q == Phase0)
+  `ASSERT(CheckAccumTrig0,  accum_trig_i && state_q == IdleSt && en_i && !clr_i |=>
+      state_q == Phase0St)
+  `ASSERT(CheckAccumTrig1,  accum_trig_i && state_q == TimeoutSt && en_i && !clr_i |=>
+      state_q == Phase0St)
   // Check if timeout correctly captured
-  `ASSERT(CheckTimeout0, state_q == Idle && timeout_en_i && en_i && timeout_cyc_i != 0 &&
-      !accum_trig_i |=> state_q == Timeout)
-  `ASSERT(CheckTimeout1, state_q == Timeout && timeout_en_i && cnt_q < timeout_cyc_i &&
-      !accum_trig_i |=> state_q == Timeout)
-  `ASSERT(CheckTimeout2, state_q == Timeout && !timeout_en_i && !accum_trig_i |=>
-      state_q == Idle)
+  `ASSERT(CheckTimeout0, state_q == IdleSt && timeout_en_i && en_i && timeout_cyc_i != 0 &&
+      !accum_trig_i |=> state_q == TimeoutSt)
+  `ASSERT(CheckTimeoutSt1, state_q == TimeoutSt && timeout_en_i && cnt_q < timeout_cyc_i &&
+      !accum_trig_i |=> state_q == TimeoutSt)
+  `ASSERT(CheckTimeoutSt2, state_q == TimeoutSt && !timeout_en_i && !accum_trig_i |=>
+      state_q == IdleSt)
   // Check if timeout correctly triggers escalation
-  `ASSERT(CheckTimeoutTrig, state_q == Timeout && timeout_en_i &&
-      cnt_q == timeout_cyc_i |=> state_q == Phase0)
+  `ASSERT(CheckTimeoutStTrig, state_q == TimeoutSt && timeout_en_i &&
+      cnt_q == timeout_cyc_i |=> state_q == Phase0St)
   // Check whether escalation phases are correctly switched
-  `ASSERT(CheckPhase0, state_q == Phase0 && !clr_i && cnt_q >= phase_cyc_i[0] |=>
-      state_q == Phase1)
-  `ASSERT(CheckPhase1, state_q == Phase1 && !clr_i && cnt_q >= phase_cyc_i[1] |=>
-      state_q == Phase2)
-  `ASSERT(CheckPhase2, state_q == Phase2 && !clr_i && cnt_q >= phase_cyc_i[2] |=>
-      state_q == Phase3)
-  `ASSERT(CheckPhase3, state_q == Phase3 && !clr_i && cnt_q >= phase_cyc_i[3] |=>
-      state_q == Terminal)
+  `ASSERT(CheckPhase0, state_q == Phase0St && !clr_i && cnt_q >= phase_cyc_i[0] |=>
+      state_q == Phase1St)
+  `ASSERT(CheckPhase1, state_q == Phase1St && !clr_i && cnt_q >= phase_cyc_i[1] |=>
+      state_q == Phase2St)
+  `ASSERT(CheckPhase2, state_q == Phase2St && !clr_i && cnt_q >= phase_cyc_i[2] |=>
+      state_q == Phase3St)
+  `ASSERT(CheckPhase3, state_q == Phase3St && !clr_i && cnt_q >= phase_cyc_i[3] |=>
+      state_q == TerminalSt)
 
 endmodule : alert_handler_esc_timer
diff --git a/hw/ip/alert_handler/rtl/alert_handler_ping_timer.sv b/hw/ip/alert_handler/rtl/alert_handler_ping_timer.sv
index 167688026ad7b..ca52b166b9bf0 100644
--- a/hw/ip/alert_handler/rtl/alert_handler_ping_timer.sv
+++ b/hw/ip/alert_handler/rtl/alert_handler_ping_timer.sv
@@ -68,7 +68,7 @@ module alert_handler_ping_timer import alert_pkg::*; #(
     .MaxLenSVA   ( MaxLenSVA       ),
     .LockupSVA   ( LockupSVA       ),
     .ExtSeedSVA  ( 1'b0            ) // ext seed is unused
-  ) i_prim_lfsr (
+  ) u_prim_lfsr (
     .clk_i,
     .rst_ni,
     .seed_en_i  ( 1'b0       ),
@@ -117,8 +117,6 @@ module alert_handler_ping_timer import alert_pkg::*; #(
   // Ping and Timeout Logic //
   ////////////////////////////
 
-  typedef enum logic [1:0] {Init, RespWait, DoPing} state_e;
-  state_e state_d, state_q;
   logic ping_en, ping_ok;
   logic [NModsToPing-1:0] ping_sel;
   logic [NModsToPing-1:0] spurious_ping;
@@ -145,6 +143,36 @@ module alert_handler_ping_timer import alert_pkg::*; #(
     .out_o(spurious_esc_ping)
   );
 
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 3 -n 8 \
+  //      -s 4178932394 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: --
+  //  4: --
+  //  5: |||||||||||||||||||| (66.67%)
+  //  6: |||||||||| (33.33%)
+  //  7: --
+  //  8: --
+  //
+  // Minimum Hamming distance: 5
+  // Maximum Hamming distance: 6
+  // Minimum Hamming weight: 3
+  // Maximum Hamming weight: 4
+  //
+  localparam int StateWidth = 8;
+  typedef enum logic [StateWidth-1:0] {
+    InitSt     = 8'b10001101,
+    RespWaitSt = 8'b10110000,
+    DoPingSt   = 8'b01010110
+  } state_e;
+
+  state_e state_d, state_q;
+
   always_comb begin : p_fsm
     // default
     state_d = state_q;
@@ -160,21 +188,21 @@ module alert_handler_ping_timer import alert_pkg::*; #(
       // wait until activiated
       // we never return to this state
       // once activated!
-      Init: begin
+      InitSt: begin
         cnt_clr = 1'b1;
         if (en_i) begin
-          state_d = RespWait;
+          state_d = RespWaitSt;
         end
       end
       // wait for random amount of cycles
       // draw another ID/wait count if the
       // peripheral ID is not valid
-      RespWait: begin
+      RespWaitSt: begin
         if (!id_vld) begin
           lfsr_en = 1'b1;
           cnt_clr = 1'b1;
         end else if (wait_ge) begin
-          state_d = DoPing;
+          state_d = DoPingSt;
           cnt_clr = 1'b1;
         end else begin
           cnt_en = 1'b1;
@@ -182,11 +210,11 @@ module alert_handler_ping_timer import alert_pkg::*; #(
       end
       // send out ping request and wait for a ping
       // response or a ping timeout (whatever comes first)
-      DoPing: begin
+      DoPingSt: begin
         cnt_en  = 1'b1;
         ping_en = 1'b1;
         if (timeout_ge || ping_ok) begin
-          state_d = RespWait;
+          state_d = RespWaitSt;
           lfsr_en = 1'b1;
           cnt_clr = 1'b1;
           if (timeout_ge) begin
@@ -212,13 +240,24 @@ module alert_handler_ping_timer import alert_pkg::*; #(
   // Registers //
   ///////////////
 
+  // This primitive is used to place a size-only constraint on the
+  // flops in order to prevent FSM state encoding optimizations.
+  logic [StateWidth-1:0] state_raw_q;
+  assign state_q = state_e'(state_raw_q);
+  prim_flop #(
+    .Width(StateWidth),
+    .ResetValue(StateWidth'(InitSt))
+  ) u_state_regs (
+    .clk_i,
+    .rst_ni,
+    .d_i ( state_d     ),
+    .q_o ( state_raw_q )
+  );
+
   always_ff @(posedge clk_i or negedge rst_ni) begin : p_regs
     if (!rst_ni) begin
-      state_q <= Init;
       cnt_q   <= '0;
     end else begin
-      state_q <= state_d;
-
       if (cnt_clr) begin
         cnt_q <= '0;
       end else if (cnt_en) begin
diff --git a/hw/ip/alert_handler/rtl/alert_pkg.sv b/hw/ip/alert_handler/rtl/alert_pkg.sv
index b474e3d79a55f..1718b86d8794d 100644
--- a/hw/ip/alert_handler/rtl/alert_pkg.sv
+++ b/hw/ip/alert_handler/rtl/alert_pkg.sv
@@ -25,7 +25,7 @@ package alert_pkg;
   // do not change the phase encoding
   typedef enum logic [2:0] {Idle = 3'b000, Timeout = 3'b001, Terminal = 3'b011,
                             Phase0 = 3'b100, Phase1 = 3'b101, Phase2 = 3'b110,
-                            Phase3 = 3'b111} cstate_e;
+                            Phase3 = 3'b111, FsmError = 3'b010} cstate_e;
 
   // These LFSR parameters have been generated with
   // $ util/design/gen-lfsr-seed.py --width 32 --seed 2700182644
diff --git a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
index 7ab2a67c951ba..dedb76ceff011 100644
--- a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
+++ b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
@@ -29,7 +29,7 @@
     { protocol: "tlul", direction: "device" }
   ],
   regwidth: "32",
-  hier_path: "i_reg_wrap"
+  hier_path: "u_reg_wrap"
   param_list: [
     // Random netlist constants
     { name:      "RndCnstLfsrSeed",
@@ -674,6 +674,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
@@ -948,6 +949,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
@@ -1222,6 +1224,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },
@@ -1496,6 +1499,7 @@
           enum: [
                   { value: "0b000", name: "Idle",     desc: "No timeout or escalation triggered." },
                   { value: "0b001", name: "Timeout",  desc: "IRQ timeout counter is active." },
+                  { value: "0b010", name: "FsmError", desc: "Terminal error state if FSM has been glitched." },
                   { value: "0b011", name: "Terminal", desc: "Terminal state after escalation protocol." },
                   { value: "0b100", name: "Phase0",   desc: "Escalation Phase0 is active." },
                   { value: "0b101", name: "Phase1",   desc: "Escalation Phase1 is active." },

PATCH_EOF
