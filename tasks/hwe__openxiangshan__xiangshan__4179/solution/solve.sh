#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/ready-to-run b/ready-to-run
index b346e75ab9d..5e3537f61aa 160000
--- a/ready-to-run
+++ b/ready-to-run
@@ -1,1 +1,1 @@
-Subproject commit b346e75ab9d57dd59bdc4e289beee9e5d01a6e4b
+Subproject commit 5e3537f61aa0d8953ea04ed425683808f427ba2b
diff --git a/src/main/scala/xiangshan/backend/fu/NewCSR/CSRAIA.scala b/src/main/scala/xiangshan/backend/fu/NewCSR/CSRAIA.scala
index 0f679129170..fe3ed11f970 100644
--- a/src/main/scala/xiangshan/backend/fu/NewCSR/CSRAIA.scala
+++ b/src/main/scala/xiangshan/backend/fu/NewCSR/CSRAIA.scala
@@ -90,25 +90,69 @@ trait CSRAIA { self: NewCSR with HypervisorLevel =>
   })
     .setAddr(CSRs.vstopi)
 
-  val miprio0 = Module(new CSRModule(s"Iprio0", new Iprio0Bundle))
+  val miprio0 = Module(new CSRModule(s"Iprio0", new Iprio0Bundle) with HasIeBundle {
+    val mask = Wire(Vec(8, UInt(8.W)))
+    for (i <- 0 until 8) {
+      mask(i) := Fill(8, mie.asUInt(i))
+    }
+    regOut := reg & mask.asUInt
+  })
     .setAddr(0x30)
 
