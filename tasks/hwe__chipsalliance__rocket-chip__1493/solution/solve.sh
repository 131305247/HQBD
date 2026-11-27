#!/bin/bash
set -euo pipefail
cd /home/rocket-chip
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/devices/debug/Periphery.scala b/src/main/scala/devices/debug/Periphery.scala
index 1eaa4c9df1a..d5899120127 100644
--- a/src/main/scala/devices/debug/Periphery.scala
+++ b/src/main/scala/devices/debug/Periphery.scala
@@ -29,8 +29,8 @@ class DebugIO(implicit val p: Parameters) extends ParameterizedBundle()(p) with
   * or exports the Debug Module Interface (DMI), based on a global parameter.
   */
 trait HasPeripheryDebug { this: BaseSubsystem =>
-  val debug = LazyModule(new TLDebugModule(pbus.beatBytes))
-  pbus.toVariableWidthSlave(Some("debug")){ debug.node }
+  val debug = LazyModule(new TLDebugModule(sbus.control_bus.beatBytes))
+  sbus.control_bus.toVariableWidthSlave(Some("debug")){ debug.node }
 
 
   debug.dmInner.dmInner.sb2tlOpt.foreach { sb2tl  =>
diff --git a/src/main/scala/devices/tilelink/BootROM.scala b/src/main/scala/devices/tilelink/BootROM.scala
index 83bf3b29b6e..ab79b5bb6cf 100644
--- a/src/main/scala/devices/tilelink/BootROM.scala
+++ b/src/main/scala/devices/tilelink/BootROM.scala
@@ -69,9 +69,9 @@ trait HasPeripheryBootROM { this: BaseSubsystem =>
   }
   def resetVector: BigInt = params.hang
 
-  val bootrom = LazyModule(new TLROM(params.address, params.size, contents, true, pbus.beatBytes))
+  val bootrom = LazyModule(new TLROM(params.address, params.size, contents, true, sbus.control_bus.beatBytes))
 
-  pbus.toVariableWidthSlave(Some("bootrom")){ bootrom.node }
+  sbus.control_bus.toVariableWidthSlave(Some("bootrom")){ bootrom.node }
 }
 
 /** Subsystem will power-on running at 0x10040 (BootROM) */
diff --git a/src/main/scala/devices/tilelink/CLINT.scala b/src/main/scala/devices/tilelink/CLINT.scala
index e37cb293cc8..14db8a6050a 100644
--- a/src/main/scala/devices/tilelink/CLINT.scala
+++ b/src/main/scala/devices/tilelink/CLINT.scala
@@ -96,8 +96,8 @@ class CLINT(params: CLINTParams, beatBytes: Int)(implicit p: Parameters) extends
 /** Trait that will connect a CLINT to a subsystem */
 trait CanHavePeripheryCLINT { this: BaseSubsystem =>
   val clintOpt = p(CLINTKey).map { params =>
-    val clint = LazyModule(new CLINT(params, pbus.beatBytes))
-    pbus.toVariableWidthSlave(Some("clint")) { clint.node }
+    val clint = LazyModule(new CLINT(params, sbus.control_bus.beatBytes))
+    sbus.control_bus.toVariableWidthSlave(Some("clint")) { clint.node }
     clint
   }
 }
diff --git a/src/main/scala/devices/tilelink/MaskROM.scala b/src/main/scala/devices/tilelink/MaskROM.scala
index e82576add57..d33557a5b41 100644
--- a/src/main/scala/devices/tilelink/MaskROM.scala
+++ b/src/main/scala/devices/tilelink/MaskROM.scala
@@ -17,7 +17,7 @@ trait HasPeripheryMaskROMSlave { this: BaseSubsystem =>
   val maskROMParams = p(PeripheryMaskROMKey)
   val maskROMs = maskROMParams map { params =>
     val maskROM = LazyModule(new TLMaskROM(params))
-    pbus.toFixedWidthSingleBeatSlave(maskROM.beatBytes, Some("MaskROM")) { maskROM.node }
+    sbus.control_bus.toFixedWidthSingleBeatSlave(maskROM.beatBytes, Some("MaskROM")) { maskROM.node }
     maskROM
   }
 }
diff --git a/src/main/scala/devices/tilelink/Plic.scala b/src/main/scala/devices/tilelink/Plic.scala
index 172274bd347..1de59751469 100644
--- a/src/main/scala/devices/tilelink/Plic.scala
+++ b/src/main/scala/devices/tilelink/Plic.scala
@@ -332,7 +332,7 @@ class PLICFanIn(nDevices: Int, prioBits: Int) extends Module {
 
 /** Trait that will connect a PLIC to a subsystem */
 trait HasPeripheryPLIC { this: BaseSubsystem =>
-  val plic  = LazyModule(new TLPLIC(p(PLICKey), pbus.beatBytes))
-  pbus.toVariableWidthSlave(Some("plic")) { plic.node }
+  val plic  = LazyModule(new TLPLIC(p(PLICKey), sbus.control_bus.beatBytes))
+  sbus.control_bus.toVariableWidthSlave(Some("plic")) { plic.node }
   plic.intnode := ibus.toPLIC
 }
diff --git a/src/main/scala/subsystem/HasTiles.scala b/src/main/scala/subsystem/HasTiles.scala
index 38762207a49..47e023a6fc7 100644
--- a/src/main/scala/subsystem/HasTiles.scala
+++ b/src/main/scala/subsystem/HasTiles.scala
@@ -59,7 +59,7 @@ trait HasTiles { this: BaseSubsystem =>
     } :=* tileMasterBuffering
   }
 
-  protected def connectSlavePortsToPBus(tile: BaseTile, crossing: RocketCrossingParams)(implicit valName: ValName) {
+  protected def connectSlavePortsToCBus(tile: BaseTile, crossing: RocketCrossingParams)(implicit valName: ValName) {
     def tileSlaveBuffering: TLInwardNode = tile {
       crossing.crossingType match {
         case RationalCrossing(_) => tile.slaveNode :*= tile.makeSlaveBoundaryBuffers
@@ -68,12 +68,12 @@ trait HasTiles { this: BaseSubsystem =>
     }
 
     DisableMonitors { implicit p =>
-      tileSlaveBuffering :*= pbus.toTile(tile.tileParams.name) {
+      tileSlaveBuffering :*= sbus.control_bus.toTile(tile.tileParams.name) {
         crossing.slave.blockerCtrlAddr
           .map { BasicBusBlockerParams(_, pbus.beatBytes, sbus.beatBytes) }
           .map { bbbp => LazyModule(new BasicBusBlocker(bbbp)) }
           .map { bbb =>
-            pbus.toVariableWidthSlave(Some("bus_blocker")) { bbb.controlNode }
+            sbus.control_bus.toVariableWidthSlave(Some("bus_blocker")) { bbb.controlNode }
             tile.crossTLIn :*= bbb.node
           } .getOrElse { tile.crossTLIn }
       }
diff --git a/src/main/scala/subsystem/RocketSubsystem.scala b/src/main/scala/subsystem/RocketSubsystem.scala
index 4a8a3362bcc..886c19e6e17 100644
--- a/src/main/scala/subsystem/RocketSubsystem.scala
+++ b/src/main/scala/subsystem/RocketSubsystem.scala
@@ -48,7 +48,7 @@ trait HasRocketTiles extends HasTiles
       .suggestName(tp.name)
 
     connectMasterPortsToSBus(rocket, crossing)
-    connectSlavePortsToPBus(rocket, crossing)
+    connectSlavePortsToCBus(rocket, crossing)
     connectInterrupts(rocket, Some(debug), clintOpt, Some(plic))
 
     rocket
diff --git a/src/main/scala/subsystem/SystemBus.scala b/src/main/scala/subsystem/SystemBus.scala
index 8cb0d1da9f1..6be8caafa12 100644
--- a/src/main/scala/subsystem/SystemBus.scala
+++ b/src/main/scala/subsystem/SystemBus.scala
@@ -11,7 +11,9 @@ import freechips.rocketchip.util._
 case class SystemBusParams(
   beatBytes: Int,
   blockBytes: Int,
-  pbusBuffer: BufferParams = BufferParams.none) extends HasTLBusParams
+  pbusBuffer: BufferParams = BufferParams.none,
+  arithmeticAtomics: Boolean = true,
+  bufferAtomics: BufferParams = BufferParams.default) extends HasTLBusParams
 
 case object SystemBusKey extends Field[SystemBusParams]
 
@@ -21,6 +23,17 @@ class SystemBus(params: SystemBusParams)(implicit p: Parameters) extends TLBusWr
   private val master_splitter = LazyModule(new TLSplitter)
   inwardNode :=* master_splitter.node
 
+  val cbus_params = new PeripheryBusParams(
+    p(PeripheryBusKey).beatBytes,
+    params.blockBytes,
+    params.arithmeticAtomics,
+    params.bufferAtomics,
+    SynchronousCrossing())
+  val control_bus = LazyModule(new PeripheryBus(cbus_params))
+  control_bus.fromSystemBus {
+    TLFIFOFixer(TLFIFOFixer.all) :*= TLWidthWidget(params.beatBytes) :*= bufferTo(params.pbusBuffer)
+  }
+
   protected def fixFromThenSplit(policy: TLFIFOFixer.Policy, buffer: BufferParams): TLInwardNode =
     master_splitter.node :=* TLBuffer(buffer) :=* TLFIFOFixer(policy)
 
@@ -29,9 +42,9 @@ class SystemBus(params: SystemBusParams)(implicit p: Parameters) extends TLBusWr
   def toPeripheryBus(gen: => TLNode): TLOutwardNode = {
     to("pbus") {
       (gen
-        := TLFIFOFixer(TLFIFOFixer.all)
-        := TLWidthWidget(params.beatBytes)
-        := bufferTo(params.pbusBuffer))
+        :*= TLFIFOFixer(TLFIFOFixer.all)
+        :*= TLWidthWidget(params.beatBytes)
+        :*= bufferTo(params.pbusBuffer))
     }
   }
 
@@ -106,4 +119,5 @@ class SystemBus(params: SystemBusParams)(implicit p: Parameters) extends TLBusWr
         TLIdentity.gen): InwardNodeHandle[D,U,E,B] = {
     from("master" named name) { fixFromThenSplit(TLFIFOFixer.all, buffer) :=* gen }
   }
+
 }

PATCH_EOF
