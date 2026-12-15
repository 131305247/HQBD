#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/mbx/rtl/mbx.sv b/hw/ip/mbx/rtl/mbx.sv
index 3f478aa473f7e..2402b3459e933 100644
--- a/hw/ip/mbx/rtl/mbx.sv
+++ b/hw/ip/mbx/rtl/mbx.sv
@@ -314,24 +314,26 @@ module mbx
     .CfgSramAddrWidth( CfgSramAddrWidth ),
     .CfgSramDataWidth( CfgSramDataWidth )
   ) u_sramrwarb (
-    .clk_i                     ( clk_i                    ),
-    .rst_ni                    ( rst_ni                   ),
-    .tl_host_o                 ( sram_tl_h_o              ),
-    .tl_host_i                 ( sram_tl_h_i              ),
-    .intg_err_o                ( tl_sram_intg_err         ),
-    .sram_err_o                ( sram_err                 ),
+    .clk_i                        ( clk_i                      ),
+    .rst_ni                       ( rst_ni                     ),
+    .tl_host_o                    ( sram_tl_h_o                ),
+    .tl_host_i                    ( sram_tl_h_i                ),
+    .intg_err_o                   ( tl_sram_intg_err           ),
+    .sram_err_o                   ( sram_err                   ),
+    // Host-side acknowledgement of an Abort operation
+    .hostif_control_abort_clear_i ( hostif_control_abort_clear ),
     // Interface to the inbound mailbox
-    .imbx_sram_write_req_i     ( imbx_sram_write_req      ),
-    .imbx_sram_write_gnt_o     ( imbx_sram_write_gnt      ),
-    .imbx_sram_write_ptr_i     ( imbx_sram_write_ptr      ),
-    .imbx_sram_all_vld_rcvd_o  ( imbx_sram_all_vld_rcvd   ),
-    .imbx_write_data_i         ( sysif_write_data         ),
+    .imbx_sram_write_req_i        ( imbx_sram_write_req        ),
+    .imbx_sram_write_gnt_o        ( imbx_sram_write_gnt        ),
+    .imbx_sram_write_ptr_i        ( imbx_sram_write_ptr        ),
+    .imbx_sram_all_vld_rcvd_o     ( imbx_sram_all_vld_rcvd     ),
+    .imbx_write_data_i            ( sysif_write_data           ),
     // Interface to the outbound mailbox
-    .ombx_sram_read_req_i      ( ombx_sram_read_req       ),
-    .ombx_sram_read_gnt_o      ( ombx_sram_read_gnt       ),
-    .ombx_sram_read_ptr_i      ( ombx_sram_read_ptr       ),
-    .ombx_sram_read_resp_vld_o ( ombx_sram_read_resp_vld  ),
-    .ombx_sram_read_resp_o     ( ombx_sram_read_data      )
+    .ombx_sram_read_req_i         ( ombx_sram_read_req         ),
+    .ombx_sram_read_gnt_o         ( ombx_sram_read_gnt         ),
+    .ombx_sram_read_ptr_i         ( ombx_sram_read_ptr         ),
+    .ombx_sram_read_resp_vld_o    ( ombx_sram_read_resp_vld    ),
+    .ombx_sram_read_resp_o        ( ombx_sram_read_data        )
   );
 
   // Assertions
diff --git a/hw/ip/mbx/rtl/mbx_fsm.sv b/hw/ip/mbx/rtl/mbx_fsm.sv
index 1e51dfd21cb70..53de33fa5cb6e 100644
--- a/hw/ip/mbx/rtl/mbx_fsm.sv
+++ b/hw/ip/mbx/rtl/mbx_fsm.sv
@@ -67,107 +67,111 @@ module mbx_fsm #(
   assign mbx_irq_ready_o  = (ctrl_state_d == MbxRead);
 
   logic ombx_set_ready, ombx_clear_ready;
-  // Outbound mailbox is ready
+  // Outbound mailbox is Ready, but only if not simultaneous with the exceptional conditions that
+  // demand clearing of the Ready status bit.
   assign ombx_set_ready = CfgOmbx
                             & mbx_idle
                             & mbx_range_valid_i
-                            & writer_close_mbx_i
-                            & ~sysif_control_abort_set_i;
+                            & writer_close_mbx_i;
 
   // MbxRead is a common state for imbx and ombx
