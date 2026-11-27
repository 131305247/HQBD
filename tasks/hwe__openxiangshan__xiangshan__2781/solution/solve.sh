#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/fudian b/fudian
index 82b3e4bcd56..c21ca1bb40b 160000
--- a/fudian
+++ b/fudian
@@ -1,1 +1,1 @@
-Subproject commit 82b3e4bcd56c7a08e85acb64615e5fa5e82c7fd6
+Subproject commit c21ca1bb40b5450b033267e07e441dede3406a22
diff --git a/src/main/scala/xiangshan/backend/fu/fpu/FMA.scala b/src/main/scala/xiangshan/backend/fu/fpu/FMA.scala
index addac90f24a..220a93f75ac 100644
--- a/src/main/scala/xiangshan/backend/fu/fpu/FMA.scala
+++ b/src/main/scala/xiangshan/backend/fu/fpu/FMA.scala
@@ -30,6 +30,7 @@ class MulToAddIO(val ftypes: Seq[FPU.FType])(implicit val p: Parameters) extends
   val mul_out = MixedVec(ftypes.map(t => new FMULToFADD(t.expWidth, t.precision)))
   val addend = UInt(ftypes.map(_.len).max.W)
   val uop = new MicroOp
+  val rm = UInt(3.W)
 
   def getFloat = mul_out.head
   def getDouble = mul_out.last
@@ -89,6 +90,7 @@ class FMUL_pipe(val mulLat: Int = 2)(implicit p: Parameters)
   val outSel = S2Reg(S1Reg(typeSel))
 
   toAdd.addend := S2Reg(S1Reg(io.in.bits.src(2)))
+  toAdd.rm := S2Reg(S1Reg(rm))
   toAdd.mul_out.zip(s3.map(_.io.to_fadd)).foreach(x => x._1 := x._2)
   toAdd.uop := uopVec.last
   io.out.bits.data := Mux1H(outSel, s3.zip(FPU.ftypes).map{
@@ -157,6 +159,7 @@ class FMAMidResult extends FMULToFADD(FPU.ftypes.last.expWidth, FPU.ftypes.last.
     floatMidResult.fp_prod.exp := fp_prod.exp
     floatMidResult.fp_prod.sig := fp_prod.sig
     floatMidResult.inter_flags := inter_flags
+    floatMidResult.rm := rm
     floatMidResult
   }
 
@@ -187,7 +190,6 @@ class FMA(implicit p: Parameters) extends FPUSubModule {
   mul_pipe.rm := rm
 
   add_pipe.io.redirectIn := io.redirectIn
-  add_pipe.rm := rm
 
   val fpCtrl = io.in.bits.uop.ctrl.fpu
   mul_pipe.io.in <> io.in
@@ -213,6 +215,7 @@ class FMA(implicit p: Parameters) extends FPUSubModule {
     add_pipe.mulToAdd.uop := io.in.bits.uop
   }
 
+  add_pipe.rm := Mux(midResult.in.valid && !isFMAReg, midResult.in.bits.rm, Mux(isFMAReg, mul_pipe.toAdd.rm, rm))
   // For FADD, it accepts instructions from io.in and FMUL.
   // When FMUL gives an FMA, FADD accepts this instead of io.in.
   // Since FADD gets FMUL data from add_pipe.mulToAdd, only uop needs Mux.

PATCH_EOF
