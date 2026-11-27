#!/bin/bash
set -euo pipefail
cd /home/rocket-chip
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/devices/tilelink/BusBypass.scala b/src/main/scala/devices/tilelink/BusBypass.scala
index 2028e94ae66..963a0f4773c 100644
--- a/src/main/scala/devices/tilelink/BusBypass.scala
+++ b/src/main/scala/devices/tilelink/BusBypass.scala
@@ -23,8 +23,8 @@ abstract class TLBusBypassBase(beatBytes: Int, deadlock: Boolean = false)(implic
     })
   }))
   protected val everything = Seq(AddressSet(0, BigInt("ffffffffffffffffffffffffffffffff", 16))) // 128-bit
-  protected val params = ErrorParams(everything, maxAtomic=16, maxTransfer=4096)
-  protected val error = if (deadlock) LazyModule(new DeadlockDevice(params, beatBytes))
+  protected val params = DevNullParams(everything, maxAtomic=16, maxTransfer=4096)
+  protected val error = if (deadlock) LazyModule(new TLDeadlock(params, beatBytes))
                         else LazyModule(new TLError(params, beatBytes))
 
   // order matters
diff --git a/src/main/scala/devices/tilelink/Deadlock.scala b/src/main/scala/devices/tilelink/Deadlock.scala
new file mode 100644
index 00000000000..4c3f1bf314d
--- /dev/null
+++ b/src/main/scala/devices/tilelink/Deadlock.scala
@@ -0,0 +1,24 @@
+// See LICENSE.SiFive for license details.
+
+package freechips.rocketchip.devices.tilelink
+
+import Chisel._
+import freechips.rocketchip.config.Parameters
+import freechips.rocketchip.diplomacy._
+
+/** Adds a /dev/null slave that does not raise ready for any incoming traffic.
+  * !!! WARNING: This device WILL cause your bus to deadlock for as long as you
+  *              continue to send traffic to it !!!
+  */
+class TLDeadlock(params: DevNullParams, beatBytes: Int = 4)(implicit p: Parameters)
+    extends DevNullDevice(params, beatBytes, new SimpleDevice("deadlock-device", Seq("sifive,deadlock0")))
+{
+  lazy val module = new LazyModuleImp(this) {
+    val (in, _) = node.in(0)
+    in.a.ready := Bool(false)
+    in.b.valid := Bool(false)
+    in.c.ready := Bool(false)
+    in.d.valid := Bool(false)
+    in.e.ready := Bool(false)
+  }
+}
diff --git a/src/main/scala/devices/tilelink/DevNull.scala b/src/main/scala/devices/tilelink/DevNull.scala
new file mode 100644
index 00000000000..3d9d986fcdc
--- /dev/null
+++ b/src/main/scala/devices/tilelink/DevNull.scala
@@ -0,0 +1,55 @@
+// See LICENSE.SiFive for license details.
+
+package freechips.rocketchip.devices.tilelink
+
+import freechips.rocketchip.config.Parameters
+import freechips.rocketchip.diplomacy._
+import freechips.rocketchip.tilelink._
+
+case class DevNullParams(
+  address: Seq[AddressSet],
+  maxAtomic: Int,
+  maxTransfer: Int,
+  region: RegionType.T = RegionType.UNCACHEABLE,
+  executable: Boolean = true,
+  mayDenyGet: Boolean = true,
+  mayDenyPut: Boolean = true,
+) {
+  require (1 <= maxAtomic, s"Atomic transfer size must be > 1 (was $maxAtomic)")
+  require (maxAtomic <= maxTransfer, s"Atomic transfer size must be <= max transfer (but $maxAtomic > $maxTransfer)")
+  require (maxTransfer <= 4096, s"Max transfer size must be <= 4096 (was $maxTransfer)")
+  def acquire: Boolean = region == RegionType.TRACKED
+}
+
+/** DevNullDevices don't obey standard memory operation semantics.
+  * They may discard writes, refuse to respond to requests, issue error responses,
+  * or otherwise violate 'expected' memory behavior.
+  */
+abstract class DevNullDevice(params: DevNullParams, beatBytes: Int, device: SimpleDevice)
+                            (implicit p: Parameters)
+    extends LazyModule with HasClockDomainCrossing {
+  val xfer = TransferSizes(1, params.maxTransfer)
+  val atom = TransferSizes(1, params.maxAtomic)
+  val node = TLManagerNode(Seq(TLManagerPortParameters(
+    Seq(TLManagerParameters(
+      address            = params.address,
+      resources          = device.reg("mem"),
+      regionType         = params.region,
+      executable         = params.executable,
+      supportsAcquireT   = if (params.acquire) xfer else TransferSizes.none,
+      supportsAcquireB   = if (params.acquire) xfer else TransferSizes.none,
+      supportsGet        = xfer,
+      supportsPutPartial = xfer,
+      supportsPutFull    = xfer,
+      supportsArithmetic = atom,
+      supportsLogical    = atom,
+      supportsHint       = xfer,
+      fifoId             = Some(0), // requests are handled in order
+      mayDenyGet         = params.mayDenyGet,
+      mayDenyPut         = params.mayDenyPut,
+      alwaysGrantsT      = params.acquire)),
+    beatBytes  = beatBytes,
+    endSinkId  = if (params.acquire) 1 else 0,
+    minLatency = 1))) // no bypass needed for this device
+  val tl_xing = this.crossIn(node)
+}
diff --git a/src/main/scala/devices/tilelink/Error.scala b/src/main/scala/devices/tilelink/Error.scala
index 0e7ddc50a32..287f48b651b 100644
--- a/src/main/scala/devices/tilelink/Error.scala
+++ b/src/main/scala/devices/tilelink/Error.scala
@@ -9,42 +9,9 @@ import freechips.rocketchip.tilelink._
 import freechips.rocketchip.util._
 import scala.math.min
 
