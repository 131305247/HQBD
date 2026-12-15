#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/prim/rtl/prim_ram_1p_scr.sv b/hw/ip/prim/rtl/prim_ram_1p_scr.sv
index c271f708a2b92..db76719123fe2 100644
--- a/hw/ip/prim/rtl/prim_ram_1p_scr.sv
+++ b/hw/ip/prim/rtl/prim_ram_1p_scr.sv
@@ -38,7 +38,6 @@ module prim_ram_1p_scr import prim_ram_1p_pkg::*; #(
   parameter  int NumDiffRounds       = 2,
   // This parameter governs the block-width of additional diffusion layers.
   // For intra-byte diffusion, set this parameter to 8.
-  // Note that DataBitsPerMask must be a multiple of this parameter.
   parameter  int DiffWidth           = DataBitsPerMask,
   // Number of address scrambling rounds. Setting this to 0 disables address scrambling.
   parameter  int NumAddrScrRounds    = 2,
@@ -102,7 +101,7 @@ module prim_ram_1p_scr import prim_ram_1p_pkg::*; #(
 
   // The depth needs to be a power of 2 in case address scrambling is turned on
   `ASSERT_INIT(DepthPow2Check_A, NumAddrScrRounds <= '0 || 2**$clog2(Depth) == Depth)
-  `ASSERT_INIT(DiffWidthAligned_A, (DataBitsPerMask % DiffWidth) == 0)
+  `ASSERT_INIT(DiffWidthMinimum_A, DiffWidth >= 4)
   `ASSERT_INIT(DiffWidthWithParity_A, EnableParity && (DiffWidth == 8) || !EnableParity)
 
   //////////////////////////////
diff --git a/hw/ip/prim_generic/rtl/prim_generic_ram_1p.sv b/hw/ip/prim_generic/rtl/prim_generic_ram_1p.sv
index 31ea2ca938026..1da54485c3362 100644
--- a/hw/ip/prim_generic/rtl/prim_generic_ram_1p.sv
+++ b/hw/ip/prim_generic/rtl/prim_generic_ram_1p.sv
@@ -25,6 +25,9 @@ module prim_generic_ram_1p import prim_ram_1p_pkg::*; #(
   input ram_1p_cfg_t       cfg_i
 );
 