-  // Exit of MbxRead is used to clear imbx.Busy and ombx.Ready
+  // Exit of MbxRead is used to clear imbx.Busy and ombx.Ready.
+  // This must also happen when an Error, Abort or FW-initiated reset occurs.
   assign ombx_clear_ready = CfgOmbx & (mbx_error_set_i |
                                        sysif_control_abort_set_i |
+                                       hostif_abort_ack_i |
                                        mbx_read_o & sys_read_all_i);
 
   assign mbx_ready_update_o = CfgOmbx & (ombx_set_ready | ombx_clear_ready);  // MUTEX(set,clr)
-  assign mbx_ready_o        = ombx_set_ready;
+  assign mbx_ready_o        = !ombx_clear_ready;  // Clearing overrules setting.
 
   always_comb begin
     ctrl_state_d      = ctrl_state_q;
     mbx_state_error_o = 1'b0;
 
-    unique case (ctrl_state_q)
-      MbxIdle: begin
-        if (CfgOmbx) begin
-          if (mbx_range_valid_i & writer_close_mbx_i) begin
-            ctrl_state_d = MbxRead;
+    // Acknowledgement of an Abort request may occur at any time, with the FSM in any state.
+    if (hostif_abort_ack_i) begin
+      ctrl_state_d = MbxIdle;
+    end else begin
+      unique case (ctrl_state_q)
+        MbxIdle: begin
+          if (CfgOmbx) begin
+            if (mbx_range_valid_i & writer_close_mbx_i) begin
+              ctrl_state_d = MbxRead;
+            end
+          end else begin
+            if (mbx_range_valid_i & writer_write_valid_i) begin
+              ctrl_state_d = MbxWrite;
+            end
           end
-        end else begin
-          if (mbx_range_valid_i & writer_write_valid_i) begin
-            ctrl_state_d = MbxWrite;
+
+          // If system wants to error or abort, it has the highest priority
+          if (mbx_error_set_i) begin
+            ctrl_state_d = MbxError;
+          end else if (sysif_control_abort_set_i) begin
+            ctrl_state_d = MbxSysAbortHost;
           end
         end
 
-        // If system wants to error or abort, it has the highest priority
-        if (mbx_error_set_i) begin
-          ctrl_state_d = MbxError;
-        end else if (sysif_control_abort_set_i) begin
-          ctrl_state_d = MbxSysAbortHost;
+        // Inbound mailbox being written by the system = writer
+        // Outbound mailbox: not applicable
+        MbxWrite: begin
+          if (mbx_error_set_i) begin                     // Host asserts an error
+            ctrl_state_d = MbxError;
+          end else if (sysif_control_abort_set_i) begin  // System wants to abort
+            ctrl_state_d = MbxSysAbortHost;
+          end else if (writer_close_mbx_i) begin  // Writer decided to close the mailbox
+            if (writer_last_word_written_i) begin
+              ctrl_state_d = MbxRead;
+            end else begin
+              ctrl_state_d = MbxWaitFinalWord;
+            end
+          end
         end
-      end
-
-      // Inbound mailbox being written by the system = writer
-      // Outbound mailbox: not applicable
-      MbxWrite: begin
-        if (mbx_error_set_i) begin                     // Host asserts an error
-          ctrl_state_d = MbxError;
-        end else if (sysif_control_abort_set_i) begin  // System wants to abort
-          ctrl_state_d = MbxSysAbortHost;
-        end else if (writer_close_mbx_i) begin  // Writer decided to close the mailbox
-          if (writer_last_word_written_i) begin
-            ctrl_state_d = MbxRead;
-          end else begin
-            ctrl_state_d = MbxWaitFinalWord;
+
+        // Inbound mailbox being written by the system = writer
+        // Outbound mailbox: not applicable
+        MbxWaitFinalWord: begin
+          if (mbx_error_set_i) begin                      // Host asserts an error
+            ctrl_state_d = MbxError;
+          end else if (sysif_control_abort_set_i) begin   // System wants to abort
+            ctrl_state_d = MbxSysAbortHost;
+          end else if (writer_last_word_written_i) begin
+           ctrl_state_d = MbxRead;
           end
         end