-case class ErrorParams(address: Seq[AddressSet], maxAtomic: Int, maxTransfer: Int, acquire: Boolean = false)
-{
-  require (1 <= maxAtomic && maxAtomic <= maxTransfer && maxTransfer <= 4096)
-}
-
-abstract class DevNullDevice(params: ErrorParams, beatBytes: Int = 4)
-                            (device: SimpleDevice)
-                            (implicit p: Parameters) extends LazyModule {
-  val xfer = TransferSizes(1, params.maxTransfer)
-  val atom = TransferSizes(1, params.maxAtomic)
-  val node = TLManagerNode(Seq(TLManagerPortParameters(
-    Seq(TLManagerParameters(
-      address            = params.address,
-      resources          = device.reg("mem"),
-      regionType         = if (params.acquire) RegionType.TRACKED else RegionType.UNCACHEABLE,
-      executable         = true,
-      supportsAcquireT   = if (params.acquire) xfer else TransferSizes.none,
-      supportsAcquireB   = if (params.acquire) xfer else TransferSizes.none,
-      supportsGet        = xfer,
-      supportsPutPartial = xfer,
-      supportsPutFull    = xfer,
-      supportsArithmetic = atom,
-      supportsLogical    = atom,
-      supportsHint       = xfer,
-      fifoId             = Some(0), // requests are handled in order
-      mayDenyGet         = true,
-      mayDenyPut         = true,
-      alwaysGrantsT      = params.acquire)),
-    beatBytes  = beatBytes,
-    endSinkId  = if (params.acquire) 1 else 0,
-    minLatency = 1))) // no bypass needed for this device
-}
-
 /** Adds a /dev/null slave that generates TL error response messages */
-class TLError(params: ErrorParams, beatBytes: Int = 4)(implicit p: Parameters)
-    extends DevNullDevice(params, beatBytes)(new SimpleDevice("error-device", Seq("sifive,error0")))
+class TLError(params: DevNullParams, beatBytes: Int = 4)(implicit p: Parameters)
+    extends DevNullDevice(params, beatBytes, new SimpleDevice("error-device", Seq("sifive,error0")))
 {
   lazy val module = new LazyModuleImp(this) {
     import TLMessages._
@@ -108,20 +75,3 @@ class TLError(params: ErrorParams, beatBytes: Int = 4)(implicit p: Parameters)
     in.e.ready := Bool(true)
   }
 }
-
-/** Adds a /dev/null slave that does not raise ready for any incoming traffic.
-  * !!! WARNING: This device WILL cause your bus to deadlock for as long as you
-  *              continue to send traffic to it !!!
-  */
-class DeadlockDevice(params: ErrorParams, beatBytes: Int = 4)(implicit p: Parameters)
-    extends DevNullDevice(params, beatBytes)(new SimpleDevice("deadlock-device", Seq("sifive,deadlock0")))
-{
-  lazy val module = new LazyModuleImp(this) {
-    val (in, _) = node.in(0)
-    in.a.ready := Bool(false)
-    in.b.valid := Bool(false)
-    in.c.ready := Bool(false)
-    in.d.valid := Bool(false)
-    in.e.ready := Bool(false)
-  }
-}
diff --git a/src/main/scala/devices/tilelink/Zero.scala b/src/main/scala/devices/tilelink/Zero.scala
index faa200172ea..fcad0257cc5 100644
--- a/src/main/scala/devices/tilelink/Zero.scala
+++ b/src/main/scala/devices/tilelink/Zero.scala
@@ -3,36 +3,34 @@
 package freechips.rocketchip.devices.tilelink
 
 import Chisel._
-import freechips.rocketchip.config.{Field, Parameters}
-import freechips.rocketchip.subsystem.BaseSubsystem
+import freechips.rocketchip.config.Parameters
 import freechips.rocketchip.diplomacy._
