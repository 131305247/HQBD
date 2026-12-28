#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rv_core_ibex/rtl/rv_core_ibex.sv b/hw/ip/rv_core_ibex/rtl/rv_core_ibex.sv
index 90edc6af25aa4..9cc209133dff4 100644
--- a/hw/ip/rv_core_ibex/rtl/rv_core_ibex.sv
+++ b/hw/ip/rv_core_ibex/rtl/rv_core_ibex.sv
@@ -60,25 +60,25 @@ module rv_core_ibex #(
   // if pipeline is 0, passthrough the fifo completely
   localparam int FifoPass = PipeLine ? 1'b0 : 1'b1;
   localparam int FifoDepth = PipeLine ? 4'h2 : 4'h0;
-  localparam int WordSize = $clog2(TL_DW / 8);
-
-  // Inst interface (internal)
-  logic        instr_req_o;
-  logic        instr_gnt_i;
-  logic        instr_rvalid_i;
-  logic [31:0] instr_addr_o;
-  logic [31:0] instr_rdata_i;
-  logic        instr_err_i;
-
-  logic        data_req_o;
-  logic        data_gnt_i;
-  logic        data_rvalid_i;
-  logic        data_we_o;
-  logic [3:0]  data_be_o;
-  logic [31:0] data_addr_o;
-  logic [31:0] data_wdata_o;
-  logic [31:0] data_rdata_i;
-  logic        data_err_i;
+
+  // Instruction interface (internal)
+  logic        instr_req;
+  logic        instr_gnt;
+  logic        instr_rvalid;
+  logic [31:0] instr_addr;
+  logic [31:0] instr_rdata;
+  logic        instr_err;
+
+  // Data interface (internal)
+  logic        data_req;
+  logic        data_gnt;
+  logic        data_rvalid;
+  logic        data_we;
+  logic [3:0]  data_be;
+  logic [31:0] data_addr;
+  logic [31:0] data_wdata;
+  logic [31:0] data_rdata;
+  logic        data_err;
 
   // Pipeline interfaces
   tl_h2d_t tl_i_ibex2fifo;
@@ -129,22 +129,22 @@ module rv_core_ibex #(
      .hart_id_i,
      .boot_addr_i,
 
-     .instr_req_o,
-     .instr_gnt_i,
-     .instr_rvalid_i,
-     .instr_addr_o,
-     .instr_rdata_i,
-     .instr_err_i,
-
-     .data_req_o,
-     .data_gnt_i,
-     .data_rvalid_i,
-     .data_we_o,
-     .data_be_o,
-     .data_addr_o,
-     .data_wdata_o,
-     .data_rdata_i,
-     .data_err_i,
+     .instr_req_o    ( instr_req    ),
+     .instr_gnt_i    ( instr_gnt    ),
+     .instr_rvalid_i ( instr_rvalid ),
+     .instr_addr_o   ( instr_addr   ),
+     .instr_rdata_i  ( instr_rdata  ),
+     .instr_err_i    ( instr_err    ),
+
+     .data_req_o     ( data_req     ),
+     .data_gnt_i     ( data_gnt     ),
+     .data_rvalid_i  ( data_rvalid  ),
+     .data_we_o      ( data_we      ),
+     .data_be_o      ( data_be      ),
+     .data_addr_o    ( data_addr    ),
+     .data_wdata_o   ( data_wdata   ),
+     .data_rdata_i   ( data_rdata   ),
+     .data_err_i     ( data_err     ),
 
      .irq_software_i,
      .irq_timer_i,
@@ -185,37 +185,23 @@ module rv_core_ibex #(
   // Convert ibex data/instruction bus to TL-UL
   //
 
