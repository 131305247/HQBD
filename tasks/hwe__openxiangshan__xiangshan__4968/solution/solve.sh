#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/xiangshan/frontend/bpu/Abstracts.scala b/src/main/scala/xiangshan/frontend/bpu/Abstracts.scala
index 73acbbf0411..958abf179df 100644
--- a/src/main/scala/xiangshan/frontend/bpu/Abstracts.scala
+++ b/src/main/scala/xiangshan/frontend/bpu/Abstracts.scala
@@ -39,6 +39,8 @@ abstract class BasePredictorIO(implicit p: Parameters) extends BpuBundle {
   val startVAddr: PrunedAddr = Input(PrunedAddr(VAddrBits))
   // train
   val train: Valid[BpuTrain] = Input(Valid(new BpuTrain))
+
+  val resetDone: Bool = Output(Bool())
 }
 
 // The abstract class is used to abstract the setIdx and tag from write requests for updating write buffer entries
diff --git a/src/main/scala/xiangshan/frontend/bpu/Bpu.scala b/src/main/scala/xiangshan/frontend/bpu/Bpu.scala
index 82a6f166adf..5b90d34754b 100644
--- a/src/main/scala/xiangshan/frontend/bpu/Bpu.scala
+++ b/src/main/scala/xiangshan/frontend/bpu/Bpu.scala
@@ -99,14 +99,11 @@ class Bpu(implicit p: Parameters) extends BpuModule with HalfAlignHelper {
 
   private val s3_override = WireDefault(false.B)
 
-  private val resetDone = RegInit(false.B)
-
   private val s0_pc    = WireDefault(0.U.asTypeOf(PrunedAddr(VAddrBits)))
   private val s0_pcReg = RegEnable(s0_pc, !s0_stall)
 
   when(RegNext(RegNext(reset.asBool)) && !reset.asBool) {
-    s0_pcReg  := io.resetVector
-    resetDone := true.B
+    s0_pcReg := io.resetVector
   }
 
   private val s1_pc = RegEnable(s0_pc, s0_fire)
@@ -162,9 +159,7 @@ class Bpu(implicit p: Parameters) extends BpuModule with HalfAlignHelper {
   s2_ready := s2_fire || !s2_valid
   s3_ready := s3_fire || !s3_valid
 
-  private val predictorsReady = true.B // FIXME
-
-  s0_fire := s1_ready && predictorsReady && resetDone
+  s0_fire := s1_ready && predictors.map(_.io.resetDone).reduce(_ && _)
   s1_fire := s1_valid && s2_ready && io.toFtq.prediction.ready
   s2_fire := s2_valid && s3_ready
   s3_fire := s3_valid
diff --git a/src/main/scala/xiangshan/frontend/bpu/FallThroughPredictor.scala b/src/main/scala/xiangshan/frontend/bpu/FallThroughPredictor.scala
index 121bf97ee9a..0c59d395fbe 100644
--- a/src/main/scala/xiangshan/frontend/bpu/FallThroughPredictor.scala
+++ b/src/main/scala/xiangshan/frontend/bpu/FallThroughPredictor.scala
@@ -29,6 +29,8 @@ class FallThroughPredictor(implicit p: Parameters) extends BasePredictor
 
   val io: FallThroughPredictorIO = IO(new FallThroughPredictorIO)
 
+  io.resetDone := true.B
+
   /* *** predict stage 0 *** */
   private val s0_fire       = io.stageCtrl.s0_fire
   private val s0_startVAddr = io.startVAddr
diff --git a/src/main/scala/xiangshan/frontend/bpu/ittage/Ittage.scala b/src/main/scala/xiangshan/frontend/bpu/ittage/Ittage.scala
index 0fe7ad68555..170ab74ec72 100644
--- a/src/main/scala/xiangshan/frontend/bpu/ittage/Ittage.scala
+++ b/src/main/scala/xiangshan/frontend/bpu/ittage/Ittage.scala
@@ -62,6 +62,8 @@ class Ittage(implicit p: Parameters) extends XSModule with HasIttageParameters w
 
   val io: IttageIO = IO(new IttageIO)
 
+  io.resetDone := true.B // FIXME: sram read ready
+
   private val s0_pc   = io.startVAddr
   private val s0_fire = io.stageCtrl.s0_fire
   private val s1_fire = io.stageCtrl.s1_fire
diff --git a/src/main/scala/xiangshan/frontend/bpu/ras/Ras.scala b/src/main/scala/xiangshan/frontend/bpu/ras/Ras.scala
index 3f124e064e2..2905048c6ed 100644
--- a/src/main/scala/xiangshan/frontend/bpu/ras/Ras.scala
+++ b/src/main/scala/xiangshan/frontend/bpu/ras/Ras.scala
@@ -50,6 +50,8 @@ class Ras(implicit p: Parameters) extends BasePredictor with HasRasParameters wi
 
   val io: RasIO = IO(new RasIO)
 
+  io.resetDone := true.B
+
   def alignMask: UInt = ((~0.U(VAddrBits.W)) << FetchBlockAlignWidth).asUInt
 
   private val stack = Module(new RasStack(StackSize, SpecQueueSize)).io
diff --git a/src/main/scala/xiangshan/frontend/bpu/tage/Tage.scala b/src/main/scala/xiangshan/frontend/bpu/tage/Tage.scala
index f9d135909be..5a6b0be09e0 100644
--- a/src/main/scala/xiangshan/frontend/bpu/tage/Tage.scala
+++ b/src/main/scala/xiangshan/frontend/bpu/tage/Tage.scala
@@ -55,6 +55,12 @@ class Tage(implicit p: Parameters) extends BasePredictor with HasTageParameters
       ).suggestName(s"tage_base_table_sram_align${alignIdx}_bank${bankIdx}")
     }
 
+  private val resetDone = RegInit(false.B)
+  when(baseTableSramBanks.flatMap(_.map(_.io.r.req.ready)).reduce(_ && _)) {
+    resetDone := true.B
+  }
+  io.resetDone := resetDone
+
   private val baseTableWriteBuffers =
     Seq.tabulate(BaseTableNumAlignBanks, BaseTableInternalBanks) { (_, _) =>
       Module(new WriteBuffer(new BaseTableSramWriteReq, WriteBufferSize, numPorts = 1, pipe = true, hasTag = false))

PATCH_EOF
