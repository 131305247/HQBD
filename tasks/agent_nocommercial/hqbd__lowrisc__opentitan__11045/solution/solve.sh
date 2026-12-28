#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/tlul/lint/tlul_socket_1n.waiver b/hw/ip/tlul/lint/tlul_socket_1n.waiver
index 28391d89e8da8..f23f9b0d0275c 100644
--- a/hw/ip/tlul/lint/tlul_socket_1n.waiver
+++ b/hw/ip/tlul/lint/tlul_socket_1n.waiver
@@ -5,7 +5,7 @@
 # waiver file for TLUL elements lint
 
 # socket 1:N
-waive -rules INVALID_COMPARE   -location {tlul_socket_1n.sv} -regexp {Comparison '.dev_select_t == NWD'.*can never be true} \
+waive -rules INVALID_COMPARE   -location {tlul_socket_1n.sv} -regexp {Comparison '.*dev_select_t == NWD'.*can never be true} \
       -comment "lint appears to be confused about the width expansion of NWD'(2)'"
 waive -rules MIXED_SIGN        -location {tlul_socket_1n.sv} -regexp {Unsigned operand .* and signed .NWD} \
       -comment "is there a way to make NWD'(idx)' an unsigned operand?"
diff --git a/hw/ip/tlul/rtl/tlul_pkg.sv b/hw/ip/tlul/rtl/tlul_pkg.sv
index 0afd59d5d91f4..1fcd362efd9f3 100644
--- a/hw/ip/tlul/rtl/tlul_pkg.sv
+++ b/hw/ip/tlul/rtl/tlul_pkg.sv
@@ -69,10 +69,19 @@ package tlul_pkg;
     logic                         d_ready;
   } tl_h2d_t;
 
+  // The choice of all 1's as the blanked value is deliberate.
+  // It is assumed that most security features of the design are opt-in instead
+  // of opt-out.
+  // Given the opt-in nature, if a 0 were to propagate, the feature would be turned
+  // off.  Whereas if a 1 were to propagate, it would either stay on or be turned on.
+  // There is however no perfect value for this purpose.
+  localparam logic [top_pkg::TL_DW-1:0] BlankedAData = {top_pkg::TL_DW{1'b1}};
+
   localparam tl_h2d_t TL_H2D_DEFAULT = '{
     d_ready:  1'b1,
     a_opcode: tl_a_op_e'('0),
     a_user:   TL_A_USER_DEFAULT,
+    a_data:   BlankedAData,
     default:  '0
   };
 
@@ -171,4 +180,18 @@ package tlul_pkg;
     return data_intg;
   endfunction  // get_data_intg
 
+  // return inverted integrity for command payload
+  function automatic logic [H2DCmdIntgWidth-1:0] get_bad_cmd_intg(tl_h2d_t tl);
+    logic [H2DCmdIntgWidth-1:0] cmd_intg;
+    cmd_intg = get_cmd_intg(tl);
+    return ~cmd_intg;
+  endfunction // get_bad_cmd_intg
+
+  // return inverted integrity for data payload
+  function automatic logic [H2DCmdIntgWidth-1:0] get_bad_data_intg(logic [top_pkg::TL_DW-1:0] data);
+    logic [H2DCmdIntgWidth-1:0] data_intg;
+    data_intg = get_data_intg(data);
+    return ~data_intg;
+  endfunction // get_bad_data_intg
+
 endpackage
diff --git a/hw/ip/tlul/rtl/tlul_socket_1n.sv b/hw/ip/tlul/rtl/tlul_socket_1n.sv
index 7355e01b28536..32e1a93afeb0e 100644
--- a/hw/ip/tlul/rtl/tlul_socket_1n.sv
+++ b/hw/ip/tlul/rtl/tlul_socket_1n.sv
@@ -137,20 +137,39 @@ module tlul_socket_1n #(
   tlul_pkg::tl_h2d_t   tl_u_o [N+1];
   tlul_pkg::tl_d2h_t   tl_u_i [N+1];
 
+  // ensure that when a device is not selected, both command
+  // data integrity can never match
+  tlul_pkg::tl_a_user_t blanked_auser;
+  assign blanked_auser = '{
+    rsvd: tl_t_o.a_user.rsvd,
+    instr_type: tl_t_o.a_user.instr_type,
+    cmd_intg: tlul_pkg::get_bad_cmd_intg(tl_t_o),
+    data_intg: tlul_pkg::get_bad_data_intg(tlul_pkg::BlankedAData)
+  };
+
+  // if a host is not selected, or if requests are held off, blank the bus
   for (genvar i = 0 ; i < N ; i++) begin : gen_u_o
-    assign tl_u_o[i].a_valid   = tl_t_o.a_valid &
-                                 (dev_select_t == NWD'(i)) &
-                                 ~hold_all_requests;
+    logic dev_select;
+    assign dev_select = dev_select_t == NWD'(i) & ~hold_all_requests;
+
+    assign tl_u_o[i].a_valid   = tl_t_o.a_valid & dev_select;
     assign tl_u_o[i].a_opcode  = tl_t_o.a_opcode;
     assign tl_u_o[i].a_param   = tl_t_o.a_param;
     assign tl_u_o[i].a_size    = tl_t_o.a_size;
     assign tl_u_o[i].a_source  = tl_t_o.a_source;
     assign tl_u_o[i].a_address = tl_t_o.a_address;
     assign tl_u_o[i].a_mask    = tl_t_o.a_mask;
-    assign tl_u_o[i].a_data    = tl_t_o.a_data;
-    assign tl_u_o[i].a_user    = tl_t_o.a_user;
+    assign tl_u_o[i].a_data    = dev_select ?
+                                 tl_t_o.a_data :
+                                 tlul_pkg::BlankedAData;
+    assign tl_u_o[i].a_user    = dev_select ?
+                                 tl_t_o.a_user :
+                                 blanked_auser;
+
+    assign tl_u_o[i].d_ready   = tl_t_o.d_ready;
   end
 
+
   tlul_pkg::tl_d2h_t tl_t_p ;
 
   // for the returning reqready, only look at the device we're addressing
@@ -183,12 +202,6 @@ module tlul_socket_1n #(
   assign tl_t_i.d_user   = tl_t_p.d_user  ;
   assign tl_t_i.d_error  = tl_t_p.d_error ;
 
-
-  // accept responses from devices when selected if upstream is accepting
-  for (genvar i = 0 ; i < N ; i++) begin : gen_u_o_d_ready
-    assign tl_u_o[i].d_ready = tl_t_o.d_ready;
-  end
-
   // Instantiate all the device FIFOs
   for (genvar i = 0 ; i < N ; i++) begin : gen_dfifo
     tlul_fifo_sync #(

PATCH_EOF