-import freechips.rocketchip.tilelink._
-
-class TLZero(address: AddressSet, resources: Seq[Resource], executable: Boolean = true, beatBytes: Int = 4)(implicit p: Parameters) extends LazyModule
-{
-  val node = TLManagerNode(Seq(TLManagerPortParameters(
-    Seq(TLManagerParameters(
-      address            = List(address),
-      resources          = resources,
-      regionType         = RegionType.UNCACHED,
-      executable         = executable,
-      supportsGet        = TransferSizes(1, beatBytes),
-      supportsPutPartial = TransferSizes(1, beatBytes),
-      supportsPutFull    = TransferSizes(1, beatBytes),
-      fifoId             = Some(0))), // requests are handled in order
-    beatBytes  = beatBytes,
-    minLatency = 1))) // no bypass needed for this device
-
+import freechips.rocketchip.tilelink.TLMessages
+
+/** This /dev/null device accepts single beat gets/puts, as well as atomics.
+  * Response data is always 0. Reequests to write data have no effect.
+  */
+class TLZero(address: AddressSet, beatBytes: Int = 4)(implicit p: Parameters)
+  extends DevNullDevice(
+    params = DevNullParams(
+      address = List(address),
+      maxAtomic = beatBytes,
+      maxTransfer = beatBytes,
+      region = RegionType.UNCACHED,
+      executable = true,
+      mayDenyGet = false,
+      mayDenyPut = false),
+    beatBytes = beatBytes,
+    device = new SimpleDevice("rom", Seq("ucbbar,cacheable-zero0"))) {
   lazy val module = new LazyModuleImp(this) {
     val (in, edge) = node.in(0)
 
     val a = Queue(in.a, 2)
-    val hasData = edge.hasData(a.bits)
 
     a.ready := in.d.ready
     in.d.valid := a.valid
     in.d.bits := edge.AccessAck(a.bits)
-    in.d.bits.opcode := Mux(hasData, TLMessages.AccessAck, TLMessages.AccessAckData)
+    in.d.bits.opcode := TLMessages.adResponse(edge.opcode(a.bits))
 
     // Tie off unused channels
     in.b.valid := Bool(false)
@@ -40,29 +38,3 @@ class TLZero(address: AddressSet, resources: Seq[Resource], executable: Boolean
     in.e.ready := Bool(true)
   }
 }
-
-/* Specifies the location of the Zero device */
-case class ZeroParams(base: Long, size: Long, beatBytes: Int)
-case object ZeroParams extends Field[ZeroParams]
-
-class MemoryZeroSlave(address: AddressSet, beatBytes: Int)(implicit p: Parameters)
-  extends TLZero(
-    address = address,
-    resources = new SimpleDevice("rom", Seq("ucbbar,cacheable-zero0")).reg("mem"),
-    executable = true,
-    beatBytes = beatBytes)
-
-/** Adds a /dev/null slave that generates zero-filled responses to reads */
-trait HasMemoryZeroSlave { this: BaseSubsystem =>
-  private val params = p(ZeroParams)
-
-  val zeros = memBuses.zipWithIndex.map { case (bus, channel) =>
-    val channels = memBuses.size
-    val base = AddressSet(params.base, params.size-1)
-    val filter = AddressSet(channel * bus.blockBytes, ~((channels-1) * bus.blockBytes))
-    val address = base.intersect(filter).get
-    val zero = LazyModule(new MemoryZeroSlave(address, beatBytes = params.beatBytes))
-    bus.toVariableWidthSlave(Some("Zero")) { zero.node }
-    zero
-  }
-}
diff --git a/src/main/scala/diplomacy/LazyModule.scala b/src/main/scala/diplomacy/LazyModule.scala
index ae2e0626a15..0b52cbe9b41 100644
--- a/src/main/scala/diplomacy/LazyModule.scala
+++ b/src/main/scala/diplomacy/LazyModule.scala
@@ -207,6 +207,7 @@ class SimpleLazyModule(implicit p: Parameters) extends LazyModule
 trait LazyScope
 {
   this: LazyModule =>
+  override def toString: String = s"LazyScope named $name"
   def apply[T](body: => T) = {
     val saved = LazyModule.scope
     LazyModule.scope = Some(this)
diff --git a/src/main/scala/subsystem/BaseSubsystem.scala b/src/main/scala/subsystem/BaseSubsystem.scala
index a34615a2981..45cd40ed39f 100644
--- a/src/main/scala/subsystem/BaseSubsystem.scala
+++ b/src/main/scala/subsystem/BaseSubsystem.scala
@@ -48,7 +48,7 @@ abstract class BaseSubsystem(implicit p: Parameters) extends BareSubsystem {
   // The sbus masters the mbus; here we convert TL-C -> TL-UH
   private val mbusParams = p(MemoryBusKey)
   private val l2Params = p(BankedL2Key)
-  val MemoryBusParams(memBusBeatBytes, memBusBlockBytes) = mbusParams
+  val MemoryBusParams(memBusBeatBytes, memBusBlockBytes, _, _) = mbusParams
   val BankedL2Params(nMemoryChannels, nBanksPerChannel, coherenceManager) = l2Params
   val nBanks = l2Params.nBanks
   val cacheBlockBytes = memBusBlockBytes
@@ -61,13 +61,13 @@ abstract class BaseSubsystem(implicit p: Parameters) extends BareSubsystem {
   require (isPow2(nBanksPerChannel))
   require (isPow2(memBusBlockBytes))
 
-  private val mask = ~BigInt((nBanks-1) * memBusBlockBytes)
   val memBuses = Seq.tabulate(nMemoryChannels) { channel =>
-    val mbus = LazyModule(new MemoryBus(mbusParams)(p))
+    val mbus = LazyModule(new MemoryBus(mbusParams, channel, nMemoryChannels, nBanks)(p))
     for (bank <- 0 until nBanksPerChannel) {
-      val offset = (bank * nMemoryChannels) + channel
       ForceFanout(a = true) { implicit p => sbus.toMemoryBus { in } }
-      mbus.fromCoherenceManager(None) { TLFilter(TLFilter.mSelectIntersect(AddressSet(offset * memBusBlockBytes, mask))) } := out
+      mbus.coupleFrom(s"coherence_manager_bank_$bank") {
+        _ := TLFilter(TLFilter.mSelectIntersect(mbus.bankFilter(bank))) := out
+      }
     }
     mbus
   }
diff --git a/src/main/scala/subsystem/Configs.scala b/src/main/scala/subsystem/Configs.scala
index b300798305a..089de04d58c 100644
--- a/src/main/scala/subsystem/Configs.scala
+++ b/src/main/scala/subsystem/Configs.scala
@@ -13,9 +13,6 @@ import freechips.rocketchip.tile._
 import freechips.rocketchip.tilelink._
 import freechips.rocketchip.util._
 
-// Fields for top-level system parameterization
-case object ErrorDeviceKey extends Field[ErrorParams]
-
 class BaseSubsystemConfig extends Config ((site, here, up) => {
   // Tile parameters
   case PgLevels => if (site(XLen) == 64) 3 /* Sv39 */ else 2 /* Sv32 */
@@ -23,11 +20,13 @@ class BaseSubsystemConfig extends Config ((site, here, up) => {
   case MaxHartIdBits => log2Up(site(RocketTilesKey).size)
   // Interconnect parameters
   case SystemBusKey => SystemBusParams(beatBytes = site(XLen)/8, blockBytes = site(CacheBlockBytes))
-  case PeripheryBusKey => PeripheryBusParams(beatBytes = site(XLen)/8, blockBytes = site(CacheBlockBytes))
+  case PeripheryBusKey => PeripheryBusParams(
+    beatBytes = site(XLen)/8,
+    blockBytes = site(CacheBlockBytes),
+    errorDevice = Some(DevNullParams(List(AddressSet(0x3000, 0xfff)), maxAtomic=site(XLen)/8, maxTransfer=4096)))
   case MemoryBusKey => MemoryBusParams(beatBytes = site(XLen)/8, blockBytes = site(CacheBlockBytes))
   case FrontBusKey => FrontBusParams(beatBytes = site(XLen)/8, blockBytes = site(CacheBlockBytes))
   // Additional device Parameters
-  case ErrorDeviceKey => ErrorParams(Seq(AddressSet(0x3000, 0xfff)), maxAtomic=site(XLen)/8, maxTransfer=4096)
   case BootROMParams => BootROMParams(contentFileName = "./bootrom/bootrom.img")
   case DebugModuleParams => DefaultDebugModuleParams(site(XLen))
   case CLINTKey => Some(CLINTParams())
diff --git a/src/main/scala/subsystem/MemoryBus.scala b/src/main/scala/subsystem/MemoryBus.scala
index 08375018c11..f9ca35f818c 100644
--- a/src/main/scala/subsystem/MemoryBus.scala
+++ b/src/main/scala/subsystem/MemoryBus.scala
@@ -4,6 +4,7 @@ package freechips.rocketchip.subsystem
 
 import Chisel._
 import freechips.rocketchip.config._
+import freechips.rocketchip.devices.tilelink.{DevNullParams, TLError, TLZero}
 import freechips.rocketchip.diplomacy._
 import freechips.rocketchip.tilelink._
 import freechips.rocketchip.util._
@@ -36,21 +37,41 @@ case class BankedL2Params(
 case object BankedL2Key extends Field(BankedL2Params())
 
 /** Parameterization of the memory-side bus created for each memory channel */
-case class MemoryBusParams(beatBytes: Int, blockBytes: Int) extends HasTLBusParams
+case class MemoryBusParams(
+  beatBytes: Int,
+  blockBytes: Int,
+  zeroDevice: Option[AddressSet] = None,
+  errorDevice: Option[DevNullParams] = None) extends HasTLBusParams
 
 case object MemoryBusKey extends Field[MemoryBusParams]
 
 /** Wrapper for creating TL nodes from a bus connected to the back of each mem channel */
-class MemoryBus(params: MemoryBusParams)(implicit p: Parameters)
+class MemoryBus(params: MemoryBusParams, channel: Int, nChannels: Int, nBanks: Int)(implicit p: Parameters)
     extends TLBusWrapper(params, "memory_bus")(p)
     with CanAttachTLSlaves
     with HasTLXbarPhy {
 
-  def fromCoherenceManager
-      (name: Option[String] = None, buffer: BufferParams = BufferParams.none)
-      (gen: => TLNode): TLInwardNode = {
-    from("coherence_manager" named name) { inwardNode := TLBuffer(buffer) := gen }
-  }
+  def channelFilter = AddressSet(
+    base = channel * params.blockBytes,
+    mask = ~BigInt((nChannels-1) * params.blockBytes))
+
+  def bankFilter(bank: Int) = AddressSet(
+    base = (bank * nChannels + channel) * params.blockBytes,
+    mask = ~BigInt((nBanks-1) * params.blockBytes))
+
+  params.zeroDevice.foreach { addr => LazyScope("wrapped_zero_device") {
+    val zero = LazyModule(new TLZero(
+      address = addr.intersect(channelFilter).get,
+      beatBytes = params.beatBytes))
+    zero.node := TLFragmenter(params.beatBytes, params.blockBytes) := TLBuffer() := outwardNode
+  }}
+
+  params.errorDevice.foreach { dnp => LazyScope("wrapped_error_device") {
+    val error = LazyModule(new TLError(
+      params = dnp.copy(address = dnp.address.map(_.intersect(channelFilter).get)),
+      beatBytes = params.beatBytes))
+    error.node := TLBuffer() := outwardNode
+  }}
 
   def toDRAMController[D,U,E,B <: Data]
       (name: Option[String] = None, buffer: BufferParams = BufferParams.none)
diff --git a/src/main/scala/subsystem/PeripheryBus.scala b/src/main/scala/subsystem/PeripheryBus.scala
index 521ab7063cf..1b78d1f375a 100644
--- a/src/main/scala/subsystem/PeripheryBus.scala
+++ b/src/main/scala/subsystem/PeripheryBus.scala
@@ -4,6 +4,7 @@ package freechips.rocketchip.subsystem
 
 import Chisel._
 import freechips.rocketchip.config.{Field, Parameters}
+import freechips.rocketchip.devices.tilelink.{DevNullParams, TLError}
 import freechips.rocketchip.diplomacy._
 import freechips.rocketchip.tilelink._
 import freechips.rocketchip.util._
@@ -18,7 +19,8 @@ case class PeripheryBusParams(
   blockBytes: Int,
   atomics: Option[BusAtomics] = Some(BusAtomics()),
   sbusCrossingType: ClockCrossingType = SynchronousCrossing(), // relative to sbus
-  frequency: BigInt = BigInt(100000000) // 100 MHz as default bus frequency
+  frequency: BigInt = BigInt(100000000), // 100 MHz as default bus frequency
+  errorDevice: Option[DevNullParams] = None
 ) extends HasTLBusParams
 
 case object PeripheryBusKey extends Field[PeripheryBusParams]
@@ -39,6 +41,11 @@ class PeripheryBus(params: PeripheryBusParams)(implicit p: Parameters)
   def inwardNode: TLInwardNode = in_xbar.node
   def outwardNode: TLOutwardNode = out_xbar.node
 
+  params.errorDevice.foreach { dnp => LazyScope("wrapped_error_device") {
+    val error = LazyModule(new TLError(params = dnp, beatBytes = params.beatBytes))
+    error.node := outwardNode
+  }}
+
   def crossFromSystemBus(gen: (=> TLInwardNode) => NoHandle) {
     from("sbus") {
       val from_sbus = this.crossIn(inwardNode)
diff --git a/src/main/scala/system/ExampleRocketSystem.scala b/src/main/scala/system/ExampleRocketSystem.scala
index c2235b2ac30..3509098cc15 100644
--- a/src/main/scala/system/ExampleRocketSystem.scala
+++ b/src/main/scala/system/ExampleRocketSystem.scala
@@ -18,11 +18,6 @@ class ExampleRocketSystem(implicit p: Parameters) extends RocketSubsystem
     with CanHaveSlaveAXI4Port
     with HasPeripheryBootROM {
   override lazy val module = new ExampleRocketSystemModuleImp(this)
-
-  // Error device used for testing and to NACK invalid front port transactions
-  val error = LazyModule(new TLError(p(ErrorDeviceKey), sbus.beatBytes))
-  // always buffer the error device because no one cares about its latency
-  sbus.coupleTo("slave_named_error"){ error.node := TLBuffer() := _ }
 }
 
 class ExampleRocketSystemModuleImp[+L <: ExampleRocketSystem](_outer: L) extends RocketSubsystemModuleImp(_outer)
diff --git a/src/main/scala/tilelink/Arbiter.scala b/src/main/scala/tilelink/Arbiter.scala
index 7383a8be1f2..0f978b4496a 100644
--- a/src/main/scala/tilelink/Arbiter.scala
+++ b/src/main/scala/tilelink/Arbiter.scala
@@ -42,6 +42,8 @@ object TLArbiter
   def apply[T <: Data](policy: Policy)(sink: DecoupledIO[T], sources: (UInt, DecoupledIO[T])*) {
     if (sources.isEmpty) {
       sink.valid := Bool(false)
+    } else if (sources.size == 1) {
+      sink <> sources.head._2
     } else {
       val pairs = sources.toList
       val beatsIn = pairs.map(_._1)
@@ -77,15 +79,10 @@ object TLArbiter
       val muxState = Mux(idle, winner, state)
       state := muxState
 
-      if (sources.size > 1) {
-        val allowed = Mux(idle, readys, state)
-        (sourcesIn zip allowed) foreach { case (s, r) =>
-          s.ready := sink.ready && r
-        }
-      } else {
-        sourcesIn(0).ready := sink.ready
+      val allowed = Mux(idle, readys, state)
+      (sourcesIn zip allowed) foreach { case (s, r) =>
+        s.ready := sink.ready && r
       }
-
       sink.valid := Mux(idle, valids.reduce(_||_), Mux1H(state, valids))
       sink.bits := Mux1H(muxState, sourcesIn.map(_.bits))
     }
diff --git a/src/main/scala/tilelink/ErrorEvaluator.scala b/src/main/scala/tilelink/ErrorEvaluator.scala
index a3c8373d387..dcb1cfc1084 100644
--- a/src/main/scala/tilelink/ErrorEvaluator.scala
+++ b/src/main/scala/tilelink/ErrorEvaluator.scala
@@ -61,7 +61,8 @@ class TLErrorEvaluator(test: RequestPattern, testOn: Boolean, testOff: Boolean,
       val d_detect = (!d_first && r_detect) || (Bool(!deny) && out.d.bits.corrupt) || out.d.bits.denied
       when (out.d.fire()) { r_detect := d_detect }
 
-      assert (Bool(!testOn)  || !out.d.fire() || !d_last || !d_inject ||  d_detect, "Denied/Corrupt flag was not set!")
+      val d_hint = out.d.bits.opcode === TLMessages.HintAck // even illegal hints can succeed
+      assert (Bool(!testOn)  || !out.d.fire() || !d_last || !d_inject ||  d_detect || d_hint, "Denied/Corrupt flag was not set!")
       assert (Bool(!testOff) || !out.d.fire() || !d_last ||  d_inject || !d_detect, "Denied/Corrupt flag was set!")
     }
   }
diff --git a/src/main/scala/tilelink/Fragmenter.scala b/src/main/scala/tilelink/Fragmenter.scala
index e80ea9f22da..53e3d3eacd4 100644
--- a/src/main/scala/tilelink/Fragmenter.scala
+++ b/src/main/scala/tilelink/Fragmenter.scala
@@ -34,9 +34,9 @@ class TLFragmenter(val minSize: Int, val maxSize: Int, val alwaysMin: Boolean =
   val toggleBits = 1
   val addedBits = fragmentBits + toggleBits + fullBits
 
-  def expandTransfer(x: TransferSizes) = if (!x) x else {
+  def expandTransfer(x: TransferSizes, op: String) = if (!x) x else {
     // validate that we can apply the fragmenter correctly
-    require (x.max >= minSize, s"max transfer size (${x.max}) must be >= min transfer size (${minSize})")
+    require (x.max >= minSize, s"TLFragmenter (with parent $parent) max transfer size $op(${x.max}) must be >= min transfer size (${minSize})")
     TransferSizes(x.min, maxSize)
   }
   def shrinkTransfer(x: TransferSizes) =
@@ -46,10 +46,10 @@ class TLFragmenter(val minSize: Int, val maxSize: Int, val alwaysMin: Boolean =
   def mapManager(m: TLManagerParameters) = m.copy(
     supportsArithmetic = shrinkTransfer(m.supportsArithmetic),
     supportsLogical    = shrinkTransfer(m.supportsLogical),
-    supportsGet        = expandTransfer(m.supportsGet),
-    supportsPutFull    = expandTransfer(m.supportsPutFull),
-    supportsPutPartial = expandTransfer(m.supportsPutPartial),
-    supportsHint       = expandTransfer(m.supportsHint))
+    supportsGet        = expandTransfer(m.supportsGet, "Get"),
+    supportsPutFull    = expandTransfer(m.supportsPutFull, "PutFull"),
+    supportsPutPartial = expandTransfer(m.supportsPutPartial, "PutParital"),
+    supportsHint       = expandTransfer(m.supportsHint, "Hint"))
 
   val node = TLAdapterNode(
     // We require that all the responses are mutually FIFO
@@ -70,11 +70,11 @@ class TLFragmenter(val minSize: Int, val maxSize: Int, val alwaysMin: Boolean =
       require (fifoId.isDefined && managers.map(_.fifoId == fifoId).reduce(_ && _))
       require (!manager.anySupportAcquireB)
 
-      require (minSize >= beatBytes, s"We don't support fragmenting ($minSize) to sub-beat ($beatBytes) accesses")
+      require (minSize >= beatBytes, s"TLFragmenter (with parent $parent) can't support fragmenting ($minSize) to sub-beat ($beatBytes) accesses")
       // We can't support devices which are cached on both sides of us
       require (!edgeOut.manager.anySupportAcquireB || !edgeIn.client.anySupportProbe)
       // We can't support denied because we reassemble fragments
-      require (!edgeOut.manager.mayDenyGet || holdFirstDeny)
+      require (!edgeOut.manager.mayDenyGet || holdFirstDeny, s"TLFragmenter (with parent $parent) can't support denials without holdFirstDeny=true")
       require (!edgeOut.manager.mayDenyPut || earlyAck == EarlyAck.None)
 
       /* The Fragmenter is a bit tricky, because there are 5 sizes in play:
diff --git a/src/main/scala/tilelink/HintHandler.scala b/src/main/scala/tilelink/HintHandler.scala
index ba0ae383128..a0839defce3 100644
--- a/src/main/scala/tilelink/HintHandler.scala
+++ b/src/main/scala/tilelink/HintHandler.scala
@@ -2,88 +2,111 @@
 
 package freechips.rocketchip.tilelink
 
-import Chisel._
+import chisel3._
+import chisel3.util._
 import freechips.rocketchip.config.Parameters
 import freechips.rocketchip.diplomacy._
+import freechips.rocketchip.util.Repeater
+import freechips.rocketchip.devices.tilelink.TLROM
 import scala.math.min
 
 // Acks Hints for managers that don't support them or Acks all Hints if !passthrough
-class TLHintHandler(supportManagers: Boolean = true, supportClients: Boolean = false, passthrough: Boolean = true)(implicit p: Parameters) extends LazyModule
+class TLHintHandler(passthrough: Boolean = true)(implicit p: Parameters) extends LazyModule
 {
   val node = TLAdapterNode(
-    clientFn  = { c => if (!supportClients)  c else c.copy(minLatency = min(1, c.minLatency), clients  = c.clients .map(_.copy(supportsHint = TransferSizes(1, c.maxTransfer)))) },
-    managerFn = { m => if (!supportManagers) m else m.copy(minLatency = min(1, m.minLatency), managers = m.managers.map(_.copy(supportsHint = TransferSizes(1, m.maxTransfer)))) })
+    clientFn = { cp =>
+      cp.copy(clients = cp.clients.map { c => c.copy(
+        sourceId = IdRange(c.sourceId.start*2, c.sourceId.end*2))})},
+    managerFn = { mp =>
+      mp.copy(managers = mp.managers.map { m => m.copy(
+        supportsHint =
+          if (m.supportsHint && passthrough) m.supportsHint
+          else if (m.supportsPutPartial) m.supportsPutPartial
+          else if (m.regionType != RegionType.GET_EFFECTS) m.supportsGet
+          else TransferSizes.none)})})
 
   lazy val module = new LazyModuleImp(this) {
     (node.in zip node.out) foreach { case ((in, edgeIn), (out, edgeOut)) =>
-      // Don't add support for clients if there is no BCE channel
-      val bce = edgeOut.manager.anySupportAcquireB && edgeIn.client.anySupportProbe
-      require (!supportClients || bce)
-
-      // Does it even make sense to add the HintHandler?
-      val smartClients = edgeIn.client.clients.map(_.supportsHint.max == edgeIn.client.maxTransfer).reduce(_&&_)
-      val smartManagers = edgeOut.manager.managers.map(_.supportsHint.max == edgeOut.manager.maxTransfer).reduce(_&&_)
-
-      if (supportManagers && !(passthrough && smartManagers)) {
-        val address = edgeIn.address(in.a.bits)
-        val handleA = if (passthrough) !edgeOut.manager.supportsHintFast(address, edgeIn.size(in.a.bits)) else Bool(true)
-        val hintBitsAtA = handleA && in.a.bits.opcode === TLMessages.Hint
-        val hint = Wire(out.d)
-
-        hint.valid  := in.a.valid &&  hintBitsAtA
-        out.a.valid := in.a.valid && !hintBitsAtA
-        in.a.ready := Mux(hintBitsAtA, hint.ready, out.a.ready)
-
-        hint.bits := edgeIn.HintAck(in.a.bits)
-        out.a.bits := in.a.bits
-
-        TLArbiter(TLArbiter.lowestIndexFirst)(in.d, (edgeOut.numBeats1(out.d.bits), out.d), (UInt(0), Queue(hint, 1)))
-      } else {
-        out.a.valid := in.a.valid
-        in.a.ready := out.a.ready
-        out.a.bits := in.a.bits
-
-        in.d.valid := out.d.valid
-        out.d.ready := in.d.ready
-        in.d.bits := out.d.bits
+      out <> in
+
+      // Confirm we have added Hint support
+      edgeIn.manager.managers.foreach { m =>
+        require (m.supportsHint, s"No legal way to implement Hints for ${m.name}")
+      }
+
+      val isHint = in.a.bits.opcode === TLMessages.Hint
+      def usePP (m: TLManagerParameters) = !(passthrough && m.supportsHint) && m.supportsPutPartial
+      def useGet(m: TLManagerParameters) = !(passthrough && m.supportsHint) && !m.supportsPutPartial
+
+      // Does the HintHandler help using PutPartial with this message?
+      val helpPP = isHint && edgeOut.manager.fastProperty(in.a.bits.address, usePP, (b:Boolean) => b.B)
+      val mapPP = WireInit(helpPP)
+
+      // What about Get?
+      val mapGet = isHint && edgeOut.manager.fastProperty(in.a.bits.address, useGet, (b:Boolean) => b.B)
+
+      // To handle multi-beat Hints using PutPartial, we need to extend the Hint when transforming A
+      // However, when used between a device (SRAM/RegisterRouter/etc) and a Fragmenter, this is not needed
+      val needRepeater = edgeOut.manager.managers.exists { m =>
+        !(passthrough && m.supportsHint) && m.supportsPutPartial.max > edgeOut.manager.beatBytes
+      }
+
+      val a = if (!needRepeater) in.a else {
+        val repeater = Module(new Repeater(in.a.bits))
+        val mux = Wire(chiselTypeOf(in.a))
+
+        repeater.io.repeat := mapPP && !edgeIn.last(out.a)
+        repeater.io.enq <> in.a
+        // Work-around broken chisel3 <>
+        out.a.bits := mux.bits
+        out.a.valid := mux.valid
+        mux.ready := out.a.ready
+
+        // Only some signals need to be repeated
+        mux.bits.opcode  := in.a.bits.opcode  // ignored when full
+        mux.bits.param   := in.a.bits.param   // ignored when full
+        mux.bits.size    := repeater.io.deq.bits.size
+        mux.bits.source  := repeater.io.deq.bits.source
+        mux.bits.address := repeater.io.deq.bits.address
+        mux.bits.data    := in.a.bits.data    // irrelevant when full (mask = 0)
+        mux.bits.mask    := in.a.bits.mask    // ignored when full
+        mux.bits.corrupt := in.a.bits.corrupt // irrelevant when full (mask = 0)
+
+        mux.valid := repeater.io.deq.valid
+        repeater.io.deq.ready := mux.ready
+
+        mapPP := repeater.io.full || helpPP
+        mux
       }
 
-      if (supportClients && !(passthrough && smartClients)) {
-        val handleB = if (passthrough) !edgeIn.client.supportsHint(out.b.bits.source, edgeOut.size(out.b.bits)) else Bool(true)
-        val hintBitsAtB = handleB && out.b.bits.opcode === TLMessages.Hint
-        val hint = Wire(in.c)
-
-        hint.valid := out.b.valid &&  hintBitsAtB
-        in.b.valid := out.b.valid && !hintBitsAtB
-        out.b.ready := Mux(hintBitsAtB, hint.ready, in.b.ready)
-
-        hint.bits := edgeOut.HintAck(out.b.bits)
-        in.b.bits := out.b.bits
-
-        TLArbiter(TLArbiter.lowestIndexFirst)(out.c, (edgeIn.numBeats1(in.c.bits), in.c), (UInt(0), Queue(hint, 1)))
-      } else if (bce) {
-        in.b.valid := out.b.valid
-        out.b.ready := in.b.ready
-        in.b.bits := out.b.bits
-
-        out.c.valid := in.c.valid
-        in.c.ready := out.c.ready
-        out.c.bits := in.c.bits
-      } else {
-        in.b.valid := Bool(false)
-        in.c.ready := Bool(true)
-        out.b.ready := Bool(true)
-        out.c.valid := Bool(false)
+      // Transform Hint to PutPartialData
+      out.a.bits.opcode := Mux(mapPP, TLMessages.PutPartialData, Mux(mapGet, TLMessages.Get, a.bits.opcode))
+      out.a.bits.param  := Mux(mapPP | mapGet, 0.U, a.bits.param)
+      out.a.bits.mask   := Mux(mapPP, 0.U, a.bits.mask)
+      out.a.bits.source := a.bits.source << 1 | (mapPP|mapGet)
+
+      // To handle multi-beat Hints using Get, we need to drop the AccessAckData when transforming D
+      val needsDrop = edgeOut.manager.managers.exists { m =>
+        !(passthrough && m.supportsHint) && !m.supportsPutPartial &&
+        m.supportsGet.max > edgeOut.manager.beatBytes
+      }
+
+      val transform = out.d.bits.source(0)
+      val drop = if (!needsDrop) false.B else {
+        // We don't need to care about if it was a Get or PP; last works for both
+        val last = edgeOut.last(out.d)
+        !last && transform
       }
 
-      if (bce) {
-        // Pass E through unchanged
-        out.e.valid := in.e.valid
-        in.e.ready := out.e.ready
-        out.e.bits := in.e.bits
-      } else {
-        in.e.ready := Bool(true)
-        out.e.valid := Bool(false)
+      // Transform AccessAck[Data] to HintAck
+      in.d.bits.source := out.d.bits.source >> 1
+      in.d.bits.opcode := Mux(transform, TLMessages.HintAck, out.d.bits.opcode)
+      in.d.valid := out.d.valid && !drop
+      out.d.ready := in.d.ready ||  drop
+
+      if (edgeOut.manager.anySupportAcquireB && edgeIn.client.anySupportProbe) {
+        in.b.bits.source := out.b.bits.source >> 1
+        out.c.bits.source := in.c.bits.source << 1
       }
     }
   }
@@ -91,9 +114,9 @@ class TLHintHandler(supportManagers: Boolean = true, supportClients: Boolean = f
 
 object TLHintHandler
 {
-  def apply(supportManagers: Boolean = true, supportClients: Boolean = false, passthrough: Boolean = true)(implicit p: Parameters): TLNode =
+  def apply(passthrough: Boolean = true)(implicit p: Parameters): TLNode =
   {
-    val hints = LazyModule(new TLHintHandler(supportManagers, supportClients, passthrough))
+    val hints = LazyModule(new TLHintHandler(passthrough))
     hints.node
   }
 }
@@ -106,12 +129,29 @@ import freechips.rocketchip.unittest._
 class TLRAMHintHandler(txns: Int)(implicit p: Parameters) extends LazyModule {
   val fuzz = LazyModule(new TLFuzzer(txns))
   val model = LazyModule(new TLRAMModel("HintHandler"))
-  val ram  = LazyModule(new TLRAM(AddressSet(0x0, 0x3ff)))
+  val ram1  = LazyModule(new TLRAM(AddressSet(0x0,   0x3ff)))
+  val ram2  = LazyModule(new TLRAM(AddressSet(0x400, 0x3ff)))
+  val rom   = LazyModule(new TLROM(0x800, 0x400, Seq.fill(128) { 0 }))
+  val xbar  = LazyModule(new TLXbar)
 
-  (ram.node
-    := TLFragmenter(4, 256)
+  (ram1.node
+    := TLDelayer(0.1)
+    := TLHintHandler() // should have no state (not multi-beat)
+    := TLDelayer(0.1)
+    := TLHintHandler() // should have no logic
+    := TLDelayer(0.1)
+    := TLFragmenter(4, 64)
+    := xbar.node)
+  (ram2.node
+    := TLFragmenter(4, 64) // should cause HintHandler to use multi-beat Put
+    := TLDelayer(0.1)
+    := xbar.node)
+  (rom.node
+    := TLFragmenter(4, 64) // should cause HintHandler to use multi-beat Get
+    := xbar.node)
+  (xbar.node
     := TLDelayer(0.1)
-    := TLHintHandler()
+    := TLHintHandler() // multi-beat with Get, PutPartial, and passthrough
     := TLDelayer(0.1)
     := model.node
     := fuzz.node)
@@ -123,5 +163,5 @@ class TLRAMHintHandler(txns: Int)(implicit p: Parameters) extends LazyModule {
 
 class TLRAMHintHandlerTest(txns: Int = 5000, timeout: Int = 500000)(implicit p: Parameters) extends UnitTest(timeout) {
   val dut = Module(LazyModule(new TLRAMHintHandler(txns)).module)
-  io.finished := dut.io.finished
+  io <> dut.io
 }
diff --git a/src/main/scala/tilelink/ToAHB.scala b/src/main/scala/tilelink/ToAHB.scala
index 57823d0d825..25a2f8e98ed 100644
--- a/src/main/scala/tilelink/ToAHB.scala
+++ b/src/main/scala/tilelink/ToAHB.scala
@@ -10,7 +10,7 @@ import freechips.rocketchip.util._
 import scala.math.{min, max}
 import AHBParameters._
 
-case class TLToAHBNode()(implicit valName: ValName) extends MixedAdapterNode(TLImp, AHBImp)(
+case class TLToAHBNode(supportHints: Boolean)(implicit valName: ValName) extends MixedAdapterNode(TLImp, AHBImp)(
   dFn = { case TLClientPortParameters(clients, minLatency) =>
     val masters = clients.map { case c => AHBMasterParameters(name = c.name, nodePath = c.nodePath) }
     AHBMasterPortParameters(masters)
@@ -25,6 +25,10 @@ case class TLToAHBNode()(implicit valName: ValName) extends MixedAdapterNode(TLI
         nodePath           = s.nodePath,
         supportsGet        = s.supportsRead,
         supportsPutFull    = s.supportsWrite, // but not PutPartial
+        supportsHint       = if (!supportHints) TransferSizes.none else
+                             if (s.supportsRead) s.supportsRead    else
+                             if (s.supportsWrite) s.supportsWrite  else
+                             TransferSizes(1, beatBytes),
         fifoId             = Some(0),
         mayDenyPut         = true)
     }
@@ -37,6 +41,7 @@ class AHBControlBundle(params: TLEdge) extends GenericParameterizedBundle(params
   val send   = Bool() // => full+data
   val first  = Bool()
   val last   = Bool()
+  val hint   = Bool()
   val write  = Bool()
   val size   = UInt(width = params.bundle.sizeBits)
   val source = UInt(width = params.bundle.sourceBits)
@@ -48,9 +53,9 @@ class AHBControlBundle(params: TLEdge) extends GenericParameterizedBundle(params
 
 // The input side has either a flow queue (aFlow=true) or a pipe queue (aFlow=false)
 // The output side always has a flow queue
-class TLToAHB(val aFlow: Boolean = false)(implicit p: Parameters) extends LazyModule
+class TLToAHB(val aFlow: Boolean = false, val supportHints: Boolean = true)(implicit p: Parameters) extends LazyModule
 {
-  val node = TLToAHBNode()
+  val node = TLToAHBNode(supportHints)
 
   lazy val module = new LazyModuleImp(this) {
    (node.in zip node.out) foreach { case ((in, edgeIn), (out, edgeOut)) =>
@@ -76,8 +81,11 @@ class TLToAHB(val aFlow: Boolean = false)(implicit p: Parameters) extends LazyMo
       val next = Wire(init = step)
       reg := next
 
+      // hreadyout, but progresses hints during idle bus
+      val a_flow = Wire(Bool())
+
       // Advance the FSM based on the result of this AHB beat
-      when (send.send && !out.hreadyout) /* retry AHB */ {
+      when (send.send && !a_flow) /* retry AHB */ {
         step.full  := Bool(true)
         step.send  := Bool(true)
       } .elsewhen (send.full && !send.send) /* retry beat */ {
@@ -102,7 +110,8 @@ class TLToAHB(val aFlow: Boolean = false)(implicit p: Parameters) extends LazyMo
 
       // Transform TL size into AHB hsize+hburst
       val a_sizeDelta = Cat(UInt(0, width = 1), in.a.bits.size) - UInt(lgBytes+1)
-      val a_singleBeat = Bool(lgBytes >= lgMax) || a_sizeDelta(edgeIn.bundle.sizeBits)
+      val a_hint = in.a.bits.opcode === TLMessages.Hint && Bool(supportHints)
+      val a_singleBeat = a_hint || Bool(lgBytes >= lgMax) || a_sizeDelta(edgeIn.bundle.sizeBits)
       val a_logBeats1 = a_sizeDelta(edgeIn.bundle.sizeBits-1, 0)
 
       // Pulse this every time we commit to sending an AHB request
@@ -124,9 +133,12 @@ class TLToAHB(val aFlow: Boolean = false)(implicit p: Parameters) extends LazyMo
           post.full  := Bool(true)
           post.send  := Bool(true)
           post.last  := a_singleBeat
-          post.write := edgeIn.hasData(in.a.bits)
+          post.hint  := a_hint
           post.size  := in.a.bits.size
           post.source:= in.a.bits.source
+        }
+        when (in.a.fire() && !a_hint) {
+          post.write := edgeIn.hasData(in.a.bits)
           post.hsize := Mux(a_singleBeat, in.a.bits.size, UInt(lgBytes))
           post.hburst:= Mux(a_singleBeat, BURST_SINGLE, (a_logBeats1<<1) | UInt(1))
           post.addr  := in.a.bits.address
@@ -135,8 +147,10 @@ class TLToAHB(val aFlow: Boolean = false)(implicit p: Parameters) extends LazyMo
       }
 
       out.hmastlock := Bool(false) // for now
-      out.htrans    := Mux(send.send, Mux(send.first, TRANS_NONSEQ, TRANS_SEQ), Mux(send.first, TRANS_IDLE, TRANS_BUSY))
-      out.hsel      := send.send || !send.first
+      out.htrans    := Mux(send.send && !send.hint,
+                         Mux(send.first, TRANS_NONSEQ, TRANS_SEQ),
+                         Mux(send.first, TRANS_IDLE,   TRANS_BUSY))
+      out.hsel      := (send.send && !send.hint) || !send.first
       out.hready    := out.hreadyout
       out.hwrite    := send.write
       out.haddr     := send.addr
@@ -163,21 +177,28 @@ class TLToAHB(val aFlow: Boolean = false)(implicit p: Parameters) extends LazyMo
 
       val d_valid   = RegInit(Bool(false))
       val d_denied  = Reg(Bool())
-      val d_write   = RegEnable(send.write,  out.hreadyout)
-      val d_source  = RegEnable(send.source, out.hreadyout)
-      val d_size    = RegEnable(send.size,   out.hreadyout)
+      val d_hint    = RegEnable(send.hint,   a_flow && send.send)
+      val d_write   = RegEnable(send.write,  a_flow && send.send)
+      val d_source  = RegEnable(send.source, a_flow && send.send)
+      val d_size    = RegEnable(send.size,   a_flow && send.send)
 
       when (out.hreadyout) {
         d_valid := send.send && (send.last || !send.write)
         when (out.hresp)  { d_denied := Bool(true) }
         when (send.first) { d_denied := Bool(false) }
+      } .elsewhen (d_hint) {
+        d_valid := Bool(false)
       }
 
-      d.valid := d_valid && out.hreadyout
+      d.valid := d_valid && (out.hreadyout || d_hint)
       d.bits  := edgeIn.AccessAck(d_source, d_size, out.hrdata)
-      d.bits.opcode := Mux(d_write, TLMessages.AccessAck, TLMessages.AccessAckData)
-      d.bits.denied  := (out.hresp || d_denied) && d_write
-      d.bits.corrupt := out.hresp && !d_write
+      d.bits.opcode := Mux(d_hint, TLMessages.HintAck, Mux(d_write, TLMessages.AccessAck, TLMessages.AccessAckData))
+      d.bits.denied  := (out.hresp || d_denied) && d_write && !d_hint
+      d.bits.corrupt := out.hresp && !d_write && !d_hint
+
+      // If the only operations in the pipe are Hints, don't stall based on hreadyout
+      val skip = Bool(supportHints) && send.hint && (!d_valid || d_hint)
+      a_flow := out.hreadyout || skip
 
       // AHB has no cache coherence
       in.b.valid := Bool(false)
@@ -189,9 +210,9 @@ class TLToAHB(val aFlow: Boolean = false)(implicit p: Parameters) extends LazyMo
 
 object TLToAHB
 {
-  def apply(aFlow: Boolean = true)(implicit p: Parameters) =
+  def apply(aFlow: Boolean = true, supportHints: Boolean = true)(implicit p: Parameters) =
   {
-    val tl2ahb = LazyModule(new TLToAHB(aFlow))
+    val tl2ahb = LazyModule(new TLToAHB(aFlow, supportHints))
     tl2ahb.node
   }
 }
diff --git a/src/main/scala/tilelink/Xbar.scala b/src/main/scala/tilelink/Xbar.scala
index 38a3ccb6c2e..6d0e5c7c027 100644
--- a/src/main/scala/tilelink/Xbar.scala
+++ b/src/main/scala/tilelink/Xbar.scala
@@ -242,7 +242,7 @@ object TLXbar
     val filtered = Wire(Vec(select.size, input))
     for (i <- 0 until select.size) {
       filtered(i).bits := (if (force.lift(i).getOrElse(false)) IdentityModule(input.bits) else input.bits)
-      filtered(i).valid := input.valid && select(i)
+      filtered(i).valid := input.valid && (select(i) || Bool(select.size == 1))
     }
     input.ready := Mux1H(select, filtered.map(_.ready))
     filtered

PATCH_EOF
