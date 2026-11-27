#!/bin/bash
set -euo pipefail
cd /home/rocket-chip
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/rocket b/rocket
index 94e2174ab65..e7920fe9cf4 160000
--- a/rocket
+++ b/rocket
@@ -1,1 +1,1 @@
-Subproject commit 94e2174ab654e0458a2d7cdc02980a0991299c9f
+Subproject commit e7920fe9cf42f4e617aed7d4b9f60a6c721d996a

PATCH_EOF
