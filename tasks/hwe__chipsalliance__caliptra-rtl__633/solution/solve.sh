#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index 5bfe0bb06..2cb812ff4 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-cd58ccb29bee90c2bcddb5f0ff09f4fb9562ea9b6ed0300a3cc9b0503eb675e8b4040d5674510cdd4d9d68be275f5bbc
\ No newline at end of file
+4728a2efeb9500d84266322c96de495e0f68008b89cd1f904d80278204eb3c85f632cd345a024cd70b2374e236799542
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index 6d63013bc..d28916aaf 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1731437165
\ No newline at end of file
+1731535119
\ No newline at end of file
diff --git a/src/riscv_core/veer_el2/rtl/common_defines.sv b/src/riscv_core/veer_el2/rtl/common_defines.sv
index 07d6623d8..bf10f8dba 100644
--- a/src/riscv_core/veer_el2/rtl/common_defines.sv
+++ b/src/riscv_core/veer_el2/rtl/common_defines.sv
@@ -16,9 +16,9 @@
 
 
 // NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE NOTE
-// This is an automatically generated file by cwhitehead on Wed Nov  6 18:02:24 PST 2024
+// This is an automatically generated file by cwhitehead on Wed Nov 13 10:25:09 PST 2024
 //
-// cmd:    veer -target=default_ahb -set=ret_stack_size=8 -set=btb_enable=1 -set=btb_fullya=0 -set=btb_size=512 -set=bht_size=512 -set=div_bit=4 -set=div_new=1 -set=dccm_enable=1 -set=dccm_num_banks=4 -set=dccm_region=0x5 -set=dccm_offset=0x00000 -set=dccm_size=128 -set=dma_buf_depth=5 -set=fast_interrupt_redirect=1 -set=icache_enable=0 -set=icache_waypack=1 -set=icache_ecc=1 -set=icache_size=16 -set=icache_2banks=1 -set=icache_num_ways=2 -set=icache_bypass_enable=1 -set=icache_num_bypass=2 -set=icache_num_tag_bypass=2 -set=icache_tag_bypass_enable=1 -set=iccm_enable=1 -set=iccm_num_banks=4 -set=iccm_region=0x4 -set=iccm_offset=0x0 -set=iccm_size=128 -set=lsu_stbuf_depth=4 -set=lsu_num_nbload=4 -set=load_to_use_plus1=0 -set=pic_2cycle=0 -set=pic_region=0x6 -set=pic_offset=0 -set=pic_size=32 -set=pic_total_int=31 -set=dma_buf_depth=5 -set=timer_legal_en=1 -set=bitmanip_zba=1 -set=bitmanip_zbb=1 -set=bitmanip_zbc=1 -set=bitmanip_zbe=0 -set=bitmanip_zbf=0 -set=bitmanip_zbp=0 -set=bitmanip_zbr=0 -set=bitmanip_zbs=1 -set=user_mode=1 -set=pmp_entries=64 -set=smepmp=1 -set=reset_vec=0x00000000 -fpga_optimize=0 -snapshot=20241106_cptra_en_pmp 
+// cmd:    veer -target=default_ahb -set=ret_stack_size=8 -set=btb_enable=1 -set=btb_fullya=0 -set=btb_size=512 -set=bht_size=512 -set=div_bit=4 -set=div_new=1 -set=dccm_enable=1 -set=dccm_num_banks=4 -set=dccm_region=0x5 -set=dccm_offset=0x00000 -set=dccm_size=128 -set=dma_buf_depth=5 -set=fast_interrupt_redirect=1 -set=icache_enable=0 -set=icache_waypack=1 -set=icache_ecc=1 -set=icache_size=16 -set=icache_2banks=1 -set=icache_num_ways=2 -set=icache_bypass_enable=1 -set=icache_num_bypass=2 -set=icache_num_tag_bypass=2 -set=icache_tag_bypass_enable=1 -set=iccm_enable=1 -set=iccm_num_banks=4 -set=iccm_region=0x4 -set=iccm_offset=0x0 -set=iccm_size=128 -set=lsu_stbuf_depth=4 -set=lsu_num_nbload=4 -set=load_to_use_plus1=0 -set=pic_2cycle=0 -set=pic_region=0x6 -set=pic_offset=0 -set=pic_size=32 -set=pic_total_int=31 -set=dma_buf_depth=5 -set=timer_legal_en=1 -set=bitmanip_zba=1 -set=bitmanip_zbb=1 -set=bitmanip_zbc=1 -set=bitmanip_zbe=0 -set=bitmanip_zbf=0 -set=bitmanip_zbp=0 -set=bitmanip_zbr=0 -set=bitmanip_zbs=1 -set=pmp_entries=64 -set=reset_vec=0x00000000 -fpga_optimize=0 -snapshot=20241106_cptra_en_pmp 
 //
 `ifndef RV_COMMON_DEFINES
 `define RV_COMMON_DEFINES
