#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/xiangshan/cache/dcache/Uncache.scala b/src/main/scala/xiangshan/cache/dcache/Uncache.scala
index e27534062f0..f7ecf99570b 100644
--- a/src/main/scala/xiangshan/cache/dcache/Uncache.scala
+++ b/src/main/scala/xiangshan/cache/dcache/Uncache.scala
@@ -340,6 +340,7 @@ class UncacheImp(outer: Uncache)extends LazyModuleImp(outer)
   val e0_req_valid = req.valid
   val e0_req = req.bits
 
+  val e0_rejectVec = Wire(Vec(UncacheBufferSize, Bool()))
   val e0_mergeVec = Wire(Vec(UncacheBufferSize, Bool()))
   val e0_allocWaitSameVec = Wire(Vec(UncacheBufferSize, Bool()))
   sizeForeach(i => {
@@ -347,6 +348,7 @@ class UncacheImp(outer: Uncache)extends LazyModuleImp(outer)
     val isAddrMatch = addrMatch(e0_req, entries(i))
     val canMerge1 = canMergePrimary(e0_req, entries(i), i.U)
     val canMerge2 = canMergeSecondary(i.U)
+    e0_rejectVec(i) := valid && isAddrMatch && !canMerge1
     e0_mergeVec(i) := valid && isAddrMatch && canMerge1 && canMerge2
     e0_allocWaitSameVec(i) := valid && isAddrMatch && canMerge1 && !canMerge2
   })
@@ -357,7 +359,8 @@ class UncacheImp(outer: Uncache)extends LazyModuleImp(outer)
   val (e0_allocIdx, e0_canAlloc) = PriorityEncoderWithFlag(e0_invalidVec)
   val e0_allocWaitSame = e0_allocWaitSameVec.reduce(_ || _)
   val e0_sid = Mux(e0_canMerge, e0_mergeIdx, e0_allocIdx)
-  val e0_reject = do_uarch_drain || (!e0_canMerge && !e0_canAlloc)
+  val e0_reject = do_uarch_drain || (!e0_canMerge && !e0_invalidVec.asUInt.orR) || e0_rejectVec.reduce(_ || _)
+  req_ready := !e0_reject
 
   // e0_fire is used to guarantee that it will not be rejected
   when(e0_canMerge && e0_fire){
@@ -370,8 +373,6 @@ class UncacheImp(outer: Uncache)extends LazyModuleImp(outer)
     }
   }
 
-  req_ready := !e0_reject
-
   /* e1: return accept */
   io.lsq.idResp.valid := RegNext(e0_fire)
   io.lsq.idResp.bits.mid := RegEnable(e0_req.id, e0_fire)

PATCH_EOF
