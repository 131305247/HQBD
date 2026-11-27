#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/core/csr_regfile.sv b/core/csr_regfile.sv
index 527823c8b0..6d268b8ca4 100644
--- a/core/csr_regfile.sv
+++ b/core/csr_regfile.sv
@@ -1938,8 +1938,10 @@ module csr_regfile
       endcase
     end
     if (CVA6Cfg.IS_XLEN64) begin
-      mstatus_d.sxl = riscv::XLEN_64;
-      mstatus_d.uxl = riscv::XLEN_64;
+      if (CVA6Cfg.RVS) mstatus_d.sxl = riscv::XLEN_64;
+      else mstatus_d.sxl = riscv::XLEN_NA;
+      if (CVA6Cfg.RVU) mstatus_d.uxl = riscv::XLEN_64;
+      else mstatus_d.uxl = riscv::XLEN_NA;
     end
     if (!CVA6Cfg.RVU) begin
       mstatus_d.mpp = riscv::PRIV_LVL_M;
diff --git a/core/include/riscv_pkg.sv b/core/include/riscv_pkg.sv
index 225089e813..519da62c7a 100644
--- a/core/include/riscv_pkg.sv
+++ b/core/include/riscv_pkg.sv
@@ -37,6 +37,7 @@ package riscv;
 
   // type which holds xlen
   typedef enum logic [1:0] {
+    XLEN_NA  = 2'b00,  // Used for mstatus.{S/U}XL when {S/U} not implemented
     XLEN_32  = 2'b01,
     XLEN_64  = 2'b10,
     XLEN_128 = 2'b11

PATCH_EOF
