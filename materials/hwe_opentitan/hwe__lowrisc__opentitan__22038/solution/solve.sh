#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
index d35944fdd4a05..18b6a5d1298bc 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
@@ -212,7 +212,8 @@ module lc_ctrl
   logic req_ready;
   assign req_ready = dmi_req_ready & dmi_resp_ready;
   dmi_jtag #(
-    .IdcodeValue(IdcodeValue)
+    .IdcodeValue(IdcodeValue),
+    .NumDmiWordAbits(7)
   ) u_dmi_jtag (
     .clk_i,
     .rst_ni,
@@ -264,6 +265,7 @@ module lc_ctrl
   // These signals are unused
   logic unused_tap_tl_d2h;
   assign unused_tap_tl_d2h = ^{
+    dmi_req.addr[31:30],
     tap_tl_d2h.d_opcode,
     tap_tl_d2h.d_param,
     tap_tl_d2h.d_size,
diff --git a/hw/ip/rv_dm/data/rv_dm.hjson b/hw/ip/rv_dm/data/rv_dm.hjson
index 87bdc3a15d1e8..f30a3dbfa51da 100644
--- a/hw/ip/rv_dm/data/rv_dm.hjson
+++ b/hw/ip/rv_dm/data/rv_dm.hjson
@@ -21,7 +21,10 @@
   design_stage:       "D2S",
   verification_stage: "V1",
   clocking: [
-    {clock: "clk_i", reset: "rst_ni"}
+    {clock: "clk_i", reset: "rst_ni", primary: true},
+    // Ideally, this is the processor clock and reset.
+    // Note that only the reset input is used here for NDM reset request tracking.
+    {clock: "clk_lc_i", reset: "rst_lc_ni"}
   ]
   bus_interfaces: [
     { protocol: "tlul", direction: "host",   name: "sba" }
@@ -55,6 +58,18 @@
     }
   ],
   inter_signal_list: [
+    {
+      package: "rv_dm_pkg"
+      struct:  "next_dm_addr"
+      type:    "uni"
+      name:    "next_dm_addr"
+      act:     "rcv"
+      default: "'0"
+      desc:    '''
+               32bit word address of the next debug module.
+               Set to 0x0 if this is the last debug module in the chain.
+               '''
+    },
     { struct:  "jtag",
       type:    "req_rsp",
       name:    "jtag",
diff --git a/hw/ip/rv_dm/doc/interfaces.md b/hw/ip/rv_dm/doc/interfaces.md
index a82530b985330..919ff010f071a 100644
--- a/hw/ip/rv_dm/doc/interfaces.md
+++ b/hw/ip/rv_dm/doc/interfaces.md
@@ -7,7 +7,7 @@ All hardware interfaces of the debug system are documented in the [PULP RISC-V D
 <!-- BEGIN CMDGEN util/regtool.py --interfaces ./hw/ip/rv_dm/data/rv_dm.hjson -->
 Referring to the [Comportable guideline for peripheral device functionality](https://opentitan.org/book/doc/contributing/hw/comportability), the module **`rv_dm`** has the following hardware interfaces defined
 - Primary Clock: **`clk_i`**
-- Other Clocks: *none*
+- Other Clocks: **`clk_lc_i`**
 - Bus Device Interfaces (TL-UL): **`regs_tl_d`**, **`mem_tl_d`**
 - Bus Host Interfaces (TL-UL): **`sba_tl_h`**
 - Peripheral Pins for Chip IO: *none*
@@ -17,6 +17,7 @@ Referring to the [Comportable guideline for peripheral device functionality](htt
 
 | Port Name                | Package::Struct                    | Type    | Act   |   Width | Description                                                                                                                                                                                                                                                                         |
 |:-------------------------|:-----------------------------------|:--------|:------|--------:|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
+| next_dm_addr             | rv_dm_pkg::next_dm_addr            | uni     | rcv   |       1 | 32bit word address of the next debug module. Set to 0x0 if this is the last debug module in the chain.                                                                                                                                                                              |
 | jtag                     | jtag_pkg::jtag                     | req_rsp | rsp   |       1 | JTAG signals for the RISC-V TAP.                                                                                                                                                                                                                                                    |
 | lc_hw_debug_en           | lc_ctrl_pkg::lc_tx                 | uni     | rcv   |       1 | Multibit life cycle hardware debug enable signal coming from life cycle controller, asserted when the hardware debug mechanisms are enabled in the system.                                                                                                                          |
 | lc_dft_en                | lc_ctrl_pkg::lc_tx                 | uni     | rcv   |       1 | Multibit life cycle hardware debug enable signal coming from life cycle controller, asserted when the DFT mechanisms are enabled in the system.                                                                                                                                     |
diff --git a/hw/ip/rv_dm/lint/rv_dm.waiver b/hw/ip/rv_dm/lint/rv_dm.waiver
index 6c074b323dece..a87a791c18b61 100644
--- a/hw/ip/rv_dm/lint/rv_dm.waiver
+++ b/hw/ip/rv_dm/lint/rv_dm.waiver
@@ -32,8 +32,11 @@ waive -rules RESET_MUX -location {rv_dm.sv} \
       -msg {Asynchronous reset 'dmi_rst_n' is driven by a multiplexer here, used as a reset 'rst_ni' at} \
       -comment "This is needed such that the reset can be properly controlled during scanmode.."
 waive -rules RESET_USE -location {rv_dm.sv} \
-      -msg {'rst_ni' is connected to 'dmi_jtag' port 'rst_ni', and used as an asynchronous reset or set at rv_dm_regs_reg_top} \
-      -comment "This message arises since due to reset synchronization inside the dmi_jtag module."
+      -msg {'rst_ni' is connected to 'dmi_jtag' port 'rst_ni', and used as an asynchronous reset or set} \
+      -comment "This message arises due to reset synchronization inside the dmi_jtag module."
+waive -rules {INPUT_NOT_READ HIER_BRANCH_NOT_READ} -location {rv_dm.sv} \
+      -regexp {'clk_lc_i' is not read from in module} \
+      -comment "This clock input is left unconnected. It is only needed so that the topgen tooling correctly connects the lc clock/reset pair."
 
 # dmi_jtag_tap
 waive -rules CLOCK_MUX -location {dmi_jtag_tap.sv} -regexp {Clock '.*tck_n' is driven by a multiplexer here, used as a clock at dmi_jtag_tap.sv} \
diff --git a/hw/ip/rv_dm/rtl/rv_dm.sv b/hw/ip/rv_dm/rtl/rv_dm.sv
index a9530bf887a15..30af79e1247a1 100644
--- a/hw/ip/rv_dm/rtl/rv_dm.sv
+++ b/hw/ip/rv_dm/rtl/rv_dm.sv
@@ -19,8 +19,13 @@ module rv_dm
   parameter logic [31:0]          IdcodeValue  = 32'h 0000_0001
 ) (
   input  logic                clk_i,       // clock
+  input  logic                clk_lc_i,    // only declared here so that the topgen
+                                           // tooling connects the correct clk/rst domains.
   input  logic                rst_ni,      // asynchronous reset active low, connect PoR
                                            // here, not the system reset
+  input  logic                rst_lc_ni,  // asynchronous reset active low, connect the lc
+                                           // reset here. this is only used for NDM reset tracking.
+  input  logic [31:0]         next_dm_addr_i, // static word address of the next debug module.
   // SEC_CM: LC_HW_DEBUG_EN.INTERSIG.MUBI
   // HW Debug lifecycle enable signal (live version from the life cycle controller)
   input  lc_ctrl_pkg::lc_tx_t lc_hw_debug_en_i,
@@ -268,16 +273,80 @@ module rv_dm
   logic dmi_rsp_valid, dmi_rsp_ready;
   logic dmi_rst_n;
 
+  logic dmi_en;
+  // SEC_CM: DM_EN.CTRL.LC_GATED
+  assign dmi_en = lc_tx_test_true_strict(pinmux_hw_debug_en[PmEnDmiReq]);
+
+  ////////////////////////
+  // NDM Reset Tracking //
+  ////////////////////////
+
   logic reset_req_en;
-  logic ndmreset_req;
+  logic ndmreset_req, ndmreset_ack;
   logic ndmreset_req_qual;
   // SEC_CM: DM_EN.CTRL.LC_GATED
   assign reset_req_en = lc_tx_test_true_strict(lc_hw_debug_en_gated[LcEnResetReq]);
   assign ndmreset_req_o = ndmreset_req_qual & reset_req_en;
 
-  logic dmi_en;
-  // SEC_CM: DM_EN.CTRL.LC_GATED
-  assign dmi_en = lc_tx_test_true_strict(pinmux_hw_debug_en[PmEnDmiReq]);
+  // Sample the processor reset to detect lc reset assertion.
+  logic lc_rst_asserted_async;
+  prim_flop_2sync #(
+    .Width(1),
+    .ResetValue(1) // Resets to 1 to indicate assertion.
+  ) u_prim_flop_2sync_lc_rst_assert (
+    .clk_i, // Use RV_DM clock
+    .rst_ni(rst_lc_ni), // Use LC reset here that resets the entire system except the RV_DM.
+    .d_i(1'b0), // Set to 0 to indicate deassertion.
+    .q_o(lc_rst_asserted_async)
+  );
+
+  // Note that the output of the above flops can be metastable at reset assertion, since the reset
+  // signal is coming from a different clock domain and has not been synchronized with clk_i.
+  logic lc_rst_asserted;
+  prim_flop_2sync #(
+    .Width(1)
+  ) u_prim_flop_2sync_lc_rst_sync (
+    .clk_i,
+    .rst_ni,
+    .d_i(lc_rst_asserted_async),
+    .q_o(lc_rst_asserted)
+  );
+
+  // The acknowledgement pulse sets the dmstatus.allhavereset / dmstatus.anyhavereset registers in
+  // RV_DM. It should only be asserted once an NDM reset request has been fully completed.
+  logic ndmreset_pending_q;
+  logic lc_rst_pending_q;
+  always_ff @(posedge clk_i or negedge rst_ni) begin : p_ndm_reset
+    if (!rst_ni) begin
+      ndmreset_pending_q <= 1'b0;
+      lc_rst_pending_q <= 1'b0;
+    end else begin
+      // Only set this if there was no previous pending NDM request.
+      if (ndmreset_req && !ndmreset_pending_q) begin
+        ndmreset_pending_q <= 1'b1;
+      end else if (ndmreset_ack && ndmreset_pending_q) begin
+        ndmreset_pending_q <= 1'b0;
+      end
+      // We only track lc resets that are asserted during an active ndm reset request..
+      if (ndmreset_pending_q && lc_rst_asserted) begin
+        lc_rst_pending_q <= 1'b1;
+      end else if (ndmreset_ack && lc_rst_pending_q) begin
+        lc_rst_pending_q <= 1'b0;
+      end
+    end
+  end
+
+  // In order to ACK the following conditions must be met
+  // 1) an NDM reset request was asserted and is pending
+  // 2) a lc reset was asserted after the NDM reset request
+  // 3) the NDM reset request was deasserted
+  // 4) the NDM lc request was deasserted
+  // 5) the debug module has been ungated for operation (depending on LC state, OTP config and CSR)
+  assign ndmreset_ack = ndmreset_pending_q &&
+                        lc_rst_pending_q &&
+                        !ndmreset_req &&
+                        !lc_rst_asserted &&
+                        reset_req_en;
 
   /////////////////////////////////////////
   // System Bus Access Port (TL-UL Host) //
@@ -402,7 +471,8 @@ module rv_dm
 
   // JTAG TAP
   dmi_jtag #(
-    .IdcodeValue    (IdcodeValue)
+    .IdcodeValue    (IdcodeValue),
+    .NumDmiWordAbits(7)
   ) dap (
     .clk_i            (clk_i),
     .rst_ni           (rst_ni),
@@ -497,8 +567,10 @@ module rv_dm
   ) u_dm_top (
     .clk_i,
     .rst_ni,
+    .next_dm_addr_i,
     .testmode_i            (testmode              ),
     .ndmreset_o            (ndmreset_req          ),
+    .ndmreset_ack_i        (ndmreset_ack          ),
     .dmactive_o,
     .debug_req_o           (debug_req             ),
     .unavailable_i,
diff --git a/hw/ip/rv_dm/rtl/rv_dm_pkg.sv b/hw/ip/rv_dm/rtl/rv_dm_pkg.sv
new file mode 100644
index 0000000000000..d9b118e6c8dcb
--- /dev/null
+++ b/hw/ip/rv_dm/rtl/rv_dm_pkg.sv
@@ -0,0 +1,12 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+//
+
+package rv_dm_pkg;
+
+  typedef logic [31:0] next_dm_addr_t;
+
+  parameter next_dm_addr_t NEXT_DM_ADDR_DEFAULT = '0;
+
+endpackage : rv_dm_pkg
diff --git a/hw/ip/rv_dm/rv_dm.core b/hw/ip/rv_dm/rv_dm.core
index 8de56a02b8c46..69f92f99a4e64 100644
--- a/hw/ip/rv_dm/rv_dm.core
+++ b/hw/ip/rv_dm/rv_dm.core
@@ -20,6 +20,7 @@ filesets:
     files:
       - rtl/rv_dm_reg_pkg.sv
       - rtl/rv_dm_regs_reg_top.sv
+      - rtl/rv_dm_pkg.sv
       - rtl/rv_dm.sv
     file_type: systemVerilogSource
 
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 3460c440fc74f..eeb8885ed79d1 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -5166,6 +5166,7 @@
       clock_srcs:
       {
         clk_i: main
+        clk_lc_i: main
       }
       clock_group: infra
       reset_connections:
@@ -5175,6 +5176,11 @@
           name: sys
           domain: "0"
         }
+        rst_lc_ni:
+        {
+          name: lc
+          domain: "0"
+        }
       }
       param_decl:
       {
@@ -5188,6 +5194,7 @@
       clock_connections:
       {
         clk_i: clkmgr_aon_clocks.clk_main_infra
+        clk_lc_i: clkmgr_aon_clocks.clk_main_infra
       }
       domain:
       [
@@ -5207,6 +5214,22 @@
       ]
       inter_signal_list:
       [
+        {
+          name: next_dm_addr
+          desc:
+            '''
+            32bit word address of the next debug module.
+            Set to 0x0 if this is the last debug module in the chain.
+            '''
+          struct: next_dm_addr
+          package: rv_dm_pkg
+          type: uni
+          act: rcv
+          width: 1
+          default: "'0"
+          inst_name: rv_dm
+          index: -1
+        }
         {
           name: jtag
           desc: JTAG signals for the RISC-V TAP.
@@ -18670,6 +18693,22 @@
         top_signame: flash_ctrl_mem_tl
         index: -1
       }
+      {
+        name: next_dm_addr
+        desc:
+          '''
+          32bit word address of the next debug module.
+          Set to 0x0 if this is the last debug module in the chain.
+          '''
+        struct: next_dm_addr
+        package: rv_dm_pkg
+        type: uni
+        act: rcv
+        width: 1
+        default: "'0"
+        inst_name: rv_dm
+        index: -1
+      }
       {
         name: jtag
         desc: JTAG signals for the RISC-V TAP.
diff --git a/hw/top_earlgrey/data/top_earlgrey.hjson b/hw/top_earlgrey/data/top_earlgrey.hjson
index 74856d84b9760..b1b4deccd110f 100644
--- a/hw/top_earlgrey/data/top_earlgrey.hjson
+++ b/hw/top_earlgrey/data/top_earlgrey.hjson
@@ -620,9 +620,9 @@
     },
     { name: "rv_dm",
       type: "rv_dm",
-      clock_srcs: {clk_i: "main"},
+      clock_srcs: {clk_i: "main", clk_lc_i: "main"},
       clock_group: "infra",
-      reset_connections: {rst_ni: "sys"},
+      reset_connections: {rst_ni: "sys", rst_lc_ni: "lc"},
       param_decl: {
         IdcodeValue: "jtag_id_pkg::RV_DM_JTAG_IDCODE",
       },
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index 60973250c44af..4aa9dfe39f653 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -2153,6 +2153,7 @@ module top_earlgrey #(
       .alert_rx_i  ( alert_rx[40:40] ),
 
       // Inter-module signals
+      .next_dm_addr_i('0),
       .jtag_i(pinmux_aon_rv_jtag_req),
       .jtag_o(pinmux_aon_rv_jtag_rsp),
       .lc_hw_debug_en_i(lc_ctrl_lc_hw_debug_en),
@@ -2174,7 +2175,9 @@ module top_earlgrey #(
 
       // Clock and reset connections
       .clk_i (clkmgr_aon_clocks.clk_main_infra),
-      .rst_ni (rstmgr_aon_resets.rst_sys_n[rstmgr_pkg::Domain0Sel])
+      .clk_lc_i (clkmgr_aon_clocks.clk_main_infra),
+      .rst_ni (rstmgr_aon_resets.rst_sys_n[rstmgr_pkg::Domain0Sel]),
+      .rst_lc_ni (rstmgr_aon_resets.rst_lc_n[rstmgr_pkg::Domain0Sel])
   );
   rv_plic #(
     .AlertAsyncOn(alert_handler_reg_pkg::AsyncOn[41:41])
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0001-Fix-lint-errors.patch b/hw/vendor/patches/pulp_riscv_dbg/0001-Fix-lint-errors.patch
index 6dae46ef8eeec..b9a6794861298 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0001-Fix-lint-errors.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0001-Fix-lint-errors.patch
@@ -1,15 +1,32 @@
-From e0f9a11ece9c212d5d59183cb4263af415e0ea23 Mon Sep 17 00:00:00 2001
+From 144819373e52cbc15ecb19cf11b374be41a26016 Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Tue, 25 Oct 2022 18:28:07 -0700
-Subject: [PATCH 1/3] Fix lint errors
+Subject: [PATCH 1/7] Fix lint errors
 
 Signed-off-by: Michael Schaffner <msf@google.com>
 
 diff --git a/src/dm_mem.sv b/src/dm_mem.sv
-index b14b390..5b2c556 100755
+index 9ff3c86..62cdf02 100755
 --- a/src/dm_mem.sv
 +++ b/src/dm_mem.sv
-@@ -265,12 +265,13 @@ module dm_mem #(
+@@ -82,7 +82,15 @@ module dm_mem #(
+   localparam logic [DbgAddressBits-1:0] ResumingAddr  = 'h110;
+   localparam logic [DbgAddressBits-1:0] ExceptionAddr = 'h118;
+ 
+-  logic [dm::ProgBufSize/2-1:0][63:0]   progbuf;
++  localparam logic [DbgAddressBits-1:0] RomBaseAddr   = dm::HaltAddress;
++  // The size is arbitrarily set to 0x800, so as to make the dm_space exactly 0x900 long. This is
++  // more than eough to cover the 19 x 64bit = 0x98 bytes currenty allocated in the debug ROM.
++  localparam logic [DbgAddressBits-1:0] RomEndAddr    = dm::HaltAddress + 'h7FF;
++  // Prog buff size after repacking the 32bit array into a 64bit array.
++  localparam int unsigned ProgBuf64Size = dm::ProgBufSize / 2;
++  localparam int unsigned ProgBuf64AddrSize = $clog2(ProgBuf64Size);
++
++  logic [ProgBuf64Size-1:0][63:0] progbuf;
+   logic [7:0][63:0]   abstract_cmd;
+   logic [NrHarts-1:0] halted_d, halted_q;
+   logic [NrHarts-1:0] resuming_d, resuming_q;
+@@ -265,12 +273,13 @@ module dm_mem #(
            // core can write data registers
            [DataBaseAddr:DataEndAddr]: begin
              data_valid_o = 1'b1;
@@ -26,7 +43,7 @@ index b14b390..5b2c556 100755
                          data_bits[dc+1][(i-4)*8+:8] = wdata_i[i*8+:8];
                        end
                      end else begin // for lower 32bit data write
-@@ -310,8 +311,11 @@ module dm_mem #(
+@@ -310,14 +319,17 @@ module dm_mem #(
  
            [DataBaseAddr:DataEndAddr]: begin
              rdata_d = {
@@ -40,8 +57,16 @@ index b14b390..5b2c556 100755
                        };
            end
  
+           [ProgBufBaseAddr:ProgBufEndAddr]: begin
+-            rdata_d = progbuf[$clog2(dm::ProgBufSize)'(addr_i[DbgAddressBits-1:3] -
+-                          ProgBufBaseAddr[DbgAddressBits-1:3])];
++            rdata_d = progbuf[ProgBuf64AddrSize'(addr_i[DbgAddressBits-1:3] -
++                                                 ProgBufBaseAddr[DbgAddressBits-1:3])];
+           end
+ 
+           // two slots for abstract command
 diff --git a/src/dmi_jtag.sv b/src/dmi_jtag.sv
-index e897bf5..6be89a6 100644
+index 577c3fd..24edad0 100644
 --- a/src/dmi_jtag.sv
 +++ b/src/dmi_jtag.sv
 @@ -58,6 +58,7 @@ module dmi_jtag #(
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0002-Add-access-error-signal-to-dm_mem.patch b/hw/vendor/patches/pulp_riscv_dbg/0002-Add-access-error-signal-to-dm_mem.patch
index 76a3aa040bdc4..74346e20d2bde 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0002-Add-access-error-signal-to-dm_mem.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0002-Add-access-error-signal-to-dm_mem.patch
@@ -1,12 +1,12 @@
-From 107fe81668549a470caccc46aad1d74c1647042c Mon Sep 17 00:00:00 2001
+From d2fe1d8aa26b8d6c03ada39962bdf779d0c43efd Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Tue, 25 Oct 2022 19:38:49 -0700
-Subject: [PATCH 2/3] Add access error signal to dm_mem
+Subject: [PATCH 2/7] Add access error signal to dm_mem
 
 Signed-off-by: Michael Schaffner <msf@google.com>
 
 diff --git a/src/dm_mem.sv b/src/dm_mem.sv
-index 5b2c556..cc0cc69 100755
+index 62cdf02..f7a5f7d 100755
 --- a/src/dm_mem.sv
 +++ b/src/dm_mem.sv
 @@ -20,7 +20,8 @@ module dm_mem #(
@@ -31,19 +31,7 @@ index 5b2c556..cc0cc69 100755
  );
    localparam int unsigned DbgAddressBits = 12;
    localparam int unsigned HartSelLen     = (NrHarts == 1) ? 1 : $clog2(NrHarts);
-@@ -82,6 +84,11 @@ module dm_mem #(
-   localparam logic [DbgAddressBits-1:0] ResumingAddr  = 'h110;
-   localparam logic [DbgAddressBits-1:0] ExceptionAddr = 'h118;
- 
-+  localparam logic [DbgAddressBits-1:0] RomBaseAddr   = dm::HaltAddress;
-+  // The size is arbitrarily set to 0x800, so as to make the dm_space exactly 0x900 long. This is
-+  // more than eough to cover the 19 x 64bit = 0x98 bytes currenty allocated in the debug ROM.
-+  localparam logic [DbgAddressBits-1:0] RomEndAddr    = dm::HaltAddress + 'h7FF;
-+
-   logic [dm::ProgBufSize/2-1:0][63:0]   progbuf;
-   logic [7:0][63:0]   abstract_cmd;
-   logic [NrHarts-1:0] halted_d, halted_q;
-@@ -231,6 +238,7 @@ module dm_mem #(
+@@ -239,6 +241,7 @@ module dm_mem #(
      rdata_d        = rdata_q;
      data_bits      = data_i;
      rdata          = '0;
@@ -51,7 +39,7 @@ index 5b2c556..cc0cc69 100755
  
      // write data in csr register
      data_valid_o   = 1'b0;
-@@ -282,7 +290,7 @@ module dm_mem #(
+@@ -290,7 +293,7 @@ module dm_mem #(
                end
              end
            end
@@ -60,7 +48,7 @@ index 5b2c556..cc0cc69 100755
          endcase
  
        // this is a read
-@@ -339,6 +347,11 @@ module dm_mem #(
+@@ -347,6 +350,11 @@ module dm_mem #(
              end
              rdata_d = rdata;
            end
@@ -72,7 +60,7 @@ index 5b2c556..cc0cc69 100755
            default: ;
          endcase
        end
-@@ -353,6 +366,54 @@ module dm_mem #(
+@@ -361,6 +369,54 @@ module dm_mem #(
      data_o = data_bits;
    end
  
@@ -127,7 +115,7 @@ index 5b2c556..cc0cc69 100755
    always_comb begin : p_abstract_cmd_rom
      // this abstract command is currently unsupported
      unsupported_command = 1'b0;
-@@ -517,10 +578,6 @@ module dm_mem #(
+@@ -527,10 +583,6 @@ module dm_mem #(
      );
    end
  
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0003-Use-lowrisc-instead-of-PULP-primitives.patch b/hw/vendor/patches/pulp_riscv_dbg/0003-Use-lowrisc-instead-of-PULP-primitives.patch
index 6bcb36edfc7b4..f949eb1ebd02a 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0003-Use-lowrisc-instead-of-PULP-primitives.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0003-Use-lowrisc-instead-of-PULP-primitives.patch
@@ -1,7 +1,7 @@
-From 51db2dfa1d52ea995f244fba457a101215381382 Mon Sep 17 00:00:00 2001
+From 9323ea206e15381283e67a780aac8ffbb5a5d19b Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Tue, 25 Oct 2022 18:27:27 -0700
-Subject: [PATCH 3/3] Use lowrisc instead of PULP primitives
+Subject: [PATCH 3/7] Use lowrisc instead of PULP primitives
 
 Signed-off-by: Michael Schaffner <msf@google.com>
 
@@ -235,7 +235,7 @@ index f9d66fd..ef9e57c 100644
  
  endmodule : dmi_cdc
 diff --git a/src/dmi_jtag.sv b/src/dmi_jtag.sv
-index 6be89a6..a7e5bff 100644
+index 24edad0..f8b8483 100644
 --- a/src/dmi_jtag.sv
 +++ b/src/dmi_jtag.sv
 @@ -22,9 +22,10 @@ module dmi_jtag #(
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0004-Extend-DMI-address-width.patch b/hw/vendor/patches/pulp_riscv_dbg/0004-Extend-DMI-address-width.patch
new file mode 100644
index 0000000000000..5c1658e068033
--- /dev/null
+++ b/hw/vendor/patches/pulp_riscv_dbg/0004-Extend-DMI-address-width.patch
@@ -0,0 +1,97 @@
+From c1d7ebe40689eced35ae6b8cc2f1431f6ce42e51 Mon Sep 17 00:00:00 2001
+From: Michael Schaffner <msf@opentitan.org>
+Date: Thu, 17 Aug 2023 10:30:17 -0700
+Subject: [PATCH 4/7] Extend DMI address width
+
+Make the DMI interface address 32bits so that larger
+address ranges can be supported (e.g. to take advantage
+of a TL-UL to DMI bridge).
+
+The effective number of address bits is made configurable
+in the TAP so that this can be determined based on
+the specific integration.
+
+Signed-off-by: Michael Schaffner <msf@opentitan.org>
+
+diff --git a/src/dm_csrs.sv b/src/dm_csrs.sv
+index 259f3fc..b899b17 100644
+--- a/src/dm_csrs.sv
++++ b/src/dm_csrs.sv
+@@ -87,7 +87,6 @@ module dm_csrs #(
+   dm::dtm_op_e dtm_op;
+   assign dtm_op = dm::dtm_op_e'(dmi_req_i.op);
+ 
+-
+   localparam dm::dm_csr_e DataEnd = dm::dm_csr_e'(dm::Data0 + {4'h0, dm::DataCount} - 8'h1);
+   localparam dm::dm_csr_e ProgBufEnd = dm::dm_csr_e'(dm::ProgBuf0 + {4'h0, dm::ProgBufSize} - 8'h1);
+ 
+@@ -212,6 +211,9 @@ module dm_csrs #(
+ 
+   // Get the data index, i.e. 0 for dm::Data0 up to 11 for dm::Data11
+   assign dm_csr_addr = dm::dm_csr_e'({1'b0, dmi_req_i.addr});
++  logic unused_addr_bits;
++  assign unused_addr_bits = ^dmi_req_i.addr[31:$bits(dm_csr_addr)];
++
+   // Xilinx Vivado 2020.1 does not allow subtraction of two enums; do the subtraction with logic
+   // types instead.
+   assign autoexecdata_idx = 4'({dm_csr_addr} - {dm::Data0});
+diff --git a/src/dm_pkg.sv b/src/dm_pkg.sv
+index cc2e1eb..a8a27d2 100644
+--- a/src/dm_pkg.sv
++++ b/src/dm_pkg.sv
+@@ -222,7 +222,7 @@ package dm;
+   } sbcs_t;
+ 
+   typedef struct packed {
+-    logic [6:0]  addr;
++    logic [31:0] addr;
+     dtm_op_e     op;
+     logic [31:0] data;
+   } dmi_req_t;
+diff --git a/src/dmi_jtag.sv b/src/dmi_jtag.sv
+index f8b8483..b82bde1 100644
+--- a/src/dmi_jtag.sv
++++ b/src/dmi_jtag.sv
+@@ -17,7 +17,8 @@
+ */
+ 
+ module dmi_jtag #(
+-  parameter logic [31:0] IdcodeValue = 32'h00000DB3
++  parameter logic [31:0] IdcodeValue = 32'h00000DB3,
++  parameter int unsigned NumDmiWordAbits = 16 // Number of DMI address bits (7 - 32)
+ ) (
+   input  logic         clk_i,      // DMI Clock
+   input  logic         rst_ni,     // Asynchronous reset active low
+@@ -78,7 +79,7 @@ module dmi_jtag #(
+                       zero0        : '0,
+                       idle         : 3'd1, // 1: Enter Run-Test/Idle and leave it immediately
+                       dmistat      : error_q, // 0: No error, 2: Op failed, 3: too fast
+-                      abits        : 6'd7, // The size of address in dmi
++                      abits        : 6'(NumDmiWordAbits), // The size of address in dmi
+                       version      : 4'd1  // Version described in spec version 0.13 (and later?)
+                     };
+       end
+@@ -113,7 +114,7 @@ module dmi_jtag #(
+   logic          dmi_resp_ready;
+ 
+   typedef struct packed {
+-    logic [6:0]  address;
++    logic [NumDmiWordAbits-1:0]  address;
+     logic [31:0] data;
+     logic [1:0]  op;
+   } dmi_t;
+@@ -122,12 +123,12 @@ module dmi_jtag #(
+   state_e state_d, state_q;
+ 
+   logic [$bits(dmi_t)-1:0] dr_d, dr_q;
+-  logic [6:0] address_d, address_q;
++  logic [NumDmiWordAbits-1:0] address_d, address_q;
+   logic [31:0] data_d, data_q;
+ 
+   dmi_t  dmi;
+   assign dmi          = dmi_t'(dr_q);
+-  assign dmi_req.addr = address_q;
++  assign dmi_req.addr = $bits(dmi_req.addr)'(address_q);
+   assign dmi_req.data = data_q;
+   assign dmi_req.op   = (state_q == Write) ? dm::DTM_WRITE : dm::DTM_READ;
+   // We will always be ready to accept the data we requested.
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0005-dm_csrs-Implement-nextdm-register.patch b/hw/vendor/patches/pulp_riscv_dbg/0005-dm_csrs-Implement-nextdm-register.patch
new file mode 100644
index 0000000000000..59d1457bc8c56
--- /dev/null
+++ b/hw/vendor/patches/pulp_riscv_dbg/0005-dm_csrs-Implement-nextdm-register.patch
@@ -0,0 +1,83 @@
+From 149fb72ccfe2af0a18e37884146c73e214817050 Mon Sep 17 00:00:00 2001
+From: Michael Schaffner <msf@opentitan.org>
+Date: Tue, 21 Nov 2023 19:40:16 -0800
+Subject: [PATCH 5/7] [dm_csrs] Implement nextdm register
+
+Signed-off-by: Michael Schaffner <msf@opentitan.org>
+
+diff --git a/src/dm_csrs.sv b/src/dm_csrs.sv
+index b899b17..9686883 100644
+--- a/src/dm_csrs.sv
++++ b/src/dm_csrs.sv
+@@ -22,6 +22,7 @@ module dm_csrs #(
+ ) (
+   input  logic                              clk_i,           // Clock
+   input  logic                              rst_ni,          // Asynchronous reset active low
++  input  logic [31:0]                       next_dm_addr_i,  // Static next_dm word address.
+   input  logic                              testmode_i,
+   input  logic                              dmi_rst_ni,      // sync. DTM reset,
+                                                              // active-low
+@@ -307,8 +308,8 @@ module dm_csrs #(
+         dm::Hartinfo:     resp_queue_inp.data = hartinfo_aligned[selected_hart];
+         dm::AbstractCS:   resp_queue_inp.data = abstractcs;
+         dm::AbstractAuto: resp_queue_inp.data = abstractauto_q;
+-        // command is read-only
+-        dm::Command:    resp_queue_inp.data = '0;
++        dm::Command:      resp_queue_inp.data = '0;
++        dm::NextDM:       resp_queue_inp.data = next_dm_addr_i;
+         [(dm::ProgBuf0):ProgBufEnd]: begin
+           resp_queue_inp.data = progbuf_q[dmi_req_i.addr[$clog2(dm::ProgBufSize)-1:0]];
+           if (!cmdbusy_i) begin
+@@ -419,6 +420,7 @@ module dm_csrs #(
+             end
+           end
+         end
++        dm::NextDM:; // nextdm is R/O
+         dm::AbstractAuto: begin
+           // this field can only be written legally when there is no command executing
+           if (!cmdbusy_i) begin
+diff --git a/src/dm_top.sv b/src/dm_top.sv
+index 6188b28..89dc590 100644
+--- a/src/dm_top.sv
++++ b/src/dm_top.sv
+@@ -30,6 +30,12 @@ module dm_top #(
+   input  logic                  clk_i,       // clock
+   // asynchronous reset active low, connect PoR here, not the system reset
+   input  logic                  rst_ni,
++  // Subsequent debug modules can be chained by setting the nextdm register value to the offset of
++  // the next debug module. The RISC-V debug spec mandates that the first debug module located at
++  // 0x0, and that the last debug module in the chain sets the nextdm register to 0x0. The nextdm
++  // register is a word address and not a byte address. This value is passed in as a static signal
++  // so that it becomes possible to assign this value with chiplet tie-offs or straps, if needed.
++  input  logic [31:0]           next_dm_addr_i,
+   input  logic                  testmode_i,
+   output logic                  ndmreset_o,  // non-debug module reset
+   output logic                  dmactive_o,  // debug module is active
+@@ -115,6 +121,7 @@ module dm_top #(
+   ) i_dm_csrs (
+     .clk_i,
+     .rst_ni,
++    .next_dm_addr_i,
+     .testmode_i,
+     .dmi_rst_ni,
+     .dmi_req_valid_i,
+diff --git a/tb/tb_test_env.sv b/tb/tb_test_env.sv
+index 4b300ca..9ac8f28 100644
+--- a/tb/tb_test_env.sv
++++ b/tb/tb_test_env.sv
+@@ -245,6 +245,7 @@ module tb_test_env #(
+ 
+        .clk_i             ( clk_i             ),
+        .rst_ni            ( rst_ni            ),
++       .next_dm_addr_i    ( '0                ),
+        .testmode_i        ( 1'b0              ),
+        .ndmreset_o        ( ndmreset          ),
+        .dmactive_o        (                   ), // active debug session TODO
+@@ -258,6 +259,7 @@ module tb_test_env #(
+        .slave_be_i        ( dm_be             ),
+        .slave_wdata_i     ( dm_wdata          ),
+        .slave_rdata_o     ( dm_rdata          ),
++       .slave_err_o       (                   ),
+ 
+        .master_req_o      ( sb_req            ),
+        .master_add_o      ( sb_addr           ),
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0006-dm_csrs-Correct-behavior-of-hartsel.patch b/hw/vendor/patches/pulp_riscv_dbg/0006-dm_csrs-Correct-behavior-of-hartsel.patch
new file mode 100644
index 0000000000000..2d99be38af8ce
--- /dev/null
+++ b/hw/vendor/patches/pulp_riscv_dbg/0006-dm_csrs-Correct-behavior-of-hartsel.patch
@@ -0,0 +1,24 @@
+From d7544597def65a4fcd7a853ed64604bdc24ae9df Mon Sep 17 00:00:00 2001
+From: Michael Schaffner <msf@opentitan.org>
+Date: Wed, 13 Mar 2024 12:15:24 -0700
+Subject: [PATCH 6/7] [dm_csrs] Correct behavior of hartsel
+
+The hartsel register is supposed to have WARL behavior depending on how
+many harts are supported.
+
+Signed-off-by: Michael Schaffner <msf@opentitan.org>
+
+diff --git a/src/dm_csrs.sv b/src/dm_csrs.sv
+index 9686883..e90a96a 100644
+--- a/src/dm_csrs.sv
++++ b/src/dm_csrs.sv
+@@ -548,6 +548,9 @@ module dm_csrs #(
+     if (dmcontrol_q.resumereq && resumeack_i) begin
+       dmcontrol_d.resumereq = 1'b0;
+     end
++    // WARL behavior of hartsel, depending on NrHarts.
++    // If NrHarts = 1 this is just masked to all-zeros.
++    {dmcontrol_d.hartselhi, dmcontrol_d.hartsello} &= (2**$clog2(NrHarts))-1;
+     // static values for dcsr
+     sbcs_d.sbversion            = 3'd1;
+     sbcs_d.sbbusy               = sbbusy_i;
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0007-dm_csrs-Pull-out-acknowledgement-signal-for-ndmreset.patch b/hw/vendor/patches/pulp_riscv_dbg/0007-dm_csrs-Pull-out-acknowledgement-signal-for-ndmreset.patch
new file mode 100644
index 0000000000000..1cab824c43ce2
--- /dev/null
+++ b/hw/vendor/patches/pulp_riscv_dbg/0007-dm_csrs-Pull-out-acknowledgement-signal-for-ndmreset.patch
@@ -0,0 +1,53 @@
+From 91dd09788d0151fb48b85fa32eb07e9e1b0b0dd3 Mon Sep 17 00:00:00 2001
+From: Michael Schaffner <msf@opentitan.org>
+Date: Thu, 14 Mar 2024 09:36:40 -0700
+Subject: [PATCH 7/7] [dm_csrs] Pull out acknowledgement signal for ndmreset
+
+This signal can be used to implement more accurate ndmreset completion
+tracking outside of RV_DM.
+
+Signed-off-by: Michael Schaffner <msf@opentitan.org>
+
+diff --git a/src/dm_csrs.sv b/src/dm_csrs.sv
+index e90a96a..a800141 100644
+--- a/src/dm_csrs.sv
++++ b/src/dm_csrs.sv
+@@ -35,6 +35,7 @@ module dm_csrs #(
+   output dm::dmi_resp_t                     dmi_resp_o,
+   // global ctrl
+   output logic                              ndmreset_o,      // non-debug module reset active-high
++  input  logic                              ndmreset_ack_i,  // non-debug module reset ack pulse
+   output logic                              dmactive_o,      // 1 -> debug-module is active,
+                                                              // 0 -> synchronous re-set
+   // hart status
+@@ -515,8 +516,8 @@ module dm_csrs #(
+       data_d = data_i;
+     end
+ 
+-    // set the havereset flag when we did a ndmreset
+-    if (ndmreset_o) begin
++    // set the havereset flag when the ndmreset completed
++    if (ndmreset_ack_i) begin
+       havereset_d_aligned[NrHarts-1:0] = '1;
+     end
+     // -------------
+diff --git a/src/dm_top.sv b/src/dm_top.sv
+index 89dc590..87b480a 100644
+--- a/src/dm_top.sv
++++ b/src/dm_top.sv
+@@ -38,6 +38,7 @@ module dm_top #(
+   input  logic [31:0]           next_dm_addr_i,
+   input  logic                  testmode_i,
+   output logic                  ndmreset_o,  // non-debug module reset
++  input  logic                  ndmreset_ack_i, // non-debug module reset acknowledgement pulse
+   output logic                  dmactive_o,  // debug module is active
+   output logic [NrHarts-1:0]    debug_req_o, // async debug request
+   // communicate whether the hart is unavailable (e.g.: power down)
+@@ -131,6 +132,7 @@ module dm_top #(
+     .dmi_resp_ready_i,
+     .dmi_resp_o,
+     .ndmreset_o              ( ndmreset              ),
++    .ndmreset_ack_i          ( ndmreset_ack_i        ),
+     .dmactive_o,
+     .hartsel_o               ( hartsel               ),
+     .hartinfo_i,
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv b/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv
index 259f3fcca8901..a800141b3ba92 100644
--- a/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv
@@ -22,6 +22,7 @@ module dm_csrs #(
 ) (
   input  logic                              clk_i,           // Clock
   input  logic                              rst_ni,          // Asynchronous reset active low
+  input  logic [31:0]                       next_dm_addr_i,  // Static next_dm word address.
   input  logic                              testmode_i,
   input  logic                              dmi_rst_ni,      // sync. DTM reset,
                                                              // active-low
@@ -34,6 +35,7 @@ module dm_csrs #(
   output dm::dmi_resp_t                     dmi_resp_o,
   // global ctrl
   output logic                              ndmreset_o,      // non-debug module reset active-high
+  input  logic                              ndmreset_ack_i,  // non-debug module reset ack pulse
   output logic                              dmactive_o,      // 1 -> debug-module is active,
                                                              // 0 -> synchronous re-set
   // hart status
@@ -87,7 +89,6 @@ module dm_csrs #(
   dm::dtm_op_e dtm_op;
   assign dtm_op = dm::dtm_op_e'(dmi_req_i.op);
 
-
   localparam dm::dm_csr_e DataEnd = dm::dm_csr_e'(dm::Data0 + {4'h0, dm::DataCount} - 8'h1);
   localparam dm::dm_csr_e ProgBufEnd = dm::dm_csr_e'(dm::ProgBuf0 + {4'h0, dm::ProgBufSize} - 8'h1);
 
@@ -212,6 +213,9 @@ module dm_csrs #(
 
   // Get the data index, i.e. 0 for dm::Data0 up to 11 for dm::Data11
   assign dm_csr_addr = dm::dm_csr_e'({1'b0, dmi_req_i.addr});
