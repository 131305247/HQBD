#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index a7d43029a..dd1fa9446 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-00520afd0dd39fc40495a91e3a3e8aa0ca6e58f0a771bd27c8026d8fabf167c3d7f8fa09d6bbc37c1c19b4b41edee02a
\ No newline at end of file
+bc9f4454934deb29a255cfa7abc99d59cee72b1a559744ecc6135930169f4ed951d15323878352b345034dbaa40b9fb0
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index a920812ae..a0b389cab 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1759443541
\ No newline at end of file
+1759542440
\ No newline at end of file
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
diff --git a/src/riscv_core/veer_el2/rtl/riscv_rev_info b/src/riscv_core/veer_el2/rtl/riscv_rev_info
index d9081bec9..b695fc980 100644
--- a/src/riscv_core/veer_el2/rtl/riscv_rev_info
+++ b/src/riscv_core/veer_el2/rtl/riscv_rev_info
@@ -1,5 +1,8 @@
-commit c5c004589ee0a308b63278ee609e1597f61a4143
-Author: Karol Gugala <kgugala@antmicro.com>
-Date:   Tue Jan 14 14:36:27 2025 +0100
+commit 7f7b0cbb5f13f6a2589918a7628c38b439969b30 (HEAD -> 2.0-ahb-fix)
+Author: Robert Szczepanski <rszczepanski@antmicro.com>
+Date:   Fri Apr 4 10:45:45 2025 +0200
 
-    This commit is tagged as release 2.0 as requested by Microsoft. Updated docs
+    Prefix design file names when prefixing VeeR macros
+
+NOTE: This commit is from the 2.0-ahb-fix branch as part of the Pull Request:
+https://github.com/chipsalliance/Cores-VeeR-EL2/pull/423

PATCH_EOF
