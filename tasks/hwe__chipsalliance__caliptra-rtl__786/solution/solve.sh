#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index d7a9ec269..dc9636423 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-669512b5c38c9334f92bbd7b26de72854ee7477af2e8844d8d19b9487ea1af3f16c8976a18c7039cb9775bb7be4f96d0
\ No newline at end of file
+df5f55effc151cab5a52aaaf00a9d3e4874d3a741c9e5ace49cd42a1b6f606369745232ce56201635cd19194390638b1
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index 31bb98309..17c4e1620 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1740886256
\ No newline at end of file
+1741052804
\ No newline at end of file
diff --git a/src/sha512/rtl/sha512.sv b/src/sha512/rtl/sha512.sv
index 236f0a4f8..4fac6a08c 100644
--- a/src/sha512/rtl/sha512.sv
+++ b/src/sha512/rtl/sha512.sv
@@ -231,6 +231,7 @@ module sha512
       pcr_sign_reg         <= '0;
       kv_read_data_present <= '0;
       digest_we            <= '0;
+      block_reg_lock       <= '0;
     end
     else begin
       ready_reg        <= core_ready;
diff --git a/submodules/adams-bridge b/submodules/adams-bridge
index 89ce132c2..cd73d9700 160000
--- a/submodules/adams-bridge
+++ b/submodules/adams-bridge
@@ -1,1 +1,1 @@
-Subproject commit 89ce132c26fcf94c9783a85c6af2654c831d43a0
+Subproject commit cd73d970071dbe6e96e12e6fdc8d3c62f10a6388

PATCH_EOF