+  logic unused_addr_bits;
+  assign unused_addr_bits = ^dmi_req_i.addr[31:$bits(dm_csr_addr)];
+
   // Xilinx Vivado 2020.1 does not allow subtraction of two enums; do the subtraction with logic
   // types instead.
   assign autoexecdata_idx = 4'({dm_csr_addr} - {dm::Data0});
@@ -305,8 +309,8 @@ module dm_csrs #(
         dm::Hartinfo:     resp_queue_inp.data = hartinfo_aligned[selected_hart];
         dm::AbstractCS:   resp_queue_inp.data = abstractcs;
         dm::AbstractAuto: resp_queue_inp.data = abstractauto_q;
-        // command is read-only
-        dm::Command:    resp_queue_inp.data = '0;
+        dm::Command:      resp_queue_inp.data = '0;
+        dm::NextDM:       resp_queue_inp.data = next_dm_addr_i;
         [(dm::ProgBuf0):ProgBufEnd]: begin
           resp_queue_inp.data = progbuf_q[dmi_req_i.addr[$clog2(dm::ProgBufSize)-1:0]];
           if (!cmdbusy_i) begin
@@ -417,6 +421,7 @@ module dm_csrs #(
             end
           end
         end
+        dm::NextDM:; // nextdm is R/O
         dm::AbstractAuto: begin
           // this field can only be written legally when there is no command executing
           if (!cmdbusy_i) begin
