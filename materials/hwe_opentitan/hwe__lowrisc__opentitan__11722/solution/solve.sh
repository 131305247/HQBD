#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rv_dm/rtl/rv_dm.sv b/hw/ip/rv_dm/rtl/rv_dm.sv
index 1d626a0a9cdf8..9c0c704a8945e 100644
--- a/hw/ip/rv_dm/rtl/rv_dm.sv
+++ b/hw/ip/rv_dm/rtl/rv_dm.sv
@@ -51,18 +51,40 @@ module rv_dm
   output jtag_pkg::jtag_rsp_t jtag_o
 );
 
+  ///////////////////////////
+  // Parameter Definitions //
+  ///////////////////////////
+
   import prim_mubi_pkg::mubi4_bool_to_mubi;
   import prim_mubi_pkg::mubi4_test_true_strict;
   import lc_ctrl_pkg::lc_tx_test_true_strict;
 
   `ASSERT_INIT(paramCheckNrHarts, NrHarts > 0)
 
+  // static debug hartinfo
+  localparam dm::hartinfo_t DebugHartInfo = '{
+    zero1:      '0,
+    nscratch:   2, // Debug module needs at least two scratch regs
+    zero0:      0,
+    dataaccess: 1'b1, // data registers are memory mapped in the debugger
+    datasize:   dm::DataCount,
+    dataaddr:   dm::DataAddr
+  };
+
+  dm::hartinfo_t [NrHarts-1:0]      hartinfo;
+  for (genvar i = 0; i < NrHarts; i++) begin : gen_dm_hart_ctrl
+    assign hartinfo[i] = DebugHartInfo;
+  end
+
   // Currently only 32 bit busses are supported by our TL-UL IP
   localparam int BusWidth = 32;
   // all harts have contiguous IDs
   localparam logic [NrHarts-1:0] SelectableHarts = {NrHarts{1'b1}};
 
-  // CSR Nodes
+  ///////////////
+  // CSR Nodes //
+  ///////////////
+
   tlul_pkg::tl_h2d_t rom_tl_win_h2d;
   tlul_pkg::tl_d2h_t rom_tl_win_d2h;
   rv_dm_reg_pkg::rv_dm_regs_reg2hw_t regs_reg2hw;
@@ -116,6 +138,14 @@ module rv_dm
     );
   end
 
+  // Decode multibit scanmode enable
+  logic testmode;
+  assign testmode = mubi4_test_true_strict(scanmode_i);
+
+  ///////////////////////
+  // Life Cycle Gating //
+  ///////////////////////
+
   // debug enable gating
   typedef enum logic [3:0] {
     EnFetch,
@@ -139,65 +169,11 @@ module rv_dm
     .lc_en_o(lc_hw_debug_en)
   );
 
-
-  // Debug CSRs
-  dm::hartinfo_t [NrHarts-1:0]      hartinfo;
-  logic [NrHarts-1:0]               halted;
-  // logic [NrHarts-1:0]               running;
-  logic [NrHarts-1:0]               resumeack;
-  logic [NrHarts-1:0]               haltreq;
-  logic [NrHarts-1:0]               resumereq;
-  logic                             clear_resumeack;
-  logic                             cmd_valid;
-  dm::command_t                     cmd;
-
-  logic                             cmderror_valid;
-  dm::cmderr_e                      cmderror;
-  logic                             cmdbusy;
-  logic [dm::ProgBufSize-1:0][31:0] progbuf;
-  logic [dm::DataCount-1:0][31:0]   data_csrs_mem;
-  logic [dm::DataCount-1:0][31:0]   data_mem_csrs;
-  logic                             data_valid;
-  logic [19:0]                      hartsel;
-  // System Bus Access Module
-  logic [BusWidth-1:0]              sbaddress_csrs_sba;
-  logic [BusWidth-1:0]              sbaddress_sba_csrs;
-  logic                             sbaddress_write_valid;
-  logic                             sbreadonaddr;
-  logic                             sbautoincrement;
-  logic [2:0]                       sbaccess;
-  logic                             sbreadondata;
-  logic [BusWidth-1:0]              sbdata_write;
-  logic                             sbdata_read_valid;
-  logic                             sbdata_write_valid;
-  logic [BusWidth-1:0]              sbdata_read;
-  logic                             sbdata_valid;
-  logic                             sbbusy;
-  logic                             sberror_valid;
-  logic [2:0]                       sberror;
-
   dm::dmi_req_t  dmi_req;
   dm::dmi_resp_t dmi_rsp;
   logic dmi_req_valid, dmi_req_ready;
   logic dmi_rsp_valid, dmi_rsp_ready;
   logic dmi_rst_n;
-  logic testmode;
-
-  // Decode multibit scanmode enable
-  assign testmode = mubi4_test_true_strict(scanmode_i);
-
-  // static debug hartinfo
-  localparam dm::hartinfo_t DebugHartInfo = '{
-    zero1:      '0,
-    nscratch:   2, // Debug module needs at least two scratch regs
-    zero0:      0,
-    dataaccess: 1'b1, // data registers are memory mapped in the debugger
-    datasize:   dm::DataCount,
-    dataaddr:   dm::DataAddr
-  };
-  for (genvar i = 0; i < NrHarts; i++) begin : gen_dm_hart_ctrl
-    assign hartinfo[i] = DebugHartInfo;
-  end
 
   logic reset_req_en;
   logic ndmreset_req;
@@ -209,56 +185,9 @@ module rv_dm
   // SEC_CM: DM_EN.CTRL.LC_GATED
   assign dmi_en = lc_tx_test_true_strict(lc_hw_debug_en[EnDmiReq]);
 
-  dm_csrs #(
-    .NrHarts(NrHarts),
-    .BusWidth(BusWidth),
-    .SelectableHarts(SelectableHarts)
-  ) i_dm_csrs (
-    .clk_i                   ( clk_i                 ),
-    .rst_ni                  ( rst_ni                ),
-    .testmode_i              ( testmode              ),
-    .dmi_rst_ni              ( dmi_rst_n             ),
-    .dmi_req_valid_i         ( dmi_req_valid & dmi_en),
-    .dmi_req_ready_o         ( dmi_req_ready         ),
-    .dmi_req_i               ( dmi_req               ),
-    .dmi_resp_valid_o        ( dmi_rsp_valid         ),
-    .dmi_resp_ready_i        ( dmi_rsp_ready & dmi_en),
-    .dmi_resp_o              ( dmi_rsp               ),
-    .ndmreset_o              ( ndmreset_req          ),
-    .dmactive_o              ( dmactive_o            ),
-    .hartsel_o               ( hartsel               ),
-    .hartinfo_i              ( hartinfo              ),
-    .halted_i                ( halted                ),
-    .unavailable_i,
-    .resumeack_i             ( resumeack             ),
-    .haltreq_o               ( haltreq               ),
-    .resumereq_o             ( resumereq             ),
-    .clear_resumeack_o       ( clear_resumeack       ),
-    .cmd_valid_o             ( cmd_valid             ),
-    .cmd_o                   ( cmd                   ),
-    .cmderror_valid_i        ( cmderror_valid        ),
-    .cmderror_i              ( cmderror              ),
-    .cmdbusy_i               ( cmdbusy               ),
-    .progbuf_o               ( progbuf               ),
-    .data_i                  ( data_mem_csrs         ),
-    .data_valid_i            ( data_valid            ),
-    .data_o                  ( data_csrs_mem         ),
-    .sbaddress_o             ( sbaddress_csrs_sba    ),
-    .sbaddress_i             ( sbaddress_sba_csrs    ),
-    .sbaddress_write_valid_o ( sbaddress_write_valid ),
-    .sbreadonaddr_o          ( sbreadonaddr          ),
-    .sbautoincrement_o       ( sbautoincrement       ),
-    .sbaccess_o              ( sbaccess              ),
-    .sbreadondata_o          ( sbreadondata          ),
-    .sbdata_o                ( sbdata_write          ),
-    .sbdata_read_valid_o     ( sbdata_read_valid     ),
-    .sbdata_write_valid_o    ( sbdata_write_valid    ),
-    .sbdata_i                ( sbdata_read           ),
-    .sbdata_valid_i          ( sbdata_valid          ),
-    .sbbusy_i                ( sbbusy                ),
-    .sberror_valid_i         ( sberror_valid         ),
-    .sberror_i               ( sberror               )
-  );
+  /////////////////////////////////////////
+  // System Bus Access Port (TL-UL Host) //
+  /////////////////////////////////////////
 
   logic                   host_req;
   logic   [BusWidth-1:0]  host_add;
@@ -269,37 +198,7 @@ module rv_dm
   logic                   host_r_valid;
   logic   [BusWidth-1:0]  host_r_rdata;
   logic                   host_r_err;
-
-  dm_sba #(
-    .BusWidth(BusWidth)
-  ) i_dm_sba (
-    .clk_i                   ( clk_i                 ),
-    .rst_ni                  ( rst_ni                ),
-    .master_req_o            ( host_req              ),
-    .master_add_o            ( host_add              ),
-    .master_we_o             ( host_we               ),
-    .master_wdata_o          ( host_wdata            ),
-    .master_be_o             ( host_be               ),
-    .master_gnt_i            ( host_gnt              ),
-    .master_r_valid_i        ( host_r_valid          ),
-    .master_r_rdata_i        ( host_r_rdata          ),
-    .dmactive_i              ( dmactive_o            ),
-    .sbaddress_i             ( sbaddress_csrs_sba    ),
-    .sbaddress_o             ( sbaddress_sba_csrs    ),
-    .sbaddress_write_valid_i ( sbaddress_write_valid ),
-    .sbreadonaddr_i          ( sbreadonaddr          ),
-    .sbautoincrement_i       ( sbautoincrement       ),
-    .sbaccess_i              ( sbaccess              ),
-    .sbreadondata_i          ( sbreadondata          ),
-    .sbdata_i                ( sbdata_write          ),
-    .sbdata_read_valid_i     ( sbdata_read_valid     ),
-    .sbdata_write_valid_i    ( sbdata_write_valid    ),
-    .sbdata_o                ( sbdata_read           ),
-    .sbdata_valid_o          ( sbdata_valid          ),
-    .sbbusy_o                ( sbbusy                ),
-    .sberror_valid_o         ( sberror_valid         ),
-    .sberror_o               ( sberror               )
-  );
+  logic                   host_r_other_err;
 
   // SEC_CM: DM_EN.CTRL.LC_GATED
   tlul_pkg::tl_h2d_t  sba_tl_h_o_int;
@@ -336,38 +235,39 @@ module rv_dm
     .err_o        (host_r_err),
     // Note: This bus integrity error is not connected to the alert due to a few reasons:
     // 1) the SBA module is not active in production life cycle states.
-    // 2) there may be value in being able to accept incoming transactions with integrity
+    // 2) there is value in being able to accept incoming transactions with integrity
     //    errors during test / debug life cycle states so that the system can be debugged
     //    without triggering alerts.
-    .intg_err_o   (),
+    // 3) the error condition is hooked up to an error CSR that can be read out by the debugger
+    //    via JTAG so that bus integrity errors can be told appart from regular bus errors.
+    .intg_err_o   (host_r_other_err),
     .tl_o         (sba_tl_h_o_int),
     .tl_i         (sba_tl_h_i_int)
   );
 
-  // DBG doesn't handle error responses - we silently drop it.
-
-  logic unused_host_r_err;
-  assign unused_host_r_err = host_r_err;
+  //////////////////////////////////////
+  // Debug Memory Port (TL-UL Device) //
+  //////////////////////////////////////
 
   localparam int unsigned AddressWidthWords = BusWidth - $clog2(BusWidth/8);
 
-  logic                         req;
-  logic                         we;
-  logic [BusWidth/8-1:0]        be;
-  logic   [BusWidth-1:0]        wmask;
-  logic   [BusWidth-1:0]        wdata;
-  logic   [BusWidth-1:0]        rdata;
-  logic                         rvalid;
+  logic                         device_req;
+  logic                         device_we;
+  logic [BusWidth/8-1:0]        device_be;
+  logic   [BusWidth-1:0]        device_wmask;
+  logic   [BusWidth-1:0]        device_wdata;
+  logic   [BusWidth-1:0]        device_rdata;
+  logic                         device_rvalid;
 
-  logic [BusWidth-1:0]          addr_b;
-  logic [AddressWidthWords-1:0] addr_w;
+  logic [BusWidth-1:0]          device_addr_b;
+  logic [AddressWidthWords-1:0] device_addr_w;
 
   // Bit-write masks are byte-aligned, so we can reduce them to byte-write enables here.
   for (genvar k = 0; k < BusWidth/8; k++) begin : gen_byte_write
-    assign be[k] = &wmask[8*k +: 8];
+    assign device_be[k] = &device_wmask[8*k +: 8];
   end
 
-  assign addr_b = {addr_w, {$clog2(BusWidth/8){1'b0}}};
+  assign device_addr_b = {device_addr_w, {$clog2(BusWidth/8){1'b0}}};
 
   logic debug_req_en;
   logic debug_req;
@@ -375,44 +275,6 @@ module rv_dm
   assign debug_req_en = lc_tx_test_true_strict(lc_hw_debug_en[EnDebugReq]);
   assign debug_req_o = debug_req & debug_req_en;
 
-
-  dm_mem #(
-    .NrHarts(NrHarts),
-    .BusWidth(BusWidth),
-    .SelectableHarts(SelectableHarts),
-    // The debug module provides a simplified ROM for systems that map the debug ROM to offset 0x0
-    // on the system bus. In that case, only one scratch register has to be implemented in the core.
-    // However, we require that the DM can be placed at arbitrary offsets in the system, which
-    // requires the generalized debug ROM implementation and two scratch registers. We hence set
-    // this parameter to a non-zero value (inside dm_mem, this just feeds into a comparison with 0).
-    .DmBaseAddress(1)
-  ) i_dm_mem (
-    .clk_i                   ( clk_i                 ),
-    .rst_ni                  ( rst_ni                ),
-    .debug_req_o             ( debug_req             ),
-    .hartsel_i               ( hartsel               ),
-    .haltreq_i               ( haltreq               ),
-    .resumereq_i             ( resumereq             ),
-    .clear_resumeack_i       ( clear_resumeack       ),
-    .halted_o                ( halted                ),
-    .resuming_o              ( resumeack             ),
-    .cmd_valid_i             ( cmd_valid             ),
-    .cmd_i                   ( cmd                   ),
-    .cmderror_valid_o        ( cmderror_valid        ),
-    .cmderror_o              ( cmderror              ),
-    .cmdbusy_o               ( cmdbusy               ),
-    .progbuf_i               ( progbuf               ),
-    .data_i                  ( data_csrs_mem         ),
-    .data_o                  ( data_mem_csrs         ),
-    .data_valid_o            ( data_valid            ),
-    .req_i                   ( req                   ),
-    .we_i                    ( we                    ),
-    .addr_i                  ( addr_b                ),
-    .wdata_i                 ( wdata                 ),
-    .be_i                    ( be                    ),
-    .rdata_o                 ( rdata                 )
-  );
-
   // Gating of JTAG signals
   jtag_pkg::jtag_req_t jtag_in_int;
   jtag_pkg::jtag_rsp_t jtag_out_int;
@@ -501,17 +363,17 @@ module rv_dm
     .rst_ni,
     // SEC_CM: EXEC.CTRL.MUBI
     .en_ifetch_i (en_ifetch),
-    .req_o       (req),
+    .req_o       (device_req),
     .req_type_o  (),
     .gnt_i       (1'b1),
-    .we_o        (we),
-    .addr_o      (addr_w),
-    .wdata_o     (wdata),
-    .wmask_o     (wmask),
+    .we_o        (device_we),
+    .addr_o      (device_addr_w),
+    .wdata_o     (device_wdata),
+    .wmask_o     (device_wmask),
     // SEC_CM: BUS.INTEGRITY
     .intg_error_o(rom_intg_error),
-    .rdata_i     (rdata),
-    .rvalid_i    (rvalid),
+    .rdata_i     (device_rdata),
+    .rvalid_i    (device_rvalid),
     .rerror_i    ('0),
 
     .tl_o        (rom_tl_win_d2h_gated),
@@ -520,12 +382,64 @@ module rv_dm
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
-      rvalid <= '0;
+      device_rvalid <= '0;
     end else begin
-      rvalid <= req & ~we;
+      device_rvalid <= device_req & ~device_we;
     end
   end
 
+  ///////////////////////////
+  // Debug Module Instance //
+  ///////////////////////////
+
+  dm_top #(
+    .NrHarts        (NrHarts),
+    .BusWidth       (BusWidth),
+    .SelectableHarts(SelectableHarts),
+    // The debug module provides a simplified ROM for systems that map the debug ROM to offset 0x0
+    // on the system bus. In that case, only one scratch register has to be implemented in the core.
+    // However, we require that the DM can be placed at arbitrary offsets in the system, which
+    // requires the generalized debug ROM implementation and two scratch registers. We hence set
+    // this parameter to a non-zero value (inside dm_mem, this just feeds into a comparison with 0).
+    .DmBaseAddress  (1)
+  ) u_dm_top (
+    .clk_i,
+    .rst_ni,
+    .testmode_i            (testmode              ),
+    .ndmreset_o            (ndmreset_req          ),
+    .dmactive_o,
+    .debug_req_o           (debug_req             ),
+    .unavailable_i,
+    .hartinfo_i            (hartinfo              ),
+    .slave_req_i           (device_req            ),
+    .slave_we_i            (device_we             ),
+    .slave_addr_i          (device_addr_b         ),
+    .slave_be_i            (device_be             ),
+    .slave_wdata_i         (device_wdata          ),
+    .slave_rdata_o         (device_rdata          ),
+    .master_req_o          (host_req              ),
+    .master_add_o          (host_add              ),
+    .master_we_o           (host_we               ),
+    .master_wdata_o        (host_wdata            ),
+    .master_be_o           (host_be               ),
+    .master_gnt_i          (host_gnt              ),
+    .master_r_valid_i      (host_r_valid          ),
+    .master_r_err_i        (host_r_err            ),
+    .master_r_other_err_i  (host_r_other_err      ),
+    .master_r_rdata_i      (host_r_rdata          ),
+    .dmi_rst_ni            (dmi_rst_n             ),
+    .dmi_req_valid_i       (dmi_req_valid & dmi_en),
+    .dmi_req_ready_o       (dmi_req_ready         ),
+    .dmi_req_i             (dmi_req               ),
+    .dmi_resp_valid_o      (dmi_rsp_valid         ),
+    .dmi_resp_ready_i      (dmi_rsp_ready & dmi_en),
+    .dmi_resp_o            (dmi_rsp               )
+  );
+
+  ////////////////
+  // Assertions //
+  ////////////////
+
   `ASSERT_KNOWN(TlRegsDValidKnown_A, regs_tl_d_o.d_valid)
   `ASSERT_KNOWN(TlRegsAReadyKnown_A, regs_tl_d_o.a_ready)
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0002-Use-lowrisc-instead-of-PULP-primitives.patch b/hw/vendor/patches/pulp_riscv_dbg/0001-Use-lowrisc-instead-of-PULP-primitives.patch
similarity index 97%
rename from hw/vendor/patches/pulp_riscv_dbg/0002-Use-lowrisc-instead-of-PULP-primitives.patch
rename to hw/vendor/patches/pulp_riscv_dbg/0001-Use-lowrisc-instead-of-PULP-primitives.patch
index 03f8c41a2dd44..6b1b5499c9797 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0002-Use-lowrisc-instead-of-PULP-primitives.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0001-Use-lowrisc-instead-of-PULP-primitives.patch
@@ -1,12 +1,12 @@
-From 2d29f145da5d2c25fadfc37c5d64fa76b8a61cd3 Mon Sep 17 00:00:00 2001
+From 86e72060181e099985454de3321b229a62ddd423 Mon Sep 17 00:00:00 2001
 From: Philipp Wagner <phw@lowrisc.org>
 Date: Fri, 22 Feb 2019 14:48:46 +0000
-Subject: [PATCH 2/2] Use lowrisc instead of PULP primitives
+Subject: [PATCH] Use lowrisc instead of PULP primitives
 
 Signed-off-by: Michael Schaffner <msf@google.com>
 
 diff --git a/src/dm_csrs.sv b/src/dm_csrs.sv
-index 1aa5374..6dbb5a7 100644
+index f742a2b..373f481 100644
 --- a/src/dm_csrs.sv
 +++ b/src/dm_csrs.sv
 @@ -78,6 +78,7 @@ module dm_csrs #(
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0001-dm_csrs-Correct-reset-value-of-sbcs-register.patch b/hw/vendor/patches/pulp_riscv_dbg/0001-dm_csrs-Correct-reset-value-of-sbcs-register.patch
deleted file mode 100644
index cc09a42814688..0000000000000
--- a/hw/vendor/patches/pulp_riscv_dbg/0001-dm_csrs-Correct-reset-value-of-sbcs-register.patch
+++ /dev/null
@@ -1,29 +0,0 @@
-From 5df0756fec8aaa40d2a8d15dfd980fcca42e8472 Mon Sep 17 00:00:00 2001
-From: Michael Schaffner <msf@google.com>
-Date: Wed, 9 Mar 2022 15:08:51 -0800
-Subject: [PATCH 1/2] [dm_csrs] Correct reset value of sbcs register
-
-Signed-off-by: Michael Schaffner <msf@google.com>
-
-diff --git a/src/dm_csrs.sv b/src/dm_csrs.sv
-index 387e18e..1aa5374 100644
---- a/src/dm_csrs.sv
-+++ b/src/dm_csrs.sv
-@@ -584,7 +584,7 @@ module dm_csrs #(
-       abstractauto_q <= '0;
-       progbuf_q      <= '0;
-       data_q         <= '0;
--      sbcs_q         <= '0;
-+      sbcs_q         <= '{default: '0,  sbaccess: 3'd2};
-       sbaddr_q       <= '0;
-       sbdata_q       <= '0;
-       havereset_q    <= '1;
-@@ -612,7 +612,7 @@ module dm_csrs #(
-         abstractauto_q               <= '0;
-         progbuf_q                    <= '0;
-         data_q                       <= '0;
--        sbcs_q                       <= '0;
-+        sbcs_q                       <= '{default: '0,  sbaccess: 3'd2};
-         sbaddr_q                     <= '0;
-         sbdata_q                     <= '0;
-       end else begin
diff --git a/hw/vendor/pulp_riscv_dbg.core b/hw/vendor/pulp_riscv_dbg.core
index 68949e8440a5f..846cab8ae701d 100644
--- a/hw/vendor/pulp_riscv_dbg.core
+++ b/hw/vendor/pulp_riscv_dbg.core
@@ -20,6 +20,7 @@ filesets:
       - pulp_riscv_dbg/src/dmi_cdc.sv
       - pulp_riscv_dbg/src/dmi_jtag.sv
       - pulp_riscv_dbg/src/dmi_jtag_tap.sv
+      - pulp_riscv_dbg/src/dm_top.sv
     file_type: systemVerilogSource
 
   files_verilator_waiver:
diff --git a/hw/vendor/pulp_riscv_dbg.lock.hjson b/hw/vendor/pulp_riscv_dbg.lock.hjson
index 98b55ba4bbedd..4858d5cc30daa 100644
--- a/hw/vendor/pulp_riscv_dbg.lock.hjson
+++ b/hw/vendor/pulp_riscv_dbg.lock.hjson
@@ -9,6 +9,6 @@
   upstream:
   {
     url: https://github.com/pulp-platform/riscv-dbg
-    rev: b11480c4f354118ff4c7da674a2461da12d8ed1e
+    rev: 39ff2cb216cab73522f5d74f8747c9a2b90b97b6
   }
 }
diff --git a/hw/vendor/pulp_riscv_dbg.vendor.hjson b/hw/vendor/pulp_riscv_dbg.vendor.hjson
index 28eef765ffccc..ca2d8ab2d0cd8 100644
--- a/hw/vendor/pulp_riscv_dbg.vendor.hjson
+++ b/hw/vendor/pulp_riscv_dbg.vendor.hjson
@@ -18,7 +18,7 @@
   },
 
   exclude_from_upstream: [
-    "src/dm_top.sv",
+    "src/dm_obi_top.sv",
     "src_files.yml",
     # We always exclude .clang-format from upstream repos
     "tb/.clang-format",
diff --git a/hw/vendor/pulp_riscv_dbg/CHANGELOG.md b/hw/vendor/pulp_riscv_dbg/CHANGELOG.md
index 91ad2d5dd99ed..737dea7526396 100644
--- a/hw/vendor/pulp_riscv_dbg/CHANGELOG.md
+++ b/hw/vendor/pulp_riscv_dbg/CHANGELOG.md
@@ -6,8 +6,13 @@ and this project adheres to [Semantic Versioning](http://semver.org/spec/v2.0.0.
 
 ## [Unreleased]
 ### Added
+- Add sbaccess8 and sbaccess16 support (#106) [@noytzach](https://github.com/noytzach)
+- Implement SBA bad address error (#12) [@msfchaffner](https://github.com/msfschaffner)
 ### Changed
 ### Fixed
+- Fixed documentation (csr)
+- Fixed reset value of sbcs register (#127) [@msfchaffner](https://github.com/msfschaffner)
+- Fixed various ascent lint warnings [@msfchaffner](https://github.com/msfschaffner)
 
 ## [0.4.1] - 2021-05-04
 ### Added
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv b/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv
index 6dbb5a7963eb0..373f481a43bcb 100644
--- a/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_csrs.sv
@@ -432,7 +432,7 @@ module dm_csrs #(
             sbcs_d = sbcs;
             // R/W1C
             sbcs_d.sbbusyerror = sbcs_q.sbbusyerror & (~sbcs.sbbusyerror);
-            sbcs_d.sberror     = sbcs_q.sberror     & (~sbcs.sberror);
+            sbcs_d.sberror     = sbcs_q.sberror     & {3{~(sbcs.sberror == 3'd1)}};
           end
         end
         dm::SBAddress0: begin
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_obi_top.sv b/hw/vendor/pulp_riscv_dbg/src/dm_obi_top.sv
deleted file mode 100644
index b1906ec7aec4d..0000000000000
--- a/hw/vendor/pulp_riscv_dbg/src/dm_obi_top.sv
+++ /dev/null
@@ -1,187 +0,0 @@
-// Copyright 2020 Silicon Labs, Inc.
-//
-// This file, and derivatives thereof are licensed under the
-// Solderpad License, Version 2.0 (the "License").
-//
-// Use of this file means you agree to the terms and conditions
-// of the license and are in full compliance with the License.
-//
-// You may obtain a copy of the License at:
-//
-//     https://solderpad.org/licenses/SHL-2.0/
-//
-// Unless required by applicable law or agreed to in writing, software
-// and hardware implementations thereof distributed under the License
-// is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS
-// OF ANY KIND, EITHER EXPRESSED OR IMPLIED.
-//
-// See the License for the specific language governing permissions and
-// limitations under the License.
-
-////////////////////////////////////////////////////////////////////////////////
-// Engineer:       Arjan Bink - arjan.bink@silabs.com                         //
-//                                                                            //
-// Design Name:    OBI Wrapper for Debug Module (dm_top)                      //
-// Project Name:   CV32E40P                                                   //
-// Language:       SystemVerilog                                              //
-//                                                                            //
-// Description:    Wrapper for the Debug Module (dm_top) which gives it an    //
-//                 OBI (Open Bus Interface) compatible interfaces so that it  //
-//                 can be integrated without further glue logic (other than   //
-//                 tie offs in an OBI compliant system.                       //
-//                                                                            //
-//                 This wrapper is only intended for OBI compliant systems;   //
-//                 in other systems the existing dm_top can be used as before //
-//                 and this wrapper can be ignored.                           //
-//                                                                            //
-//                 The OBI spec is available at:                              //
-//                                                                            //
-//                 - https://github.com/openhwgroup/core-v-docs/blob/master/  //
-//                   cores/cv32e40p/                                          //
-//                                                                            //
-//                 Compared to 'logint' interfaces of dm_top the following    //
-//                 signals are added:                                         //
-//                                                                            //
-//                 - slave_* OBI interface:                                   //
-//                                                                            //
-//                   - slave_gnt_o                                            //
-//                   - slave_rvalid_o                                         //
-//                   - slave_aid_i                                            //
-//                   - slave_rid_o                                            //
-//                                                                            //
-//                 Compared to 'logint' interfaces of dm_top the following    //
-//                 signals have been renamed:                                 //
-//                                                                            //
-//                 - master_* OBI interface:                                  //
-//                                                                            //
-//                   - Renamed master_add_o to master_addr_o                  //
-//                   - Renamed master_r_valid_i to master_rvalid_i            //
-//                   - Renamed master_r_rdata_i to master_rdata_i             //
-//                                                                            //
-////////////////////////////////////////////////////////////////////////////////
-
-module dm_obi_top #(
-  parameter int unsigned        IdWidth          = 1,      // Width of aid/rid
-  parameter int unsigned        NrHarts          = 1,
-  parameter int unsigned        BusWidth         = 32,
-  parameter int unsigned        DmBaseAddress    = 'h1000, // default to non-zero page
-  // Bitmask to select physically available harts for systems
-  // that don't use hart numbers in a contiguous fashion.
-  parameter logic [NrHarts-1:0] SelectableHarts  = {NrHarts{1'b1}}
-) (
-  input  logic                  clk_i,           // clock
-  // asynchronous reset active low, connect PoR here, not the system reset
-  input  logic                  rst_ni,
-  input  logic                  testmode_i,
-  output logic                  ndmreset_o,      // non-debug module reset
-  output logic                  dmactive_o,      // debug module is active
-  output logic [NrHarts-1:0]    debug_req_o,     // async debug request
-  // communicate whether the hart is unavailable (e.g.: power down)
-  input  logic [NrHarts-1:0]    unavailable_i,
-  input  dm::hartinfo_t [NrHarts-1:0]  hartinfo_i,
-
-  input  logic                  slave_req_i,
-  // OBI grant for slave_req_i (not present on dm_top)
-  output logic                  slave_gnt_o,
-  input  logic                  slave_we_i,
-  input  logic [BusWidth-1:0]   slave_addr_i,
-  input  logic [BusWidth/8-1:0] slave_be_i,
-  input  logic [BusWidth-1:0]   slave_wdata_i,
-  // Address phase transaction identifier (not present on dm_top)
-  input  logic [IdWidth-1:0]    slave_aid_i,
-  // OBI rvalid signal (end of response phase for reads/writes) (not present on dm_top)
-  output logic                  slave_rvalid_o,
-  output logic [BusWidth-1:0]   slave_rdata_o,
-  // Response phase transaction identifier (not present on dm_top)
-  output logic [IdWidth-1:0]    slave_rid_o,
-
-  output logic                  master_req_o,
-  output logic [BusWidth-1:0]   master_addr_o,   // Renamed according to OBI spec
-  output logic                  master_we_o,
-  output logic [BusWidth-1:0]   master_wdata_o,
-  output logic [BusWidth/8-1:0] master_be_o,
-  input  logic                  master_gnt_i,
-  input  logic                  master_rvalid_i, // Renamed according to OBI spec
-  input  logic [BusWidth-1:0]   master_rdata_i,  // Renamed according to OBI spec
-
-  // Connection to DTM - compatible to RocketChip Debug Module
-  input  logic                  dmi_rst_ni,
-  input  logic                  dmi_req_valid_i,
-  output logic                  dmi_req_ready_o,
-  input  dm::dmi_req_t          dmi_req_i,
-
-  output logic                  dmi_resp_valid_o,
-  input  logic                  dmi_resp_ready_i,
-  output dm::dmi_resp_t         dmi_resp_o
-);
-
-  // Slave response phase (rvalid and identifier)
-  logic               slave_rvalid_q;
-  logic [IdWidth-1:0] slave_rid_q;
-
-  // dm_top instance
-  dm_top #(
-    .NrHarts                 ( NrHarts               ),
-    .BusWidth                ( BusWidth              ),
-    .DmBaseAddress           ( DmBaseAddress         ),
-    .SelectableHarts         ( SelectableHarts       )
-  ) i_dm_top (
-    .clk_i                   ( clk_i                 ),
-    .rst_ni                  ( rst_ni                ),
-    .testmode_i              ( testmode_i            ),
-    .ndmreset_o              ( ndmreset_o            ),
-    .dmactive_o              ( dmactive_o            ),
-    .debug_req_o             ( debug_req_o           ),
-    .unavailable_i           ( unavailable_i         ),
-    .hartinfo_i              ( hartinfo_i            ),
-
-    .slave_req_i             ( slave_req_i           ),
-    .slave_we_i              ( slave_we_i            ),
-    .slave_addr_i            ( slave_addr_i          ),
-    .slave_be_i              ( slave_be_i            ),
-    .slave_wdata_i           ( slave_wdata_i         ),
-    .slave_rdata_o           ( slave_rdata_o         ),
-
-    .master_req_o            ( master_req_o          ),
-    .master_add_o            ( master_addr_o         ), // Renamed according to OBI spec
-    .master_we_o             ( master_we_o           ),
-    .master_wdata_o          ( master_wdata_o        ),
-    .master_be_o             ( master_be_o           ),
-    .master_gnt_i            ( master_gnt_i          ),
-    .master_r_valid_i        ( master_rvalid_i       ), // Renamed according to OBI spec
-    .master_r_rdata_i        ( master_rdata_i        ), // Renamed according to OBI spec
-
-    .dmi_rst_ni              ( dmi_rst_ni            ),
-    .dmi_req_valid_i         ( dmi_req_valid_i       ),
-    .dmi_req_ready_o         ( dmi_req_ready_o       ),
-    .dmi_req_i               ( dmi_req_i             ),
-
-    .dmi_resp_valid_o        ( dmi_resp_valid_o      ),
-    .dmi_resp_ready_i        ( dmi_resp_ready_i      ),
-    .dmi_resp_o              ( dmi_resp_o            )
-  );
-
-  // Extension to wrap dm_top as an OBI-compliant module
-  //
-  // dm_top has an implied rvalid pulse the cycle after its granted request.
-
-  // Registers
-  always_ff @(posedge clk_i or negedge rst_ni) begin : obi_regs
-    if (!rst_ni) begin
-      slave_rvalid_q   <= 1'b0;
-      slave_rid_q      <= 'b0;
-    end else begin
-      if (slave_req_i && slave_gnt_o) begin // 1 cycle pulse on rvalid for every granted request
-        slave_rvalid_q <= 1'b1;
-        slave_rid_q    <= slave_aid_i;      // Mirror aid to rid
-      end else begin
-        slave_rvalid_q <= 1'b0;             // rid is don't care if rvalid = 0
-      end
-    end
-  end
-
-  assign slave_gnt_o = 1'b1;                // Always receptive to request (slave_req_i)
-  assign slave_rvalid_o = slave_rvalid_q;
-  assign slave_rid_o = slave_rid_q;
-
-endmodule : dm_obi_top
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_sba.sv b/hw/vendor/pulp_riscv_dbg/src/dm_sba.sv
index 37537e9509cfb..1c31c52eb7c4c 100644
--- a/hw/vendor/pulp_riscv_dbg/src/dm_sba.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_sba.sv
@@ -30,6 +30,8 @@ module dm_sba #(
   output logic [BusWidth/8-1:0]  master_be_o,
   input  logic                   master_gnt_i,
   input  logic                   master_r_valid_i,
+  input  logic                   master_r_err_i,
+  input  logic                   master_r_other_err_i, // *other_err_i has priority over *err_i
   input  logic [BusWidth-1:0]    master_r_rdata_i,
 
   input  logic [BusWidth-1:0]    sbaddress_i,
@@ -53,6 +55,7 @@ module dm_sba #(
   output logic [2:0]             sberror_o // bus error occurred
 );
 
+  localparam int BeIdxWidth = $clog2(BusWidth/8);
   dm::sba_state_e state_d, state_q;
 
   logic [BusWidth-1:0]           address;
@@ -61,7 +64,7 @@ module dm_sba #(
   logic                          we;
   logic [BusWidth/8-1:0]         be;
   logic [BusWidth/8-1:0]         be_mask;
-  logic [$clog2(BusWidth/8)-1:0] be_idx;
+  logic [BeIdxWidth-1:0] be_idx;
 
   assign sbbusy_o = logic'(state_q != dm::Idle);
 
@@ -85,16 +88,26 @@ module dm_sba #(
     endcase
   end
 
+  logic [BusWidth-1:0] sbaccess_mask;
+  assign sbaccess_mask = {BusWidth{1'b1}} << sbaccess_i;
+
+  logic addr_incr_en;
+  logic [BusWidth-1:0] addr_incr;
+  assign addr_incr = (addr_incr_en) ? (BusWidth'(1'b1) << sbaccess_i) : '0;
+  assign sbaddress_o = sbaddress_i + addr_incr;
+
+
   always_comb begin : p_fsm
     req     = 1'b0;
     address = sbaddress_i;
     we      = 1'b0;
     be      = '0;
-    be_idx  = sbaddress_i[$clog2(BusWidth/8)-1:0];
+    be_idx  = sbaddress_i[BeIdxWidth-1:0];
 
     sberror_o       = '0;
     sberror_valid_o = 1'b0;
-    sbaddress_o     = sbaddress_i;
+
+    addr_incr_en    = 1'b0;
 
     state_d = state_q;
 
@@ -125,7 +138,16 @@ module dm_sba #(
         if (sbdata_valid_o) begin
           state_d = dm::Idle;
           // auto-increment address
-          if (sbautoincrement_i) sbaddress_o = sbaddress_i + (32'h1 << sbaccess_i);
+          addr_incr_en = sbautoincrement_i;
+          // check whether an "other" error has been encountered.
+          if (master_r_other_err_i) begin
+            sberror_valid_o = 1'b1;
+            sberror_o = 3'd7;
+          // check whether there was a bus error (== bad address).
+          end else if (master_r_err_i) begin
+            sberror_valid_o = 1'b1;
+            sberror_o = 3'd2;
+          end
         end
       end
 
@@ -133,7 +155,16 @@ module dm_sba #(
         if (sbdata_valid_o) begin
           state_d = dm::Idle;
           // auto-increment address
-          if (sbautoincrement_i) sbaddress_o = sbaddress_i + (32'h1 << sbaccess_i);
+          addr_incr_en = sbautoincrement_i;
+          // check whether an "other" error has been encountered.
+          if (master_r_other_err_i) begin
+            sberror_valid_o = 1'b1;
+            sberror_o = 3'd7;
+          // check whether there was a bus error (== bad address).
+          end else if (master_r_err_i) begin
+            sberror_valid_o = 1'b1;
+            sberror_o = 3'd2;
+          end
         end
       end
 
@@ -141,7 +172,7 @@ module dm_sba #(
     endcase
 
     // handle error case
-    if (sbaccess_i > $clog2(BusWidth/8) && state_q != dm::Idle) begin
+    if (32'(sbaccess_i) > BeIdxWidth && state_q != dm::Idle) begin
       req             = 1'b0;
       state_d         = dm::Idle;
       sberror_valid_o = 1'b1;
@@ -149,7 +180,7 @@ module dm_sba #(
     end
 
     //if sbaccess_i lsbs of address are not 0 - report misalignment error
-    if (|(sbaddress_i & ~('1<<sbaccess_i)) && state_q != dm::Idle) begin
+    if (|(sbaddress_i & ~sbaccess_mask) && state_q != dm::Idle) begin
       req             = 1'b0;
       state_d         = dm::Idle;
       sberror_valid_o = 1'b1;
@@ -166,13 +197,15 @@ module dm_sba #(
     end
   end
 
+  logic [BeIdxWidth-1:0] be_idx_masked;
+  assign be_idx_masked   = be_idx & BeIdxWidth'(sbaccess_mask);
   assign master_req_o    = req;
   assign master_add_o    = address[BusWidth-1:0];
   assign master_we_o     = we;
-  assign master_wdata_o  = sbdata_i[BusWidth-1:0] << (8*(be_idx & ('1<<sbaccess_i)));
+  assign master_wdata_o  = sbdata_i[BusWidth-1:0] << (8 * be_idx_masked);
   assign master_be_o     = be[BusWidth/8-1:0];
   assign gnt             = master_gnt_i;
   assign sbdata_valid_o  = master_r_valid_i;
-  assign sbdata_o        = master_r_rdata_i[BusWidth-1:0] >> (8*(be_idx & '1<<sbaccess_i));
+  assign sbdata_o        = master_r_rdata_i[BusWidth-1:0] >> (8 * be_idx_masked);
 
 endmodule : dm_sba
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_top.sv b/hw/vendor/pulp_riscv_dbg/src/dm_top.sv
new file mode 100644
index 0000000000000..ce71d07001f92
--- /dev/null
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_top.sv
@@ -0,0 +1,225 @@
+/* Copyright 2018 ETH Zurich and University of Bologna.
+* Copyright and related rights are licensed under the Solderpad Hardware
+* License, Version 0.51 (the “License”); you may not use this file except in
+* compliance with the License.  You may obtain a copy of the License at
+* http://solderpad.org/licenses/SHL-0.51. Unless required by applicable law
+* or agreed to in writing, software, hardware and materials distributed under
+* this License is distributed on an “AS IS” BASIS, WITHOUT WARRANTIES OR
+* CONDITIONS OF ANY KIND, either express or implied. See the License for the
+* specific language governing permissions and limitations under the License.
+*
+* File:   dm_top.sv
+* Author: Florian Zaruba <zarubaf@iis.ee.ethz.ch>
+* Date:   30.6.2018
+*
+* Description: Top-level of debug module (DM). This is an AXI-Slave.
+*              DTM protocol is equal to SiFives debug protocol to leverage
+*              SW infrastructure re-use. As of version 0.13
+*/
+
+module dm_top #(
+  parameter int unsigned        NrHarts          = 1,
+  parameter int unsigned        BusWidth         = 32,
+  parameter int unsigned        DmBaseAddress    = 'h1000, // default to non-zero page
+  // Bitmask to select physically available harts for systems
+  // that don't use hart numbers in a contiguous fashion.
+  parameter logic [NrHarts-1:0] SelectableHarts  = {NrHarts{1'b1}},
+  // toggle new behavior to drive master_be_o during a read
+  parameter bit                 ReadByteEnable   = 1
+) (
+  input  logic                  clk_i,       // clock
+  // asynchronous reset active low, connect PoR here, not the system reset
+  input  logic                  rst_ni,
+  input  logic                  testmode_i,
+  output logic                  ndmreset_o,  // non-debug module reset
+  output logic                  dmactive_o,  // debug module is active
+  output logic [NrHarts-1:0]    debug_req_o, // async debug request
+  // communicate whether the hart is unavailable (e.g.: power down)
+  input  logic [NrHarts-1:0]    unavailable_i,
+  input  dm::hartinfo_t [NrHarts-1:0] hartinfo_i,
+
+  input  logic                  slave_req_i,
+  input  logic                  slave_we_i,
+  input  logic [BusWidth-1:0]   slave_addr_i,
+  input  logic [BusWidth/8-1:0] slave_be_i,
+  input  logic [BusWidth-1:0]   slave_wdata_i,
+  output logic [BusWidth-1:0]   slave_rdata_o,
+
+  output logic                  master_req_o,
+  output logic [BusWidth-1:0]   master_add_o,
+  output logic                  master_we_o,
+  output logic [BusWidth-1:0]   master_wdata_o,
+  output logic [BusWidth/8-1:0] master_be_o,
+  input  logic                  master_gnt_i,
+  input  logic                  master_r_valid_i,
+  input  logic                  master_r_err_i,
+  input  logic                  master_r_other_err_i, // *other_err_i has priority over *err_i
+  input  logic [BusWidth-1:0]   master_r_rdata_i,
+
+  // Connection to DTM - compatible to RocketChip Debug Module
+  input  logic                  dmi_rst_ni,
+  input  logic                  dmi_req_valid_i,
+  output logic                  dmi_req_ready_o,
+  input  dm::dmi_req_t          dmi_req_i,
+
+  output logic                  dmi_resp_valid_o,
+  input  logic                  dmi_resp_ready_i,
+  output dm::dmi_resp_t         dmi_resp_o
+);
+
+  // Debug CSRs
+  logic [NrHarts-1:0]               halted;
+  // logic [NrHarts-1:0]               running;
+  logic [NrHarts-1:0]               resumeack;
+  logic [NrHarts-1:0]               haltreq;
+  logic [NrHarts-1:0]               resumereq;
+  logic                             clear_resumeack;
+  logic                             cmd_valid;
+  dm::command_t                     cmd;
+
+  logic                             cmderror_valid;
+  dm::cmderr_e                      cmderror;
+  logic                             cmdbusy;
+  logic [dm::ProgBufSize-1:0][31:0] progbuf;
+  logic [dm::DataCount-1:0][31:0]   data_csrs_mem;
+  logic [dm::DataCount-1:0][31:0]   data_mem_csrs;
+  logic                             data_valid;
+  logic [19:0]                      hartsel;
+  // System Bus Access Module
+  logic [BusWidth-1:0]              sbaddress_csrs_sba;
+  logic [BusWidth-1:0]              sbaddress_sba_csrs;
+  logic                             sbaddress_write_valid;
+  logic                             sbreadonaddr;
+  logic                             sbautoincrement;
+  logic [2:0]                       sbaccess;
+  logic                             sbreadondata;
+  logic [BusWidth-1:0]              sbdata_write;
+  logic                             sbdata_read_valid;
+  logic                             sbdata_write_valid;
+  logic [BusWidth-1:0]              sbdata_read;
+  logic                             sbdata_valid;
+  logic                             sbbusy;
+  logic                             sberror_valid;
+  logic [2:0]                       sberror;
+
+
+  dm_csrs #(
+    .NrHarts(NrHarts),
+    .BusWidth(BusWidth),
+    .SelectableHarts(SelectableHarts)
+  ) i_dm_csrs (
+    .clk_i,
+    .rst_ni,
+    .testmode_i,
+    .dmi_rst_ni,
+    .dmi_req_valid_i,
+    .dmi_req_ready_o,
+    .dmi_req_i,
+    .dmi_resp_valid_o,
+    .dmi_resp_ready_i,
+    .dmi_resp_o,
+    .ndmreset_o,
+    .dmactive_o,
+    .hartsel_o               ( hartsel               ),
+    .hartinfo_i,
+    .halted_i                ( halted                ),
+    .unavailable_i,
+    .resumeack_i             ( resumeack             ),
+    .haltreq_o               ( haltreq               ),
+    .resumereq_o             ( resumereq             ),
+    .clear_resumeack_o       ( clear_resumeack       ),
+    .cmd_valid_o             ( cmd_valid             ),
+    .cmd_o                   ( cmd                   ),
+    .cmderror_valid_i        ( cmderror_valid        ),
+    .cmderror_i              ( cmderror              ),
+    .cmdbusy_i               ( cmdbusy               ),
+    .progbuf_o               ( progbuf               ),
+    .data_i                  ( data_mem_csrs         ),
+    .data_valid_i            ( data_valid            ),
+    .data_o                  ( data_csrs_mem         ),
+    .sbaddress_o             ( sbaddress_csrs_sba    ),
+    .sbaddress_i             ( sbaddress_sba_csrs    ),
+    .sbaddress_write_valid_o ( sbaddress_write_valid ),
+    .sbreadonaddr_o          ( sbreadonaddr          ),
+    .sbautoincrement_o       ( sbautoincrement       ),
+    .sbaccess_o              ( sbaccess              ),
+    .sbreadondata_o          ( sbreadondata          ),
+    .sbdata_o                ( sbdata_write          ),
+    .sbdata_read_valid_o     ( sbdata_read_valid     ),
+    .sbdata_write_valid_o    ( sbdata_write_valid    ),
+    .sbdata_i                ( sbdata_read           ),
+    .sbdata_valid_i          ( sbdata_valid          ),
+    .sbbusy_i                ( sbbusy                ),
+    .sberror_valid_i         ( sberror_valid         ),
+    .sberror_i               ( sberror               )
+  );
+
+  dm_sba #(
+    .BusWidth(BusWidth),
+    .ReadByteEnable(ReadByteEnable)
+  ) i_dm_sba (
+    .clk_i,
+    .rst_ni,
+    .dmactive_i              ( dmactive_o            ),
+
+    .master_req_o,
+    .master_add_o,
+    .master_we_o,
+    .master_wdata_o,
+    .master_be_o,
+    .master_gnt_i,
+    .master_r_valid_i,
+    .master_r_err_i,
+    .master_r_other_err_i,
+    .master_r_rdata_i,
+
+    .sbaddress_i             ( sbaddress_csrs_sba    ),
+    .sbaddress_o             ( sbaddress_sba_csrs    ),
+    .sbaddress_write_valid_i ( sbaddress_write_valid ),
+    .sbreadonaddr_i          ( sbreadonaddr          ),
+    .sbautoincrement_i       ( sbautoincrement       ),
+    .sbaccess_i              ( sbaccess              ),
+    .sbreadondata_i          ( sbreadondata          ),
+    .sbdata_i                ( sbdata_write          ),
+    .sbdata_read_valid_i     ( sbdata_read_valid     ),
+    .sbdata_write_valid_i    ( sbdata_write_valid    ),
+    .sbdata_o                ( sbdata_read           ),
+    .sbdata_valid_o          ( sbdata_valid          ),
+    .sbbusy_o                ( sbbusy                ),
+    .sberror_valid_o         ( sberror_valid         ),
+    .sberror_o               ( sberror               )
+  );
+
+  dm_mem #(
+    .NrHarts(NrHarts),
+    .BusWidth(BusWidth),
+    .SelectableHarts(SelectableHarts),
+    .DmBaseAddress(DmBaseAddress)
+  ) i_dm_mem (
+    .clk_i,
+    .rst_ni,
+    .debug_req_o,
+    .hartsel_i               ( hartsel               ),
+    .haltreq_i               ( haltreq               ),
+    .resumereq_i             ( resumereq             ),
+    .clear_resumeack_i       ( clear_resumeack       ),
+    .halted_o                ( halted                ),
+    .resuming_o              ( resumeack             ),
+    .cmd_valid_i             ( cmd_valid             ),
+    .cmd_i                   ( cmd                   ),
+    .cmderror_valid_o        ( cmderror_valid        ),
+    .cmderror_o              ( cmderror              ),
+    .cmdbusy_o               ( cmdbusy               ),
+    .progbuf_i               ( progbuf               ),
+    .data_i                  ( data_csrs_mem         ),
+    .data_o                  ( data_mem_csrs         ),
+    .data_valid_o            ( data_valid            ),
+    .req_i                   ( slave_req_i           ),
+    .we_i                    ( slave_we_i            ),
+    .addr_i                  ( slave_addr_i          ),
+    .wdata_i                 ( slave_wdata_i         ),
+    .be_i                    ( slave_be_i            ),
+    .rdata_o                 ( slave_rdata_o         )
+  );
+
+endmodule : dm_top

PATCH_EOF
