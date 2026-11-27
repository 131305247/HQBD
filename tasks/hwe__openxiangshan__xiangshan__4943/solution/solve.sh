#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/xiangshan/frontend/icache/ICache.scala b/src/main/scala/xiangshan/frontend/icache/ICache.scala
index 1c3fd37636c..15a9f4b8a4e 100644
--- a/src/main/scala/xiangshan/frontend/icache/ICache.scala
+++ b/src/main/scala/xiangshan/frontend/icache/ICache.scala
@@ -23,14 +23,13 @@
 
 package xiangshan.frontend.icache
 
-import chisel3.util._
+import coupledL2.MemBackTypeMMField
 import freechips.rocketchip.diplomacy.IdRange
 import freechips.rocketchip.diplomacy.LazyModule
 import freechips.rocketchip.tilelink.TLClientNode
 import freechips.rocketchip.tilelink.TLMasterParameters
 import freechips.rocketchip.tilelink.TLMasterPortParameters
 import huancun.AliasField
-import huancun.PrefetchField
 import org.chipsalliance.cde.config.Parameters
 import utility.ReqSourceField
 
@@ -43,12 +42,19 @@ class ICache()(implicit p: Parameters) extends LazyModule with HasICacheParamete
       sourceId = IdRange(0, NumFetchMshr + NumPrefetchMshr + 1)
     )),
     requestFields = Seq(
-      PrefetchField(), // FIXME: do we really need this? we didn't set it properly in Mshr
-      ReqSourceField()
-    ) ++ Option.when(SetBytes > PageSize)(
-      AliasField(log2Ceil(SetBytes / PageSize)) // FIXME: do we really need this? we didn't set it properly in Mshr
-    ),
-    echoFields = Nil
+      // distinguish between i/d cache
+      ReqSourceField(),
+      // tell L2 back type is main memory
+      MemBackTypeMMField()
+    ) ++
+      // resolve aliasing, refer to comments on AliasTagBits in trait HasICacheParameters
+      AliasTagBits.map(AliasField).toSeq
+  )
+
+  // currently, L2 cache supports only 2 bits alias tag
+  require(
+    AliasTagBits.isEmpty || AliasTagBits.get <= 2,
+    s"L2 cache supports only 2bits alias tag, ICache with ${nSets}sets * ${blockBytes}B need ${AliasTagBits.get}bits"
   )
 
   val clientNode: TLClientNode = TLClientNode(Seq(clientParameters))
diff --git a/src/main/scala/xiangshan/frontend/icache/ICacheImp.scala b/src/main/scala/xiangshan/frontend/icache/ICacheImp.scala
index cf5489871d4..6bc10925771 100644
--- a/src/main/scala/xiangshan/frontend/icache/ICacheImp.scala
+++ b/src/main/scala/xiangshan/frontend/icache/ICacheImp.scala
@@ -75,6 +75,7 @@ class ICacheImp(outer: ICache) extends LazyModuleImp(outer) with HasICacheParame
   println(s"  DataEccUnit: $DataEccUnit bits")
   println(s"  DataSramWidth(data + ecc + padding): $ICacheDataBits + $DataEccBits + $DataPaddingBits = $DataSramWidth")
   println(s"  Ecc(meta, data): $MetaEcc, $DataEcc")
+  println(s"  AliasTagBits: $AliasTagBits")
   println(s"  CtrlUnit:")
   println(s"    Enabled: $EnableCtrlUnit")
   println(s"    Address: ${icacheParameters.ctrlUnitParameters.Address}")
diff --git a/src/main/scala/xiangshan/frontend/icache/ICacheMshr.scala b/src/main/scala/xiangshan/frontend/icache/ICacheMshr.scala
index 5c08b6c647e..49ac9579aa3 100644
--- a/src/main/scala/xiangshan/frontend/icache/ICacheMshr.scala
+++ b/src/main/scala/xiangshan/frontend/icache/ICacheMshr.scala
@@ -17,7 +17,9 @@ package xiangshan.frontend.icache
 
 import chisel3._
 import chisel3.util._
+import coupledL2.MemBackTypeMM
 import freechips.rocketchip.tilelink.TLEdgeOut
+import huancun.AliasKey
 import org.chipsalliance.cde.config.Parameters
 import utility.BoolStopWatch
 import utility.MemReqSource