-      end
-
-      // Inbound mailbox being written by the system = writer
-      // Outbound mailbox: not applicable
-      MbxWaitFinalWord: begin
-        if (mbx_error_set_i) begin                      // Host asserts an error
-          ctrl_state_d = MbxError;
-        end else if (sysif_control_abort_set_i) begin   // System wants to abort
-          ctrl_state_d = MbxSysAbortHost;
-        end else if (writer_last_word_written_i) begin
-         ctrl_state_d = MbxRead;
+
+        // Inbound mailbox being read by the reader = host
+        // Outbound mailbox being read by the reader = system
+        MbxRead: begin
+          if (mbx_error_set_i) begin                      // Host asserts an error
+            ctrl_state_d = MbxError;
+          end else if (sysif_control_abort_set_i) begin   // System wants to abort
+            ctrl_state_d = MbxSysAbortHost;
+          end else if (sys_read_all_i) begin
+            // Inbound and outbound mailbox go back to idle after all data has
+            // been read by the sys requester
+            ctrl_state_d = MbxIdle;
+          end
         end
-      end
-
-      // Inbound mailbox being read by the reader = host
-      // Outbound mailbox being read by the reader = system
-      MbxRead: begin
-        if (mbx_error_set_i) begin                      // Host asserts an error
-          ctrl_state_d = MbxError;
-        end else if (sysif_control_abort_set_i) begin   // System wants to abort
-          ctrl_state_d = MbxSysAbortHost;
-        end else if (sys_read_all_i) begin
-          // Inbound and outbound mailbox go back to idle after all data has
-          // been read by the sys requester
-          ctrl_state_d = MbxIdle;
+
+        // Wait for the abort request to occur
+        MbxError: begin
+          if (sysif_control_abort_set_i) begin
+            ctrl_state_d = MbxSysAbortHost;
+          end
         end
-      end
 
-      // Wait for the abort request to occur
-      MbxError: begin
-        if (sysif_control_abort_set_i) begin
-          ctrl_state_d = MbxSysAbortHost;
+        MbxSysAbortHost: begin
+          // Wait for the host to acknowledge the abort; handled above.
         end
-      end
 
-      MbxSysAbortHost: begin
-        // Wait for the host to acknowledge the abort
-        if (hostif_abort_ack_i) begin
-          ctrl_state_d = MbxIdle;
+        default: begin
+          // Should not reach this
+          ctrl_state_d      = MbxIdle;
+          mbx_state_error_o = 1'b1;
         end
-      end
-
-      default: begin
-        // Should not reach this
-        ctrl_state_d      = MbxIdle;
-        mbx_state_error_o = 1'b1;
-      end
-    endcase
+      endcase
+    end
   end
 endmodule
diff --git a/hw/ip/mbx/rtl/mbx_imbx.sv b/hw/ip/mbx/rtl/mbx_imbx.sv
index e54e62689763c..5424d6ae3d61d 100644
--- a/hw/ip/mbx/rtl/mbx_imbx.sv
+++ b/hw/ip/mbx/rtl/mbx_imbx.sv
@@ -48,9 +48,15 @@ module mbx_imbx #(
   // hostif_sram_write_req_o is actually sticky because the sys-side TLUL_adapter_reg is
   // NOT ack'ed until the command is granted by the host-side TLUL_adapter_host
   // RW2A = sticky from DEC/RW-stage to (srm command) ACK
-  logic   write_req;
-  assign  write_req = (mbx_empty & sysif_data_write_valid_i) |
-                      (mbx_write & sysif_data_write_valid_i & (sram_write_ptr_q <= hostif_limit_i));
+  logic write_req;
+  assign write_req = (mbx_empty & sysif_data_write_valid_i) |
+                     (mbx_write & sysif_data_write_valid_i & (sram_write_ptr_q <= hostif_limit_i));
+
+  // Waiting for a write request to be accepted onto the TL-UL bus; reset state if the host side
+  // is acknowledging an Abort request from the SoC side.
+  logic awaiting_gnt;
+  assign awaiting_gnt = hostif_sram_write_req_o & ~hostif_sram_write_gnt_i &
+                       ~hostif_control_abort_clear_i;
 
   // Raise an error if the requester tries to write out of the limits
   assign imbx_overflow_error_set_o = mbx_write & sysif_data_write_valid_i &
@@ -63,10 +69,10 @@ module mbx_imbx #(
   prim_flop #(
     .Width(1)
   ) u_req_state (
-    .clk_i ( clk_i                                              ),
-    .rst_ni( rst_ni                                             ),
-    .d_i   ( hostif_sram_write_req_o & ~hostif_sram_write_gnt_i ),
-    .q_o   ( req_q                                              )
+    .clk_i ( clk_i        ),
+    .rst_ni( rst_ni       ),
+    .d_i   ( awaiting_gnt ),
+    .q_o   ( req_q        )
   );
 
   // The abort requested was handled by the host. This re-initialzes the write pointer
