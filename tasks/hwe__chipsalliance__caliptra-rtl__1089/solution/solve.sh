#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index 336f01304..fd6734642 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-9a84dab19ab4c92be0b50895f5fa955a05ea86e2ef97e49abf15481d52bdc947591ea185e51779257b20f6b0a59c9e06
\ No newline at end of file
+4e73beaf2d96836f4ebe0daaeef0a5b7424894ad3538d68792167749d60c461f2b05843cabdfe28aabb2457b66f3f4d8
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index 9394813bc..0d8cb5173 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1758755604
\ No newline at end of file
+1760995374
\ No newline at end of file
diff --git a/src/riscv_core/veer_el2/rtl/common_defines.sv b/src/riscv_core/veer_el2/rtl/common_defines.sv
index 1b45931b5..bb8ca16eb 100644
--- a/src/riscv_core/veer_el2/rtl/common_defines.sv
+++ b/src/riscv_core/veer_el2/rtl/common_defines.sv
@@ -16,7 +16,7 @@
 
 
 // NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE
-// This is an automatically generated file by cwhitehead on Tue Jan 14 14:44:30 PST 2025
+// This is an automatically generated file by cwhitehead on Wed Oct  8 18:26:01 PDT 2025
 //
 // cmd:    veer -target=default_ahb -set=ret_stack_size=8 -set=btb_enable=1 -set=btb_fullya=0 -set=btb_size=512 -set=bht_size=512 -set=div_bit=4 -set=div_new=1 -set=dccm_enable=1 -set=dccm_num_banks=4 -set=dccm_region=0x5 -set=dccm_offset=0x00000 -set=dccm_size=256 -set=dma_buf_depth=5 -set=fast_interrupt_redirect=1 -set=icache_enable=0 -set=icache_waypack=1 -set=icache_ecc=1 -set=icache_size=16 -set=icache_2banks=1 -set=icache_num_ways=2 -set=icache_bypass_enable=1 -set=icache_num_bypass=2 -set=icache_num_tag_bypass=2 -set=icache_tag_bypass_enable=1 -set=iccm_enable=1 -set=iccm_num_banks=4 -set=iccm_region=0x4 -set=iccm_offset=0x0 -set=iccm_size=256 -set=lsu_stbuf_depth=4 -set=lsu_num_nbload=4 -set=load_to_use_plus1=0 -set=pic_2cycle=0 -set=pic_region=0x6 -set=pic_offset=0 -set=pic_size=32 -set=pic_total_int=31 -set=dma_buf_depth=5 -set=timer_legal_en=1 -set=bitmanip_zba=1 -set=bitmanip_zbb=1 -set=bitmanip_zbc=1 -set=bitmanip_zbe=0 -set=bitmanip_zbf=0 -set=bitmanip_zbp=0 -set=bitmanip_zbr=0 -set=bitmanip_zbs=1 -set=pmp_entries=64 -set=reset_vec=0x00000000 -fpga_optimize=0 -snapshot=Cores-VeeR-EL2 
 //
diff --git a/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv b/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv
index b15057b41..a8f7933f9 100644
--- a/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv
+++ b/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv
@@ -98,6 +98,7 @@ module el2_dec_pmp_ctl
    //  [7:0] : PMP entry (x*4 + 0) configuration
 
    localparam PMPCFG       = 12'h3a0;
+   localparam PMP_ENTRIES_WIDTH = $clog2(pt.PMP_ENTRIES);
 
    assign wr_pmpcfg_r = dec_csr_wen_r_mod & (dec_csr_wraddr_r[11:4] == PMPCFG[11:4]);
    assign wr_pmpcfg_group = dec_csr_wraddr_r[3:0]; // selects group of 4 pmpcfg entries (group 1 -> entries 4-7; up to 16 groups)
@@ -161,19 +162,25 @@ module el2_dec_pmp_ctl
    end
 
    // CSR read mux
