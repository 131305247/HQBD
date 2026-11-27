#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.gitlab-ci/expected_synth.yml b/.gitlab-ci/expected_synth.yml
index b1b7a1e917..d9fa51864e 100644
--- a/.gitlab-ci/expected_synth.yml
+++ b/.gitlab-ci/expected_synth.yml
@@ -1,2 +1,2 @@
 cv32a65x:
-  gates: 128464
+  gates: 129171
diff --git a/core/csr_regfile.sv b/core/csr_regfile.sv
index b47d6398c3..ebc5adad63 100644
--- a/core/csr_regfile.sv
+++ b/core/csr_regfile.sv
@@ -1641,7 +1641,7 @@ module csr_regfile
           if (CVA6Cfg.XLEN == 64 && index[0] == 1'b1) update_access_exception = 1'b1;
           else begin
             for (int i = 0; i < CVA6Cfg.XLEN / 8; i++) begin
-              if (!pmpcfg_q[index+i].locked) pmpcfg_d[index+i] = csr_wdata[i*8+:8];
+              if (!pmpcfg_q[index*4+i].locked) pmpcfg_d[index*4+i] = csr_wdata[i*8+:8];
             end
           end
         end

PATCH_EOF
