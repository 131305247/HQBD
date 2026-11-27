#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/core/issue_read_operands.sv b/core/issue_read_operands.sv
index 6123aaef8d..5df98c3b2e 100644
--- a/core/issue_read_operands.sv
+++ b/core/issue_read_operands.sv
@@ -764,7 +764,7 @@ module issue_read_operands
           case (issue_instr_i[i].fu)
             CVXIF: begin
               cvxif_valid_n[i]  = 1'b1;
-              cvxif_off_instr_n = orig_instr[i];
+              cvxif_off_instr_n = orig_instr_i[i];
             end
             default: ;
           endcase

PATCH_EOF