@@ -511,8 +516,8 @@ module dm_csrs #(
       data_d = data_i;
     end
 
-    // set the havereset flag when we did a ndmreset
-    if (ndmreset_o) begin
+    // set the havereset flag when the ndmreset completed
+    if (ndmreset_ack_i) begin
       havereset_d_aligned[NrHarts-1:0] = '1;
     end
     // -------------
@@ -544,6 +549,9 @@ module dm_csrs #(
     if (dmcontrol_q.resumereq && resumeack_i) begin
       dmcontrol_d.resumereq = 1'b0;
     end
+    // WARL behavior of hartsel, depending on NrHarts.
+    // If NrHarts = 1 this is just masked to all-zeros.
+    {dmcontrol_d.hartselhi, dmcontrol_d.hartsello} &= (2**$clog2(NrHarts))-1;
     // static values for dcsr
     sbcs_d.sbversion            = 3'd1;
     sbcs_d.sbbusy               = sbbusy_i;
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv b/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv
index d0d12feaeffce..f7a5f7df51405 100755
--- a/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv
@@ -88,8 +88,11 @@ module dm_mem #(
   // The size is arbitrarily set to 0x800, so as to make the dm_space exactly 0x900 long. This is
   // more than eough to cover the 19 x 64bit = 0x98 bytes currenty allocated in the debug ROM.
   localparam logic [DbgAddressBits-1:0] RomEndAddr    = dm::HaltAddress + 'h7FF;
