#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.gitlab-ci/expected_synth.yml b/.gitlab-ci/expected_synth.yml
index 6541d9908d..a746dd7d19 100644
--- a/.gitlab-ci/expected_synth.yml
+++ b/.gitlab-ci/expected_synth.yml
@@ -1,4 +1,4 @@
 cv32a6_embedded:
-  gates: 110738
+  gates: 110095
 cv32a65x:
-  gates: 110129
+  gates: 109555
diff --git a/core/csr_regfile.sv b/core/csr_regfile.sv
index 3d400b40e1..28fa39f9bf 100644
--- a/core/csr_regfile.sv
+++ b/core/csr_regfile.sv
@@ -1306,12 +1306,18 @@ module csr_regfile
                     | CVA6Cfg.XLEN'(riscv::MIP_MTIP)
                     | CVA6Cfg.XLEN'(riscv::MIP_MEIP);
           end else begin
-            mask = CVA6Cfg.XLEN'(riscv::MIP_SSIP)
-                    | CVA6Cfg.XLEN'(riscv::MIP_STIP)
-                    | CVA6Cfg.XLEN'(riscv::MIP_SEIP)
-                    | CVA6Cfg.XLEN'(riscv::MIP_MSIP)
-                    | CVA6Cfg.XLEN'(riscv::MIP_MTIP)
-                    | CVA6Cfg.XLEN'(riscv::MIP_MEIP);
+            if (CVA6Cfg.RVS) begin
+              mask = CVA6Cfg.XLEN'(riscv::MIP_SSIP)
+                      | CVA6Cfg.XLEN'(riscv::MIP_STIP)
+                      | CVA6Cfg.XLEN'(riscv::MIP_SEIP)
+                      | CVA6Cfg.XLEN'(riscv::MIP_MSIP)
+                      | CVA6Cfg.XLEN'(riscv::MIP_MTIP)
+                      | CVA6Cfg.XLEN'(riscv::MIP_MEIP);
+            end else begin
+              mask = CVA6Cfg.XLEN'(riscv::MIP_MSIP)
+                      | CVA6Cfg.XLEN'(riscv::MIP_MTIP)
+                      | CVA6Cfg.XLEN'(riscv::MIP_MEIP);
+            end
           end
           mie_d = (mie_q & ~mask) | (csr_wdata & mask); // we only support supervisor and M-mode interrupts
         end
@@ -1346,10 +1352,12 @@ module csr_regfile
                     | CVA6Cfg.XLEN'(riscv::MIP_STIP)
                     | CVA6Cfg.XLEN'(riscv::MIP_SEIP)
                     | CVA6Cfg.XLEN'(riscv::MIP_VSSIP);
-          end else begin
+          end else if (CVA6Cfg.RVS) begin
             mask = CVA6Cfg.XLEN'(riscv::MIP_SSIP)
                     | CVA6Cfg.XLEN'(riscv::MIP_STIP)
                     | CVA6Cfg.XLEN'(riscv::MIP_SEIP);
+          end else begin
+            mask = '0;
           end
           mip_d = (mip_q & ~mask) | (csr_wdata & mask);
         end

PATCH_EOF
