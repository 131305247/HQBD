#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/coupledL2 b/coupledL2
index cbd1d461fd7..e175f13c8ab 160000
--- a/coupledL2
+++ b/coupledL2
@@ -1,1 +1,1 @@
-Subproject commit cbd1d461fd7d5e002c10e7cc298bb2b82f4dbf90
+Subproject commit e175f13c8ab7f37aef3a6bd5ab0256b93b57405a
diff --git a/src/main/scala/xiangshan/XSTile.scala b/src/main/scala/xiangshan/XSTile.scala
index ee03ec468c2..7986c8e929e 100644
--- a/src/main/scala/xiangshan/XSTile.scala
+++ b/src/main/scala/xiangshan/XSTile.scala
@@ -96,7 +96,10 @@ class XSTile()(implicit p: Parameters) extends LazyModule
   private val misc = LazyModule(new XSTileMisc())
   private val l2cache = coreParams.L2CacheParamsOpt.map(l2param =>
     LazyModule(new CoupledL2()(new Config((_, _, _) => {
-      case L2ParamKey => l2param.copy(hartIds = Seq(p(XSCoreParamsKey).HartId))
+      case L2ParamKey => l2param.copy(
+        hartIds = Seq(p(XSCoreParamsKey).HartId),
+        FPGAPlatform = debugOpts.FPGAPlatform
+      )
     })))
   )
 

PATCH_EOF