-  // Generate a_source fields by toggling between 0 and 1
-  logic tl_i_source, tl_d_source;
-  always_ff @(posedge clk_i or negedge rst_ni) begin
-    if (!rst_ni) begin
-      {tl_i_source, tl_d_source} <= '0;
-    end else begin
-      if (instr_req_o && instr_gnt_i) tl_i_source <= !tl_i_source;
-      if (data_req_o && data_gnt_i)  tl_d_source <= !tl_d_source;
-    end
-  end
-
-  // Convert core instruction interface to TL-UL
-  // The outgoing address is always word aligned
-  assign tl_i_ibex2fifo = '{
-    a_valid:   instr_req_o,
-    a_opcode:  tlul_pkg::Get,
-    a_param:   3'h0,
-    a_size:    2'(WordSize),
-    a_mask:    {TL_DBW{1'b1}},
-    a_source:  TL_AIW'(tl_i_source),
-    a_address: {instr_addr_o[31:WordSize], {WordSize{1'b0}}},
-    a_data:    {TL_DW{1'b0}},
-    a_user:    '{default:'0},
-
-    d_ready:   1'b1
-  };
-
-  assign instr_gnt_i    = tl_i_fifo2ibex.a_ready & tl_i_ibex2fifo.a_valid;
-  assign instr_rvalid_i = tl_i_fifo2ibex.d_valid;
-  assign instr_rdata_i  = tl_i_fifo2ibex.d_data;
-  assign instr_err_i    = tl_i_fifo2ibex.d_error;
+  tlul_adapter_host #(
+    .MAX_REQS(2)
+  ) tl_adapter_host_i_ibex (
+    .clk_i,
+    .rst_ni,
+    .req_i   (instr_req),
+    .gnt_o   (instr_gnt),
+    .addr_i  (instr_addr),
+    .we_i    (1'b0),
+    .wdata_i (32'b0),
+    .be_i    (4'hF),
+    .valid_o (instr_rvalid),
+    .rdata_o (instr_rdata),
+    .err_o   (instr_err),
+    .tl_o    (tl_i_ibex2fifo),
+    .tl_i    (tl_i_fifo2ibex)
+  );
 
   tlul_fifo_sync #(
     .ReqPass(FifoPass),
@@ -234,30 +220,23 @@ module rv_core_ibex #(
     .spare_rsp_i (1'b0),
     .spare_rsp_o ());
 
-  // Convert core data interface to TL-UL
-  // The outgoing address is always word aligned.  If it's a write access that occupies
-  // all lanes, then the operation is always PutFullData; otherwise it is always PutPartialData
-  // When in partial opertaion, tlul allows writes smaller than the operation size, thus
-  // size / mask information can be directly passed through
-  assign tl_d_ibex2fifo = '{
-    a_valid:   data_req_o,
-    a_opcode:  (~data_we_o)        ? tlul_pkg::Get           :
-               (data_be_o == 4'hf) ? tlul_pkg::PutFullData   :
-                                     tlul_pkg::PutPartialData,
-    a_param:   3'h0,
-    a_size:    2'(WordSize),
-    a_mask:    data_be_o,
-    a_source:  TL_AIW'(tl_d_source),
-    a_address: {data_addr_o[31:WordSize], {WordSize{1'b0}}},
-    a_data:    data_wdata_o,
-    a_user:    '{default:'0},
-
-    d_ready:   1'b1
-  };
-  assign data_gnt_i    = tl_d_fifo2ibex.a_ready & tl_d_ibex2fifo.a_valid;
-  assign data_rvalid_i = tl_d_fifo2ibex.d_valid;
-  assign data_rdata_i  = tl_d_fifo2ibex.d_data;
-  assign data_err_i    = tl_d_fifo2ibex.d_error;
+  tlul_adapter_host #(
+    .MAX_REQS(2)
+  ) tl_adapter_host_d_ibex (
+    .clk_i,
+    .rst_ni,
+    .req_i   (data_req),
+    .gnt_o   (data_gnt),
+    .addr_i  (data_addr),
+    .we_i    (data_we),
+    .wdata_i (data_wdata),
+    .be_i    (data_be),
+    .valid_o (data_rvalid),
+    .rdata_o (data_rdata),
+    .err_o   (data_err),
+    .tl_o    (tl_d_ibex2fifo),
+    .tl_i    (tl_d_fifo2ibex)
+  );
 
   tlul_fifo_sync #(
     .ReqPass(FifoPass),
diff --git a/hw/ip/rv_core_ibex/rv_core_ibex.core b/hw/ip/rv_core_ibex/rv_core_ibex.core
index a047d1069b7b7..2a7e6429e0639 100644
--- a/hw/ip/rv_core_ibex/rv_core_ibex.core
+++ b/hw/ip/rv_core_ibex/rv_core_ibex.core
@@ -11,6 +11,7 @@ filesets:
       - lowrisc:prim:all
       - lowrisc:prim:clock_gating
       - lowrisc:ip:tlul
+      - lowrisc:tlul:adapter_host
     files:
       - rtl/rv_core_ibex.sv
     file_type: systemVerilogSource
diff --git a/hw/ip/rv_dm/rtl/rv_dm.sv b/hw/ip/rv_dm/rtl/rv_dm.sv
index 0611c4c9451cc..c3703a3115a27 100644
--- a/hw/ip/rv_dm/rtl/rv_dm.sv
+++ b/hw/ip/rv_dm/rtl/rv_dm.sv
@@ -163,6 +163,7 @@ module rv_dm #(
   logic                   master_gnt;
   logic                   master_r_valid;
   logic   [BusWidth-1:0]  master_r_rdata;
+  logic                   master_r_err;
 
   dm_sba #(
     .BusWidth(BusWidth)
@@ -196,8 +197,7 @@ module rv_dm #(
   );
 
   tlul_adapter_host #(
-    .AW(BusWidth),
-    .DW(BusWidth)
+    .MAX_REQS(1)
   ) tl_adapter_host_sba (
     .clk_i,
     .rst_ni,
@@ -207,13 +207,16 @@ module rv_dm #(
     .we_i         (master_we),
     .wdata_i      (master_wdata),
     .be_i         (master_be),
-    .size_i       (sbaccess[1:0]),
     .valid_o      (master_r_valid),
     .rdata_o      (master_r_rdata),
+    .err_o        (master_r_err),
     .tl_o         (tl_h_o),
     .tl_i         (tl_h_i)
   );
 
+  // DBG doesn't handle error responses so raise assertion if we see one
+  `ASSERT(dbgNoErrorResponse, master_r_valid |-> !master_r_err)
+
   localparam int unsigned AddressWidthWords = BusWidth - $clog2(BusWidth/8);
 
   logic                         req;
diff --git a/hw/ip/rv_dm/rtl/tlul_adapter_host.sv b/hw/ip/rv_dm/rtl/tlul_adapter_host.sv
deleted file mode 100644
index 3961f900e95de..0000000000000
--- a/hw/ip/rv_dm/rtl/tlul_adapter_host.sv
+++ /dev/null
@@ -1,58 +0,0 @@
-// Copyright lowRISC contributors.
-// Licensed under the Apache License, Version 2.0, see LICENSE for details.
-// SPDX-License-Identifier: Apache-2.0
-//
-// tlul_adapter (Host adapter) converts basic req/grant/rvalid into TL-UL
-// interface. It doesn't need register but combinational logics.
-
-`include "prim_assert.sv"
-
-module tlul_adapter_host #(
-  parameter int unsigned AW = 32,
-  parameter int unsigned DW = 32
-) (
-  input clk_i   ,
-  input rst_ni  ,
-
-  input                   req_i   ,
-  output logic            gnt_o   ,
-  input        [AW-1:0]   addr_i  ,
-  input                   we_i    ,
-  input        [DW-1:0]   wdata_i ,
-  input        [DW/8-1:0] be_i    ,
-  input        [1:0]      size_i  , // 2**(size_i)
-
-  output logic            valid_o ,
-  output logic [DW-1:0]   rdata_o ,
-
-  output tlul_pkg::tl_h2d_t tl_o ,
-  input  tlul_pkg::tl_d2h_t tl_i
-);
-
-  tlul_pkg::tl_a_op_e req_op;
-
-  assign req_op = (we_i) ? tlul_pkg::PutFullData : tlul_pkg::Get ;
-
-  assign tl_o = '{
-    a_valid:      req_i       ,
-    a_opcode:     req_op      ,
-    a_param:      '0          ,
-    a_size:       size_i      ,
-    a_source:     '0          ,
-    a_address:    addr_i      ,
-    a_mask:       be_i        ,
-    a_data:       wdata_i     ,
-    a_user:       '0          ,
-
-    d_ready:      1'b1          // Ready to accept
-  };
-
-  assign gnt_o   = tl_i.a_ready; // Do we need to and with req_i? then registers are required
-
-  assign valid_o = tl_i.d_valid;
-  assign rdata_o = tl_i.d_data;
-
-  // this assertion fails when DBG adapter cannot handle error response
-  `ASSERT(handleErrorResponse, tl_i.d_valid |-> (tl_i.d_error == 1'b0))
-
-endmodule
diff --git a/hw/ip/rv_dm/rv_dm.core b/hw/ip/rv_dm/rv_dm.core
index 8bfc8ecc9c60b..0808d59c6fd0b 100644
--- a/hw/ip/rv_dm/rv_dm.core
+++ b/hw/ip/rv_dm/rv_dm.core
@@ -10,10 +10,10 @@ filesets:
     depend:
       - lowrisc:ip:tlul
       - lowrisc:prim:all
+      - lowrisc:tlul:adapter_host
       - pulp-platform:riscv-dbg:0.1
     files:
       - rtl/rv_dm.sv
-      - rtl/tlul_adapter_host.sv
     file_type: systemVerilogSource
 
   files_verilator_waiver:
diff --git a/hw/ip/tlul/adapter_host.core b/hw/ip/tlul/adapter_host.core
new file mode 100644
index 0000000000000..998261078707e
--- /dev/null
+++ b/hw/ip/tlul/adapter_host.core
@@ -0,0 +1,58 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+name: "lowrisc:tlul:adapter_host:0.1"
+description: "Req/Grant/RValid to TL-UL adapter (host)"
+
+filesets:
+  files_rtl:
+    depend:
+      - lowrisc:prim:all
+      - lowrisc:tlul:common
+      - lowrisc:constants:top_pkg
+    files:
+      - rtl/tlul_adapter_host.sv
+    file_type: systemVerilogSource
+
+  files_verilator_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+      - lint/tlul_adapter_host.vlt
+    file_type: vlt
+
+  files_ascentlint_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+      - lint/tlul_adapter_host.waiver
+    file_type: waiver
+
+
+parameters:
+  SYNTHESIS:
+    datatype: bool
+    paramtype: vlogdefine
+
+
+targets:
+  default: &default_target
+    filesets:
+      - tool_verilator  ? (files_verilator_waiver)
+      - tool_ascentlint ? (files_ascentlint_waiver)
+      - files_rtl
+    toplevel: tlul_adapter_host
+
+  lint:
+    <<: *default_target
+    default_tool: verilator
+    parameters:
+      - SYNTHESIS=true
+    tools:
+      verilator:
+        mode: lint-only
+        verilator_options:
+          - "-Wall"
diff --git a/hw/ip/tlul/lint/tlul_adapter_host.vlt b/hw/ip/tlul/lint/tlul_adapter_host.vlt
new file mode 100644
index 0000000000000..544a7b79b1f03
--- /dev/null
+++ b/hw/ip/tlul/lint/tlul_adapter_host.vlt
@@ -0,0 +1,4 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+//
diff --git a/hw/ip/tlul/lint/tlul_adapter_host.waiver b/hw/ip/tlul/lint/tlul_adapter_host.waiver
new file mode 100644
index 0000000000000..99d2e8d62ab39
--- /dev/null
+++ b/hw/ip/tlul/lint/tlul_adapter_host.waiver
@@ -0,0 +1,6 @@
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+#
+# waiver file for TLUL elements lint
+
diff --git a/hw/ip/tlul/rtl/tlul_adapter_host.sv b/hw/ip/tlul/rtl/tlul_adapter_host.sv
new file mode 100644
index 0000000000000..cd832a7c9c7d7
--- /dev/null
+++ b/hw/ip/tlul/rtl/tlul_adapter_host.sv
@@ -0,0 +1,133 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+//
+// tlul_adapter (Host adapter) converts basic req/grant/rvalid into TL-UL interface. If
+// MAX_REQS == 1 it is purely combinational logic. If MAX_REQS > 1 flops are required.
+//
+// The host driving the adapter is responsible for ensuring it doesn't have more requests in flight
+// than the specified MAX_REQS.
+//
+// The outgoing address is always word aligned. The access size is always the word size (as
+// specified by TL_DW). For write accesses that occupy all lanes the operation is PutFullData,
+// otherwise it is PutPartialData, mask is generated from be_i. For reads all lanes are enabled as
+// required by TL-UL (every bit in mask set).
+//
+// When MAX_REQS > 1 tlul_adapter_host does not do anything to order responses from the TL-UL
+// interface which could return them out of order. It is the host's responsibility to either only have
+// outstanding requests to an address space it knows will return responses in order or to not care
+// about out of order responses (note that if read data is returned out of order there is no way to
+// determine this)
+
+`include "prim_assert.sv"
+
+module tlul_adapter_host #(
+  parameter int unsigned MAX_REQS = 2
+) (
+  input clk_i,
+  input rst_ni,
+
+  input                              req_i,
+  output logic                       gnt_o,
+  input  logic [top_pkg::TL_AW-1:0]  addr_i,
+  input  logic                       we_i,
+  input  logic [top_pkg::TL_DW-1:0]  wdata_i,
+  input  logic [top_pkg::TL_DBW-1:0] be_i,
+
+  output logic                       valid_o,
+  output logic [top_pkg::TL_DW-1:0]  rdata_o,
+  output logic                       err_o,
+
+  output tlul_pkg::tl_h2d_t          tl_o,
+  input  tlul_pkg::tl_d2h_t          tl_i
+);
+  localparam int WordSize = $clog2(top_pkg::TL_DBW);
+
+  logic [top_pkg::TL_AIW-1:0] tl_source;
+  logic [top_pkg::TL_DBW-1:0] tl_be;
+
+  if (MAX_REQS == 1) begin : g_single_req
+    assign tl_source = '0;
+  end else begin : g_multiple_reqs
+    localparam int ReqNumW  = $clog2(MAX_REQS);
+
+    logic [ReqNumW-1:0] source_d;
+    logic [ReqNumW-1:0] source_q;
+
+    always_ff @(posedge clk_i or negedge rst_ni) begin
+      if (!rst_ni) begin
+        source_q <= '0;
+      end else begin
+        source_q <= source_d;
+      end
+    end
+
+    always_comb begin
+      source_d = source_q;
+
+      if (req_i && gnt_o) begin
+        if (source_q == MAX_REQS - 1) begin
+          source_d = '0;
+        end else  begin
+          source_d = source_q + 1;
+        end
+      end
+    end
+
+    assign tl_source = top_pkg::TL_AIW'(source_q);
+  end
+
+  // For TL-UL Get opcode all active bytes must have their mask bit set, so all reads get all tl_be
+  // bits set. For writes the supplied be_i is used as the mask.
+  assign tl_be = ~we_i ? {top_pkg::TL_DBW{1'b1}} : be_i;
+
+  assign tl_o = '{
+    a_valid:   req_i,
+    a_opcode:  (~we_i) ? tlul_pkg::Get           :
+               (&be_i) ? tlul_pkg::PutFullData   :
+                         tlul_pkg::PutPartialData,
+    a_param:   3'h0,
+    a_size:    top_pkg::TL_SZW'(WordSize),
+    a_mask:    tl_be,
+    a_source:  tl_source,
+    a_address: {addr_i[31:WordSize], {WordSize{1'b0}}},
+    a_data:    wdata_i,
+    a_user:    '{default:'0},
+
+    d_ready:   1'b1
+  };
+
+  assign gnt_o   = tl_i.a_ready & req_i;
+
+  assign valid_o = tl_i.d_valid;
+  assign rdata_o = tl_i.d_data;
+  assign err_o   = tl_i.d_error;
+
+`ifdef INC_ASSERT
+  localparam OutstandingReqCntW =
+    (MAX_REQS == 2 ** $clog2(MAX_REQS)) ? $clog2(MAX_REQS) + 1 : $clog2(MAX_REQS);
+
+  logic [OutstandingReqCntW-1:0] outstanding_reqs_q;
+  logic [OutstandingReqCntW-1:0] outstanding_reqs_d;
+
+  always_comb begin
+    outstanding_reqs_d = outstanding_reqs_q;
+
+    if ((req_i && gnt_o) && !valid_o) begin
+      outstanding_reqs_d = outstanding_reqs_q + 1;
+    end else if (!(req_i && gnt_o) && valid_o) begin
+      outstanding_reqs_d = outstanding_reqs_q - 1;
+    end
+  end
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      outstanding_reqs_q <= '0;
+    end else begin
+      outstanding_reqs_q <= outstanding_reqs_d;
+    end
+  end
+
+  `ASSERT(DontExceeedMaxReqs, req_i |-> outstanding_reqs_d <= MAX_REQS);
+`endif
+endmodule

PATCH_EOF
