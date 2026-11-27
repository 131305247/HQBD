#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/core/csr_regfile.sv b/core/csr_regfile.sv
index 8dbfe038f3..3548faf920 100644
--- a/core/csr_regfile.sv
+++ b/core/csr_regfile.sv
@@ -2247,7 +2247,7 @@ module csr_regfile
       // precedence over interrupts
       if (csr_op_i inside {CSR_WRITE, CSR_SET, CSR_CLEAR, CSR_READ}) begin
         if (access_priv < csr_addr.csr_decode.priv_lvl) begin
-          if (v_q && csr_addr.csr_decode.priv_lvl == riscv::PRIV_LVL_HS)
+          if (v_q && csr_addr.csr_decode.priv_lvl <= riscv::PRIV_LVL_HS)
             virtual_privilege_violation = 1'b1;
           else privilege_violation = 1'b1;
         end

PATCH_EOF