-  val miprios: Seq[CSRModule[_]] = (2 to (0xF, 2)).map(num =>
-    Module(new CSRModule(s"Iprio$num", new IprioBundle))
+  val miprio2 = Module(new CSRModule(s"Iprio2", new MIprio2Bundle) with HasIeBundle {
+    val mask = Wire(Vec(8, UInt(8.W)))
+    for (i <- 0 until 8) {
+      mask(i) := Fill(8, mie.asUInt(i+8))
+    }
+    regOut := reg & mask.asUInt
+  })
+    .setAddr(0x32)
+
+  val miprios: Seq[CSRModule[_]] = (4 to (0xF, 2)).map(num =>
+    Module(new CSRModule(s"Iprio$num", new IprioBundle) with HasIeBundle {
+      val mask = Wire(Vec(8, UInt(8.W)))
+      for (i <- 0 until 8) {
+        mask(i) := Fill(8, mie.asUInt(num*4+i))
+      }
+      regOut := reg & mask.asUInt
+    })
       .setAddr(0x30 + num)
   )
 
-  val siprio0 = Module(new CSRModule(s"Iprio0", new Iprio0Bundle))
+  val siprio0 = Module(new CSRModule(s"Iprio0", new Iprio0Bundle) with HasIeBundle {
+    val mask = Wire(Vec(8, UInt(8.W)))
+    for (i <- 0 until 8) {
+      mask(i) := Fill(8, sie.asUInt(i))
+    }
+    regOut := reg & mask.asUInt
+  })
     .setAddr(0x30)
 
-  val siprios: Seq[CSRModule[_]] = (2 to (0xF, 2)).map(num =>
-    Module(new CSRModule(s"Iprio$num", new IprioBundle))
+  val siprio2 = Module(new CSRModule(s"Iprio2", new SIprio2Bundle) with HasIeBundle {
+    val mask = Wire(Vec(8, UInt(8.W)))
+    for (i <- 0 until 8) {
+      mask(i) := Fill(8, sie.asUInt(i+8))
+    }
+    regOut := reg & mask.asUInt
+  })
+    .setAddr(0x32)
+
+  val siprios: Seq[CSRModule[_]] = (4 to (0xF, 2)).map(num =>
+    Module(new CSRModule(s"Iprio$num", new IprioBundle) with HasIeBundle{
+      val mask = Wire(Vec(8, UInt(8.W)))
+      for (i <- 0 until 8) {
+        mask(i) := Fill(8, sie.asUInt(num*4+i))
+      }
+      regOut := reg & mask.asUInt
+    })
     .setAddr(0x30 + num)
   )
 
-  val miregiprios: Seq[CSRModule[_]] = Seq(miprio0) ++: miprios
+  val miregiprios: Seq[CSRModule[_]] = Seq(miprio0, miprio2) ++: miprios
 
-  val siregiprios: Seq[CSRModule[_]] = Seq(siprio0) ++: siprios
+  val siregiprios: Seq[CSRModule[_]] = Seq(siprio0, siprio2) ++: siprios
+
+  val iregiprios = miregiprios ++ siregiprios
 
   val aiaCSRMods = Seq(
     miselect,
@@ -214,6 +258,26 @@ class Iprio0Bundle extends CSRBundle {
   val PrioMTI  = RW(63, 56).withReset(0.U)
 }
 
+class MIprio2Bundle extends CSRBundle {
+  val PrioSEI   = RW(15,  8).withReset(0.U)
+  val PrioVSEI  = RW(23, 16).withReset(0.U)
+  val PrioMEI   = RO(31, 24).withReset(0.U)
+  val PrioSGEI  = RW(39, 32).withReset(0.U)
+  val PrioLCOFI = RW(47, 40).withReset(0.U)
+  val Prio14    = RW(55, 48).withReset(0.U)
+  val Prio15    = RW(63, 56).withReset(0.U)
+}
+
+class SIprio2Bundle extends CSRBundle {
+  val PrioSEI   = RO(15,  8).withReset(0.U)
+  val PrioVSEI  = RW(23, 16).withReset(0.U)
+  val PrioMEI   = RW(31, 24).withReset(0.U)
+  val PrioSGEI  = RW(39, 32).withReset(0.U)
+  val PrioLCOFI = RW(47, 40).withReset(0.U)
+  val Prio14    = RW(55, 48).withReset(0.U)
+  val Prio15    = RW(63, 56).withReset(0.U)
+}
+
 class CSRToAIABundle extends Bundle {
   private final val AddrWidth = 12
 
@@ -273,3 +337,8 @@ trait HasIregSink { self: CSRModule[_] =>
     val vsireg = UInt(XLEN.W)
   }))
 }
+
+trait HasIeBundle { self: CSRModule[_] =>
+  val mie = IO(Input(new MieBundle))
+  val sie = IO(Input(new SieBundle))
+}
diff --git a/src/main/scala/xiangshan/backend/fu/NewCSR/InterruptFilter.scala b/src/main/scala/xiangshan/backend/fu/NewCSR/InterruptFilter.scala
index 729e378d78e..c1e5291d376 100644
--- a/src/main/scala/xiangshan/backend/fu/NewCSR/InterruptFilter.scala
+++ b/src/main/scala/xiangshan/backend/fu/NewCSR/InterruptFilter.scala
@@ -38,7 +38,8 @@ class InterruptFilter extends Module {
   val miprios = io.in.miprios
   val hsiprios = io.in.hsiprios
   val hviprios = Cat(hviprio2.asUInt, hviprio1.asUInt)
-
+  val fromAIAValid = io.in.fromAIA.meip || io.in.fromAIA.seip
+  val platformValid = io.in.platform.meip || io.in.platform.seip
 
   /**
    * Sort by implemented interrupt default priority
@@ -59,22 +60,88 @@ class InterruptFilter extends Module {
   val mtopigather = mip & mie & (~mideleg).asUInt
   val hstopigather = hsip & hsie & (~hideleg).asUInt
   val vstopigather = vsip & vsie
-  val mipriosSort:  Vec[UInt] = VecInit(Seq.fill(InterruptNO.interruptDefaultPrio.size)(0.U(9.W)))
-  val hsipriosSort: Vec[UInt] = VecInit(Seq.fill(InterruptNO.interruptDefaultPrio.size)(0.U(9.W)))
-  val hvipriosSort: Vec[UInt] = VecInit(Seq.fill(InterruptNO.interruptDefaultPrio.size)(0.U(9.W)))
-  val indexSort   : Vec[UInt] = VecInit(Seq.fill(InterruptNO.interruptDefaultPrio.size)(0.U(6.W)))
-
-  InterruptNO.interruptDefaultPrio.zipWithIndex.foreach { case (value, index) =>
-    mipriosSort(index)  := Mux(mtopigather(value), Cat(1.U, miprios(7 + 8 * value, 8 * value)), 0.U)
-    hsipriosSort(index) := Mux(hstopigather(value), Cat(1.U, hsiprios(7 + 8 * value, 8 * value)), 0.U)
-    hvipriosSort(index) := Mux(vstopigather(value), Cat(1.U, 0.U(8.W)), 0.U)
-    indexSort(index) := index.U
+
+  val flag = RegInit(false.B)
+  when (platformValid) {
+    flag := true.B
+  }.elsewhen(fromAIAValid) {
+    flag := false.B
+  }
+
+  val mipriosSort = Wire(Vec(InterruptNO.interruptDefaultPrio.size, new IpriosSort))
+  mipriosSort.zip(InterruptNO.interruptDefaultPrio).zipWithIndex.foreach { case ((iprio, defaultPrio), i) =>
+    iprio.idx := i.U
+    when (mtopigather(defaultPrio)) {
+      iprio.enable := true.B
+      when (defaultPrio.U === InterruptNO.MEI.U) {
+        iprio.isZero := platformValid || flag
+        val mtopeiGreaterThan255 = mtopei.IPRIO.asUInt(10, 8).orR
+        iprio.greaterThan255 := mtopeiGreaterThan255
+        iprio.prioNum := mtopei.IPRIO.asUInt(7, 0)
+      }.otherwise {
+        iprio.isZero := !miprios(7 + 8 * defaultPrio, 8 * defaultPrio).orR
+        iprio.greaterThan255 := false.B
+        iprio.prioNum := miprios(7 + 8 * defaultPrio, 8 * defaultPrio)
+      }
+    }.otherwise {
+      iprio.enable := false.B
+      iprio.isZero := false.B
+      iprio.greaterThan255 := false.B
+      iprio.prioNum := 0.U
+    }
+  }
+  val hsipriosSort = Wire(Vec(InterruptNO.interruptDefaultPrio.size, new IpriosSort))
+  hsipriosSort.zip(InterruptNO.interruptDefaultPrio).zipWithIndex.foreach { case ((iprio, defaultPrio), i) =>
+    iprio.idx := i.U
+    when (hstopigather(defaultPrio)) {
+      iprio.enable := true.B
+      when (defaultPrio.U === InterruptNO.SEI.U) {
+        iprio.isZero := platformValid || flag
+        val stopeiGreaterThan255 = stopei.IPRIO.asUInt(10, 8).orR
+        iprio.greaterThan255 := stopeiGreaterThan255
+        iprio.prioNum := stopei.IPRIO.asUInt(7, 0)
+      }.otherwise {
+        iprio.isZero := !hsiprios(7 + 8 * defaultPrio, 8 * defaultPrio).orR
+        iprio.greaterThan255 := false.B
+        iprio.prioNum := hsiprios(7 + 8 * defaultPrio, 8 * defaultPrio)
+      }
+    }.otherwise {
+      iprio.enable := false.B
+      iprio.isZero := false.B
+      iprio.greaterThan255 := false.B
+      iprio.prioNum := 0.U
+    }
+  }
+  val hvipriosSort = Wire(Vec(InterruptNO.interruptDefaultPrio.size, new IpriosSort))
+  hvipriosSort.zip(InterruptNO.interruptDefaultPrio).zipWithIndex.foreach { case ((iprio, defaultPrio), i) =>
+    iprio.idx := i.U
+    when(vstopigather(defaultPrio)) {
+      iprio.enable := true.B
+      iprio.isZero := true.B
+      iprio.greaterThan255 := false.B
+      iprio.prioNum := 0.U
+    }.otherwise {
+      iprio.enable := false.B
+      iprio.isZero := false.B
+      iprio.greaterThan255 := false.B
+      iprio.prioNum := 0.U
+    }
+  }
+  when(vstopigather(1).asBool) {
+    hvipriosSort(findIndex(1.U)).isZero := !hviprio1.PrioSSI.asUInt.orR
+    hvipriosSort(findIndex(1.U)).prioNum := hviprio1.PrioSSI.asUInt
+  }
+
+  when(vstopigather(5).asBool) {
+    hvipriosSort(findIndex(5.U)).isZero := !hviprio1.PrioSTI.asUInt.orR
+    hvipriosSort(findIndex(5.U)).prioNum := hviprio1.PrioSTI.asUInt
   }
-  hvipriosSort(findIndex(1.U)) := Mux(vstopigather(1).asBool, Cat(1.U, hviprio1.PrioSSI.asUInt), 0.U)
-  hvipriosSort(findIndex(5.U)) := Mux(vstopigather(5).asBool, Cat(1.U, hviprio1.PrioSTI.asUInt), 0.U)
 
   for (i <- 0 to 10) {
-    hvipriosSort(findIndex((i+13).U)) := Mux(vstopigather(i+13).asBool, Cat(1.U, hviprios(7 + 8 * (i+5), 8 * (i+5))), 0.U)
+    when(vstopigather(i + 13).asBool) {
+      hvipriosSort(findIndex((i + 13).U)).isZero := !hviprios(7 + 8 * (i + 5), 8 * (i + 5)).orR
+      hvipriosSort(findIndex((i + 13).U)).prioNum := hviprios(7 + 8 * (i + 5), 8 * (i + 5))
+    }
   }
 
   def findNum(input: UInt): UInt = {
@@ -93,149 +160,104 @@ class InterruptFilter extends Module {
   }
 
   // value lower, priority higher
-  def minSelect(index: Vec[UInt], value: Vec[UInt], xei: UInt): (Vec[UInt], Vec[UInt]) = {
-    value.size match {
+  def minSelect(iprios: Vec[IpriosSort], xei: UInt): Vec[IpriosSort] = {
+    iprios.size match {
       case 1 =>
-        (index, value)
+        iprios
       case 2 =>
-        /**
-         * default: index(0) priority > index(1) priority
-         *
-         * AIA Spec table 5.3/5.5
-         *
-         * xei is InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.MEI).U for M
-         * xei is InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.SEI).U for S
-         *
-         * if index(0) enable, index(1) disable:
-         *    select index(0)
-         * else if index(0) disable, index(1) enable:
-         *    select index(1)
-         * else if index(0), index(1) all enable:
-         *    if index(0), index(1) priority number all 0s:
-         *      select index(0)
-         *    else if index(0) priority number is 0, index(1) priority number is not 0:
-         *      if index(0) <= xei, index(1) > xei:
-         *        select index(0)
-         *      else:
-         *        select index(1)
-         *    else if index(0) priority number is not 0, index(1) priority number is 0:
-         *      if index(1) <= xei, index(0) > xei:
-         *        select index(1)
-         *      else:
-         *        select index(0)
-         *    else if index(0) priority number is not 0, index(1) priority number is not 0:
-         *      if value(0) <= value(1):
-         *        select index(0)
-         *      else:
-         *        select index(1)
-         */
-        val minIndex = Mux1H(Seq(
-          ( value(0)(8).asBool && !value(1)(8).asBool) -> index(0),
-          (!value(0)(8).asBool &&  value(1)(8).asBool) -> index(1),
-          ( value(0)(8).asBool &&  value(1)(8).asBool) -> Mux1H(Seq(
-            (!value(0)(7, 0).orR && !value(1)(7, 0).orR) -> index(0),
-            (!value(0)(7, 0).orR &&  value(1)(7, 0).orR) -> Mux(index(0) <= xei && index(1) > xei, index(0), index(1)),
-            ( value(0)(7, 0).orR && !value(1)(7, 0).orR) -> Mux(index(1) <= xei && index(0) > xei, index(1), index(0)),
-            ( value(0)(7, 0).orR &&  value(1)(7, 0).orR) -> Mux(value(0)(7, 0) <= value(1)(7, 0), index(0), index(1)),
-          ))
-        ))
-        val minValue = Mux1H(Seq(
-          ( value(0)(8).asBool && !value(1)(8).asBool) -> value(0),
-          (!value(0)(8).asBool &&  value(1)(8).asBool) -> value(1),
-          ( value(0)(8).asBool &&  value(1)(8).asBool) -> Mux1H(Seq(
-            (!value(0)(7, 0).orR && !value(1)(7, 0).orR) -> value(0),
-            (!value(0)(7, 0).orR &&  value(1)(7, 0).orR) -> Mux(index(0) <= xei && index(1) > xei, value(0), value(1)),
-            ( value(0)(7, 0).orR && !value(1)(7, 0).orR) -> Mux(index(1) <= xei && index(0) > xei, value(1), value(0)),
-            ( value(0)(7, 0).orR &&  value(1)(7, 0).orR) -> Mux(value(0)(7, 0) <= value(1)(7, 0), value(0), value(1)),
+        val left = iprios(0)
+        val right = iprios(1)
+        val minIprio = Mux1H(Seq(
+          (left.enable && !right.enable) -> left,
+          (!left.enable && right.enable) -> right,
+          (left.enable && right.enable) -> Mux1H(Seq(
+            (left.isZero && right.isZero) -> left,
+            (left.isZero && !right.isZero) -> Mux(left.idx <= xei, left, right),
+            (!left.isZero && right.isZero) -> Mux(right.idx <= xei, right, left),
+            (!left.isZero && !right.isZero) -> Mux1H(Seq(
+              (left.greaterThan255 && !right.greaterThan255) -> right,
+              (!left.greaterThan255 && right.greaterThan255) -> left,
+              (!left.greaterThan255 && !right.greaterThan255) -> Mux(left.prioNum <= right.prioNum, left, right),
+            ))
           ))
         ))
-        (VecInit(minIndex), VecInit(minValue))
+        VecInit(minIprio)
       case _ =>
-        val (leftIndex,  leftValue)  = minSelect(VecInit(index.take((value.size + 1)/2)), VecInit(value.take((value.size + 1)/2)), xei)
-        val (rightIndex, rightValue) = minSelect(VecInit(index.drop((value.size + 1)/2)), VecInit(value.drop((value.size + 1)/2)), xei)
-        minSelect(VecInit(leftIndex ++ rightIndex), VecInit(leftValue ++ rightValue), xei)
+        val leftIprio = minSelect(VecInit(iprios.take((iprios.size + 1) / 2)), xei)
+        val rightIprio = minSelect(VecInit(iprios.drop((iprios.size + 1) / 2)), xei)
+        minSelect(VecInit(leftIprio ++ rightIprio), xei)
     }
   }
 
-  def highIprio(index: Vec[UInt], iprios: Vec[UInt], xei: UInt = 0.U): (UInt, UInt, UInt) = {
-    val result = minSelect(index, iprios, xei)
-    (result._1(0), result._2(0)(8), result._2(0)(7, 0))
+  def highIprio(iprios: Vec[IpriosSort], xei: UInt): IpriosSort = {
+    val result = minSelect(iprios, xei)
+    result(0)
   }
 
-  private val indexTmp = VecInit(Seq.fill(8)(VecInit(Seq.fill(8)(0.U(6.W)))))
-  (0 until 8).foreach { i =>
-    val end = math.min(8*(i+1), InterruptNO.interruptDefaultPrio.size)
-    val slice = indexSort.slice(8*i, end).map(_.asUInt)
-    val paddingSlice = slice ++ Seq.fill(8 - slice.length)(0.U(6.W))
-    indexTmp(i) := VecInit(paddingSlice)
+  def sliceIpriosSort(ipriosSort: Vec[IpriosSort]): Vec[Vec[IpriosSort]] = {
+    val ipriosSortTmp = Wire(Vec(8, Vec(8, new IpriosSort)))
+    for (i <- 0 until 8) {
+      val end = math.min(8 * (i + 1), InterruptNO.interruptDefaultPrio.size)
+      val ipriosSlice = ipriosSort.slice(8 * i, end)
+      val paddingSlice = ipriosSlice ++ Seq.fill(8 - ipriosSlice.length)(0.U.asTypeOf(new IpriosSort))
+      ipriosSortTmp(i) := VecInit(paddingSlice)
+    }
+    ipriosSortTmp
   }
 
-  private val mipriosSortTmp = VecInit(Seq.fill(8)(VecInit(Seq.fill(8)(0.U(9.W)))))
-  (0 until 8).foreach { i =>
-    val end = math.min(8*(i+1), InterruptNO.interruptDefaultPrio.size)
-    val slice = mipriosSort.slice(8*i, end).map(_.asUInt)
-    val paddingSlice = slice ++ Seq.fill(8 - slice.length)(0.U(9.W))
-    mipriosSortTmp(i) := VecInit(paddingSlice)
-  }
+  private val mipriosSortTmp  = sliceIpriosSort(mipriosSort)
+  private val hsipriosSortTmp = sliceIpriosSort(hsipriosSort)
+  private val hvipriosSortTmp = sliceIpriosSort(hvipriosSort)
 
-  private val hsipriosSortTmp = VecInit(Seq.fill(8)(VecInit(Seq.fill(8)(0.U(9.W)))))
-  (0 until 8).foreach { i =>
-    val end = math.min(8*(i+1), InterruptNO.interruptDefaultPrio.size)
-    val slice = hsipriosSort.slice(8 * i, end).map(_.asUInt)
-    val paddingSlice = slice ++ Seq.fill(8 - slice.length)(0.U(9.W))
-    hsipriosSortTmp(i) := VecInit(paddingSlice)
-  }
+  private val meiPrioIdx = InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.MEI).U
+  private val seiPrioIdx = InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.SEI).U
+  private val vseiPrioIdx = InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.VSEI).U
 
-  private val mIidIdx   = VecInit(Seq.fill(8)(0.U(6.W)))
-  private val hsIidIdx  = VecInit(Seq.fill(8)(0.U(6.W)))
-  private val mEnable   = VecInit(Seq.fill(8)(0.U(1.W)))
-  private val hsEnable  = VecInit(Seq.fill(8)(0.U(1.W)))
-  private val mPrioNum  = VecInit(Seq.fill(8)(0.U(8.W)))
-  private val hsPrioNum = VecInit(Seq.fill(8)(0.U(8.W)))
-
-  indexTmp.zip(mipriosSortTmp).zipWithIndex.foreach { case ((index, iprios), i) =>
-    val (iidTmp, enableTmp, prioTmp) = highIprio(index, iprios, InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.MEI).U)
-    mIidIdx(i) := iidTmp
-    mEnable(i) := enableTmp
-    mPrioNum(i) := prioTmp
+  private val mipriosTmp = Wire(Vec(8, new IpriosSort))
+  mipriosSortTmp.zipWithIndex.foreach { case (iprios, i) =>
+    val ipriosTmp = highIprio(iprios, meiPrioIdx)
+    mipriosTmp(i) := ipriosTmp
   }
 
-
-  indexTmp.zip(hsipriosSortTmp).zipWithIndex.foreach { case ((index, iprios), i) =>
-    val (iidTmp, enableTmp, prioTmp) = highIprio(index, iprios, InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.SEI).U)
-    hsIidIdx(i) := iidTmp
-    hsEnable(i) := enableTmp
-    hsPrioNum(i) := prioTmp
+  private val hsipriosTmp = Wire(Vec(8, new IpriosSort))
+  hsipriosSortTmp.zipWithIndex.foreach { case (iprios, i) =>
+    val ipriosTmp = highIprio(iprios, seiPrioIdx)
+    hsipriosTmp(i) := ipriosTmp
   }
 
-  private val mIndexReg = RegInit(VecInit(Seq.fill(8)(0.U(6.W))))
-  (0 until 8).foreach(i => mIndexReg(i) := mIidIdx(i))
-
-  private val hsIndexReg = RegInit(VecInit(Seq.fill(8)(0.U(6.W))))
-  (0 until 8).foreach(i => hsIndexReg(i) := hsIidIdx(i))
-
-  private val mipriosSortReg = RegInit(VecInit(Seq.fill(8)(0.U(9.W))))
-  (0 until 8).foreach(i => mipriosSortReg(i) := Cat(mEnable(i), mPrioNum(i)))
+  private val hvipriosTmp = Wire(Vec(8, new IpriosSort))
+  hvipriosSortTmp.zipWithIndex.foreach { case (iprios, i) =>
+    val ipriosTmp = highIprio(iprios, vseiPrioIdx)
+    hvipriosTmp(i) := ipriosTmp
+  }
 
-  private val hsipriosSortReg = RegInit(VecInit(Seq.fill(8)(0.U(9.W))))
-  (0 until 8).foreach(i => hsipriosSortReg(i) := Cat(hsEnable(i), hsPrioNum(i)))
+  private val mipriosReg = Reg(Vec(8, new IpriosSort))
+  private val hsipriosReg = Reg(Vec(8, new IpriosSort))
+  private val hvipriosReg = Reg(Vec(8, new IpriosSort))
 
+  for (i <- 0 until 8) {
+    mipriosReg(i) := mipriosTmp(i)
+    hsipriosReg(i) := hsipriosTmp(i)
+    hvipriosReg(i) := hvipriosTmp(i)
+  }
 
-  private val (mIidIdxReg, mEnableReg, mPrioNumReg)  = highIprio(mIndexReg, mipriosSortReg, InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.MEI).U)
-  private val (hsIidIdxReg, hsEnableReg, hsPrioNumReg) = highIprio(hsIndexReg, hsipriosSortReg, InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.SEI).U)
+  private val mipriosRegTmp = highIprio(mipriosReg, meiPrioIdx)
+  private val hsipriosRegTmp = highIprio(hsipriosReg, seiPrioIdx)
+  private val hvipriosRegTmp = highIprio(hvipriosReg, vseiPrioIdx)
 
+  private val mIidIdxReg = mipriosRegTmp.idx
+  private val hsIidIdxReg = hsipriosRegTmp.idx
+  private val vsIidIdxReg = hvipriosRegTmp.idx
 
   private val mIidNum  = findNum(mIidIdxReg)
   private val hsIidNum = findNum(hsIidIdxReg)
+  private val vsIidNum = findNum(vsIidIdxReg)
 
-  private val mIidDefaultPrioHighMEI: Bool = mIidIdxReg < InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.MEI).U
-  private val mIidDefaultPrioLowMEI : Bool = mIidIdxReg > InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.MEI).U
-
-  private val hsIidDefaultPrioHighSEI: Bool = hsIidIdxReg < InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.SEI).U
-  private val hsIidDefaultPrioLowSEI : Bool = hsIidIdxReg > InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.SEI).U
+  private val mIidDefaultPrioHighMEI: Bool = mIidIdxReg < meiPrioIdx
+  private val mIidDefaultPrioLowMEI : Bool = mIidIdxReg > meiPrioIdx
 
