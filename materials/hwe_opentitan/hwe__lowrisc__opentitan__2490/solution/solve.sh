#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv b/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
index b6016ced094ce..08f9942ba58d3 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
@@ -86,11 +86,10 @@ module flash_phy_rd import flash_phy_pkg::*; (
     assign dummy_data[i] = '0;
   end
 
-  // using prim arbiter tree since it supports per cycle arbitration instead of
-  // winner lock
   prim_arbiter_tree #(
     .N(NumBuf),
-    .Lock(0),
+    // disable request stability assertion
+    .EnReqStabA(0),
     .DW(2)
   ) i_valid_random (
     .clk_i,
diff --git a/hw/ip/prim/fpv/prim_arbiter_ppc_fpv.core b/hw/ip/prim/fpv/prim_arbiter_ppc_fpv.core
index 88e3f31618c7c..9fba5d08c0f16 100644
--- a/hw/ip/prim/fpv/prim_arbiter_ppc_fpv.core
+++ b/hw/ip/prim/fpv/prim_arbiter_ppc_fpv.core
@@ -8,10 +8,7 @@ filesets:
   files_formal:
     depend:
       - lowrisc:prim:all
-      # TODO: add more dependencies here if needed
     files:
-      - vip/prim_arbiter_ppc_assert_fpv.sv
-      - tb/prim_arbiter_ppc_bind_fpv.sv
       - tb/prim_arbiter_ppc_fpv.sv
     file_type: systemVerilogSource
 
diff --git a/hw/ip/prim/fpv/prim_arbiter_tree_fpv.core b/hw/ip/prim/fpv/prim_arbiter_tree_fpv.core
index 57dc41948cbdf..7c84d8d592159 100644
--- a/hw/ip/prim/fpv/prim_arbiter_tree_fpv.core
+++ b/hw/ip/prim/fpv/prim_arbiter_tree_fpv.core
@@ -8,10 +8,7 @@ filesets:
   files_formal:
     depend:
       - lowrisc:prim:all
-      # TODO: add more dependencies here if needed
     files:
-      - vip/prim_arbiter_tree_assert_fpv.sv
-      - tb/prim_arbiter_tree_bind_fpv.sv
       - tb/prim_arbiter_tree_fpv.sv
     file_type: systemVerilogSource
 
diff --git a/hw/ip/prim/fpv/vip/prim_arbiter_ppc_assert_fpv.sv b/hw/ip/prim/fpv/vip/prim_arbiter_ppc_assert_fpv.sv
deleted file mode 100644
index 2ae1ae78f061f..0000000000000
--- a/hw/ip/prim/fpv/vip/prim_arbiter_ppc_assert_fpv.sv
+++ /dev/null
@@ -1,47 +0,0 @@
-// Copyright lowRISC contributors.
-// Licensed under the Apache License, Version 2.0, see LICENSE for details.
-// SPDX-License-Identifier: Apache-2.0
-//
-// Assertions for prim_arbiter_ppc.
-// Intended to be used with a formal tool.
-
-`include "prim_assert.sv"
-
-module prim_arbiter_ppc_assert_fpv #(
-  parameter int unsigned N = 4,
-  parameter int unsigned DW = 32 
-) (
-  input  clk_i,
-  input  rst_ni,
-  input [N-1:0] req_i,
-  input [DW-1:0]data_i [N],
-  input logic[N-1:0] gnt_o,
-  input logic[$clog2(N)-1:0] idx_o,
-  input logic valid_o,
-  input logic[DW-1:0] data_o,
-  input  ready_i
-);
-
-  ///////////////////////////////
-  // Declarations & Parameters //
-  ///////////////////////////////
-
-  /////////////////
-  // Assumptions //
-  /////////////////
-
-  // `ASSUME(MyAssumption_M, ..., clk_i, !rst_ni)
-
-  ////////////////////////
-  // Forward Assertions //
-  ////////////////////////
-
-  // `ASSERT(MyFwdAssertion_A, ..., clk_i, !rst_ni)
-
-  /////////////////////////
-  // Backward Assertions //
-  /////////////////////////
-
-  // `ASSERT(MyBkwdAssertion_A, ..., clk_i, !rst_ni)
-
-endmodule : prim_arbiter_ppc_assert_fpv
diff --git a/hw/ip/prim/fpv/vip/prim_arbiter_tree_assert_fpv.sv b/hw/ip/prim/fpv/vip/prim_arbiter_tree_assert_fpv.sv
deleted file mode 100644
index 70210075dd3af..0000000000000
--- a/hw/ip/prim/fpv/vip/prim_arbiter_tree_assert_fpv.sv
+++ /dev/null
@@ -1,48 +0,0 @@
-// Copyright lowRISC contributors.
-// Licensed under the Apache License, Version 2.0, see LICENSE for details.
-// SPDX-License-Identifier: Apache-2.0
-//
-// Assertions for prim_arbiter_tree.
-// Intended to be used with a formal tool.
-
-`include "prim_assert.sv"
-
-module prim_arbiter_tree_assert_fpv #(
-  parameter int unsigned N = 4,
-  parameter int unsigned DW = 32,
-  parameter bit Lock = 1'b1 
-) (
-  input  clk_i,
-  input  rst_ni,
-  input [N-1:0] req_i,
-  input [DW-1:0]data_i [N],
-  input logic[N-1:0] gnt_o,
-  input logic[$clog2(N)-1:0] idx_o,
-  input logic valid_o,
-  input logic[DW-1:0] data_o,
-  input  ready_i
-);
-
-  ///////////////////////////////
-  // Declarations & Parameters //
-  ///////////////////////////////
-
-  /////////////////
-  // Assumptions //
-  /////////////////
-
-  // `ASSUME(MyAssumption_M, ..., clk_i, !rst_ni)
-
-  ////////////////////////
-  // Forward Assertions //
-  ////////////////////////
-
-  // `ASSERT(MyFwdAssertion_A, ..., clk_i, !rst_ni)
-
-  /////////////////////////
-  // Backward Assertions //
-  /////////////////////////
-
-  // `ASSERT(MyBkwdAssertion_A, ..., clk_i, !rst_ni)
-
-endmodule : prim_arbiter_tree_assert_fpv
diff --git a/hw/ip/prim/rtl/prim_arbiter_ppc.sv b/hw/ip/prim/rtl/prim_arbiter_ppc.sv
index 298f2b97a8997..9ec473f85c210 100644
--- a/hw/ip/prim/rtl/prim_arbiter_ppc.sv
+++ b/hw/ip/prim/rtl/prim_arbiter_ppc.sv
@@ -5,45 +5,51 @@
 // N:1 arbiter module
 //
 // Verilog parameter
-//   N:    Number of request ports
-//   DW:   Data width
+//   N:           Number of request ports
+//   DW:          Data width
+//   DataPort:    Set to 1 to enable the data port. Otherwise that port will be ignored.
+//   EnReqStabA:  Checks whether requests remain asserted until granted
 //
-// This is the original implementation of the arbiter which relies on parallel prefix
-// computing optimization to optimize the request / arbiter tree. Not all synthesis tools
-// may support this.
+// This is the original implementation of the arbiter which relies on parallel prefix computing
+// optimization to optimize the request / arbiter tree. Not all synthesis tools may support this.
 //
-// Note that the currently winning request is held if the data sink is not ready.
-// This behavior is required by some interconnect protocols (AXI, TL). Note that
-// this implies that an asserted request must stay asserted
-// until it has been granted. Note that for PPC, this option cannot
-// be disabled.
+// Note that the currently winning request is held if the data sink is not ready. This behavior is
+// required by some interconnect protocols (AXI, TL). The module contains an assertion that checks
+// this behavior.
+//
+// Also, this module contains a request stability assertion that checks that requests stay asserted
+// until they have been served. This assertion can be optionally disabled by setting EnReqStabA to
+// zero. This is a non-functional parameter and does not affect the designs behavior.
 //
 // See also: prim_arbiter_tree
 
 `include "prim_assert.sv"
 
 module prim_arbiter_ppc #(
-  parameter int unsigned N  = 4,
+  parameter int unsigned N  = 8,
   parameter int unsigned DW = 32,
 
   // Configurations
   // EnDataPort: {0, 1}, if 0, input data will be ignored
-  parameter int EnDataPort = 1,
+  parameter bit EnDataPort = 1,
+
+  // Non-functional parameter to switch on the request stability assertion
+  parameter bit EnReqStabA = 1,
 
   // Derived parameters
-  localparam int unsigned IdxW = $clog2(N)
+  localparam int IdxW = $clog2(N)
 ) (
   input clk_i,
   input rst_ni,
 
-  input        [ N-1:0]        req_i,
-  input        [DW-1:0]        data_i [N],
-  output logic [ N-1:0]        gnt_o,
-  output logic [IdxW-1:0]      idx_o,
+  input        [ N-1:0]    req_i,
+  input        [DW-1:0]    data_i [N],
+  output logic [ N-1:0]    gnt_o,
+  output logic [IdxW-1:0]  idx_o,
 
-  output logic          valid_o,
-  output logic [DW-1:0] data_o,
-  input                 ready_i
+  output logic             valid_o,
+  output logic [DW-1:0]    data_o,
+  input                    ready_i
 );
 
   `ASSERT_INIT(CheckNGreaterZero_A, N > 0)
@@ -118,20 +124,23 @@ module prim_arbiter_ppc #(
         end
       end
     end
-
-    ////////////////
-    // assertions //
-    ////////////////
-    // grant shall be higher index than prev. unless no higher requests exist
-    `ASSERT(RoundRobin_A, valid_o && ready_i && $past(ready_i) && $past(valid_o) &&
-        |(masked_req) |-> idx_o > $past(idx_o))
-
   end
 
   ////////////////
   // assertions //
   ////////////////
 
+  // KNOWN assertions on outputs, except for data as that may be partially X in simulation
+  // e.g. when used on a BUS
+  `ASSERT_KNOWN(ValidKnown_A, valid_o)
+  `ASSERT_KNOWN(GrantKnown_A, gnt_o)
+  `ASSERT_KNOWN(IdxKnown_A, idx_o)
+
+  // grant index shall be higher index than previous index, unless no higher requests exist.
+  `ASSERT(RoundRobin_A,
+      ##1 valid_o && ready_i && $past(ready_i) && $past(valid_o) &&
+      |(req_i & ~((N'(1) << $past(idx_o)+1) - 1)) |->
+      idx_o > $past(idx_o))
   // we can only grant one requestor at a time
   `ASSERT(CheckHotOne_A, $onehot0(gnt_o))
   // A grant implies that the sink is ready
@@ -148,27 +157,69 @@ module prim_arbiter_ppc #(
   `ASSERT(NoReadyValidNoGrant_A, !(ready_i || valid_o) |-> gnt_o == 0)
   // check index / grant correspond
   `ASSERT(IndexIsCorrect_A, ready_i && valid_o |-> gnt_o[idx_o] && req_i[idx_o])
+
+if (EnDataPort) begin: gen_data_port_assertion
   // data flow
   `ASSERT(DataFlow_A, ready_i && valid_o |-> data_o == data_i[idx_o])
-  // KNOWN assertions on outputs, except for data as that may be partially X in simulation
-  // e.g. when used on a BUS
-  `ASSERT_KNOWN(ValidKnown_A, valid_o)
-  `ASSERT_KNOWN(GrantKnown_A, gnt_o)
-  `ASSERT_KNOWN(IdxKnown_A, idx_o)
-
-`ifndef SYNTHESIS
-  // A grant implies a request
-  int unsigned k; // this is a symbolic variable
-  `ASSUME(KStable_M, ##1 $stable(k), clk_i, !rst_ni)
-  `ASSUME(KRange_M, k < N, clk_i, !rst_ni)
-  `ASSERT(GntImpliesReq_A, gnt_o[k] |-> req_i[k])
+end
 
+if (EnReqStabA) begin : gen_lock_assertion
   // requests must stay asserted until they have been granted
-  `ASSUME(ReqStaysHighUntilGranted_M, (|req_i) && !ready_i |=>
+  `ASSUME(ReqStaysHighUntilGranted0_M, (|req_i) && !ready_i |=>
       (req_i & $past(req_i)) == $past(req_i))
   // check that the arbitration decision is held if the sink is not ready
   `ASSERT(LockArbDecision_A, |req_i && !ready_i |=> idx_o == $past(idx_o))
+end
+
+// FPV-only assertions with symbolic variables
+`ifdef FPV_ON
+  // symbolic variables
+  int unsigned k;
+  bit ReadyIsStable;
+  bit ReqsAreStable;
+
+  // constraints for symbolic variables
+  `ASSUME(KStable_M, ##1 $stable(k))
+  `ASSUME(KRange_M, k < N)
+  // this is used enable checking for stable and unstable ready_i and req_i signals in the same run.
+  // the symbolic variables act like a switch that the solver can trun on and off.
+  `ASSUME(ReadyIsStable_M, ##1 $stable(ReadyIsStable))
+  `ASSUME(ReqsAreStable_M, ##1 $stable(ReqsAreStable))
+  `ASSUME(ReadyStable_M, ##1 !ReadyIsStable || $stable(ready_i))
+  `ASSUME(ReqsStable_M, ##1 !ReqsAreStable || $stable(req_i))
+
+  // A grant implies a request
+  `ASSERT(GntImpliesReq_A, gnt_o[k] |-> req_i[k])
 
+  // if request and ready are constantly held at 1, we should eventually get a grant
+  `ASSERT(NoStarvation_A,
+      ReqsAreStable && ReadyIsStable && ready_i && req_i[k] |->
+      strong(##[0:$] gnt_o[k]))
+
+  // if N requests are constantly asserted and ready is constant 1, each request must
+  // be granted exactly once over a time window of N cycles for the arbiter to be fair.
+  for (genvar n = 1; n <= N; n++) begin : gen_fairness
+    integer gnt_cnt;
+    `ASSERT(Fairness_A,
+        ReqsAreStable && ReadyIsStable && ready_i && req_i[k] &&
+        $countones(req_i) == n |->
+        ##n gnt_cnt == $past(gnt_cnt, n) + 1)
+
+    always_ff @(posedge clk_i or negedge rst_ni) begin : p_cnt
+      if (!rst_ni) begin
+        gnt_cnt <= 0;
+      end else begin
+        gnt_cnt <= gnt_cnt + gnt_o[k];
+      end
+    end
+  end
+
+  if (EnReqStabA) begin : gen_lock_assertion_fpv
+    // requests must stay asserted until they have been granted
+    `ASSUME(ReqStaysHighUntilGranted1_M, req_i[k] & !gnt_o[k] |=>
+        req_i[k], clk_i, !rst_ni)
+  end
 `endif
 
-endmodule
+endmodule : prim_arbiter_ppc
+
diff --git a/hw/ip/prim/rtl/prim_arbiter_tree.sv b/hw/ip/prim/rtl/prim_arbiter_tree.sv
index e0b4267947e8e..ca398055465d8 100644
--- a/hw/ip/prim/rtl/prim_arbiter_tree.sv
+++ b/hw/ip/prim/rtl/prim_arbiter_tree.sv
@@ -5,43 +5,58 @@
 // N:1 arbiter module
 //
 // Verilog parameter
-//   N:    Number of request ports
-//   DW:   Data width
-//   Lock: Lock arbiter decision when destination is not ready
+//   N:           Number of request ports
+//   DW:          Data width
+//   DataPort:    Set to 1 to enable the data port. Otherwise that port will be ignored.
+//   EnReqStabA:  Checks whether requests remain asserted until granted
 //
-// Hand optimized version which implements a binary tree to optimize
-// timing. In particular, arbitration decisions and data mux steering happen
-// simultaneously on the corresponding tree level, which leads to improved propagation
-// delay compared to a solution that arbitrates first, followed by a data mux selection.
+// This is a tree implementation of a round robin arbiter. It has the same behavior as the PPC
+// implementation in prim_arbiter_ppc, and also uses a prefix summing approach to determine the next
+// request to be granted. The main difference with respect to the PPC arbiter is that the leading 1
+// detection and the prefix summation are performed with a binary tree instead of a sequential loop.
+// Also, if the data port is enabled, the data is muxed based on the local arbitration decisions  at
+// each node of the arbiter tree. This means that the data can propagate through the tree
+// simultaneously with the requests, instead of waiting for the arbitration to determine the winner
+// index first. As a result, this design has a shorter critical path than other implementations,
+// leading to better ovberall timing.
 //
-// If Lock is turned on, the currently winning request is held if the
-// data sink is not ready. This behavior is required by some interconnect
-// protocols (AXI, TL), and hence it is turned on by default.
-// Note that this implies that an asserted request must stay asserted
-// until it has been granted.
+// Note that the currently winning request is held if the data sink is not ready. This behavior is
+// required by some interconnect protocols (AXI, TL). The module contains an assertion that checks
+// this behavior.
+//
+// Also, this module contains a request stability assertion that checks that requests stay asserted
+// until they have been served. This assertion can be optionally disabled by setting EnReqStabA to
+// zero. This is a non-functional parameter and does not affect the designs behavior.
 //
 // See also: prim_arbiter_ppc
 
 `include "prim_assert.sv"
 
 module prim_arbiter_tree #(
-  parameter int unsigned N  = 4,
-  parameter int unsigned DW = 32,
-  // holds the last arbiter decision in case the sink is not ready
-  // this should be enabled when used in AXI or TL protocols.
-  parameter bit Lock      = 1'b1
+  parameter int N   = 8,
+  parameter int DW  = 32,
+
+  // Configurations
+  // EnDataPort: {0, 1}, if 0, input data will be ignored
+  parameter bit EnDataPort = 1,
+
+  // Non-functional parameter to switch on the request stability assertion
+  parameter bit EnReqStabA = 1,
+
+  // Derived parameters
+  localparam int IdxW = $clog2(N)
 ) (
   input clk_i,
   input rst_ni,
 
-  input        [ N-1:0]        req_i,
-  input        [DW-1:0]        data_i [N],
-  output logic [ N-1:0]        gnt_o,
-  output logic [$clog2(N)-1:0] idx_o,
+  input        [ N-1:0]    req_i,
+  input        [DW-1:0]    data_i [N],
+  output logic [ N-1:0]    gnt_o,
+  output logic [IdxW-1:0]  idx_o,
 
-  output logic          valid_o,
-  output logic [DW-1:0] data_o,
-  input                 ready_i
+  output logic             valid_o,
+  output logic [DW-1:0]    data_o,
+  input                    ready_i
 );
 
   `ASSERT_INIT(CheckNGreaterZero_A, N > 0)
@@ -58,34 +73,16 @@ module prim_arbiter_tree #(
 
     // align to powers of 2 for simplicity
     // a full binary tree with N levels has 2**N + 2**N-1 nodes
-    localparam int unsigned NumLevels = $clog2(N);
-    logic [N-1:0]                             req;
-    logic [2**(NumLevels+1)-2:0]               req_tree;
-    logic [2**(NumLevels+1)-2:0]               gnt_tree;
-    logic [2**(NumLevels+1)-2:0][NumLevels-1:0] idx_tree;
-    logic [2**(NumLevels+1)-2:0][DW-1:0]       data_tree;
-    logic [NumLevels-1:0]                      rr_q;
-
-    // req_locked
-    if (Lock) begin : gen_lock
-      logic [N-1:0]        mask_d, mask_q;
-      // if the request cannot be served, we store the current request bits
-      // and apply it as a mask to the incoming requests in the next cycle.
-      assign mask_d = (valid_o && (!ready_i)) ? req : {N{1'b1}};
-      assign req    = mask_q & req_i;
-
-      always_ff @(posedge clk_i) begin : p_lock_regs
-        if (!rst_ni) begin
-          mask_q  <= {N{1'b1}};
-        end else begin
-          mask_q  <= mask_d;
-        end
-      end
-    end else begin : gen_no_lock
-      assign req = req_i;
-    end
+    logic [2**(IdxW+1)-2:0]           req_tree;
+    logic [2**(IdxW+1)-2:0]           prio_tree;
+    logic [2**(IdxW+1)-2:0]           rdy_tree;
+    logic [2**(IdxW+1)-2:0]           sel_tree;
+    logic [2**(IdxW+1)-2:0]           mask_tree;
+    logic [2**(IdxW+1)-2:0][IdxW-1:0] idx_tree;
+    logic [2**(IdxW+1)-2:0][DW-1:0]   data_tree;
+    logic [2**IdxW-1:0]               prio_mask_d, prio_mask_q;
 
-    for (genvar level = 0; level < NumLevels+1; level++) begin : gen_tree
+    for (genvar level = 0; level < IdxW+1; level++) begin : gen_tree
       //
       // level+1   C0   C1   <- "Base1" points to the first node on "level+1",
       //            \  /         these nodes are the children of the nodes one level below
@@ -97,89 +94,114 @@ module prim_arbiter_tree #(
       // C0 = 2**(level+1) - 1 + 2*offset     = Base1 + 2*offset
       // C1 = 2**(level+1) - 1 + 2*offset + 1 = Base1 + 2*offset + 1
       //
-      localparam int unsigned Base0 = (2**level)-1;
-      localparam int unsigned Base1 = (2**(level+1))-1;
+      localparam int Base0 = (2**level)-1;
+      localparam int Base1 = (2**(level+1))-1;
 
       for (genvar offset = 0; offset < 2**level; offset++) begin : gen_level
-        localparam int unsigned Pa = Base0 + offset;
-        localparam int unsigned C0 = Base1 + 2*offset;
-        localparam int unsigned C1 = Base1 + 2*offset + 1;
+        localparam int Pa = Base0 + offset;
+        localparam int C0 = Base1 + 2*offset;
+        localparam int C1 = Base1 + 2*offset + 1;
 
         // this assigns the gated interrupt source signals, their
         // corresponding IDs and priorities to the tree leafs
-        if (level == NumLevels) begin : gen_leafs
+        if (level == IdxW) begin : gen_leafs
           if (offset < N) begin : gen_assign
-            // forward path
-            assign req_tree[Pa]  = req[offset];
-            assign idx_tree[Pa]  = offset;
-            assign data_tree[Pa] = data_i[offset];
-            // backward (grant) path
-            assign gnt_o[offset] = gnt_tree[Pa];
+            // forward path (requests and data)
+            // all requests inputs are assigned to the request tree
+            assign req_tree[Pa]      = req_i[offset];
+            // we basically split the incoming request vector into two halves with the following
+            // priority assignment. the prio_mask_q register contains a prefix sum that has been
+            // computed using the last winning index, and hence masks out all requests at offsets
+            // lower or equal the previously granted index. hence, all higher indices are considered
+            // first in the arbitration tree nodes below, before considering the lower indices.
+            assign prio_tree[Pa]     = req_i[offset] & prio_mask_q[offset];
+            // input for the index muxes (used to compute the winner index)
+            assign idx_tree[Pa]      = offset;
+            // input for the data muxes
+            assign data_tree[Pa]     = data_i[offset];
+
+            // backward path (grants and prefix sum)
+            // grant if selected, ready and request asserted
+            assign gnt_o[offset]       = req_i[offset] & sel_tree[Pa] & ready_i;
+            // only update mask if there is a valid request
+            assign prio_mask_d[offset] = (|req_i) ?
+                                         mask_tree[Pa] | sel_tree[Pa] & ~ready_i :
+                                         prio_mask_q[offset];
           end else begin : gen_tie_off
             // forward path
             assign req_tree[Pa]  = '0;
             assign idx_tree[Pa]  = '0;
             assign data_tree[Pa] = '0;
+            assign prio_mask_d[offset] = '0;
           end
         // this creates the node assignments
         end else begin : gen_nodes
-          // NOTE: the code below has been written in this way in order to work
-          // around a synthesis issue in Vivado 2018.3 and 2019.2 where the whole
-          // module would be optimized away if these assign statements contained
-          // ternary statements to implement the muxes.
-          //
-          // TODO: rewrite these lines with ternary statmements onec the problem
-          // has been fixed in the tool.
-          //
-          // See also originating issue:
-          // https://github.com/lowRISC/opentitan/issues/1355
-          // Xilinx issue:
-          // https://forums.xilinx.com/t5/Synthesis/Simulation-Synthesis-Mismatch-with-Vivado-2018-3/m-p/1065923#M33849
-
-          // forward path
-          logic sel; // local helper variable
-          // this performs a (local) round robin arbitration using the associated rr counter bit
-          assign sel = ~req_tree[C0] | req_tree[C1] & rr_q[NumLevels-1-level];
-          // propagate requests
-          assign req_tree[Pa]  = req_tree[C0] | req_tree[C1];
-          // muxes
-          assign idx_tree[Pa]  = ({NumLevels{sel}}  & idx_tree[C1]) |
-                                 ({NumLevels{~sel}}  & idx_tree[C0]);
-          assign data_tree[Pa] = ({DW{sel}} & data_tree[C1])       |
-                                 ({DW{~sel}} & data_tree[C0]);
-          // backward (grant) path
-          assign gnt_tree[C0] = gnt_tree[Pa] & ~sel;
-          assign gnt_tree[C1] = gnt_tree[Pa] &  sel;
+          // local helper variable
+          logic sel;
+          always_comb begin : p_node
+            // forward path (requests and data)
+            // each node looks at its two children, and selects the one with higher priority
+            sel = ~req_tree[C0] | ~prio_tree[C0] & prio_tree[C1];
+            // propagate requests
+            req_tree[Pa]  = req_tree[C0] | req_tree[C1];
+            prio_tree[Pa] = prio_tree[C1] | prio_tree[C0];
+            // data and index muxes
+            idx_tree[Pa]  = (sel) ? idx_tree[C1]  : idx_tree[C0];
+            data_tree[Pa] = (sel) ? data_tree[C1] : data_tree[C0];
+
+            // backward path (grants and prefix sum)
+            // this propagates the selction index back and computes a hot one mask
+            sel_tree[C0] = sel_tree[Pa] & ~sel;
+            sel_tree[C1] = sel_tree[Pa] &  sel;
+            // this performs a prefix sum for masking the input requests in the next cycle
+            mask_tree[C0] = mask_tree[Pa];
+            mask_tree[C1] = mask_tree[Pa] | sel_tree[C0];
+          end
         end
       end : gen_level
     end : gen_tree
 
     // the results can be found at the tree root
+    if (EnDataPort) begin : gen_data_port
+      assign data_o      = data_tree[0];
+    end else begin : gen_no_dataport
+      logic [DW-1:0] unused_data [N];
+      assign unused_data = data_i;
+      assign data_o = '1;
+    end
+
     assign idx_o       = idx_tree[0];
-    assign data_o      = data_tree[0];
     assign valid_o     = req_tree[0];
-    // propagate the grant back to the requestors
-    assign gnt_tree[0] = valid_o & ready_i;
 
-    // this is the round robin counter
-    always_ff @(posedge clk_i or negedge rst_ni) begin : p_regs
+    // the select tree computes a hot one signal that indicates which request is currently selected
+    assign sel_tree[0] = 1'b1;
+    // the mask tree is basically a prefix sum of the hot one select signal computed above
+    assign mask_tree[0] = 1'b0;
+
+    always_ff @(posedge clk_i or negedge rst_ni) begin : p_mask_reg
       if (!rst_ni) begin
-        rr_q <= '0;
+        prio_mask_q <= '0;
       end else begin
-        if (gnt_tree[0] && (rr_q == N-1)) begin
-          rr_q <= '0;
-        end else if (gnt_tree[0]) begin
-          rr_q <= rr_q + 1'b1;
-        end
+        prio_mask_q <= prio_mask_d;
       end
     end
-
   end
 
   ////////////////
   // assertions //
   ////////////////
 
+  // KNOWN assertions on outputs, except for data as that may be partially X in simulation
+  // e.g. when used on a BUS
+  `ASSERT_KNOWN(ValidKnown_A, valid_o)
+  `ASSERT_KNOWN(GrantKnown_A, gnt_o)
+  `ASSERT_KNOWN(IdxKnown_A, idx_o)
+
+  // grant index shall be higher index than previous index, unless no higher requests exist.
+  `ASSERT(RoundRobin_A,
+      ##1 valid_o && ready_i && $past(ready_i) && $past(valid_o) &&
+      |(req_i & ~((N'(1) << $past(idx_o)+1) - 1)) |->
+      idx_o > $past(idx_o))
   // we can only grant one requestor at a time
   `ASSERT(CheckHotOne_A, $onehot0(gnt_o))
   // A grant implies that the sink is ready
@@ -196,29 +218,68 @@ module prim_arbiter_tree #(
   `ASSERT(NoReadyValidNoGrant_A, !(ready_i || valid_o) |-> gnt_o == 0)
   // check index / grant correspond
   `ASSERT(IndexIsCorrect_A, ready_i && valid_o |-> gnt_o[idx_o] && req_i[idx_o])
+
+if (EnDataPort) begin: gen_data_port_assertion
   // data flow
   `ASSERT(DataFlow_A, ready_i && valid_o |-> data_o == data_i[idx_o])
-  // KNOWN assertions on outputs, except for data as that may be partially X in simulation
-  // e.g. when used on a BUS
-  `ASSERT_KNOWN(ValidKnown_A, valid_o)
-  `ASSERT_KNOWN(GrantKnown_A, gnt_o)
-  `ASSERT_KNOWN(IdxKnown_A, idx_o)
+end
+
+if (EnReqStabA) begin : gen_lock_assertion
+  // requests must stay asserted until they have been granted
+  `ASSUME(ReqStaysHighUntilGranted0_M, (|req_i) && !ready_i |=>
+      (req_i & $past(req_i)) == $past(req_i))
+  // check that the arbitration decision is held if the sink is not ready
+  `ASSERT(LockArbDecision_A, |req_i && !ready_i |=> idx_o == $past(idx_o))
+end
+
+// FPV-only assertions with symbolic variables
+`ifdef FPV_ON
+  // symbolic variables
+  int unsigned k;
+  bit ReadyIsStable;
+  bit ReqsAreStable;
+
+  // constraints for symbolic variables
+  `ASSUME(KStable_M, ##1 $stable(k))
+  `ASSUME(KRange_M, k < N)
+  // this is used enable checking for stable and unstable ready_i and req_i signals in the same run.
+  // the symbolic variables act like a switch that the solver can trun on and off.
+  `ASSUME(ReadyIsStable_M, ##1 $stable(ReadyIsStable))
+  `ASSUME(ReqsAreStable_M, ##1 $stable(ReqsAreStable))
+  `ASSUME(ReadyStable_M, ##1 !ReadyIsStable || $stable(ready_i))
+  `ASSUME(ReqsStable_M, ##1 !ReqsAreStable || $stable(req_i))
 
-`ifndef SYNTHESIS
   // A grant implies a request
-  int unsigned k; // this is a symbolic variable
-  `ASSUME(KStable_M, ##1 $stable(k), clk_i, !rst_ni)
-  `ASSUME(KRange_M, k < N, clk_i, !rst_ni)
   `ASSERT(GntImpliesReq_A, gnt_o[k] |-> req_i[k])
 
-  if (Lock) begin : gen_lock_assertion
-    // requests must stay asserted until they have been granted
-    `ASSUME(ReqStaysHighUntilGranted_M, (|req_i) && !ready_i |=>
-        (req_i & $past(req_i)) == $past(req_i), clk_i, !rst_ni)
-    // check that the arbitration decision is held if the sink is not ready
-    `ASSERT(LockArbDecision_A, |req_i && !ready_i |=> idx_o == $past(idx_o))
+  // if request and ready are constantly held at 1, we should eventually get a grant
+  `ASSERT(NoStarvation_A,
+      ReqsAreStable && ReadyIsStable && ready_i && req_i[k] |->
+      strong(##[0:$] gnt_o[k]))
+
+  // if N requests are constantly asserted and ready is constant 1, each request must
+  // be granted exactly once over a time window of N cycles for the arbiter to be fair.
+  for (genvar n = 1; n <= N; n++) begin : gen_fairness
+    integer gnt_cnt;
+    `ASSERT(Fairness_A,
+        ReqsAreStable && ReadyIsStable && ready_i && req_i[k] &&
+        $countones(req_i) == n |->
+        ##n gnt_cnt == $past(gnt_cnt, n) + 1)
+
+    always_ff @(posedge clk_i or negedge rst_ni) begin : p_cnt
+      if (!rst_ni) begin
+        gnt_cnt <= 0;
+      end else begin
+        gnt_cnt <= gnt_cnt + gnt_o[k];
+      end
+    end
   end
 
+  if (EnReqStabA) begin : gen_lock_assertion_fpv
+    // requests must stay asserted until they have been granted
+    `ASSUME(ReqStaysHighUntilGranted1_M, req_i[k] & !gnt_o[k] |=>
+        req_i[k], clk_i, !rst_ni)
+  end
 `endif
 
-endmodule
+endmodule : prim_arbiter_tree
diff --git a/hw/ip/prim/rtl/prim_sram_arbiter.sv b/hw/ip/prim/rtl/prim_sram_arbiter.sv
index 9a5d7948f53df..4ba0ebba2c5c3 100644
--- a/hw/ip/prim/rtl/prim_sram_arbiter.sv
+++ b/hw/ip/prim/rtl/prim_sram_arbiter.sv
@@ -76,7 +76,7 @@ module prim_sram_arbiter #(
       .ready_i ( 1'b1        )
     );
   end else if (ArbiterImpl == "BINTREE") begin : gen_tree_arb
-    prim_arbiter_arb #(
+    prim_arbiter_tree #(
       .N (N),
       .DW(ARB_DW)
     ) u_reqarb (

PATCH_EOF