@@ -108,9 +114,10 @@ module mbx_imbx #(
   // Backpressure the next write data until the current write data is granted by the TLUL adapter
   logic set_pending, clear_pending;
 
-  // Block the request from TLUL until the SRAM write is complete
+  // Block the request from TLUL until the SRAM write is complete.
+  // Reset state if the host side is acknowledging an Abort request.
   assign set_pending   = write_req;
-  assign clear_pending = hostif_sram_write_gnt_i;
+  assign clear_pending = hostif_sram_write_gnt_i | hostif_control_abort_clear_i;
 
   prim_flop #(
     .Width(1)
diff --git a/hw/ip/mbx/rtl/mbx_ombx.sv b/hw/ip/mbx/rtl/mbx_ombx.sv
index 8e56245abe6c7..d45d07681a74b 100644
--- a/hw/ip/mbx/rtl/mbx_ombx.sv
+++ b/hw/ip/mbx/rtl/mbx_ombx.sv
@@ -63,6 +63,12 @@ module mbx_ombx #(
                     (sram_read_ptr_q <= hostif_limit_i)         &
                     (sram_read_ptr_q < sram_read_ptr_limit_q));
 
+  // Waiting for a read request to be accepted onto the TL-UL bus; reset state if the host side
+  // is acknowledging an Abort request from the SoC side.
+  logic awaiting_gnt;
+  assign awaiting_gnt = ombx_sram_read_req_o & ~ombx_sram_read_gnt_i &
+                       ~hostif_control_abort_clear_i;
+
   // Create a sticky TLUL read request until its granted
   logic req_q;
   assign ombx_sram_read_req_o = read_req | req_q;
@@ -70,10 +76,10 @@ module mbx_ombx #(
   prim_flop #(
     .Width(1)
   ) u_req_state (
-    .clk_i ( clk_i                                        ),
-    .rst_ni( rst_ni                                       ),
-    .d_i   ( ombx_sram_read_req_o & ~ombx_sram_read_gnt_i ),
-    .q_o   ( req_q                                        )
+    .clk_i ( clk_i        ),
+    .rst_ni( rst_ni       ),
+    .d_i   ( awaiting_gnt ),
+    .q_o   ( req_q        )
   );
 
   // Backpressure the next read data until the current write data brings back the data from SRAM
@@ -86,14 +92,15 @@ module mbx_ombx #(
   assign set_pending   = mbx_read & sysif_read_data_write_valid_i &
                         (sram_read_ptr_q <= hostif_limit_i)       &
                         (sram_read_ptr_q < sram_read_ptr_limit_q);
-  assign clear_pending = ombx_sram_read_resp_valid_i;
+  // Reset state if the host side is acknowledging an Abort request.
+  assign clear_pending = ombx_sram_read_resp_valid_i | hostif_control_abort_clear_i;
 
   prim_flop #(
     .Width(1)
   ) u_pending (
     .clk_i ( clk_i                                           ),
     .rst_ni( rst_ni                                          ),
-    .d_i   ( set_pending | (ombx_pending_o & ~clear_pending) ),
+    .d_i   ( ~clear_pending & (set_pending | ombx_pending_o) ),
     .q_o   ( ombx_pending_o                                  )
   );
 
@@ -144,12 +151,18 @@ module mbx_ombx #(
   );
   assign ombx_sram_read_ptr_o = sram_read_ptr_q;
 
-  // Clear ombx read data register in case of all data is read, an error happens,
-  // or the requester aborts the transaction
+  // Abort has been requested by the SoC but not yet acknowledged on the host side.
+  logic aborting;
+  assign aborting = sysif_control_abort_set_i | mbx_sys_abort;
+
+  // Clear ombx read data register in case of all data is read, an error happens, or an Abort or
+  // FW-initiated reset occurs.
   logic clear_read_data;
-  assign clear_read_data = sys_read_all_o             |
-                           mbx_error_set_i            |
-                           sysif_control_abort_set_i;
+  assign clear_read_data = sys_read_all_o             |   // Normal completion of Response
+                           mbx_error_set_i            |   // Error raised by host side
+                           aborting                   |   // Abort requested by SoC side
+                           hostif_control_abort_clear_i;  // Abort ack or FW reset from host side
+
   // Advance the SRAM read response to read data
   prim_generic_flop_en #(
     .Width(CfgSramDataWidth)