-  val mtopiPrioNumReal = mPrioNumReg
-  val stopiPrioNumReal = hsPrioNumReg
+  private val hsIidDefaultPrioHighSEI: Bool = hsIidIdxReg < seiPrioIdx
+  private val hsIidDefaultPrioLowSEI : Bool = hsIidIdxReg > seiPrioIdx
 
   // update mtopi
   io.out.mtopi.IID := Mux(mtopiIsNotZero, mIidNum, 0.U)
@@ -245,9 +267,9 @@ class InterruptFilter extends Module {
       mIpriosIsZero,
       1.U,
       Mux1H(Seq(
-        (mtopiPrioNumReal >= 1.U && mtopiPrioNumReal <= 255.U) -> mtopiPrioNumReal(7, 0),
-        ((mtopiPrioNumReal > 255.U) || ((mtopiPrioNumReal === 0.U) && mIidDefaultPrioLowMEI)) -> 255.U,
-        ((mtopiPrioNumReal === 0.U) && mIidDefaultPrioHighMEI) -> 0.U,
+        (!mipriosRegTmp.isZero && !mipriosRegTmp.greaterThan255) -> mipriosRegTmp.prioNum,
+        (mipriosRegTmp.greaterThan255 || mipriosRegTmp.isZero && mIidDefaultPrioLowMEI) -> 255.U,
+        (mipriosRegTmp.isZero && mIidDefaultPrioHighMEI) -> 0.U,
       ))
     ),
     0.U