@@ -60,6 +62,10 @@ class ICacheMshr(edge: TLEdgeOut, isFetch: Boolean, ID: Int)(implicit p: Paramet
   private val blkPAddr = RegInit(UInt((PAddrBits - blockOffBits).W), 0.U)
   private val vSetIdx  = RegInit(UInt(idxBits.W), 0.U)
   private val way      = RegInit(UInt(wayBits.W), 0.U)
+  // resolve aliasing, refer to comments on AliasTagBits in trait HasICacheParameters
+  // vSetIdx is vAddr(untagBits, blockOffBits), aliasTag should be vAddr(untagBits, pgIdxBits)
+  // and, AliasTagBits = untagBits - pgIdxBits, so we actually need AliasTagBits-most-significant bits of vSetIdx
+  private val aliasTag = AliasTagBits.map(w => vSetIdx.head(w))
 
   // look up and return result at the same cycle
   private val hits = io.lookUps.map { lookup =>
@@ -103,6 +109,8 @@ class ICacheMshr(edge: TLEdgeOut, isFetch: Boolean, ID: Int)(implicit p: Paramet
   )._2
   io.acquire.bits.acquire := getBlock
   io.acquire.bits.acquire.user.lift(ReqSourceKey).foreach(_ := MemReqSource.CPUInst.id.U)
+  io.acquire.bits.acquire.user.lift(MemBackTypeMM).foreach(_ := true.B) // icache is always requesting main memory
+  io.acquire.bits.acquire.user.lift(AliasKey).foreach(_ := aliasTag.get)
   io.acquire.bits.vSetIdx := vSetIdx
 
   // get victim way when acquire fire
diff --git a/src/main/scala/xiangshan/frontend/icache/Parameters.scala b/src/main/scala/xiangshan/frontend/icache/Parameters.scala
index d99cec76edf..3bc1fc3381f 100644
--- a/src/main/scala/xiangshan/frontend/icache/Parameters.scala
+++ b/src/main/scala/xiangshan/frontend/icache/Parameters.scala
@@ -70,8 +70,18 @@ trait HasICacheParameters extends HasFrontendParameters with HasL1CacheParameter
   // implement cacheParams to use HasL1CacheParameters trait
   val cacheParams: ICacheParameters = icacheParameters
   // and nSets, nWays, rowBits, blockBytes, etc. are inherited from HasL1CacheParameters
-  def PageSize: Int = icacheParameters.pageSize
-  def SetBytes: Int = nSets * blockBytes
+
+  // If untagBits(idxBits + blockOffBits) is longer than pgIdxBits, different vSets may map to a same physical page,
+  // we need to give L2 cache alias tag to resolve the aliasing problem
+  // e.g. By default, we have 256 sets, 64B block, so idxBits = log2(256) = 8bits, blockOffBits = log2(64) = 6bits,
+  //      and, pgIdxBits = log2(4096) = 12bits,
+  //      in this case, we need vAddr(8+6-1, 12) as alias tag, it's 2 bits long
+  // Also refer to https://xiangshan-doc-en.readthedocs.io/en/latest/huancun/cache_alias/
+  // Actually, ICache aliasing may not be a functional problem, as its cached data is never dirty,
+  // and, currently ICache is using software fence.i to ensure coherency, so we can assume cached data is always newest,
+  // even when we support hardware coherency later, we can simply flush all aliased sets when receiving a probe request,
+  // therefore, this may not be necessary, but anyway, we still implement it to keep consistent with DCache.
+  def AliasTagBits: Option[Int] = Option.when(untagBits > pgIdxBits)(untagBits - pgIdxBits)
 
   def PortNumber: Int = icacheParameters.PortNumber
 
diff --git a/src/main/scala/xiangshan/frontend/ifu/Ifu.scala b/src/main/scala/xiangshan/frontend/ifu/Ifu.scala
index b989be00d41..e258ee235ef 100644
--- a/src/main/scala/xiangshan/frontend/ifu/Ifu.scala
+++ b/src/main/scala/xiangshan/frontend/ifu/Ifu.scala
@@ -991,7 +991,12 @@ class Ifu(implicit p: Parameters) extends IfuModule
     s4_reqIsMmio && s4_valid
 
   toUncache.bits.addr := Mux(mmioState === MmioFsmState.ResendReq, mmioResendAddr, s4_icacheInfo(0).pAddr(0))
-  fromUncache.ready   := true.B
+  // if !pmp_mmio, then we're actually sending a MMIO request to main memory, it must be pbmt.nc/io
+  // we need to tell L2 Cache about this to make it work correctly
+  toUncache.bits.memBackTypeMM := !s4_icacheInfo(0).pmpMmio
+  toUncache.bits.memPageTypeNC := s4_icacheInfo(0).itlbPbmt === Pbmt.nc
+
+  fromUncache.ready := true.B
 
   // send itlb request in MmioFsmState.SendTlb state
   io.itlb.req.valid                   := (mmioState === MmioFsmState.SendTlb) && s4_reqIsMmio
diff --git a/src/main/scala/xiangshan/frontend/instruncache/Bundles.scala b/src/main/scala/xiangshan/frontend/instruncache/Bundles.scala
index 3039161328b..bafd783a930 100644
--- a/src/main/scala/xiangshan/frontend/instruncache/Bundles.scala
+++ b/src/main/scala/xiangshan/frontend/instruncache/Bundles.scala
@@ -20,7 +20,9 @@ import org.chipsalliance.cde.config.Parameters
 import xiangshan.frontend.PrunedAddr
 
 class InstrUncacheReq(implicit p: Parameters) extends InstrUncacheBundle {
-  val addr: PrunedAddr = PrunedAddr(PAddrBits)
+  val addr:          PrunedAddr = PrunedAddr(PAddrBits)
+  val memBackTypeMM: Bool       = Bool() // !pmp.mmio, pbmt.nc/io on a main memory region
+  val memPageTypeNC: Bool       = Bool() // pbmt.nc
 }
 
 class InstrUncacheResp(implicit p: Parameters) extends InstrUncacheBundle {
diff --git a/src/main/scala/xiangshan/frontend/instruncache/InstrUncache.scala b/src/main/scala/xiangshan/frontend/instruncache/InstrUncache.scala
index 08daff82275..9701cfc292e 100644
--- a/src/main/scala/xiangshan/frontend/instruncache/InstrUncache.scala
+++ b/src/main/scala/xiangshan/frontend/instruncache/InstrUncache.scala
@@ -15,6 +15,8 @@
 
 package xiangshan.frontend.instruncache
 
+import coupledL2.MemBackTypeMMField
+import coupledL2.MemPageTypeNCField
 import freechips.rocketchip.diplomacy.IdRange
 import freechips.rocketchip.diplomacy.LazyModule
 import freechips.rocketchip.tilelink.TLClientNode
@@ -26,10 +28,14 @@ class InstrUncache(implicit p: Parameters) extends LazyModule with HasInstrUncac
   override def shouldBeInlined: Boolean = false
 
   val clientParameters: TLMasterPortParameters = TLMasterPortParameters.v1(
-    clients = Seq(TLMasterParameters.v1(
+    Seq(TLMasterParameters.v1(
       "InstrUncache",
       sourceId = IdRange(0, nMmioEntry)
-    ))
+    )),
+    requestFields = Seq(
+      MemBackTypeMMField(),
+      MemPageTypeNCField()
+    )
   )
   val clientNode: TLClientNode = TLClientNode(Seq(clientParameters))
 
diff --git a/src/main/scala/xiangshan/frontend/instruncache/InstrUncacheEntry.scala b/src/main/scala/xiangshan/frontend/instruncache/InstrUncacheEntry.scala
index c3724130b5d..8d529ae9056 100644
--- a/src/main/scala/xiangshan/frontend/instruncache/InstrUncacheEntry.scala
+++ b/src/main/scala/xiangshan/frontend/instruncache/InstrUncacheEntry.scala
@@ -17,6 +17,8 @@ package xiangshan.frontend.instruncache
 
 import chisel3._
 import chisel3.util._
+import coupledL2.MemBackTypeMM
+import coupledL2.MemPageTypeNC
 import freechips.rocketchip.tilelink.TLBundleA
 import freechips.rocketchip.tilelink.TLBundleD
 import freechips.rocketchip.tilelink.TLEdgeOut
@@ -71,6 +73,8 @@ class InstrUncacheEntry(edge: TLEdgeOut)(implicit p: Parameters) extends InstrUn
     toAddress = Cat(alignedAddr, 0.U(log2Ceil(MmioBusBytes).W)),
     lgSize = log2Ceil(MmioBusBytes).U
   )._2
+  io.mmioAcquire.bits.user.lift(MemBackTypeMM).foreach(_ := reqReg.memBackTypeMM)
+  io.mmioAcquire.bits.user.lift(MemPageTypeNC).foreach(_ := reqReg.memPageTypeNC)
 
   // receive tilelink response
   io.mmioGrant.ready := state === State.RefillResp

PATCH_EOF