+  // Prog buff size after repacking the 32bit array into a 64bit array.
+  localparam int unsigned ProgBuf64Size = dm::ProgBufSize / 2;
+  localparam int unsigned ProgBuf64AddrSize = $clog2(ProgBuf64Size);
 
-  logic [dm::ProgBufSize/2-1:0][63:0]   progbuf;
+  logic [ProgBuf64Size-1:0][63:0] progbuf;
   logic [7:0][63:0]   abstract_cmd;
   logic [NrHarts-1:0] halted_d, halted_q;
   logic [NrHarts-1:0] resuming_d, resuming_q;
@@ -328,8 +331,8 @@ module dm_mem #(
           end
 
           [ProgBufBaseAddr:ProgBufEndAddr]: begin
-            rdata_d = progbuf[$clog2(dm::ProgBufSize)'(addr_i[DbgAddressBits-1:3] -
-                          ProgBufBaseAddr[DbgAddressBits-1:3])];
+            rdata_d = progbuf[ProgBuf64AddrSize'(addr_i[DbgAddressBits-1:3] -
+                                                 ProgBufBaseAddr[DbgAddressBits-1:3])];
           end
 
           // two slots for abstract command
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_pkg.sv b/hw/vendor/pulp_riscv_dbg/src/dm_pkg.sv
index cc2e1ebcfadf0..a8a27d2f1fa31 100644
--- a/hw/vendor/pulp_riscv_dbg/src/dm_pkg.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_pkg.sv
@@ -222,7 +222,7 @@ package dm;
   } sbcs_t;
 
   typedef struct packed {
-    logic [6:0]  addr;
+    logic [31:0] addr;
     dtm_op_e     op;
     logic [31:0] data;
   } dmi_req_t;
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_top.sv b/hw/vendor/pulp_riscv_dbg/src/dm_top.sv
index 6188b285dbabf..87b480aa1ce9a 100644
--- a/hw/vendor/pulp_riscv_dbg/src/dm_top.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_top.sv
@@ -30,8 +30,15 @@ module dm_top #(
   input  logic                  clk_i,       // clock
   // asynchronous reset active low, connect PoR here, not the system reset
   input  logic                  rst_ni,