@@ -261,9 +283,9 @@ class InterruptFilter extends Module {
       hsIpriosIsZero,
       1.U,
       Mux1H(Seq(
-        (stopiPrioNumReal >= 1.U && stopiPrioNumReal <= 255.U) -> stopiPrioNumReal(7, 0),
-        ((stopiPrioNumReal > 255.U) || ((stopiPrioNumReal === 0.U) && hsIidDefaultPrioLowSEI)) -> 255.U,
-        ((stopiPrioNumReal === 0.U) && hsIidDefaultPrioHighSEI) -> 0.U,
+        (!hsipriosRegTmp.isZero && !hsipriosRegTmp.greaterThan255) -> hsipriosRegTmp.prioNum,
+        (hsipriosRegTmp.greaterThan255 || hsipriosRegTmp.isZero && hsIidDefaultPrioLowSEI) -> 255.U,
+        (hsipriosRegTmp.isZero && hsIidDefaultPrioHighSEI) -> 0.U,
       ))
     ),
     0.U
@@ -280,36 +302,6 @@ class InterruptFilter extends Module {
   assert(PopCount(Cat(Candidate1, Candidate2, Candidate3)) < 2.U, "Only one Candidate could be select from Candidate1/2/3 in VS-level!")
   assert(PopCount(Cat(Candidate4, Candidate5)) < 2.U, "Only one Candidate could be select from Candidate4/5 in VS-level!")
 
-  private val hvipriosSortTmp = VecInit(Seq.fill(8)(VecInit(Seq.fill(8)(0.U(9.W)))))
-  (0 until 8).foreach { i =>
-    val end = math.min(8*(i+1), InterruptNO.interruptDefaultPrio.size)
-    val slice = hvipriosSort.slice(8*i, end).map(_.asUInt)
-    val paddingSlice = slice ++ Seq.fill(8 - slice.length)(0.U(9.W))
-    hvipriosSortTmp(i) := VecInit(paddingSlice)
-  }
-
-  private val vsIidIdx  = VecInit(Seq.fill(8)(0.U(6.W)))
-  private val vsEnable  = VecInit(Seq.fill(8)(0.U(1.W)))
-  private val vsPrioNum = VecInit(Seq.fill(8)(0.U(8.W)))
-
-  indexTmp.zip(hvipriosSortTmp).zipWithIndex.foreach { case ((index, iprios), i) =>
-    val (iidTmp, enableTmp, prioTmp) = highIprio(index, iprios, InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.VSEI).U)
-    vsIidIdx(i) := iidTmp
-    vsEnable(i) := enableTmp
-    vsPrioNum(i) := prioTmp
-  }
-
-  private val vsIndexReg = RegInit(VecInit(Seq.fill(8)(0.U(6.W))))
-  (0 until 8).foreach(i => vsIndexReg(i) := vsIidIdx(i))
-
-  private val hvipriosSortReg = RegInit(VecInit(Seq.fill(8)(0.U(9.W))))
-  (0 until 8).foreach(i => hvipriosSortReg(i) := Cat(vsEnable(i), vsPrioNum(i)))
-
-  private val (vsIidIdxReg, vsEnableReg, vsPrioNumReg) = highIprio(vsIndexReg, hvipriosSortReg, InterruptNO.getPrioIdxInGroup(_.interruptDefaultPrio)(_.VSEI).U)
-
-  private val vsIidNum = findNum(vsIidIdxReg)
-
-
   val iidCandidate123   = Wire(UInt(12.W))
   val iidCandidate45    = Wire(UInt(12.W))
   val iprioCandidate123 = Wire(UInt(11.W))