+   logic [5:0] pmp_pmpcfg_rdata_selector [4];
+   logic [5:0] dec_pmp_rdata_selector [4];
 
    assign pmp_quarter_rdaddr     = dec_csr_rdaddr_d[3:0];
-   assign pmp_pmpcfg_rddata      = { pmp_pmpcfg[{pmp_quarter_rdaddr, 2'h3}],
-                                     pmp_pmpcfg[{pmp_quarter_rdaddr, 2'h2}],
-                                     pmp_pmpcfg[{pmp_quarter_rdaddr, 2'h1}],
-                                     pmp_pmpcfg[{pmp_quarter_rdaddr, 2'h0}]
-                                     };
+   for (genvar i = 0; i < 4; i++) begin: gen_csr_selector
+      assign pmp_pmpcfg_rdata_selector[i] = {pmp_quarter_rdaddr, 2'(i)};
+      assign dec_pmp_rdata_selector[i] = {2'(i), pmp_quarter_rdaddr};
+   end
+
+   assign pmp_pmpcfg_rddata      = { pmp_pmpcfg[pmp_pmpcfg_rdata_selector[3][PMP_ENTRIES_WIDTH-1:0]],
+                                     pmp_pmpcfg[pmp_pmpcfg_rdata_selector[2][PMP_ENTRIES_WIDTH-1:0]],
+                                     pmp_pmpcfg[pmp_pmpcfg_rdata_selector[1][PMP_ENTRIES_WIDTH-1:0]],
+                                     pmp_pmpcfg[pmp_pmpcfg_rdata_selector[0][PMP_ENTRIES_WIDTH-1:0]]
+                                   };
    assign dec_pmp_read_d         = csr_pmpcfg | csr_pmpaddr0 | csr_pmpaddr16 | csr_pmpaddr32 | csr_pmpaddr48;
    assign dec_pmp_rddata_d[31:0] = ( ({32{csr_pmpcfg}}    & pmp_pmpcfg_rddata) |
-                                     ({32{csr_pmpaddr0}}  & pmp_pmpaddr[{2'h0, pmp_quarter_rdaddr}]) |
-                                     ({32{csr_pmpaddr16}} & pmp_pmpaddr[{2'h1, pmp_quarter_rdaddr}]) |
-                                     ({32{csr_pmpaddr32}} & pmp_pmpaddr[{2'h2, pmp_quarter_rdaddr}]) |
-                                     ({32{csr_pmpaddr48}} & pmp_pmpaddr[{2'h3, pmp_quarter_rdaddr}])
+                                     ({32{csr_pmpaddr0}}  & pmp_pmpaddr[dec_pmp_rdata_selector[0][PMP_ENTRIES_WIDTH-1:0]]) |
+                                     ({32{csr_pmpaddr16}} & pmp_pmpaddr[dec_pmp_rdata_selector[1][PMP_ENTRIES_WIDTH-1:0]]) |
+                                     ({32{csr_pmpaddr32}} & pmp_pmpaddr[dec_pmp_rdata_selector[2][PMP_ENTRIES_WIDTH-1:0]]) |
+                                     ({32{csr_pmpaddr48}} & pmp_pmpaddr[dec_pmp_rdata_selector[3][PMP_ENTRIES_WIDTH-1:0]])
                                      );
-
 endmodule // dec_pmp_ctl
diff --git a/src/riscv_core/veer_el2/rtl/el2_mem.sv b/src/riscv_core/veer_el2/rtl/el2_mem.sv
index 873535cf7..85b965855 100644
--- a/src/riscv_core/veer_el2/rtl/el2_mem.sv
+++ b/src/riscv_core/veer_el2/rtl/el2_mem.sv
@@ -98,7 +98,7 @@ import el2_pkg::*;
 
    assign mem_export_local.clk = clk;
 
-   assign mem_export      .clk                = mem_export_local.clk;
+   assign mem_export      .clk                = clk;
 
    assign mem_export      .iccm_clken         = mem_export_local.iccm_clken;
    assign mem_export      .iccm_wren_bank     = mem_export_local.iccm_wren_bank;
@@ -174,8 +174,13 @@ if (pt.ICCM_ENABLE) begin : iccm
                    );
 end
 else  begin
-   assign  iccm_rd_data    = '0 ;
+   assign iccm_rd_data     = '0 ;
    assign iccm_rd_data_ecc = '0 ;
+   assign mem_export_local.iccm_addr_bank = '0;
+   assign mem_export_local.iccm_bank_wr_data = '0;
+   assign mem_export_local.iccm_bank_wr_ecc = '0;
+   assign mem_export_local.iccm_clken = '0;
+   assign mem_export_local.iccm_wren_bank = '0;
 end
 
 
diff --git a/src/riscv_core/veer_el2/rtl/el2_veer_wrapper.sv b/src/riscv_core/veer_el2/rtl/el2_veer_wrapper.sv
index 0b7f2eeb2..ec23996e6 100644
--- a/src/riscv_core/veer_el2/rtl/el2_veer_wrapper.sv
+++ b/src/riscv_core/veer_el2/rtl/el2_veer_wrapper.sv
@@ -884,6 +884,7 @@ import el2_pkg::*;
                              );
 
 
+   logic unused_dmi_hard_reset;
    //  JTAG/DMI instance
    dmi_wrapper  dmi_wrapper (
     // JTAG signals
@@ -901,7 +902,7 @@ import el2_pkg::*;
     .reg_wr_addr (dmi_addr),        // Write address to Processor
     .reg_en      (dmi_en),          // Write interface bit to Processor
     .reg_wr_en   (dmi_wr_en),       // Write enable to Processor
-    .dmi_hard_reset   ()
+    .dmi_hard_reset   (unused_dmi_hard_reset)
    );
 
    // DMI core/uncore mux
diff --git a/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_bp_ctl.sv b/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_bp_ctl.sv
index e7d946939..d43b37787 100644
--- a/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_bp_ctl.sv
+++ b/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_bp_ctl.sv
@@ -845,6 +845,8 @@ end // block: fa
                                     (bht_wr_en2[i] & ((bht_wr_addr2[pt.BHT_ADDR_HI: NUM_BHT_LOOP_OUTER_LO]==k) |  BHT_NO_ADDR_MATCH));
 `ifndef RV_FPGA_OPTIMIZE
      rvclkhdr bht_bank_grp_cgc ( .en(bht_bank_clken[i][k]), .l1clk(bht_bank_clk[i][k]), .* ); // ifndef RV_FPGA_OPTIMIZE
+`else
+     assign bht_bank_clk[i][k] = clk;
 `endif
 
      for (j=0 ; j<NUM_BHT_LOOP ; j++) begin : BHT_FLOPS
diff --git a/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_ic_mem.sv b/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_ic_mem.sv
index 1b1c1b502..097838c95 100644
--- a/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_ic_mem.sv
+++ b/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_ic_mem.sv
@@ -205,10 +205,10 @@ import el2_pkg::*;
 
 
    logic [pt.ICACHE_BANKS_WAY-1:0]                 [31 : pt.ICACHE_DATA_INDEX_LO] ic_b_rw_addr;
-   logic [pt.ICACHE_BANKS_WAY-1:0]                 [31 : pt.ICACHE_DATA_INDEX_LO] ic_b_rw_addr_index_only;
+   logic [pt.ICACHE_BANKS_WAY-1:0] [pt.ICACHE_INDEX_HI : pt.ICACHE_DATA_INDEX_LO] ic_b_rw_addr_index_only;
 
    logic [pt.ICACHE_NUM_WAYS-1:0][pt.ICACHE_BANKS_WAY-1:0]                 [31 : pt.ICACHE_DATA_INDEX_LO] ic_b_rw_addr_up;
-   logic [pt.ICACHE_NUM_WAYS-1:0][pt.ICACHE_BANKS_WAY-1:0]                 [31 : pt.ICACHE_DATA_INDEX_LO] ic_b_rw_addr_index_only_up;
+   logic [pt.ICACHE_NUM_WAYS-1:0][pt.ICACHE_BANKS_WAY-1:0] [pt.ICACHE_INDEX_HI : pt.ICACHE_DATA_INDEX_LO] ic_b_rw_addr_index_only_up;
 
 
 
@@ -289,7 +289,10 @@ import el2_pkg::*;
     logic [pt.ICACHE_NUM_WAYS-1:0][pt.ICACHE_BANKS_WAY-1:0]                                 any_bypass_up;
     logic [pt.ICACHE_NUM_WAYS-1:0][pt.ICACHE_BANKS_WAY-1:0]                                 any_addr_match_up;
 
-   for (genvar i=0; i<pt.ICACHE_NUM_WAYS; i++) begin: WAYS
+    assign ic_bank_way_clken_final = '0;
+    assign icache_export.ic_b_sb_bit_en_vec = '0;
+
+    for (genvar i=0; i<pt.ICACHE_NUM_WAYS; i++) begin: WAYS
       for (genvar k=0; k<pt.ICACHE_BANKS_WAY; k++) begin: BANKS_WAY   // 16B subbank
       if (pt.ICACHE_ECC) begin : ECC1
         logic [pt.ICACHE_NUM_WAYS-1:0][pt.ICACHE_BANKS_WAY-1:0] [71-1:0]        wb_dout_pre_up;           // data and its bit enables
@@ -429,6 +432,7 @@ import el2_pkg::*;
     logic [pt.ICACHE_BANKS_WAY-1:0][(71*pt.ICACHE_NUM_WAYS)-1:0]  sel_bypass_data;
     logic [pt.ICACHE_BANKS_WAY-1:0]                               any_bypass;
     logic [pt.ICACHE_BANKS_WAY-1:0]                               any_addr_match;
+    assign ic_bank_way_clken_final_up = '0;
 
  // generate IC DATA PACKED SRAMS for 2/4 ways
   for (genvar k=0; k<pt.ICACHE_BANKS_WAY; k++) begin: BANKS_WAY   // 16B subbank
@@ -616,7 +620,7 @@ import el2_pkg::*;
       assign wb_dout_way[i][63:0] = (ic_rw_addr_ff[2:1] == 2'b00) ? wb_dout_way_pre[i][63:0]   :
                                     (ic_rw_addr_ff[2:1] == 2'b01) ?{wb_dout_way_pre[i][86:71], wb_dout_way_pre[i][63:16]} :
                                     (ic_rw_addr_ff[2:1] == 2'b10) ?{wb_dout_way_pre[i][102:71],wb_dout_way_pre[i][63:32]} :
-                                                                   {wb_dout_way_pre[i][119:71],wb_dout_way_pre[i][63:48]};
+                                                                   {wb_dout_way_pre[i][118:71],wb_dout_way_pre[i][63:48]};
 
       assign wb_dout_way_with_premux[i][63:0]  =  ic_sel_premux_data ? ic_premux_data[63:0] : wb_dout_way[i][63:0] ;
    end
@@ -896,6 +900,7 @@ end // block: OTHERS
     // Use exported ICache interface.
     always_comb begin
       icache_export.ic_tag_clken_final = ic_tag_clken_final;
+      icache_export.ic_tag_wren_biten_vec = '0;
     end
     for (genvar i=0; i<pt.ICACHE_NUM_WAYS; i++) begin: WAYS
 
@@ -976,7 +981,6 @@ end // block: OTHERS
       end
       else  begin : ECC0
         logic [pt.ICACHE_NUM_WAYS-1:0] [pt.ICACHE_TAG_NUM_BYPASS-1:0][21 :0] wb_dout_hold;
-        assign ic_tag_data_raw_pre[i][25:22] = '0 ;
 
         if (pt.ICACHE_TAG_BYPASS_ENABLE == 1) begin
           assign wrptr_in[i] = (wrptr[i] == (pt.ICACHE_TAG_NUM_BYPASS-1)) ? '0 : (wrptr[i] + 1'd1);
@@ -1076,11 +1080,6 @@ end // block: OTHERS
     logic                                any_addr_match;
     logic                                ic_tag_clken_final;
 
-    // Use exported ICache interface.
-    always_comb begin
-      icache_export.ic_tag_clken_final = ic_tag_clken_final;
-    end
-
    if (pt.ICACHE_ECC) begin  : ECC1
     logic [(26*pt.ICACHE_NUM_WAYS)-1 :0]  ic_tag_data_raw_packed, ic_tag_wren_biten_vec, ic_tag_data_raw_packed_pre;           // data and its bit enables
     logic [pt.ICACHE_TAG_NUM_BYPASS-1:0][(26*pt.ICACHE_NUM_WAYS)-1 :0] wb_packeddout_hold;
@@ -1093,6 +1092,10 @@ end // block: OTHERS
 
     for (genvar i=0; i<pt.ICACHE_NUM_WAYS; i++) begin: BITEN
       assign ic_tag_wren_biten_vec[(26*i)+25:26*i] = {26{ic_tag_wren_q[i]}};
+      // Use exported ICache interface.
+      always_comb begin
+        icache_export.ic_tag_clken_final[i] = ic_tag_clken_final;
+      end
     end
 
     if (pt.ICACHE_NUM_WAYS == 4) begin : WAYS
@@ -1238,8 +1241,19 @@ end // block: OTHERS
    else  begin : ECC0
     logic [(22*pt.ICACHE_NUM_WAYS)-1 :0]  ic_tag_data_raw_packed, ic_tag_wren_biten_vec, ic_tag_data_raw_packed_pre;           // data and its bit enables
     logic [pt.ICACHE_TAG_NUM_BYPASS-1:0][(22*pt.ICACHE_NUM_WAYS)-1 :0] wb_packeddout_hold;
+
+    // Use exported ICache interface.
+    always_comb begin
+      icache_export.ic_tag_wren_biten_vec = ic_tag_wren_biten_vec;
+      ic_tag_data_raw_packed_pre = icache_export.ic_tag_data_raw_packed_pre;
+    end
+
     for (genvar i=0; i<pt.ICACHE_NUM_WAYS; i++) begin: BITEN
         assign ic_tag_wren_biten_vec[(22*i)+21:22*i] = {22{ic_tag_wren_q[i]}};
+        // Use exported ICache interface.
+        always_comb begin
+          icache_export.ic_tag_clken_final[i] = ic_tag_clken_final;
+        end
      end
       if (pt.ICACHE_NUM_WAYS == 4) begin : WAYS
         if (pt.ICACHE_TAG_BYPASS_ENABLE == 1) begin
diff --git a/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_mem_ctl.sv b/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_mem_ctl.sv
index b7b7183ef..1ca28c75c 100644
--- a/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_mem_ctl.sv
+++ b/src/riscv_core/veer_el2/rtl/ifu/el2_ifu_mem_ctl.sv
@@ -1355,7 +1355,8 @@ end
 
 
 
-
+         assign iccm_dma_rd_ecc_single_err             = '0;
+         assign iccm_dma_rd_ecc_double_err             = '0;
          assign iccm_rd_ecc_single_err                 = 1'b0 ;
          assign iccm_rd_ecc_double_err                 = '0 ;
          assign iccm_rd_ecc_single_err_ff              = 1'b0 ;
diff --git a/src/riscv_core/veer_el2/rtl/lib/axi4_to_ahb.sv b/src/riscv_core/veer_el2/rtl/lib/axi4_to_ahb.sv
index 730122ac3..86e5166d6 100644
--- a/src/riscv_core/veer_el2/rtl/lib/axi4_to_ahb.sv
+++ b/src/riscv_core/veer_el2/rtl/lib/axi4_to_ahb.sv
@@ -327,7 +327,7 @@ import el2_pkg::*;
                   cmd_done        = buf_state_en & ~master_valid;                     // last one of the stream should not send a htrans
                   bypass_en       = master_ready & master_valid & (buf_nxtstate == STREAM_RD) & buf_state_en;
                   buf_cmd_byte_ptr[2:0] = bypass_en ? master_addr[2:0] : buf_addr[2:0];
-                  ahb_htrans[1:0] = {2{~((buf_nxtstate != STREAM_RD) & buf_state_en)}};
+                  ahb_htrans[1:0] = 2'b10 & {2{~((buf_nxtstate != STREAM_RD) & buf_state_en)}};
                   slvbuf_wr_en    = buf_wr_en;                                         // shifting the contents from the buf to slv_buf for streaming cases
          end // case: STREAM_RD
          STREAM_ERR_RD: begin
diff --git a/src/riscv_core/veer_el2/rtl/lib/el2_mem_if.sv b/src/riscv_core/veer_el2/rtl/lib/el2_mem_if.sv
index 3ccb30600..dce5a0417 100644
--- a/src/riscv_core/veer_el2/rtl/lib/el2_mem_if.sv
+++ b/src/riscv_core/veer_el2/rtl/lib/el2_mem_if.sv
@@ -72,6 +72,23 @@ interface el2_mem_if #(
 
   //////////////////////////////////////////
   // MODPORTS
+  // Complete modport
+  modport veer_sram_icache_src(
+      output clk,
+      // ICCM
+      output iccm_clken, iccm_wren_bank, iccm_addr_bank, iccm_bank_wr_data, iccm_bank_wr_ecc,
+      input iccm_bank_dout, iccm_bank_ecc,
+      // DCCM
+      output dccm_clken, dccm_wren_bank, dccm_addr_bank, dccm_wr_data_bank, dccm_wr_ecc_bank,
+      input dccm_bank_dout, dccm_bank_ecc,
+      // ICACHE data
+      output ic_b_sb_wren, ic_b_sb_bit_en_vec, ic_sb_wr_data, ic_rw_addr_bank_q, ic_bank_way_clken_final, ic_bank_way_clken_final_up,
+      input wb_packeddout_pre, wb_dout_pre_up,
+      // ICACHE tag
+      output ic_tag_clken_final, ic_tag_wren_q, ic_tag_wren_biten_vec, ic_tag_wr_data, ic_rw_addr_q,
+      input ic_tag_data_raw_packed_pre, ic_tag_data_raw_pre
+  );
+
   modport veer_iccm(
       input clk,
       // ICCM
@@ -119,7 +136,8 @@ interface el2_mem_if #(
   );
 
   modport veer_icache_src(
-      output clk,
+      // cache uses the same clk as sram, we do not define clk port in this modport,
+      // assuming the clk will be connected in sram_src
       // data
       output ic_b_sb_wren, ic_b_sb_bit_en_vec, ic_sb_wr_data, ic_rw_addr_bank_q, ic_bank_way_clken_final, ic_bank_way_clken_final_up,
       input wb_packeddout_pre, wb_dout_pre_up,
diff --git a/src/riscv_core/veer_el2/rtl/riscv_rev_info b/src/riscv_core/veer_el2/rtl/riscv_rev_info
index d9081bec9..8015a82f8 100644
--- a/src/riscv_core/veer_el2/rtl/riscv_rev_info
+++ b/src/riscv_core/veer_el2/rtl/riscv_rev_info
@@ -1,5 +1,7 @@
-commit c5c004589ee0a308b63278ee609e1597f61a4143
+commit 8d9457af9f7966506c871aba1ae4ff8a2a4e17b0 (HEAD -> 2.0-patches, origin/2.0-patches)
 Author: Karol Gugala <kgugala@antmicro.com>
-Date:   Tue Jan 14 14:36:27 2025 +0100
+Date:   Wed Oct 8 19:31:52 2025 +0200
 
-    This commit is tagged as release 2.0 as requested by Microsoft. Updated docs
+    CI: bump riscv_dv_matrix_include.py
+
+    Signed-off-by: Karol Gugala <kgugala@antmicro.com>

PATCH_EOF