@@ -79,7 +79,6 @@
 `define RV_LSU_NUM_NBLOAD_WIDTH 2
 `define RV_LSU_STBUF_DEPTH 4
 `define RV_TIMER_LEGAL_EN 1
-`define RV_USER_MODE 1
 `define RV_DCCM_BANK_BITS 2
 `define RV_DCCM_BITS 17
 `define RV_DCCM_BYTE_WIDTH 4
@@ -246,7 +245,6 @@
 `define RV_INST_ACCESS_MASK6 'hffffffff
 `define RV_INST_ACCESS_MASK7 'hffffffff
 `define RV_PMP_ENTRIES 64
-`define RV_SMEPMP 1
 `define REGWIDTH 32
 `define RV_RESET_VEC 'h00000000
 `define RV_RET_STACK_SIZE 8
diff --git a/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv b/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv
index 1dc734d3a..3459843d7 100644
--- a/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv
+++ b/src/riscv_core/veer_el2/rtl/dec/el2_dec_pmp_ctl.sv
@@ -110,7 +110,7 @@ module el2_dec_pmp_ctl
 `ifdef RV_SMEPMP
       assign csr_wdata = raw_wdata & 8'b10011111;
 `else
-      assign csr_wdata = (raw_wdata & 8'b00000001) ? (raw_wdata & 8'b10011111) : (raw_wdata & 8'b10011101);
+      assign csr_wdata = raw_wdata[0] ? (raw_wdata & 8'b10011111) : (raw_wdata & 8'b10011101);
 `endif
 
       rvdffe #(8) pmpcfg_ff (.*, .clk(free_l2clk),
diff --git a/src/riscv_core/veer_el2/rtl/el2_param.vh b/src/riscv_core/veer_el2/rtl/el2_param.vh
index eab3a4837..36a7b1507 100644
--- a/src/riscv_core/veer_el2/rtl/el2_param.vh
+++ b/src/riscv_core/veer_el2/rtl/el2_param.vh
@@ -189,8 +189,8 @@ parameter el2_param_t pt = '{
 	SB_BUS_ID              : 5'h01         ,
 	SB_BUS_PRTY            : 6'h02         ,
 	SB_BUS_TAG             : 8'h01         ,
-	SMEPMP                 : 1'h1          ,
+	SMEPMP                 : 4'h0          ,
 	TIMER_LEGAL_EN         : 5'h01         ,
-	USER_MODE              : 1'h1          
+	USER_MODE              : 4'h0          
 }
-// parameter el2_param_t pt = 2291'h04840400010040010840000020908200002840004808220A0C848200060410C00000000000000000000000000000000000000000000000000000000000000000000000000000000003FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC104420401C21386810141400000000800820428042010840830C2010281840200081002008E0C0801004040800C01002100400606810104100C08110E10068102080800000000400420300000000000000000000000000000000000000000000000000000000000000000000000000000000000FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF000210181010441000060000000078083008007C040100202100C3
+// parameter el2_param_t pt = 2291'h04840400010040010840000020908200002840004808220A0C848200060410C00000000000000000000000000000000000000000000000000000000000000000000000000000000003FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC3FFFFFFFC104420401C21386810141400000000800820428042010840830C2010281840200081002008E0C0801004040800C01002100400606810104100C08110E10068102080800000000400420300000000000000000000000000000000000000000000000000000000000000000000000000000000000FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF0FFFFFFFF000210181010441000060000000078083008007C04010020210082
diff --git a/src/riscv_core/veer_el2/rtl/riscv_rev_info b/src/riscv_core/veer_el2/rtl/riscv_rev_info
index 275dc24c4..8658a2dfb 100644
--- a/src/riscv_core/veer_el2/rtl/riscv_rev_info
+++ b/src/riscv_core/veer_el2/rtl/riscv_rev_info
@@ -1,8 +1,8 @@
-commit ad30bae95f921c7356abebaf9f1f65230c5c7b9f
-Merge: d4e359372f8 0ec4c4d5db0
+commit fe63594a775c1258a6fec06e574c4fe03f629cd4
+Merge: 78cac32bfcc 2d868166ce3
 Author: Tomasz Michalak <tmichalak@antmicro.com>
-Date:   Thu Oct 24 13:13:26 2024 +0200
+Date:   Fri Nov 8 15:57:47 2024 +0100
 
-    Merge pull request #253 from chipsalliance/wsip/ci_fix
+    Merge pull request #259 from chipsalliance/wsip/export_dmi
     
-    CI fix: use docker image
+    export DMI signals
diff --git a/tools/scripts/veer_build_command.sh b/tools/scripts/veer_build_command.sh
index ce2132742..03d51961e 100644
--- a/tools/scripts/veer_build_command.sh
+++ b/tools/scripts/veer_build_command.sh
@@ -84,9 +84,7 @@ $RV_ROOT/configs/veer.config    \
 -set=bitmanip_zbp=0              \
 -set=bitmanip_zbr=0              \
 -set=bitmanip_zbs=1              \
--set=user_mode=1                 \
 -set=pmp_entries=64              \
--set=smepmp=1                    \
 -set=reset_vec=0x00000000        \
 -fpga_optimize=0                 \
 -snapshot=$1

PATCH_EOF