@@ -325,7 +317,7 @@ class InterruptFilter extends Module {
     Candidate5 -> hvictl.IID.asUInt,
   ))
   iprioCandidate45 := Mux1H(Seq(
-    Candidate4 -> vsPrioNumReg,
+    Candidate4 -> hvipriosRegTmp.prioNum,
     Candidate5 -> hvictl.IPRIO.asUInt,
   ))
 
@@ -508,6 +500,14 @@ class InterruptFilterIO extends Bundle {
     val nmi = Bool()
     val nmiVec = UInt(64.W)
     val mnstatusNMIE = Bool()
+    val platform = new Bundle {
+      val meip = Bool()
+      val seip = Bool()
+    }
+    val fromAIA = new Bundle {
+      val meip = Bool()
+      val seip = Bool()
+    }
   })
 
   val out = Output(new Bundle {
@@ -522,3 +522,12 @@ class InterruptFilterIO extends Bundle {
     val irToVS = Bool()
   })
 }
+
+
+class IpriosSort extends Bundle {
+  val idx = UInt(6.W)
+  val enable = Bool()
+  val isZero = Bool()
+  val greaterThan255 = Bool()
+  val prioNum = UInt(8.W)
+}
diff --git a/src/main/scala/xiangshan/backend/fu/NewCSR/NewCSR.scala b/src/main/scala/xiangshan/backend/fu/NewCSR/NewCSR.scala
index 90adf5c3557..4b049fb6669 100644
--- a/src/main/scala/xiangshan/backend/fu/NewCSR/NewCSR.scala
+++ b/src/main/scala/xiangshan/backend/fu/NewCSR/NewCSR.scala
@@ -382,6 +382,10 @@ class NewCSR(implicit val p: Parameters) extends Module
   intrMod.io.in.debugMode := debugMode
   intrMod.io.in.debugIntr := debugIntr
   intrMod.io.in.dcsr      := dcsr.regOut