+  // Subsequent debug modules can be chained by setting the nextdm register value to the offset of
+  // the next debug module. The RISC-V debug spec mandates that the first debug module located at
+  // 0x0, and that the last debug module in the chain sets the nextdm register to 0x0. The nextdm
+  // register is a word address and not a byte address. This value is passed in as a static signal
+  // so that it becomes possible to assign this value with chiplet tie-offs or straps, if needed.
+  input  logic [31:0]           next_dm_addr_i,
   input  logic                  testmode_i,
   output logic                  ndmreset_o,  // non-debug module reset
+  input  logic                  ndmreset_ack_i, // non-debug module reset acknowledgement pulse
   output logic                  dmactive_o,  // debug module is active
   output logic [NrHarts-1:0]    debug_req_o, // async debug request
   // communicate whether the hart is unavailable (e.g.: power down)
@@ -115,6 +122,7 @@ module dm_top #(
   ) i_dm_csrs (
     .clk_i,
     .rst_ni,
+    .next_dm_addr_i,
     .testmode_i,
     .dmi_rst_ni,
     .dmi_req_valid_i,
@@ -124,6 +132,7 @@ module dm_top #(
     .dmi_resp_ready_i,
     .dmi_resp_o,
     .ndmreset_o              ( ndmreset              ),
+    .ndmreset_ack_i          ( ndmreset_ack_i        ),
     .dmactive_o,
     .hartsel_o               ( hartsel               ),
     .hartinfo_i,
diff --git a/hw/vendor/pulp_riscv_dbg/src/dmi_jtag.sv b/hw/vendor/pulp_riscv_dbg/src/dmi_jtag.sv
index f8b8483bca039..b82bde1248335 100644
--- a/hw/vendor/pulp_riscv_dbg/src/dmi_jtag.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dmi_jtag.sv
@@ -17,7 +17,8 @@
 */
 
 module dmi_jtag #(
-  parameter logic [31:0] IdcodeValue = 32'h00000DB3
+  parameter logic [31:0] IdcodeValue = 32'h00000DB3,
+  parameter int unsigned NumDmiWordAbits = 16 // Number of DMI address bits (7 - 32)
 ) (
   input  logic         clk_i,      // DMI Clock
   input  logic         rst_ni,     // Asynchronous reset active low
@@ -78,7 +79,7 @@ module dmi_jtag #(
                       zero0        : '0,
                       idle         : 3'd1, // 1: Enter Run-Test/Idle and leave it immediately
                       dmistat      : error_q, // 0: No error, 2: Op failed, 3: too fast
-                      abits        : 6'd7, // The size of address in dmi
+                      abits        : 6'(NumDmiWordAbits), // The size of address in dmi
                       version      : 4'd1  // Version described in spec version 0.13 (and later?)
                     };
       end
@@ -113,7 +114,7 @@ module dmi_jtag #(
   logic          dmi_resp_ready;
 
   typedef struct packed {
-    logic [6:0]  address;
+    logic [NumDmiWordAbits-1:0]  address;
     logic [31:0] data;
     logic [1:0]  op;
   } dmi_t;
@@ -122,12 +123,12 @@ module dmi_jtag #(
   state_e state_d, state_q;
 
   logic [$bits(dmi_t)-1:0] dr_d, dr_q;
-  logic [6:0] address_d, address_q;
+  logic [NumDmiWordAbits-1:0] address_d, address_q;
   logic [31:0] data_d, data_q;
 
   dmi_t  dmi;
   assign dmi          = dmi_t'(dr_q);
-  assign dmi_req.addr = address_q;
+  assign dmi_req.addr = $bits(dmi_req.addr)'(address_q);
   assign dmi_req.data = data_q;
   assign dmi_req.op   = (state_q == Write) ? dm::DTM_WRITE : dm::DTM_READ;
   // We will always be ready to accept the data we requested.

PATCH_EOF
