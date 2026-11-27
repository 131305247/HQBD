#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/core/cva6_iti/iti.sv b/core/cva6_iti/iti.sv
index ce45c61998..50acfc09fe 100644
--- a/core/cva6_iti/iti.sv
+++ b/core/cva6_iti/iti.sv
@@ -139,6 +139,9 @@ module cva6_iti #(
       iti_to_encoder_o.ilastsize[i] = '0;
       iti_to_encoder_o.itype[i] = '0;
       iti_to_encoder_o.iaddr[i] = '0;
+
+      valid_o[i] = 1'b0;
+
       if (itt_out[i].valid) begin
         valid_o[i] = itt_out[i].valid;
         iti_to_encoder_o.valid[i] = itt_out[i].valid;

PATCH_EOF