+  // Width must be fully divisible by DataBitsPerMask
+  `ASSERT_INIT(DataBitsPerMaskCheck_A, (Width % DataBitsPerMask) == 0)
+
   logic unused_cfg;
   assign unused_cfg = ^cfg_i;
 
diff --git a/hw/ip/tlul/rtl/tlul_adapter_sram.sv b/hw/ip/tlul/rtl/tlul_adapter_sram.sv
index 4d6b1505d299d..87c03eb48ed38 100644
--- a/hw/ip/tlul/rtl/tlul_adapter_sram.sv
+++ b/hw/ip/tlul/rtl/tlul_adapter_sram.sv
@@ -10,6 +10,12 @@
  * - Intentionally omitted BaseAddr in case of multiple memory maps are used in a SoC,
  *   it means that aliasing can happen if target device size in TL-UL crossbar is bigger
  *   than SRAM size
+ * - At most one of EnableDataIntgGen / EnableDataIntgPt can be enabled. However it
+ *   possible for both to be disabled.
+ *   A module can neither generate an integrity response nor pass through any pre-existing
+ *   integrity.  This might be the case for non-security critical memories where there is
+ *   no stored integrity AND another entity upstream is already generating returning integrity.
+ *   There is however no case where EnableDataIntgGen and EnableDataIntgPt are both true.
  */
 module tlul_adapter_sram import tlul_pkg::*; #(
   parameter int SramAw            = 12,
@@ -20,7 +26,11 @@ module tlul_adapter_sram import tlul_pkg::*; #(
   parameter bit ErrOnRead         = 0,  // 1: Reads not allowed, automatically error
   parameter bit CmdIntgCheck      = 0,  // 1: Enable command integrity check
   parameter bit EnableRspIntgGen  = 0,  // 1: Generate response integrity
-  parameter bit EnableDataIntgGen = 0   // 1: Generate data integrity
+  parameter bit EnableDataIntgGen = 0,  // 1: Generate response data integrity
+  parameter bit EnableDataIntgPt  = 0,  // 1: Passthrough command/response data integrity
+  localparam int WidthMult        = SramDw / top_pkg::TL_DW,
+  localparam int IntgWidth        = tlul_pkg::DataIntgWidth * WidthMult,
+  localparam int DataOutW         = EnableDataIntgPt ? SramDw + IntgWidth : SramDw
 ) (
   input   clk_i,
   input   rst_ni,
@@ -33,21 +43,20 @@ module tlul_adapter_sram import tlul_pkg::*; #(
   input   tl_instr_en_e     en_ifetch_i,
 
   // SRAM interface
-  output logic              req_o,
-  input                     gnt_i,
-  output logic              we_o,
-  output logic [SramAw-1:0] addr_o,
-  output logic [SramDw-1:0] wdata_o,
-  output logic [SramDw-1:0] wmask_o,
-  output logic              intg_error_o,
-  input        [SramDw-1:0] rdata_i,
-  input                     rvalid_i,
-  input        [1:0]        rerror_i // 2 bit error [1]: Uncorrectable, [0]: Correctable
+  output logic                req_o,
+  input                       gnt_i,
+  output logic                we_o,
+  output logic [SramAw-1:0]   addr_o,
+  output logic [DataOutW-1:0] wdata_o,
+  output logic [DataOutW-1:0] wmask_o,
+  output logic                intg_error_o,
+  input        [DataOutW-1:0] rdata_i,
+  input                       rvalid_i,
+  input        [1:0]          rerror_i // 2 bit error [1]: Uncorrectable, [0]: Correctable
 );
 
   localparam int SramByte = SramDw/8;
   localparam int DataBitWidth = prim_util_pkg::vbits(SramByte);
-  localparam int WidthMult = SramDw / top_pkg::TL_DW;
   localparam int WoffsetWidth = (SramByte == top_pkg::TL_DBW) ? 1 :
                                 DataBitWidth - prim_util_pkg::vbits(top_pkg::TL_DBW);
 
@@ -71,6 +80,7 @@ module tlul_adapter_sram import tlul_pkg::*; #(
 
   typedef struct packed {
     logic [top_pkg::TL_DW-1:0] data ;
+    logic [DataIntgWidth-1:0]  data_intg ;
     logic                      error ;
   } rsp_t ;
 
@@ -152,7 +162,7 @@ module tlul_adapter_sram import tlul_pkg::*; #(
       d_sink   : 1'b0,
       d_data   : (d_valid && rspfifo_rvalid && reqfifo_rdata.op == OpRead)
                  ? rspfifo_rdata.data : '0,
-      d_user   : TL_D_USER_DEFAULT,
+      d_user   : '{default: '1, data_intg: d_valid ? rspfifo_rdata.data_intg : '1},
       d_error  : d_valid && d_error,
 
       a_ready  : (gnt_i | error_internal) & reqfifo_wready & sramreqfifo_wready
@@ -188,10 +198,23 @@ module tlul_adapter_sram import tlul_pkg::*; #(
     assign woffset = '0;
   end
 
-  // Convert byte mask to SRAM bit mask for writes, and only forward valid data
+  // The size of the data/wmask depends on whether passthrough integrity is enabled.
+  // If passthrough integrity is enabled, the data is concatenated with the integrity passed through
+  // the user bits.  Otherwise, it is the data only.
+  localparam int DataWidth = EnableDataIntgPt ? top_pkg::TL_DW + DataIntgWidth : top_pkg::TL_DW;
+
+  // Final combined wmask / wdata
+  logic [WidthMult-1:0][DataWidth-1:0] wmask_combined;
+  logic [WidthMult-1:0][DataWidth-1:0] wdata_combined;
+
+  // Original tlul portion
   logic [WidthMult-1:0][top_pkg::TL_DW-1:0] wmask_int;
   logic [WidthMult-1:0][top_pkg::TL_DW-1:0] wdata_int;
 
+  // Integrity portion
+  logic [WidthMult-1:0][DataIntgWidth-1:0] wmask_intg;
+  logic [WidthMult-1:0][DataIntgWidth-1:0] wdata_intg;
+
   always_comb begin
     wmask_int = '0;
     wdata_int = '0;
@@ -204,8 +227,36 @@ module tlul_adapter_sram import tlul_pkg::*; #(
     end
   end
 
-  assign wmask_o = wmask_int;
-  assign wdata_o = wdata_int;
+  // TODO: The logic below is incomplete.  If the adapter detects a write is NOT
+  // the full word, it must read back the other parts of the data from memory and
+  // re-generate the integrity.
+  // Since that will cause back-pressure to the upstream agent and likely substantial
+  // change into this module, it is left to a different PR.
+  always_comb begin
+    wmask_intg  = '0;
+    wdata_intg  = '0;
+
+    if (tl_i.a_valid) begin
+      wmask_intg[woffset] = '1;
+      wdata_intg[woffset] = tl_i.a_user.data_intg;
+    end
+  end
+
+  for (genvar i = 0; i < WidthMult; i++) begin : gen_write_output
+    if (EnableDataIntgPt) begin : gen_combined_output
+      assign wmask_combined[i] = {wmask_intg[i], wmask_int[i]};
+      assign wdata_combined[i] = {wdata_intg[i], wdata_int[i]};
+    end else begin : gen_ft_output
+      logic unused_w;
+      assign wmask_combined[i] = wmask_int[i];
+      assign wdata_combined[i] = wdata_int[i];
+      assign unused_w = |wmask_intg & |wdata_intg;
+    end
+  end
+
+  assign wmask_o = wmask_combined;
+  assign wdata_o = wdata_combined;
+
 
   // Begin: Request Error Detection
 
@@ -287,15 +338,20 @@ module tlul_adapter_sram import tlul_pkg::*; #(
   assign rspfifo_wvalid = rvalid_i & reqfifo_rvalid;
 
   // Make sure only requested bytes are forwarded
-  logic [WidthMult-1:0][top_pkg::TL_DW-1:0] rdata;
-  logic [WidthMult-1:0][top_pkg::TL_DW-1:0] rmask;
-  //logic [SramDw-1:0] rmask;
-  logic [top_pkg::TL_DW-1:0] rdata_tlword;
-
-  always_comb begin
-    rmask = '0;
-    for (int i = 0 ; i < top_pkg::TL_DW/8 ; i++) begin
-      rmask[sramreqfifo_rdata.woffset][8*i +: 8] = {8{sramreqfifo_rdata.mask[i]}};
+  logic [WidthMult-1:0][DataWidth-1:0] rdata;
+  logic [WidthMult-1:0][DataWidth-1:0] rmask;
+  logic [DataWidth-1:0] rdata_tlword;
+
+  // When passing through data integrity, we must feedback the entire
+  // read data, otherwise the stored integrity will not calculate correctly
+  if (EnableDataIntgPt) begin : gen_no_rmask
+    assign rmask = {DataOutW{|sramreqfifo_rdata.mask}};
+  end else begin : gen_rmask
+    always_comb begin
+      rmask = '0;
+      for (int i = 0 ; i < top_pkg::TL_DW/8 ; i++) begin
+        rmask[sramreqfifo_rdata.woffset][8*i +: 8] = {8{sramreqfifo_rdata.mask[i]}};
+      end
     end
   end
 
@@ -303,8 +359,9 @@ module tlul_adapter_sram import tlul_pkg::*; #(
   assign rdata_tlword = rdata[sramreqfifo_rdata.woffset];
 
   assign rspfifo_wdata  = '{
-    data : rdata_tlword,
-    error: rerror_i[1] // Only care for Uncorrectable error
+    data      : rdata_tlword[top_pkg::TL_DW-1:0],
+    data_intg : EnableDataIntgPt ? rdata_tlword[DataWidth-1 -: DataIntgWidth] : '1,
+    error     : rerror_i[1] // Only care for Uncorrectable error
   };
   assign rspfifo_rready = (reqfifo_rdata.op == OpRead & ~reqfifo_rdata.error)
                         ? reqfifo_rready : 1'b0 ;
@@ -405,7 +462,10 @@ module tlul_adapter_sram import tlul_pkg::*; #(
   `ASSERT_INIT(adapterNoReadOrWrite, (ErrOnWrite & ErrOnRead) == 0)
 
   `ASSERT_INIT(SramDwHasByteGranularity_A, SramDw % 8 == 0)
-  `ASSERT_INIT(SramDwIsMultipleOfTlUlWidth_A, SramDw % top_pkg::TL_DW == 0)
+  `ASSERT_INIT(SramDwIsMultipleOfTlulWidth_A, SramDw % top_pkg::TL_DW == 0)
+
+  // These parameter options cannot both be true at the same time
+  `ASSERT_INIT(DataIntgOptions_A, ~(EnableDataIntgGen & EnableDataIntgPt))
 
   // make sure outputs are defined
   `ASSERT_KNOWN(TlOutKnown_A,    tl_o   )
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index d778c6e969d37..faac82eb0fe6c 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -768,8 +768,8 @@ module top_earlgrey #(
   logic        ram_main_we;
   logic        ram_main_intg_err;
   logic [14:0] ram_main_addr;
-  logic [31:0] ram_main_wdata;
-  logic [31:0] ram_main_wmask;
+  logic [38:0] ram_main_wdata;
+  logic [38:0] ram_main_wmask;
   logic [38:0] ram_main_rdata;
   logic        ram_main_rvalid;
   logic [1:0]  ram_main_rerror;
@@ -780,7 +780,8 @@ module top_earlgrey #(
     .Outstanding(2),
     .CmdIntgCheck(1),
     .EnableRspIntgGen(1),
-    .EnableDataIntgGen(1)  // TODO: Needs to be updated for integrity passthrough
+    .EnableDataIntgGen(0),
+    .EnableDataIntgPt(1)
   ) u_tl_adapter_ram_main (
     .clk_i   (clkmgr_aon_clocks.clk_main_infra),
     .rst_ni   (rstmgr_aon_resets.rst_sys_n[rstmgr_pkg::Domain0Sel]),
@@ -794,7 +795,7 @@ module top_earlgrey #(
     .wdata_o     (ram_main_wdata),
     .wmask_o     (ram_main_wmask),
     .intg_error_o(ram_main_intg_err),
-    .rdata_i     (ram_main_rdata[31:0]),
+    .rdata_i     (ram_main_rdata),
     .rvalid_i    (ram_main_rvalid),
     .rerror_i    (ram_main_rerror)
   );
@@ -804,7 +805,9 @@ module top_earlgrey #(
     .Depth(32768),
     .EnableParity(0),
     .LfsrWidth(32),
-    .StatePerm(RndCnstSramCtrlMainSramLfsrPerm)
+    .StatePerm(RndCnstSramCtrlMainSramLfsrPerm),
+    .DataBitsPerMask(1), // TODO: Temporary change to ensure byte updates can still be done
+    .DiffWidth(8)
   ) u_ram1p_ram_main (
     .clk_i   (clkmgr_aon_clocks.clk_main_infra),
     .rst_ni   (rstmgr_aon_resets.rst_sys_n[rstmgr_pkg::Domain0Sel]),
@@ -821,8 +824,8 @@ module top_earlgrey #(
     .gnt_o       (ram_main_gnt),
     .write_i     (ram_main_we),
     .addr_i      (ram_main_addr),
-    .wdata_i     (39'(ram_main_wdata)),
-    .wmask_i     (39'(ram_main_wmask)),
+    .wdata_i     (ram_main_wdata),
+    .wmask_i     (ram_main_wmask),
     .rdata_o     (ram_main_rdata),
     .rvalid_o    (ram_main_rvalid),
     .rerror_o    (ram_main_rerror),
@@ -839,8 +842,8 @@ module top_earlgrey #(
   logic        ram_ret_aon_we;
   logic        ram_ret_aon_intg_err;
   logic [9:0] ram_ret_aon_addr;
-  logic [31:0] ram_ret_aon_wdata;
-  logic [31:0] ram_ret_aon_wmask;
+  logic [38:0] ram_ret_aon_wdata;
+  logic [38:0] ram_ret_aon_wmask;
   logic [38:0] ram_ret_aon_rdata;
   logic        ram_ret_aon_rvalid;
   logic [1:0]  ram_ret_aon_rerror;
@@ -851,7 +854,8 @@ module top_earlgrey #(
     .Outstanding(2),
     .CmdIntgCheck(1),
     .EnableRspIntgGen(1),
-    .EnableDataIntgGen(1)  // TODO: Needs to be updated for integrity passthrough
+    .EnableDataIntgGen(0),
+    .EnableDataIntgPt(1)
   ) u_tl_adapter_ram_ret_aon (
     .clk_i   (clkmgr_aon_clocks.clk_io_div4_infra),
     .rst_ni   (rstmgr_aon_resets.rst_sys_io_div4_n[rstmgr_pkg::DomainAonSel]),
@@ -865,7 +869,7 @@ module top_earlgrey #(
     .wdata_o     (ram_ret_aon_wdata),
     .wmask_o     (ram_ret_aon_wmask),
     .intg_error_o(ram_ret_aon_intg_err),
-    .rdata_i     (ram_ret_aon_rdata[31:0]),
+    .rdata_i     (ram_ret_aon_rdata),
     .rvalid_i    (ram_ret_aon_rvalid),
     .rerror_i    (ram_ret_aon_rerror)
   );
@@ -875,7 +879,9 @@ module top_earlgrey #(
     .Depth(1024),
     .EnableParity(0),
     .LfsrWidth(32),
-    .StatePerm(RndCnstSramCtrlRetAonSramLfsrPerm)
+    .StatePerm(RndCnstSramCtrlRetAonSramLfsrPerm),
+    .DataBitsPerMask(1), // TODO: Temporary change to ensure byte updates can still be done
+    .DiffWidth(8)
   ) u_ram1p_ram_ret_aon (
     .clk_i   (clkmgr_aon_clocks.clk_io_div4_infra),
     .rst_ni   (rstmgr_aon_resets.rst_sys_io_div4_n[rstmgr_pkg::DomainAonSel]),
@@ -892,8 +898,8 @@ module top_earlgrey #(
     .gnt_o       (ram_ret_aon_gnt),
     .write_i     (ram_ret_aon_we),
     .addr_i      (ram_ret_aon_addr),
-    .wdata_i     (39'(ram_ret_aon_wdata)),
-    .wmask_i     (39'(ram_ret_aon_wmask)),
+    .wdata_i     (ram_ret_aon_wdata),
+    .wmask_i     (ram_ret_aon_wmask),
     .rdata_o     (ram_ret_aon_rdata),
     .rvalid_o    (ram_ret_aon_rvalid),
     .rerror_o    (ram_ret_aon_rerror),
diff --git a/hw/top_earlgrey/top_earlgrey_verilator.core b/hw/top_earlgrey/top_earlgrey_verilator.core
index 1403d7b28cef1..bf3166b85aa07 100644
--- a/hw/top_earlgrey/top_earlgrey_verilator.core
+++ b/hw/top_earlgrey/top_earlgrey_verilator.core
@@ -107,6 +107,7 @@ targets:
           - '--trace-structs'
           - '--trace-params'
           - '--trace-max-array 1024'
+          - '--unroll-count 512'
           - '-CFLAGS "-std=c++11 -Wall -DVM_TRACE_FMT_FST -DVL_USER_STOP -DTOPLEVEL_NAME=top_earlgrey_verilator -g"'
           - '-LDFLAGS "-pthread -lutil -lelf"'
           - '-Wall'
diff --git a/hw/top_englishbreakfast/top_englishbreakfast_verilator.core b/hw/top_englishbreakfast/top_englishbreakfast_verilator.core
index f02fe3adeaf76..42ed2611bb09d 100644
--- a/hw/top_englishbreakfast/top_englishbreakfast_verilator.core
+++ b/hw/top_englishbreakfast/top_englishbreakfast_verilator.core
@@ -97,6 +97,7 @@ targets:
           - '--trace-structs'
           - '--trace-params'
           - '--trace-max-array 1024'
+          - '--unroll-count 512'
           - '-CFLAGS "-std=c++11 -Wall -DVM_TRACE_FMT_FST -DVL_USER_STOP -DTOPLEVEL_NAME=top_englishbreakfast_verilator -g"'
           - '-LDFLAGS "-pthread -lutil -lelf"'
           - '-Wall'
diff --git a/util/topgen/templates/toplevel.sv.tpl b/util/topgen/templates/toplevel.sv.tpl
index 4241dad3185d4..ddfecad14b070 100644
--- a/util/topgen/templates/toplevel.sv.tpl
+++ b/util/topgen/templates/toplevel.sv.tpl
@@ -359,8 +359,8 @@ module top_${top["name"]} #(
   logic ${lib.bitarray(1,          max_char)} ${m["name"]}_we;
   logic ${lib.bitarray(1,          max_char)} ${m["name"]}_intg_err;
   logic ${lib.bitarray(addr_width, max_char)} ${m["name"]}_addr;
-  logic ${lib.bitarray(data_width, max_char)} ${m["name"]}_wdata;
-  logic ${lib.bitarray(data_width, max_char)} ${m["name"]}_wmask;
+  logic ${lib.bitarray(full_data_width, max_char)} ${m["name"]}_wdata;
+  logic ${lib.bitarray(full_data_width, max_char)} ${m["name"]}_wmask;
   logic ${lib.bitarray(full_data_width, max_char)} ${m["name"]}_rdata;
   logic ${lib.bitarray(1,          max_char)} ${m["name"]}_rvalid;
   logic ${lib.bitarray(2,          max_char)} ${m["name"]}_rerror;
@@ -371,7 +371,8 @@ module top_${top["name"]} #(
     .Outstanding(2),
     .CmdIntgCheck(1),
     .EnableRspIntgGen(1),
-    .EnableDataIntgGen(1)  // TODO: Needs to be updated for integrity passthrough
+    .EnableDataIntgGen(0),
+    .EnableDataIntgPt(1)
   ) u_tl_adapter_${m["name"]} (
     % for key in clocks:
     .${key}   (${clocks[key]}),
@@ -389,7 +390,7 @@ module top_${top["name"]} #(
     .wdata_o     (${m["name"]}_wdata),
     .wmask_o     (${m["name"]}_wmask),
     .intg_error_o(${m["name"]}_intg_err),
-    .rdata_i     (${m["name"]}_rdata[${data_width-1}:0]),
+    .rdata_i     (${m["name"]}_rdata),
     .rvalid_i    (${m["name"]}_rvalid),
     .rerror_i    (${m["name"]}_rerror)
   );
@@ -403,7 +404,9 @@ mem_name = Name(mem_name[1:])
     .Depth(${sram_depth}),
     .EnableParity(0),
     .LfsrWidth(${data_width}),
-    .StatePerm(RndCnstSramCtrl${mem_name.as_camel_case()}SramLfsrPerm)
+    .StatePerm(RndCnstSramCtrl${mem_name.as_camel_case()}SramLfsrPerm),
+    .DataBitsPerMask(1), // TODO: Temporary change to ensure byte updates can still be done
+    .DiffWidth(8)
   ) u_ram1p_${m["name"]} (
     % for key in clocks:
     .${key}   (${clocks[key]}),
@@ -424,8 +427,8 @@ mem_name = Name(mem_name[1:])
     .gnt_o       (${m["name"]}_gnt),
     .write_i     (${m["name"]}_we),
     .addr_i      (${m["name"]}_addr),
-    .wdata_i     (${full_data_width}'(${m["name"]}_wdata)),
-    .wmask_i     (${full_data_width}'(${m["name"]}_wmask)),
+    .wdata_i     (${m["name"]}_wdata),
+    .wmask_i     (${m["name"]}_wmask),
     .rdata_o     (${m["name"]}_rdata),
     .rvalid_o    (${m["name"]}_rvalid),
     .rerror_o    (${m["name"]}_rerror),

PATCH_EOF
