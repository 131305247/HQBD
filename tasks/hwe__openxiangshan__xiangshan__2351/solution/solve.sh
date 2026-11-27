#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/xiangshan/backend/Scheduler.scala b/src/main/scala/xiangshan/backend/Scheduler.scala
index 7f6f1d01b25..b48d60c5a7d 100644
--- a/src/main/scala/xiangshan/backend/Scheduler.scala
+++ b/src/main/scala/xiangshan/backend/Scheduler.scala
@@ -463,12 +463,14 @@ class SchedulerImp(outer: Scheduler) extends LazyModuleImp(outer) with HasXSPara
     val innerFpUop = outer.innerFpFastSources(i).map(_._2).map(rs_all(_).module.io.fastWakeup.get).fold(Seq())(_ ++ _)
     val innerUop = innerIntUop ++ innerFpUop
     val innerData = outer.innerFastPorts(i).map(io.writeback(_).bits.data)
-    node.connectFastWakeup(innerUop, innerData)
+    val innerDataValid = outer.innerFastPorts(i).map(io.writeback(_).valid)
+    node.connectFastWakeup(innerUop, innerData, innerDataValid)
     require(innerUop.length == innerData.length)
 
     val outerUop = outer.outFastPorts(i).map(io.fastUopIn(_))
     val outerData = outer.outFastPorts(i).map(io.writeback(_).bits.data)
-    node.connectFastWakeup(outerUop, outerData)
+    val outerDataValid = outer.outFastPorts(i).map(io.writeback(_).valid)
+    node.connectFastWakeup(outerUop, outerData, outerDataValid)
     require(outerUop.length == outerData.length)
   }
   require(issueIdx == io.issue.length)
diff --git a/src/main/scala/xiangshan/backend/issue/ReservationStation.scala b/src/main/scala/xiangshan/backend/issue/ReservationStation.scala
index 7c387819d92..e94d2d7118d 100644
--- a/src/main/scala/xiangshan/backend/issue/ReservationStation.scala
+++ b/src/main/scala/xiangshan/backend/issue/ReservationStation.scala
@@ -205,14 +205,15 @@ class ReservationStationWrapper(implicit p: Parameters) extends LazyModule with
   lazy val module = new RSWrapperImp(this)
 
   var fastWakeupIdx = 0
-  def connectFastWakeup(uop: ValidIO[MicroOp], data: UInt): Unit = {
+  def connectFastWakeup(uop: ValidIO[MicroOp], data: UInt, valid: Bool): Unit = {
     module.io.fastUopsIn(fastWakeupIdx) := uop
-    module.io.fastDatas(fastWakeupIdx) := data
+    module.io.fastDatas(fastWakeupIdx).valid := valid
+    module.io.fastDatas(fastWakeupIdx).bits := data
     fastWakeupIdx += 1
   }
-  def connectFastWakeup(uop: Seq[ValidIO[MicroOp]], data: Seq[UInt]): Unit = {
-    for ((u, d) <- uop.zip(data)) {
-      connectFastWakeup(u, d)
+  def connectFastWakeup(uop: Seq[ValidIO[MicroOp]], data: Seq[UInt], valid: Seq[Bool]): Unit = {
+    for ((u, (d, v)) <- uop.zip(data.zip(valid))) {
+      connectFastWakeup(u, d, v)
     }
   }
 }
@@ -227,7 +228,7 @@ class ReservationStationIO(params: RSParams)(implicit p: Parameters) extends XSB
   val deq = Vec(params.numDeq, DecoupledIO(new ExuInput))
   // wakeup
   val fastUopsIn = Vec(params.numFastWakeup, Flipped(ValidIO(new MicroOp)))
-  val fastDatas = Vec(params.numFastWakeup, Input(UInt(params.dataBits.W)))
+  val fastDatas = Vec(params.numFastWakeup, Flipped(ValidIO(UInt(params.dataBits.W))))
   val slowPorts = Vec(params.numWakeup, Flipped(ValidIO(new ExuOutput)))
   // extra
   val fastWakeup = if (params.fixedLatency >= 0) Some(Vec(params.numDeq, ValidIO(new MicroOp))) else None
@@ -767,8 +768,11 @@ class ReservationStation(params: RSParams)(implicit p: Parameters) extends XSMod
       bypassNetwork.io.hold := !s2_deq(i).ready || !s1_out(i).valid
       bypassNetwork.io.source := s1_out(i).bits.src.take(params.numSrc)
       bypassNetwork.io.bypass.zip(wakeupBypassMask.zip(io.fastDatas)).foreach { case (by, (m, d)) =>
-        by.valid := m
-        by.data := d
+        by.valid.zipWithIndex.foreach{
+            case(v,i) => v := m(i) && d.valid
+        }
+
+        by.data := d.bits
       }
       bypassNetwork.io.target <> s2_deq(i).bits.src.take(params.numSrc)
 

PATCH_EOF
