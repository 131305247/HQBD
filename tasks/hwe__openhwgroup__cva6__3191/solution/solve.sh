#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/core/issue_read_operands.sv b/core/issue_read_operands.sv
index 880cac0ced..c8f551fd09 100644
--- a/core/issue_read_operands.sv
+++ b/core/issue_read_operands.sv
@@ -538,7 +538,7 @@ module issue_read_operands
   always_comb begin
     for (int unsigned i = 0; i < CVA6Cfg.NR_SB_ENTRIES; i++) begin
       fwd_res[i] = fwd_i.sbe[i].result;
-      fwd_res_valid[i] = fwd_i.sbe[i].valid;
+      fwd_res_valid[i] = fwd_i.sbe[i].valid & (~fwd_i.sbe[i].ex.valid);
     end
     for (int unsigned i = 0; i < CVA6Cfg.NrWbPorts; i++) begin
       if (fwd_i.wb[i].valid && !fwd_i.wb[i].ex_valid) begin

PATCH_EOF
