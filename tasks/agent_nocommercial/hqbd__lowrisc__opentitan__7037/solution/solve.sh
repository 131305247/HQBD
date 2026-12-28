#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/dv/sv/cip_lib/seq_lib/cip_tl_seq_item.sv b/hw/dv/sv/cip_lib/seq_lib/cip_tl_seq_item.sv
index 3dc19a2143cec..f66312f23fb1c 100644
--- a/hw/dv/sv/cip_lib/seq_lib/cip_tl_seq_item.sv
+++ b/hw/dv/sv/cip_lib/seq_lib/cip_tl_seq_item.sv
@@ -39,7 +39,7 @@ class cip_tl_seq_item extends tl_seq_item;
     cmd_with_intg = prim_secded_pkg::prim_secded_64_57_enc(H2DCmdMaxWidth'(cmd_intg_payload));
 
     // construct data integrity
-    data_with_intg = prim_secded_pkg::prim_secded_64_57_enc(DataMaxWidth'(a_data));
+    data_with_intg = prim_secded_pkg::prim_secded_39_32_enc(DataMaxWidth'(a_data));
 
     user.rsvd = '0;
     user.tl_type = tl_type;
@@ -62,7 +62,7 @@ class cip_tl_seq_item extends tl_seq_item;
     rsp_with_intg = prim_secded_pkg::prim_secded_64_57_enc(D2HRspMaxWidth'(rsp_intg_payload));
 
     // construct data integrity
-    data_with_intg = prim_secded_pkg::prim_secded_64_57_enc(DataMaxWidth'(d_data));
+    data_with_intg = prim_secded_pkg::prim_secded_39_32_enc(DataMaxWidth'(d_data));
 
     user.rsp_intg = rsp_with_intg[D2HRspFullWidth -1 -: D2HRspIntgWidth];
     user.data_intg = data_with_intg[DataFullWidth -1 -: DataIntgWidth];
diff --git a/hw/ip/tlul/rtl/tlul_cmd_intg_chk.sv b/hw/ip/tlul/rtl/tlul_cmd_intg_chk.sv
index 5d9a6c3dcbff2..bc036ed5d264e 100644
--- a/hw/ip/tlul/rtl/tlul_cmd_intg_chk.sv
+++ b/hw/ip/tlul/rtl/tlul_cmd_intg_chk.sv
@@ -17,6 +17,7 @@ module tlul_cmd_intg_chk import tlul_pkg::*; (
 );
 
   logic [1:0] err;
+  logic [1:0] data_err;
   tl_h2d_cmd_intg_t cmd;
   assign cmd = extract_h2d_cmd_intg(tl_i);
 
@@ -27,9 +28,22 @@ module tlul_cmd_intg_chk import tlul_pkg::*; (
     .err_o(err)
   );
 
+  prim_secded_39_32_dec u_data_chk (
+    .data_i({tl_i.a_user.data_intg, DataMaxWidth'(tl_i.a_data)}),
+    .data_o(),
+    .syndrome_o(),
+    .err_o(data_err)
+  );
+
   // error output is transactional, it is up to the instantiating module
   // to determine if a permanent latch is feasible
-  assign err_o = tl_i.a_valid & |err;
+  logic wr_txn;
+  assign wr_txn = tl_i.a_valid &
+                  (tl_i.a_opcode == PutFullData | tl_i.a_opcode == PutPartialData);
+
+  assign err_o = tl_i.a_valid & |err |
+                 wr_txn & |data_err;
+
 
   logic unused_tl;
   assign unused_tl = |tl_i;
diff --git a/hw/ip/tlul/rtl/tlul_cmd_intg_gen.sv b/hw/ip/tlul/rtl/tlul_cmd_intg_gen.sv
index 5e50fc5f933e3..bfcd3a6512484 100644
--- a/hw/ip/tlul/rtl/tlul_cmd_intg_gen.sv
+++ b/hw/ip/tlul/rtl/tlul_cmd_intg_gen.sv
@@ -8,7 +8,11 @@
  * Tile-Link UL command integrity generator
  */
 
-module tlul_cmd_intg_gen import tlul_pkg::*; (
+module tlul_cmd_intg_gen import tlul_pkg::*; #(
+  // TODO: default generation of data integrity is on until host native
+  // generation is ready
+  parameter bit EnableDataIntgGen = 1'b1
+) (
   // TL-UL interface
   input  tl_h2d_t tl_i,
   output tl_h2d_t tl_o
@@ -24,11 +28,32 @@ module tlul_cmd_intg_gen import tlul_pkg::*; (
     .data_o({cmd_intg, unused_cmd_payload})
   );
 
+  logic [top_pkg::TL_DW-1:0] data_final;
+  logic [DataIntgWidth-1:0] data_intg;
+
+  if (EnableDataIntgGen) begin : gen_data_intg
+    for (genvar i = 0; i < top_pkg::TL_DBW; i++) begin : gen_data_fill
+      assign data_final[i*8 +: 8] = tl_i.a_mask[i] ? tl_i.a_data[i*8 +: 8] : '0;
+    end
+
+    logic [DataMaxWidth-1:0] unused_data;
+    prim_secded_39_32_enc u_data_gen (
+      .data_i(DataMaxWidth'(data_final)),
+      .data_o({data_intg, unused_data})
+    );
+  end else begin : gen_passthrough_data_intg
+    assign data_final = tl_i.a_data;
+    assign data_intg = tl_i.a_user.data_intg;
+  end
+
   always_comb begin
     tl_o = tl_i;
+    tl_o.a_data = data_final;
     tl_o.a_user.cmd_intg = cmd_intg;
+    tl_o.a_user.data_intg = data_intg;
   end
 
+
   logic unused_tl;
   assign unused_tl = ^tl_i;
 
diff --git a/hw/ip/tlul/rtl/tlul_pkg.sv b/hw/ip/tlul/rtl/tlul_pkg.sv
index 8c55992d5f35b..0e68202d00c65 100644
--- a/hw/ip/tlul/rtl/tlul_pkg.sv
+++ b/hw/ip/tlul/rtl/tlul_pkg.sv
@@ -43,7 +43,7 @@ package tlul_pkg;
   parameter int D2HRspMaxWidth  = 57;
   parameter int D2HRspIntgWidth = 7;
   parameter int D2HRspFullWidth = D2HRspMaxWidth + D2HRspIntgWidth;
-  parameter int DataMaxWidth    = 57;
+  parameter int DataMaxWidth    = 32;
   parameter int DataIntgWidth   = 7;
   parameter int DataFullWidth   = DataMaxWidth + DataIntgWidth;
 
diff --git a/hw/ip/tlul/rtl/tlul_rsp_intg_gen.sv b/hw/ip/tlul/rtl/tlul_rsp_intg_gen.sv
index 0a15ad57fcc08..7f09774c6257a 100644
--- a/hw/ip/tlul/rtl/tlul_rsp_intg_gen.sv
+++ b/hw/ip/tlul/rtl/tlul_rsp_intg_gen.sv
@@ -36,7 +36,7 @@ module tlul_rsp_intg_gen import tlul_pkg::*; #(
   if (EnableDataIntgGen) begin : gen_data_intg
     logic [DataMaxWidth-1:0] unused_data;
 
-    prim_secded_64_57_enc u_data_gen (
+    prim_secded_39_32_enc u_data_gen (
       .data_i(DataMaxWidth'(tl_i.d_data)),
       .data_o({data_intg, unused_data})
     );

PATCH_EOF