@@ -184,10 +197,10 @@ module mbx_ombx #(
   logic [CfgObjectSizeWidth-1:0] hostif_ob_object_size_minus_one;
   // Update the hostif.object_size register on every transaction or when aborting the transaction
   assign hostif_ombx_object_size_update_o = (ombx_sram_read_req_o & ombx_sram_read_gnt_i) |
-                                             sysif_control_abort_set_i;
+                                             hostif_control_abort_clear_i;
   // The updated value is the decremented by 1 size or zero-ed out if the transaction is aborted
   assign hostif_ob_object_size_minus_one = hostif_ombx_object_size_i - 1;
-  assign hostif_ombx_object_size_o       = {CfgObjectSizeWidth{~sysif_control_abort_set_i}} &
+  assign hostif_ombx_object_size_o       = {CfgObjectSizeWidth{~hostif_control_abort_clear_i}} &
                                            hostif_ob_object_size_minus_one;
 
   prim_flop #(
diff --git a/hw/ip/mbx/rtl/mbx_sramrwarb.sv b/hw/ip/mbx/rtl/mbx_sramrwarb.sv
index 50877d917b6bb..2d116b25d93ef 100644
--- a/hw/ip/mbx/rtl/mbx_sramrwarb.sv
+++ b/hw/ip/mbx/rtl/mbx_sramrwarb.sv
@@ -16,6 +16,9 @@ module mbx_sramrwarb
   output  logic                       intg_err_o,
   output  logic                       sram_err_o,
 
+  // Host-side acknowledgement of an Abort operation
+  input   logic                       hostif_control_abort_clear_i,
+
   // Interface to the inbound mailbox
   input  logic                        imbx_sram_write_req_i,
   output logic                        imbx_sram_write_gnt_o,
@@ -60,9 +63,20 @@ module mbx_sramrwarb
   // FIFO Counting logic for maximum outstanding requests
   logic [LCFG_MAX_REQS_LOG2-1:0] outstanding_req_count_d, outstanding_req_count_q;
   logic inc_cnt, dec_cnt;
-  assign  inc_cnt                 = sram_req & ~max_outstanding_reqs_reached & sram_gnt;
-  assign  dec_cnt                 = sram_valid;
-  assign  outstanding_req_count_d = outstanding_req_count_q + inc_cnt - dec_cnt;
+
+  // Do we have knowledge of any outstanding requests, including one currently being accepted?
+  // Note: a device may respond in the same cycle as accepting the request.
+  logic any_outstanding_reqs;
+  assign any_outstanding_reqs = inc_cnt || (outstanding_req_count_q != '0);
+
+  // Increment the count of outstanding requests when a new request is accepted onto the bus,
+  // being sure not to drive out more requests than we can track.
+  assign inc_cnt = sram_req & ~max_outstanding_reqs_reached & sram_gnt;
+  // Decrement the count when a reply is received, being sure not to underflow if we have had to
+  // process an Abort operation whilst one or more requests was still outstanding.
+  assign dec_cnt = sram_valid & any_outstanding_reqs;
+  assign outstanding_req_count_d = hostif_control_abort_clear_i ? '0 :
+                                  (outstanding_req_count_q + inc_cnt - dec_cnt);
 
   prim_generic_flop_en #(
     .Width(LCFG_MAX_REQS_LOG2)
@@ -111,8 +125,10 @@ module mbx_sramrwarb
   // to look if the response was a response with data or not. It it's with data, it was a read
   // request and we serve ombx_sram_read_resp_vld_o. If it was a response without data
   // it was a write request.
-  assign  ombx_sram_read_resp_vld_o  = sram_valid & (tl_host_i.d_opcode == tlul_pkg::AccessAckData);
+  // We also ensure that any responses are not propagated after an Abort operation.
+  assign ombx_sram_read_resp_vld_o = sram_valid & any_outstanding_reqs &
+                                    (tl_host_i.d_opcode == tlul_pkg::AccessAckData);
 
   // Functional Coverage
-  `COVER(MaxOutstandingRequetsReached_C, sram_req & max_outstanding_reqs_reached)
+  `COVER(MaxOutstandingRequestsReached_C, sram_req & max_outstanding_reqs_reached)
 endmodule

PATCH_EOF
