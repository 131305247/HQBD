#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/spi_host/doc/_index.md b/hw/ip/spi_host/doc/_index.md
index 97ae6e15f10a8..a358aa055676f 100644
--- a/hw/ip/spi_host/doc/_index.md
+++ b/hw/ip/spi_host/doc/_index.md
@@ -981,8 +981,6 @@ These *milestone signals* mark the progress of each command segment.
 The coordination of the milestone signals and the shift register controls are shown in the following waveform.
 Since the milestone signal pulses coincide with *entering* particular FSM states, they are derived from the state register *inputs* (i.e., `state_d`), as opposed to the state register outputs (`state_q`).
 
-***TODO***: Revisit the name of the `state_q` register in the following wavedrom and the previous paragraph.
-
 {{< wavejson >}}
 {signal: [
   {name: 'clk', wave: 'p........................'},
@@ -1233,9 +1231,11 @@ In the SPI_HOST FSM this is realized by disabling all flop updates whenever a st
 
 Furthermore, all control signals out of the FSM are suppressed during a stall condition.
 
-*TODO*: See if we can simplify the current scheme for "Actual" vs. "Prestall" state machine registers
+From an implementation standpoint, the presence of a stall condition has two effects on the SPI_HOST FSM:
+1. No flops or registers may be updated during a stall condition.
+Thus the FSM may not progress while stalled.
 
-#### Special consideration: State machine transactions
+2. All handshaking or control signals to other blocks must be surpressed during a stall condition, placing backpressure on the rest the blocks within the IP to also stop operations until the stall is resolved.
 
 ## Config/Command CDC
 
diff --git a/hw/ip/spi_host/rtl/spi_host_fsm.sv b/hw/ip/spi_host/rtl/spi_host_fsm.sv
index 7589dd35d20eb..906fbd7a9b368 100644
--- a/hw/ip/spi_host/rtl/spi_host_fsm.sv
+++ b/hw/ip/spi_host/rtl/spi_host_fsm.sv
@@ -86,7 +86,7 @@ module spi_host_fsm
 
   logic wr_en_internal, rd_en_internal, sample_en_internal, shift_en_internal;
 
-  logic stall, stall_q;
+  logic stall;
 
   assign stall = rx_stall_o | tx_stall_o;
 
@@ -107,39 +107,12 @@ module spi_host_fsm
     IdleCSBActive
   } spi_host_st_e;
 
-  // The FSM stall mechanism halts the FSM by preventing the update of any internal registers.
-  // Since most register data values in this do not actually depend on the stall signal, this
-  // means that the stall signal is routed to the enable line of the corresponding flop but does
-  // not influence the and flip-flop data (_d) signals.
-  //
-  // This is not the case for the main FSM state variable, where there there is actually a logical
-  // cyclical dependency to worry about.  The stall variable depends on the FSM state, because an
-  // empty/full data FIFO only stalls the FSM when during states where data is needed from the
-  // FIFO.  Meanwhile, the FSM state depends on the stall variable through the `command_ready_o`
-  // signal. We only want to start processing an incoming command when it has been acknowledged,
-  // and we don't want to acknowledge the next command during a stall condition.
-  //
-  // Linting reports this cyclical dependency as unoptimizable and simulations can hang
-  // if this is not resolved.
-  //
-  // In principle, this cyclical dependency could possibly be broken through careful analysis of
-  // the logical dependencies between these three signals.  However, this may become a
-  // developmental challenge as we revise and debug this block.  So instead we take a simpler
-  // approach of breaking this combinational logic loop with a second FSM state register.
-  //
-  // That said there are then two copies of the FSM state variable
-  // Actual:   The true state of the FSM, which controls the peripheral IOs and the interactions
-  //           with the other blocks.
-  // Prestall: The "tentative" state of the FSM, which can be overridden by stall events. Normally
-  //           this matches the actual state. However when a stall event is recieved, the actual
-  //           state remains unchanged.  Once the stall event is resolved, the actual state is
-  //           updated to match the prestall state.
-  //
-  // The prestall state variable has no combinational logic dependency on the stall signal.
+  spi_host_st_e state_q, state_d;
 
-  spi_host_st_e prestall_st_q, prestall_st_d, actual_st_d, actual_st_q;
+  logic command_ready_int;
+  assign command_ready_o = command_ready_int & ~stall;
 
-  assign new_command     = command_valid_i && command_ready_o;
+  assign new_command     = command_valid_i && command_ready_int;
   assign switch_required = command_valid_i && (command_i.csid != csid_q);
 
   // TODO: use functions/combinational logic to simplify "bypassable"
@@ -177,22 +150,22 @@ module spi_host_fsm
       cmd_wr_en_q <= 1'b0;
       cmd_speed_q <= 2'b00;
     end else begin
-      csid_q      <= new_command ? csid : csid_q;
-      cpol_q      <= new_command ? cpol : cpol_q;
-      cpha_q      <= new_command ? cpha : cpha_q;
-      full_cyc_q  <= new_command ? full_cyc : full_cyc_q;
-      csnidle_q   <= new_command ? csnidle : csnidle_q;
-      csnlead_q   <= new_command ? csnlead : csnlead_q;
-      csntrail_q  <= new_command ? csntrail : csntrail_q;
-      clkdiv_q    <= new_command ? clkdiv : clkdiv_q;
-      csaat_q     <= new_command ? csaat : csaat_q;
-      cmd_rd_en_q <= new_command ? cmd_rd_en : cmd_rd_en_q;
-      cmd_wr_en_q <= new_command ? cmd_wr_en : cmd_wr_en_q;
-      cmd_speed_q <= new_command ? cmd_speed : cmd_speed_q;
+      csid_q      <= (new_command && !stall) ? csid : csid_q;
+      cpol_q      <= (new_command && !stall) ? cpol : cpol_q;
+      cpha_q      <= (new_command && !stall) ? cpha : cpha_q;
+      full_cyc_q  <= (new_command && !stall) ? full_cyc : full_cyc_q;
+      csnidle_q   <= (new_command && !stall) ? csnidle : csnidle_q;
+      csnlead_q   <= (new_command && !stall) ? csnlead : csnlead_q;
+      csntrail_q  <= (new_command && !stall) ? csntrail : csntrail_q;
+      clkdiv_q    <= (new_command && !stall) ? clkdiv : clkdiv_q;
+      csaat_q     <= (new_command && !stall) ? csaat : csaat_q;
+      cmd_rd_en_q <= (new_command && !stall) ? cmd_rd_en : cmd_rd_en_q;
+      cmd_wr_en_q <= (new_command && !stall) ? cmd_wr_en : cmd_wr_en_q;
+      cmd_speed_q <= (new_command && !stall) ? cmd_speed : cmd_speed_q;
     end
   end
 
-  assign isIdle     = (actual_st_q == Idle) || (actual_st_q == IdleCSBActive);
+  assign isIdle     = (state_q == Idle) || (state_q == IdleCSBActive);
 
   assign active_o   = ~isIdle;
 
@@ -208,81 +181,70 @@ module spi_host_fsm
   assign clk_cntr_en = en_i;
   assign fsm_en = (clk_cntr_en && clk_cntr_q == 0);
 
-  // FSM main body: Controls state transitions and command_ready_o signaling
-  //
-  // command_ready_o Note: New commands should may be acknowled as we enter into the idle condition
-  // with two subtle exceptions:
-  //   1. During stall conditions the FSM does not actually perform transitions and so
-  //      command_ready_o should be held low during stalls regardless of the current state
-  //   2. In cases where the next segment is for a different CSID, command_ready_o is held
-  //      explicitly low to enforce CSNTRAIL, CSIDLE requirements for the previous segment.
-  //      Holding command_ready_o low in this case defers updates of the internal state variables
   always_comb begin
-    prestall_st_d = actual_st_q;
-    command_ready_o = 1'b0;
+    state_d = state_q;
+    command_ready_int = 1'b0;
     if (sw_rst_i) begin
-      prestall_st_d = Idle;
-    end else if (stall_q) begin
-      prestall_st_d = prestall_st_q;
+      state_d = Idle;
     end else if (fsm_en) begin
-      unique case (actual_st_q)
+      unique case (state_q)
         Idle: begin
           // Initial state, wait for commands.
-          command_ready_o = 1'b1;
+          command_ready_int = 1'b1;
           if (command_valid_i) begin
             if (command_i.csid != csid_q) begin
-              prestall_st_d = CSBSwitch;
+              state_d = CSBSwitch;
             end else begin
-              prestall_st_d = WaitLead;
+              state_d = WaitLead;
             end
           end
         end
         WaitLead: begin
           // Transaction lead: CSB is low, waiting to start sck pulses.
           if (lead_cntr_q == 4'h0) begin
-            prestall_st_d = InternalClkHigh;
+            state_d = InternalClkHigh;
           end
         end
         InternalClkLow: begin
           // One of two active clock states. sck is low when CPOL=0.
-          prestall_st_d = InternalClkHigh;
+          state_d = InternalClkHigh;
         end
         InternalClkHigh: begin
           // One of two active clock states. sck is low when CPOL=0.
           // Typically often the last state in a command, and so the next state depends on CSAAT,
           // and of CSAAT is asserted, the details of the subsequent command.
           if (!last_bit || !last_byte) begin
-            prestall_st_d = InternalClkLow;
+            state_d = InternalClkLow;
           end else if (!command_i.segment.csaat) begin
-            prestall_st_d = WaitTrail;
+            state_d = WaitTrail;
           end else if (!command_valid_i) begin
-            prestall_st_d = IdleCSBActive;
+            state_d = IdleCSBActive;
           end else if (command_i.csid != csid_q) begin
-            prestall_st_d = WaitTrail;
+            state_d = WaitTrail;
           end else begin
-            command_ready_o  = 1'b1;
-            prestall_st_d = InternalClkLow;
+            command_ready_int  = 1'b1;
+            state_d = InternalClkLow;
           end
         end
         WaitTrail: begin
           // Prepare to enter CSB high idle state by waiting csntrail cycles.
           if (trail_cntr_q == 4'h0) begin
-            prestall_st_d = WaitIdle;
+            state_d = WaitIdle;
           end
         end
         WaitIdle: begin
           // Once CSB is high, wait for the designated number of cyclse before accepting commands.
           if (idle_cntr_q == 4'h0) begin
             // ready to accept new command
-            command_ready_o = 1'b1;
+            command_ready_int = 1'b1;
             if (command_valid_i) begin
               if (switch_required) begin
-                 prestall_st_d = CSBSwitch;
+                 state_d = CSBSwitch;
               end else begin
-                 prestall_st_d = WaitLead;
+                 state_d = WaitLead;
               end
             end else begin
-              prestall_st_d = Idle;
+              state_d = Idle;
             end
           end
         end
@@ -291,9 +253,9 @@ module spi_host_fsm
           // CPOL and clkdiv settings, as well as guarantee that the idle delay requirements have
           // been observed for the new device.
           if (idle_cntr_q == 4'h0) begin
-            prestall_st_d = WaitLead;
+            state_d = WaitLead;
           end else begin
-            prestall_st_d = WaitIdle;
+            state_d = WaitIdle;
           end
         end
         IdleCSBActive: begin
@@ -302,22 +264,22 @@ module spi_host_fsm
             if (command_i.csid != csid_q) begin
               // New command received, but for a different CSID than the last.  Deactivate CSB,
               // while still adhering to trail and idle time requirements
-              prestall_st_d = WaitTrail;
+              state_d = WaitTrail;
               // Explicitly delay command_ready until the end of WaitIdle.  We need to observe
               // the trail time requirements for the current CSID, so we can't update our
               // configopts until CSB is high.
-              command_ready_o = 1'b0;
+              command_ready_int = 1'b0;
             end else begin
-              command_ready_o = 1'b1;
-              prestall_st_d = InternalClkLow;
+              command_ready_int = 1'b1;
+              state_d = InternalClkLow;
             end
           end else begin
-            command_ready_o = 1'b1;
+            command_ready_int = 1'b1;
           end
         end
         default: begin
-          command_ready_o  = 1'b0;
-          prestall_st_d = Idle;
+          command_ready_int  = 1'b0;
+          state_d = Idle;
         end
       endcase
     end
@@ -325,45 +287,27 @@ module spi_host_fsm
 
   // All register updates freeze when a stall is detected.
   // The definition of the stall signal looks ahead to determine whether a conflict is looming.
-  // Thus stall depends on actual_st_d.  Making the actual state depend on stall
+  // Thus stall depends on state_d.  Making state_d depend on stall
   // would create a circular logic loop, and lint errors.  Therefore stall is applied here, not
   // in the previous always_comb block;
-
-  logic stall_resolve;
-
-  assign stall_resolve = !stall && stall_q;
-  assign actual_st_d   = stall         ? actual_st_q :
-                         stall_resolve ? prestall_st_q :
-                         prestall_st_d;
-
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
-      actual_st_q         <= Idle;
-      prestall_st_q       <= Idle;
-      clk_cntr_q          <= 16'h0;
-      stall_q             <= 1'b0;
+      state_q <= Idle;
+      clk_cntr_q    <= 16'h0;
     end else begin
-      stall_q             <= stall;
-      prestall_st_q       <= prestall_st_d;
-      actual_st_q         <= actual_st_d;
-      clk_cntr_q          <= stall ? clk_cntr_q : clk_cntr_d;
+      state_q <= stall ? state_q : state_d;
+      clk_cntr_q    <= stall ? clk_cntr_q : clk_cntr_d;
     end
   end
 
-  assign state_changing = (actual_st_q != prestall_st_d);
-
-  // The stall signal depends on byte_starting, and since acutal_st_d depends on stall,
-  // byte_starting_cpha0 is based off prestall_st_d.   In the event of a stall
-  // byte_starting may be high for multiple cycles until the stall is resolved.
-  // The rd_en_o and wr_en_o signals held low during a stall, thus the control signals
-  // sent to the byte_merge and byte_sleect blocks are active for only one cycle.
+  assign state_changing = (state_q != state_d);
   assign byte_starting_cpha0 = ~sw_rst_i & state_changing &
-                               ((prestall_st_d == WaitLead) |
-                                (prestall_st_d == InternalClkLow & bit_cntr_q==0));
+                               ((state_d == WaitLead) |
+                                (state_d == InternalClkLow & bit_cntr_q==0));
   assign bit_shifting_cpha0  = ~sw_rst_i & state_changing &
-                               (actual_st_d == InternalClkLow & bit_cntr_q != 0);
+                               (state_d == InternalClkLow & bit_cntr_q != 0);
   assign byte_ending_cpha0   = ~sw_rst_i & state_changing &
-                               (actual_st_q == InternalClkHigh & bit_cntr_q == 0);
+                               (state_q == InternalClkHigh & bit_cntr_q == 0);
 
   // We can calculate byte transitions for CHPA=1 by noting
   // that in this implmentation, the sck edges have a 1-1
@@ -441,7 +385,7 @@ module spi_host_fsm
                        byte_ending ? byte_cntr_q - 1 :
                        byte_cntr_q;
 
-  assign lead_starting = state_changing && actual_st_d == WaitLead;
+  assign lead_starting = state_changing && state_d == WaitLead;
 
   assign lead_cntr_d = sw_rst_i         ? 4'h0 :
                        !fsm_en          ? lead_cntr_q :
@@ -449,7 +393,7 @@ module spi_host_fsm
                        lead_cntr_q == 0 ? 4'h0 :
                        lead_cntr_q - 1;
 
-  assign trail_starting = state_changing && actual_st_d == WaitTrail;
+  assign trail_starting = state_changing && state_d == WaitTrail;
 
   assign trail_cntr_d = sw_rst_i          ? 4'h0 :
                         !fsm_en           ? trail_cntr_q :
@@ -458,8 +402,8 @@ module spi_host_fsm
                         trail_cntr_q - 1;
 
   assign idle_starting = state_changing &&
-                        (actual_st_d == WaitIdle ||
-                         actual_st_d == CSBSwitch);
+                        (state_d == WaitIdle ||
+                         state_d == CSBSwitch);
 
   assign idle_cntr_d = sw_rst_i         ? 4'h0 :
                        !fsm_en          ? idle_cntr_q :
@@ -504,7 +448,7 @@ module spi_host_fsm
   assign sample_en_internal = full_cyc_o ? sample_en_q2 : sample_en_q;
 
   always_comb begin
-    unique case (actual_st_d)
+    unique case (state_d)
       WaitLead, InternalClkLow, InternalClkHigh, IdleCSBActive, WaitTrail:
         csb_single_d = 1'b0;
       default:
@@ -512,8 +456,8 @@ module spi_host_fsm
     endcase
   end
 
-  assign sck_d = cpol ? (actual_st_d != InternalClkHigh) :
-                        (actual_st_d == InternalClkHigh);
+  assign sck_d = cpol ? (state_d != InternalClkHigh) :
+                        (state_d == InternalClkHigh);
 
   assign sck_o = sck_q;
 

PATCH_EOF