+  intrMod.io.in.platform.meip := platformIRP.MEIP
+  intrMod.io.in.platform.seip := platformIRP.SEIP
+  intrMod.io.in.fromAIA.meip := fromAIA.meip
+  intrMod.io.in.fromAIA.seip := fromAIA.seip
 
   when(intrMod.io.out.nmi && intrMod.io.out.interruptVec.valid) {
     nmip.NMI_31 := nmip.NMI_31 & !UIntToOH(intrMod.io.out.interruptVec.bits, 64)(NonMaskableIRNO.NMI_31)
@@ -519,6 +523,15 @@ class NewCSR(implicit val p: Parameters) extends Module
     mod.w.wdata := wdata
   }
 
+  iregiprios.foreach { mod =>
+    mod match {
+      case m: HasIeBundle =>
+        m.mie := mie.regOut
+        m.sie := sie.regOut
+      case _ =>
+    }
+  }
+
   mhartid.hartid := this.io.fromTop.hartId
 
   cfgs.zipWithIndex.foreach { case (mod, i) =>
@@ -1521,37 +1534,36 @@ class NewCSR(implicit val p: Parameters) extends Module
     diffHCSRState.vsatp       := vsatp.rdata.asUInt
     diffHCSRState.vsscratch   := vsscratch.rdata.asUInt
 
-    val platformIRPMeipChange = !platformIRP.MEIP &&  RegNext(platformIRP.MEIP) ||
-                                 platformIRP.MEIP && !RegNext(platformIRP.MEIP) ||
-                                !fromAIA.meip     &&  RegNext(fromAIA.meip)     ||
-                                 fromAIA.meip     && !RegNext(fromAIA.meip)
+    val platformIRPMeipChange = !platformIRP.MEIP &&  RegNext(platformIRP.MEIP) || platformIRP.MEIP && !RegNext(platformIRP.MEIP)
     val platformIRPMtipChange = !platformIRP.MTIP &&  RegNext(platformIRP.MTIP) || platformIRP.MTIP && !RegNext(platformIRP.MTIP)
     val platformIRPMsipChange = !platformIRP.MSIP &&  RegNext(platformIRP.MSIP) || platformIRP.MSIP && !RegNext(platformIRP.MSIP)
-    val platformIRPSeipChange = !platformIRP.SEIP &&  RegNext(platformIRP.SEIP) ||
-                                 platformIRP.SEIP && !RegNext(platformIRP.SEIP) ||
-                                !fromAIA.seip     &&  RegNext(fromAIA.seip)     ||
-                                 fromAIA.seip     && !RegNext(fromAIA.seip)
+    val platformIRPSeipChange = !platformIRP.SEIP &&  RegNext(platformIRP.SEIP) || platformIRP.SEIP && !RegNext(platformIRP.SEIP)
     val platformIRPStipChange = !sstcIRGen.o.STIP &&  RegNext(sstcIRGen.o.STIP) || sstcIRGen.o.STIP && !RegNext(sstcIRGen.o.STIP)
     val platformIRPVseipChange = !platformIRP.VSEIP &&  RegNext(platformIRP.VSEIP) ||
                                   platformIRP.VSEIP && !RegNext(platformIRP.VSEIP) ||
                                  !hgeip.rdata.asUInt(hstatus.regOut.VGEIN.asUInt) &&  RegNext(hgeip.rdata.asUInt(hstatus.regOut.VGEIN.asUInt)) ||
                                   hgeip.rdata.asUInt(hstatus.regOut.VGEIN.asUInt) && !RegNext(hgeip.rdata.asUInt(hstatus.regOut.VGEIN.asUInt))
     val platformIRPVstipChange = !sstcIRGen.o.VSTIP && RegNext(sstcIRGen.o.VSTIP) || sstcIRGen.o.VSTIP && !RegNext(sstcIRGen.o.VSTIP)
-    val lcofiReqChange         = !lcofiReq && RegNext(lcofiReq) || lcofiReq && !RegNext(lcofiReq)
+    val fromAIAMeipChange = !fromAIA.meip && RegNext(fromAIA.meip) || fromAIA.meip && !RegNext(fromAIA.meip)
+    val fromAIASeipChange = !fromAIA.seip && RegNext(fromAIA.seip) || fromAIA.seip && !RegNext(fromAIA.seip)
+    val lcofiReqChange = !lcofiReq && RegNext(lcofiReq) || lcofiReq && !RegNext(lcofiReq)
 
     val diffNonRegInterruptPendingEvent = DifftestModule(new DiffNonRegInterruptPendingEvent)
     diffNonRegInterruptPendingEvent.coreid           := hartId
     diffNonRegInterruptPendingEvent.valid            := platformIRPMeipChange || platformIRPMtipChange || platformIRPMsipChange ||
                                                         platformIRPSeipChange || platformIRPStipChange ||
                                                         platformIRPVseipChange || platformIRPVstipChange ||
+                                                        fromAIAMeipChange || fromAIASeipChange ||
                                                         lcofiReqChange
-    diffNonRegInterruptPendingEvent.platformIRPMeip  := platformIRP.MEIP || fromAIA.meip
+    diffNonRegInterruptPendingEvent.platformIRPMeip  := platformIRP.MEIP
     diffNonRegInterruptPendingEvent.platformIRPMtip  := platformIRP.MTIP
     diffNonRegInterruptPendingEvent.platformIRPMsip  := platformIRP.MSIP
-    diffNonRegInterruptPendingEvent.platformIRPSeip  := platformIRP.SEIP || fromAIA.seip
+    diffNonRegInterruptPendingEvent.platformIRPSeip  := platformIRP.SEIP
     diffNonRegInterruptPendingEvent.platformIRPStip  := sstcIRGen.o.STIP
     diffNonRegInterruptPendingEvent.platformIRPVseip := platformIRP.VSEIP || hgeip.rdata.asUInt(hstatus.regOut.VGEIN.asUInt)
     diffNonRegInterruptPendingEvent.platformIRPVstip := sstcIRGen.o.VSTIP
+    diffNonRegInterruptPendingEvent.fromAIAMeip := fromAIA.meip
+    diffNonRegInterruptPendingEvent.fromAIASeip := fromAIA.seip
     diffNonRegInterruptPendingEvent.localCounterOverflowInterruptReq  := mip.regOut.LCOFIP.asBool
 
     val diffMhpmeventOverflowEvent = DifftestModule(new DiffMhpmeventOverflowEvent)

PATCH_EOF
