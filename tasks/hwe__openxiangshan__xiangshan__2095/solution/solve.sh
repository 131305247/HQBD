#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/xiangshan/DbEntry.scala b/src/main/scala/xiangshan/DbEntry.scala
index e4b6f71cacc..0d776728ca0 100644
--- a/src/main/scala/xiangshan/DbEntry.scala
+++ b/src/main/scala/xiangshan/DbEntry.scala
@@ -16,6 +16,12 @@ class LoadMissEntry(implicit p: Parameters) extends DCacheBundle {
   val missState = UInt(3.W)
 }
 
+class LoadAccessEntry(implicit p: Parameters) extends LoadMissEntry{
+  val pred_way_num = UInt(XLEN.W)
+  val dm_way_num = UInt(XLEN.W)
+  val real_way_num = UInt(XLEN.W)
+}
+
 class InstInfoEntry(implicit p: Parameters) extends XSBundle{
   val globalID = UInt(XLEN.W)
   val robIdx = UInt(log2Ceil(RobSize).W)
diff --git a/src/main/scala/xiangshan/Parameters.scala b/src/main/scala/xiangshan/Parameters.scala
index b21e14faac6..c7e163d4fef 100644
--- a/src/main/scala/xiangshan/Parameters.scala
+++ b/src/main/scala/xiangshan/Parameters.scala
@@ -30,6 +30,7 @@ import freechips.rocketchip.diplomacy.AddressSet
 import system.SoCParamsKey
 import huancun._
 import huancun.debug._
+import xiangshan.cache.wpu.WPUParameters
 import coupledL2._
 import xiangshan.mem.prefetch.{PrefetcherParams, SMSParams}
 
@@ -180,11 +181,21 @@ case class XSCoreParameters
   EnableLdVioCheckAfterReset: Boolean = true,
   EnableSoftPrefetchAfterReset: Boolean = true,
   EnableCacheErrorAfterReset: Boolean = true,
-  EnableDCacheWPU: Boolean = false,
   EnableAccurateLoadError: Boolean = true,
   EnableUncacheWriteOutstanding: Boolean = false,
   MMUAsidLen: Int = 16, // max is 16, 0 is not supported now
   ReSelectLen: Int = 7, // load replay queue replay select counter len
+  iwpuParameters: WPUParameters = WPUParameters(
+    enWPU = false,
+    algoName = "mmru",
+    isICache = true,
+  ),
+  dwpuParameters: WPUParameters = WPUParameters(
+    enWPU = false,
+    algoName = "mmru",
+    enCfPred = false,
+    isICache = false,
+  ),
   itlbParameters: TLBParameters = TLBParameters(
     name = "itlb",
     fetchi = true,
@@ -442,12 +453,13 @@ trait HasXSParameter {
   val EnableLdVioCheckAfterReset = coreParams.EnableLdVioCheckAfterReset
   val EnableSoftPrefetchAfterReset = coreParams.EnableSoftPrefetchAfterReset
   val EnableCacheErrorAfterReset = coreParams.EnableCacheErrorAfterReset
-  val EnableDCacheWPU = coreParams.EnableDCacheWPU
   val EnableAccurateLoadError = coreParams.EnableAccurateLoadError
   val EnableUncacheWriteOutstanding = coreParams.EnableUncacheWriteOutstanding
   val asidLen = coreParams.MMUAsidLen
   val BTLBWidth = coreParams.LoadPipelineWidth + coreParams.StorePipelineWidth
   val refillBothTlb = coreParams.refillBothTlb
+  val iwpuParam = coreParams.iwpuParameters
+  val dwpuParam = coreParams.dwpuParameters
   val itlbParams = coreParams.itlbParameters
   val ldtlbParams = coreParams.ldtlbParameters
   val sttlbParams = coreParams.sttlbParameters
diff --git a/src/main/scala/xiangshan/cache/L1Cache.scala b/src/main/scala/xiangshan/cache/L1Cache.scala
index 7d78f45e712..96be9f3bec1 100644
--- a/src/main/scala/xiangshan/cache/L1Cache.scala
+++ b/src/main/scala/xiangshan/cache/L1Cache.scala
@@ -53,6 +53,7 @@ trait HasL1CacheParameters extends HasXSParameter
   def pgIdxBits = 12
   def pgUntagBits = untagBits min pgIdxBits
   def tagBits = PAddrBits - pgUntagBits
+  def vtagBits = VAddrBits - untagBits
 
   // the basic unit at which we store contents
   // SRAM bank width
@@ -77,6 +78,7 @@ trait HasL1CacheParameters extends HasXSParameter
   def refillWords = refillBytes / wordBytes
 
   def get_phy_tag(paddr: UInt) = (paddr >> pgUntagBits).asUInt()
+  def get_vir_tag(vaddr: UInt) = (vaddr >> untagBits).asUInt
   def get_tag(addr: UInt) = get_phy_tag(addr)
   def get_idx(addr: UInt) = addr(untagBits-1, blockOffBits)
   def get_untag(addr: UInt) = addr(pgUntagBits-1, 0)
diff --git a/src/main/scala/xiangshan/cache/dcache/DCacheWPU.scala b/src/main/scala/xiangshan/cache/dcache/DCacheWPU.scala
deleted file mode 100644
index a22f54958b5..00000000000
--- a/src/main/scala/xiangshan/cache/dcache/DCacheWPU.scala
+++ /dev/null
@@ -1,142 +0,0 @@
-package xiangshan.cache.dcache
-
-import chipsalliance.rocketchip.config.Parameters
-import chisel3._
-import chisel3.experimental.ExtModule
-import chisel3.util._
-import xiangshan._
-import utils._
-import xiangshan.cache.{HasDCacheParameters, HasL1CacheParameters, L1CacheParameters, Meta}
-
-trait HasWPUParameters extends HasDCacheParameters
-abstract class WPUBuddle(implicit P: Parameters) extends XSBundle with HasWPUParameters
-abstract class WPUModule(implicit P: Parameters) extends XSModule with HasWPUParameters
-
-class ReplayCarry(implicit p: Parameters) extends XSBundle with HasDCacheParameters {
-  val real_way_en = UInt(nWays.W)
-  val valid = Bool()
-}
-
-object ReplayCarry{
-  def apply(rwe: UInt, v: Bool)(implicit p: Parameters): ReplayCarry = {
-    val rcry = Wire(new ReplayCarry)
-    rcry.real_way_en := rwe
-    rcry.valid := v
-    rcry
-  }
-}
-
-class WPUReq(implicit p: Parameters) extends WPUBuddle {
-  val vaddr = UInt(PAddrBits.W)
-  val replayCarry = new ReplayCarry
-}
-
-class WPUResp(implicit p:Parameters) extends WPUBuddle{
-  val predict_way = UInt(wayBits.W)
-  val predict_way_en = UInt(nWays.W)
-}
-
-class WPUCheck(implicit p: Parameters) extends WPUBuddle{
-  val s1_tag_resp = Input(Vec(nWays, UInt(encTagBits.W)))
-  val s1_meta_resp = Input(Vec(nWays, new Meta))
-  val s1_real_tag = Input(UInt(encTagBits.W))
-}
-
-class WPUIO(implicit p:Parameters) extends WPUBuddle{
-  val req = Flipped(Decoupled(new WPUReq))
-  val resp = ValidIO(new WPUResp)
-  val check = Flipped(ValidIO(new WPUCheck))
-  val s2_pred_fail = Output(Bool())
-  val s2_real_way_en = Output(UInt(nWays.W))
-}
-
-class DCacheWPU (implicit p:Parameters) extends WPUModule{
-  val io = IO(new WPUIO)
-  
-  // deploy
-  val predict_regs = RegInit(VecInit(Seq.fill(nSets)(0.U(wayBits.W))))
-
-  // predict in s0
-  io.req.ready := true.B
-  val idx = addr_to_dcache_set(io.req.bits.vaddr)
-  val pred_way_en = Wire(UInt(nWays.W))
-  // when (io.req.valid){
-    when (io.req.bits.replayCarry.valid){
-      pred_way_en := io.req.bits.replayCarry.real_way_en
-    }.otherwise{
-      pred_way_en := predict_regs(idx)
-    }
-  // }.otherwise{
-  //   pred_way_en := 0.U(nWays.W)
-  // }
-
-  // resp in s1
-  val s1_pred_way_en = Reg(chiselTypeOf(pred_way_en))
-  s1_pred_way_en := pred_way_en
-  io.resp.bits.predict_way := OHToUInt(s1_pred_way_en)
-  io.resp.bits.predict_way_en := s1_pred_way_en
-  if(EnableDCacheWPU){
-    io.resp.valid := true.B
-  }else{
-    io.resp.valid := false.B
-  }
-  assert(RegNext(PopCount(io.resp.bits.predict_way_en) <= 1.U), "tag should not match with more than 1 way")
-
-  // check and update in s1
-  val real_way_en = VecInit((0 until nWays).map(x =>
-    io.check.bits.s1_tag_resp(x.U) === io.check.bits.s1_real_tag && io.check.bits.s1_meta_resp(x.U).coh.isValid()
-  )).asUInt
-  when(io.check.valid) {
-    when(real_way_en.orR){ // not cache miss
-      predict_regs(RegNext(idx)) := real_way_en
-    }
-  }
-
-  // correct in s2 (not in s1 due to meeting the timing requirements)
-  // val s2_pred_hit = RegNext(s1_pred_way_en =/= real_way_en && real_way_en.orR)
-  val s2_pred_fail = RegNext(s1_pred_way_en =/= real_way_en && io.resp.valid)
-  val s2_real_way_en = Reg(chiselTypeOf(real_way_en))
-  s2_real_way_en := real_way_en
-  
-  // wire out
-  io.s2_pred_fail := s2_pred_fail
-  io.s2_real_way_en := s2_real_way_en
-}
-
-
-
-/** IdealWPU:
-  * req in s1 and resp in s1
-  */
-class IdealWPUIO(implicit p:Parameters) extends WPUBuddle{
-  val req = Flipped(ValidIO(new WPUReq))
-  val resp = ValidIO(new WPUResp)
-  val idealIf = new WPUCheck()
-}
-class IdealWPU(implicit p:Parameters) extends WPUModule{
-  val io = IO(new IdealWPUIO)
-
-  val pred_way = MuxCase(
-    nWays.U,
-    io.idealIf.s1_tag_resp.zipWithIndex.map {
-      case (x, i) => (x === io.idealIf.s1_real_tag && io.idealIf.s1_meta_resp(i.U).coh.isValid(), i.U)
-    }
-  )
-
-  if(EnableDCacheWPU){
-    io.resp.valid := true.B
-  }else{
-    io.resp.valid := false.B
-  }
-  io.resp.bits.predict_way := pred_way
-  io.resp.bits.predict_way_en := VecInit((0 until nWays).map(x => x.U === pred_way)).asUInt
-  
-  /* 
-  val predict_way_en = VecInit((0 until nWays).map(x =>
-    io.idealIf.s1_real_tag(x.U) === io.idealIf.s1_real_tag && io.idealIf.s1_meta_resp(x.U).coh.isValid()
-  )).asUInt
-  io.resp.valid := true.B
-  io.resp.bits.predict_way_en := predict_way_oh
-  io.resp.bits.predict_way := OHToUInt(predict_way_oh)
-  */
-}
diff --git a/src/main/scala/xiangshan/cache/dcache/DCacheWrapper.scala b/src/main/scala/xiangshan/cache/dcache/DCacheWrapper.scala
index 276c31bce0f..e673e422154 100644
--- a/src/main/scala/xiangshan/cache/dcache/DCacheWrapper.scala
+++ b/src/main/scala/xiangshan/cache/dcache/DCacheWrapper.scala
@@ -30,8 +30,8 @@ import device.RAMHelper
 import coupledL2.{AliasField, AliasKey, DirtyField, PrefetchField}
 import utility.ReqSourceField
 import utility.FastArbiter
-import mem.{AddPipelineReg}
-import xiangshan.cache.dcache.ReplayCarry
+import mem.AddPipelineReg
+import xiangshan.cache.wpu._
 
 import scala.math.max
 
@@ -227,6 +227,10 @@ trait HasDCacheParameters extends HasL1CacheParameters {
     data(DCacheSRAMRowBytes * (bank + 1) - 1, DCacheSRAMRowBytes * bank)
   }
 
+  def get_direct_map_way(addr:UInt): UInt = {
+    addr(DCacheAboveIndexOffset + log2Up(DCacheWays) - 1, DCacheAboveIndexOffset)
+  }
+
   def arbiter[T <: Bundle](
     in: Seq[DecoupledIO[T]],
     out: DecoupledIO[T],
@@ -312,6 +316,7 @@ class ReplacementAccessBundle(implicit p: Parameters) extends DCacheBundle {
 
 class ReplacementWayReqIO(implicit p: Parameters) extends DCacheBundle {
   val set = ValidIO(UInt(log2Up(nSets).W))
+  val dmWay = Output(UInt(log2Up(nWays).W))
   val way = Input(UInt(log2Up(nWays).W))
 }
 
@@ -334,7 +339,7 @@ class DCacheWordReq(implicit p: Parameters) extends DCacheBundle
   val id     = UInt(reqIdWidth.W)
   val instrtype   = UInt(sourceTypeWidth.W)
   val isFirstIssue = Bool()
-  val replayCarry = new ReplayCarry
+  val replayCarry = new ReplayCarry(nWays)
 
   val debug_robIdx = UInt(log2Ceil(RobSize).W)
   def dump() = {
@@ -375,7 +380,7 @@ class BaseDCacheWordResp(implicit p: Parameters) extends DCacheBundle
   val miss   = Bool()
   // cache miss, and failed to enter the missqueue, replay from RS is needed
   val replay = Bool()
-  val replayCarry = new ReplayCarry
+  val replayCarry = new ReplayCarry(nWays)
   // data has been corrupted
   val tag_error = Bool() // tag error
   val mshr_id = UInt(log2Up(cfg.nMissEntries).W)
@@ -463,7 +468,7 @@ class UncacheWordReq(implicit p: Parameters) extends DCacheBundle
   val instrtype = UInt(sourceTypeWidth.W)
   val atomic = Bool()
   val isFirstIssue = Bool()
-  val replayCarry = new ReplayCarry
+  val replayCarry = new ReplayCarry(nWays)
 
   def dump() = {
     XSDebug("UncacheWordReq: cmd: %x addr: %x data: %x mask: %x id: %d\n",
@@ -480,7 +485,7 @@ class UncacheWordResp(implicit p: Parameters) extends DCacheBundle
   val replay    = Bool()
   val tag_error = Bool()
   val error     = Bool()
-  val replayCarry = new ReplayCarry
+  val replayCarry = new ReplayCarry(nWays)
   val mshr_id = UInt(log2Up(cfg.nMissEntries).W)  // FIXME: why uncacheWordResp is not merged to baseDcacheResp
 
   val debug_robIdx = UInt(log2Ceil(RobSize).W)
@@ -521,6 +526,8 @@ class DCacheLoadIO(implicit p: Parameters) extends DCacheWordIO
   // kill previous cycle's req
   val s1_kill  = Output(Bool())
   val s2_kill  = Output(Bool())
+  val s0_pc = Output(UInt(VAddrBits.W))
+  val s1_pc = Output(UInt(VAddrBits.W))
   val s2_pc = Output(UInt(VAddrBits.W))
   // cycle 0: load has updated replacement before
   val replacementUpdated = Output(Bool())
@@ -538,6 +545,9 @@ class DCacheLoadIO(implicit p: Parameters) extends DCacheWordIO
 
   // debug
   val debug_s1_hit_way = Input(UInt(nWays.W))
+  val debug_s2_pred_way_num = Input(UInt(XLEN.W))
+  val debug_s2_dm_way_num = Input(UInt(XLEN.W))
+  val debug_s2_real_way_num = Input(UInt(XLEN.W))
 }
 
 class DCacheLineIO(implicit p: Parameters) extends DCacheBundle
@@ -731,10 +741,13 @@ class DCacheImp(outer: DCache) extends LazyModuleImp(outer) with HasDCacheParame
   println("  DCacheSetOffset: " + DCacheSetOffset)
   println("  DCacheTagOffset: " + DCacheTagOffset)
   println("  DCacheAboveIndexOffset: " + DCacheAboveIndexOffset)
+  println("  WPUEnable: " + dwpuParam.enWPU)
+  println("  WPUEnableCfPred: " + dwpuParam.enCfPred)
+  println("  WPUAlgorithm: " + dwpuParam.algoName)
 
   //----------------------------------------
   // core data structures
-  val bankedDataArray = if(EnableDCacheWPU) Module(new SramedDataArray) else Module(new BankedDataArray)
+  val bankedDataArray = if(dwpuParam.enWPU) Module(new SramedDataArray) else Module(new BankedDataArray)
   val metaArray = Module(new L1CohMetaArray(readPorts = LoadPipelineWidth + 1, writePorts = 2))
   val errorArray = Module(new L1FlagMetaArray(readPorts = LoadPipelineWidth + 1, writePorts = 2))
   val prefetchArray = Module(new L1FlagMetaArray(readPorts = LoadPipelineWidth + 1, writePorts = 2)) // prefetch flag array
@@ -832,6 +845,11 @@ class DCacheImp(outer: DCache) extends LazyModuleImp(outer) with HasDCacheParame
   tag_write_arb.io.in(1) <> mainPipe.io.tag_write
   tagArray.io.write <> tag_write_arb.io.out
 
+  ldu.map(m => {
+    m.io.vtag_update.valid := tagArray.io.write.valid
+    m.io.vtag_update.bits := tagArray.io.write.bits
+  })
+
   //----------------------------------------
   // data array
   mainPipe.io.data_read.zip(ldu).map(x => x._1 := x._2.io.lsu.req.valid)
@@ -877,6 +895,18 @@ class DCacheImp(outer: DCache) extends LazyModuleImp(outer) with HasDCacheParame
   })
   mainPipe.io.force_write <> io.force_write
 
+  /** dwpu */
+  val dwpu = Module(new DCacheWpuWrapper(LoadPipelineWidth))
+  for(i <- 0 until LoadPipelineWidth){
+    dwpu.io.req(i) <> ldu(i).io.dwpu.req(0)
+    dwpu.io.resp(i) <> ldu(i).io.dwpu.resp(0)
+    dwpu.io.lookup_upd(i) <> ldu(i).io.dwpu.lookup_upd(0)
+    dwpu.io.cfpred(i) <> ldu(i).io.dwpu.cfpred(0)
+  }
+  dwpu.io.tagwrite_upd.valid := tagArray.io.write.valid
+  dwpu.io.tagwrite_upd.bits.vaddr := tagArray.io.write.bits.vaddr
+  dwpu.io.tagwrite_upd.bits.s1_real_way_en := tagArray.io.write.bits.way_en
+
   //----------------------------------------
   // load pipe
   // the s1 kill signal
@@ -924,6 +954,31 @@ class DCacheImp(outer: DCache) extends LazyModuleImp(outer) with HasDCacheParame
     )
   }
 
+  val isWriteLoadAccessTable = WireInit(Constantin.createRecord("isWriteLoadAccessTable" + p(XSCoreParamsKey).HartId.toString))
+  val loadAccessTable = ChiselDB.createTable("LoadAccessDB" + p(XSCoreParamsKey).HartId.toString, new LoadAccessEntry)
+  for (i <- 0 until LoadPipelineWidth) {
+    val loadAccessEntry = Wire(new LoadAccessEntry)
+    loadAccessEntry.timeCnt := GTimer()
+    loadAccessEntry.robIdx := ldu(i).io.lsu.resp.bits.debug_robIdx
+    loadAccessEntry.paddr := ldu(i).io.miss_req.bits.addr
+    loadAccessEntry.vaddr := ldu(i).io.miss_req.bits.vaddr
+    loadAccessEntry.missState := OHToUInt(Cat(Seq(
+      ldu(i).io.miss_req.fire & ldu(i).io.miss_resp.merged,
+      ldu(i).io.miss_req.fire & !ldu(i).io.miss_resp.merged,
+      ldu(i).io.lsu.s2_first_hit && ldu(i).io.lsu.resp.valid
+    )))
+    loadAccessEntry.pred_way_num := ldu(i).io.lsu.debug_s2_pred_way_num
+    loadAccessEntry.real_way_num := ldu(i).io.lsu.debug_s2_real_way_num
+    loadAccessEntry.dm_way_num := ldu(i).io.lsu.debug_s2_dm_way_num
+    loadAccessTable.log(
+      data = loadAccessEntry,
+      en = isWriteLoadAccessTable.orR && ldu(i).io.lsu.resp.valid,
+      site = siteName + "_loadpipe" + i.toString,
+      clock = clock,
+      reset = reset
+    )
+  }
+
   //----------------------------------------
   // atomics
   // atomics not finished yet
@@ -1102,12 +1157,32 @@ class DCacheImp(outer: DCache) extends LazyModuleImp(outer) with HasDCacheParame
   //----------------------------------------
   // replacement algorithm
   val replacer = ReplacementPolicy.fromString(cacheParams.replacer, nWays, nSets)
-
   val replWayReqs = ldu.map(_.io.replace_way) ++ Seq(mainPipe.io.replace_way)
-  replWayReqs.foreach{
-    case req =>
-      req.way := DontCare
-      when (req.set.valid) { req.way := replacer.way(req.set.bits) }
+
+  val victimList = VictimList(nSets)
+  if (dwpuParam.enCfPred) {
+    when(missQueue.io.replace_pipe_req.valid) {
+      victimList.replace(get_idx(missQueue.io.replace_pipe_req.bits.vaddr))
+    }
+    replWayReqs.foreach {
+      case req =>
+        req.way := DontCare
+        when(req.set.valid) {
+          when(victimList.whether_sa(req.set.bits)) {
+            req.way := replacer.way(req.set.bits)
+          }.otherwise {
+            req.way := req.dmWay
+          }
+        }
+    }
+  } else {
+    replWayReqs.foreach {
+      case req =>
+        req.way := DontCare
+        when(req.set.valid) {
+          req.way := replacer.way(req.set.bits)
+        }
+    }
   }
 
   val replAccessReqs = ldu.map(_.io.replace_access) ++ Seq(
diff --git a/src/main/scala/xiangshan/cache/dcache/data/BankedDataArray.scala b/src/main/scala/xiangshan/cache/dcache/data/BankedDataArray.scala
index ae69d3f4524..dded36335d9 100644
--- a/src/main/scala/xiangshan/cache/dcache/data/BankedDataArray.scala
+++ b/src/main/scala/xiangshan/cache/dcache/data/BankedDataArray.scala
@@ -116,7 +116,7 @@ class DataSRAM(bankIdx: Int, wayIdx: Int)(implicit p: Parameters) extends DCache
   data_sram.io.r.req.valid := io.r.en
   data_sram.io.r.req.bits.apply(setIdx = io.r.addr)
   io.r.data := data_sram.io.r.resp.data(0)
-  XSPerfAccumulate("data_sram_read_counter", data_sram.io.r.req.valid)
+  XSPerfAccumulate("part_data_read_counter", data_sram.io.r.req.valid)
 
   def dump_r() = {
     when(RegNext(io.r.en)) {
@@ -191,7 +191,7 @@ class DataSRAMBank(index: Int)(implicit p: Parameters) extends DCacheModule {
     data_bank(w).io.r.req.valid := io.r.en
     data_bank(w).io.r.req.bits.apply(setIdx = io.r.addr)
   }
-  XSPerfAccumulate("data_read_counter", PopCount(Cat(data_bank.map(_.io.r.req.valid))))
+  XSPerfAccumulate("part_data_read_counter", PopCount(Cat(data_bank.map(_.io.r.req.valid))))
 
   val half = nWays / 2
   val data_read = data_bank.map(_.io.r.resp.data(0))
@@ -345,7 +345,9 @@ class SramedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
 
   val line_set_addr = addr_to_dcache_div_set(io.readline.bits.addr)
   val line_div_addr = addr_to_dcache_div(io.readline.bits.addr)
-  val line_way_en = io.readline.bits.way_en
+  // when WPU is enabled, line_way_en is all enabled when read data
+  val line_way_en = Fill(DCacheWays, 1.U) // val line_way_en = io.readline.bits.way_en
+  val line_way_en_reg = RegNext(io.readline.bits.way_en)
 
   val write_bank_mask_reg = RegNext(io.write.bits.wmask)
   val write_data_reg = RegNext(io.write.bits.data)
@@ -380,8 +382,8 @@ class SramedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
   val rrl_bank_conflict = Wire(Vec(LoadPipelineWidth, Bool()))
   val rrl_bank_conflict_intend = Wire(Vec(LoadPipelineWidth, Bool()))
   (0 until LoadPipelineWidth).foreach { i =>
-    val judge = if (ReduceReadlineConflict) io.read(i).valid && (io.readline.bits.rmask & io.read(i).bits.bankMask) =/= 0.U && line_div_addr === div_addrs(i) && io.readline.bits.way_en === way_en(i) && line_set_addr =/= set_addrs(i)
-                else io.read(i).valid && line_div_addr === div_addrs(i) && io.readline.bits.way_en === way_en(i) && line_set_addr =/= set_addrs(i)
+    val judge = if (ReduceReadlineConflict) io.read(i).valid && (io.readline.bits.rmask & io.read(i).bits.bankMask) =/= 0.U && line_div_addr === div_addrs(i) && line_set_addr =/= set_addrs(i)
+                else io.read(i).valid && line_div_addr === div_addrs(i) && line_set_addr =/= set_addrs(i)
     rrl_bank_conflict(i) := judge && io.readline.valid
     rrl_bank_conflict_intend(i) := judge && io.readline_intend
   }
@@ -391,7 +393,7 @@ class SramedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
     way_en(x) === write_wayen_dup_reg.head &&
     (write_bank_mask_reg(bank_addrs(x)(0)) || write_bank_mask_reg(bank_addrs(x)(1)) && io.is128Req(x))
   )
-  val wrl_bank_conflict = io.readline.valid && write_valid_reg && line_div_addr === write_div_addr_dup_reg.head && line_way_en === write_wayen_dup_reg.head
+  val wrl_bank_conflict = io.readline.valid && write_valid_reg && line_div_addr === write_div_addr_dup_reg.head
   // ready
   io.readline.ready := !(wrl_bank_conflict)
   io.read.zipWithIndex.map { case (x, i) => x.ready := !(wr_bank_conflict(i) || rrhazard) }
@@ -443,9 +445,9 @@ class SramedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
         })))
         val readline_en = Wire(Bool())
         if (ReduceReadlineConflict) {
-          readline_en := io.readline.valid && io.readline.bits.rmask(bank_index) && io.readline.bits.way_en(way_index) && div_index.U === line_div_addr
+          readline_en := io.readline.valid && io.readline.bits.rmask(bank_index) && line_way_en(way_index) && div_index.U === line_div_addr
         } else {
-          readline_en := io.readline.valid && io.readline.bits.way_en(way_index) && div_index.U === line_div_addr
+          readline_en := io.readline.valid && line_way_en(way_index) && div_index.U === line_div_addr
         }
         val sram_set_addr = Mux(readline_en,
           addr_to_dcache_div_set(io.readline.bits.addr),
@@ -471,6 +473,16 @@ class SramedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
       }
     }
   }
+  
+  val data_read_oh = WireInit(VecInit(Seq.fill(DCacheSetDiv * DCacheBanks * DCacheWays)(0.U(1.W))))
+  for(div_index <- 0 until DCacheSetDiv){
+    for (bank_index <- 0 until DCacheBanks) {
+      for (way_index <- 0 until DCacheWays) {
+        data_read_oh(div_index *  DCacheBanks * DCacheWays + bank_index * DCacheBanks + way_index) := data_banks(div_index)(bank_index)(way_index).io.r.en
+      }
+    }
+  }
+  XSPerfAccumulate("data_read_counter", PopCount(Cat(data_read_oh)))
 
   // read result: expose banked read result
   val read_result_delayed = RegNext(read_result)
@@ -641,7 +653,7 @@ class SramedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
   )
 
   (1 until LoadPipelineWidth).foreach(y => (0 until y).foreach(x =>
-    XSPerfAccumulate(s"data_array_fake_rr_bank_conflict_${x}_${y}", rr_bank_conflict(x)(y) && set_addrs(x)===set_addrs(y))
+    XSPerfAccumulate(s"data_array_fake_rr_bank_conflict_${x}_${y}", rr_bank_conflict(x)(y) && set_addrs(x)===set_addrs(y) && div_addrs(x) === div_addrs(y))
   ))
 
 }
@@ -821,6 +833,16 @@ class BankedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
     }
   }
 
+  val data_read_oh = WireInit(VecInit(Seq.fill(DCacheSetDiv)(0.U(XLEN.W))))
+  for (div_index <- 0 until DCacheSetDiv){
+    val temp = WireInit(VecInit(Seq.fill(DCacheBanks)(0.U(XLEN.W))))
+    for (bank_index <- 0 until DCacheBanks) {
+      temp(bank_index) := PopCount(Fill(DCacheWays, data_banks(div_index)(bank_index).io.r.en.asUInt))
+    }
+    data_read_oh(div_index) := temp.reduce(_ + _)
+  }
+  XSPerfAccumulate("data_read_counter", data_read_oh.foldLeft(0.U)(_ + _))
+
   val bank_result_delayed = RegNext(bank_result)
   (0 until LoadPipelineWidth).map(i => {
     val rr_read_fire = RegNext(RegNext(io.read(i).fire))
@@ -978,7 +1000,7 @@ class BankedDataArray(implicit p: Parameters) extends AbstractBankedDataArray {
   )
 
   (1 until LoadPipelineWidth).foreach(y => (0 until y).foreach(x =>
-    XSPerfAccumulate(s"data_array_fake_rr_bank_conflict_${x}_${y}", rr_bank_conflict(x)(y) && set_addrs(x) === set_addrs(y))
+    XSPerfAccumulate(s"data_array_fake_rr_bank_conflict_${x}_${y}", rr_bank_conflict(x)(y) && set_addrs(x) === set_addrs(y) && div_addrs(x) === div_addrs(y))
   ))
 
 }
\ No newline at end of file
diff --git a/src/main/scala/xiangshan/cache/dcache/loadpipe/LoadPipe.scala b/src/main/scala/xiangshan/cache/dcache/loadpipe/LoadPipe.scala
index fece7ef50d0..00ad02fa278 100644
--- a/src/main/scala/xiangshan/cache/dcache/loadpipe/LoadPipe.scala
+++ b/src/main/scala/xiangshan/cache/dcache/loadpipe/LoadPipe.scala
@@ -21,14 +21,15 @@ import chisel3._
 import chisel3.util._
 import freechips.rocketchip.tilelink.ClientMetadata
 import utils.{HasPerfEvents, XSDebug, XSPerfAccumulate}
-import utility.ParallelPriorityMux
+import utility.{ParallelPriorityMux, OneHot}
 import xiangshan.L1CacheErrorInfo
-import xiangshan.cache.dcache.{DCacheWPU, IdealWPU}
+import xiangshan.cache.wpu._
 
 class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPerfEvents {
   val io = IO(new DCacheBundle {
     // incoming requests
     val lsu = Flipped(new DCacheLoadIO)
+    val dwpu = Flipped(new DwpuBaseIO(nWays = nWays, nPorts = 1))
     val load128Req = Input(Bool())
     // req got nacked in stage 0?
     val nack      = Input(Bool())
@@ -40,6 +41,7 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
 
     val tag_read = DecoupledIO(new TagReadReq)
     val tag_resp = Input(Vec(nWays, UInt(encTagBits.W)))
+    val vtag_update = Flipped(DecoupledIO(new TagWriteReq))
 
     val banked_data_read = DecoupledIO(new L1BankedDataReadReqWithMask)
     val is128Req = Output(Bool())
@@ -80,28 +82,17 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   val not_nacked_ready = io.meta_read.ready && io.tag_read.ready && s1_ready
   val nacked_ready     = true.B
 
-  // ready can wait for valid
-  io.lsu.req.ready := (!io.nack && not_nacked_ready) || (io.nack && nacked_ready)
-  io.meta_read.valid := io.lsu.req.fire() && !io.nack
-  io.tag_read.valid := io.lsu.req.fire() && !io.nack
-
-  val meta_read = io.meta_read.bits
-  val tag_read = io.tag_read.bits
-
-  // Tag read for new requests
-  meta_read.idx := get_idx(io.lsu.req.bits.vaddr)
-  meta_read.way_en := ~0.U(nWays.W)
-  // meta_read.tag := DontCare
-
-  tag_read.idx := get_idx(io.lsu.req.bits.vaddr)
-  tag_read.way_en := ~0.U(nWays.W)
-
   // Pipeline
   // --------------------------------------------------------------------------------
   // stage 0
   // --------------------------------------------------------------------------------
   // read tag
 
+  // ready can wait for valid
+  io.lsu.req.ready := (!io.nack && not_nacked_ready) || (io.nack && nacked_ready)
+  io.meta_read.valid := io.lsu.req.fire() && !io.nack
+  io.tag_read.valid := io.lsu.req.fire() && !io.nack
+  
   val s0_valid = io.lsu.req.fire()
   val s0_req = io.lsu.req.bits
   val s0_fire = s0_valid && s1_ready
@@ -114,6 +105,30 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   assert(RegNext(!(s0_valid && (s0_req.cmd =/= MemoryOpConstants.M_XRD && s0_req.cmd =/= MemoryOpConstants.M_PFR && s0_req.cmd =/= MemoryOpConstants.M_PFW))), "LoadPipe only accepts load req / softprefetch read or write!")
   dump_pipeline_reqs("LoadPipe s0", s0_valid, s0_req)
 
+  // wpu
+  // val dwpu = Module(new DCacheWpuWrapper)
+  // req in s0
+  if(dwpuParam.enWPU){
+    io.dwpu.req(0).bits.vaddr := s0_vaddr
+    io.dwpu.req(0).bits.replayCarry := s0_replayCarry
+    io.dwpu.req(0).valid := s0_valid
+  }else{
+    io.dwpu.req(0).valid := false.B
+    io.dwpu.req(0).bits := DontCare
+  }
+
+
+  val meta_read = io.meta_read.bits
+  val tag_read = io.tag_read.bits
+
+  // Tag read for new requests
+  meta_read.idx := get_idx(io.lsu.req.bits.vaddr)
+  meta_read.way_en := ~0.U(nWays.W)
+  // meta_read.tag := DontCare
+
+  tag_read.idx := get_idx(io.lsu.req.bits.vaddr)
+  tag_read.way_en := ~0.U(nWays.W)
+
   // --------------------------------------------------------------------------------
   // stage 1
   // --------------------------------------------------------------------------------
@@ -143,46 +158,57 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   val tag_resp = io.tag_resp.map(r => r(tagBits - 1, 0))
   def wayMap[T <: Data](f: Int => T) = VecInit((0 until nWays).map(f))
 
-  // dcache side tag match
-  /* // just ideal situation
-  val idealWPU = Module(new IdealWPU)
-  val s1_vaddr_dup_dc = Wire(UInt(PAddrBits.W))
-  s1_vaddr_dup_dc := RegEnable(s0_req.addr, s0_fire)
-  idealWPU.io.req.bits.vaddr := s1_vaddr_dup_dc
-  idealWPU.io.req.valid := true.B
-  idealWPU.io.idealIf.s1_tag_resp := tag_resp
-  idealWPU.io.idealIf.s1_meta_resp := meta_resp
-  idealWPU.io.idealIf.s1_real_tag := get_tag(s1_paddr_dup_dcache)
-  */
-  // real wpu
-  val wpu = Module(new DCacheWPU)
-  // req in s0
-  wpu.io.req.bits.vaddr := s0_vaddr
-  wpu.io.req.bits.replayCarry := s0_replayCarry
-  wpu.io.req.valid := s0_valid
-  // check in s1
-  wpu.io.check.bits.s1_tag_resp := tag_resp
-  wpu.io.check.bits.s1_meta_resp := meta_resp
-  wpu.io.check.bits.s1_real_tag := get_tag(s1_paddr_dup_dcache)
-  wpu.io.check.valid := s1_valid
-  // correct in s2
-  val s2_wpu_pred_fail = wpu.io.s2_pred_fail
-  val s2_real_way_en = wpu.io.s2_real_way_en
-
   // resp in s1
-  val s1_tag_match_way_dup_dc = Wire(UInt(nWays.W))
-  val s1_tag_match_way_dup_lsu = Wire(UInt(nWays.W))
-  when (wpu.io.resp.valid){
-    s1_tag_match_way_dup_dc := wpu.io.resp.bits.predict_way_en
-    s1_tag_match_way_dup_lsu := wpu.io.resp.bits.predict_way_en
-  }.otherwise {
-    val s1_tag_eq_way_dup_dc = wayMap((w: Int) => tag_resp(w) === (get_tag(s1_paddr_dup_dcache))).asUInt
-    s1_tag_match_way_dup_dc := wayMap((w: Int) => s1_tag_eq_way_dup_dc(w) && meta_resp(w).coh.isValid()).asUInt
-
-    // lsu side tag match
-    val s1_tag_eq_way_dup_lsu = wayMap((w: Int) => tag_resp(w) === (get_tag(s1_paddr_dup_lsu))).asUInt
-    s1_tag_match_way_dup_lsu := wayMap((w: Int) => s1_tag_eq_way_dup_lsu(w) && meta_resp(w).coh.isValid()).asUInt
+  val s1_tag_match_way_dup_dc = wayMap((w: Int) => tag_resp(w) === get_tag(s1_paddr_dup_dcache) && meta_resp(w).coh.isValid()).asUInt
+  val s1_tag_match_way_dup_lsu = wayMap((w: Int) => tag_resp(w) === get_tag(s1_paddr_dup_lsu) && meta_resp(w).coh.isValid()).asUInt
+  val s1_wpu_pred_valid = RegEnable(io.dwpu.resp(0).valid, s0_fire)
+  val s1_wpu_pred_way_en = RegEnable(io.dwpu.resp(0).bits.s0_pred_way_en, s0_fire)
+
+  // lookup update
+  io.dwpu.lookup_upd(0).valid := s1_valid
+  io.dwpu.lookup_upd(0).bits.vaddr := s1_vaddr
+  io.dwpu.lookup_upd(0).bits.s1_real_way_en := s1_tag_match_way_dup_dc
+  io.dwpu.lookup_upd(0).bits.s1_pred_way_en := s1_wpu_pred_way_en
+  // replace / tag write
+  io.vtag_update.ready := true.B
+  // dwpu.io.tagwrite_upd.valid := io.vtag_update.valid
+  // dwpu.io.tagwrite_upd.bits.vaddr := io.vtag_update.bits.vaddr
+  // dwpu.io.tagwrite_upd.bits.s1_real_way_en := io.vtag_update.bits.way_en
+
+  val s1_direct_map_way_num = get_direct_map_way(s1_req.vaddr)
+  if(dwpuParam.enCfPred || !env.FPGAPlatform){
+    /* method1: record the pc */
+    // if (!env.FPGAPlatform){
+    //    io.dwpu.cfpred(0).s0_vaddr := io.lsu.s0_pc
+    //    io.dwpu.cfpred(0).s1_vaddr := io.lsu.s1_pc
+    // }
+
+    /* method2: record the vaddr */
+    io.dwpu.cfpred(0).s0_vaddr := s0_vaddr
+    io.dwpu.cfpred(0).s1_vaddr := s1_vaddr
+    // whether direct_map_way miss with valid tag value
+    io.dwpu.cfpred(0).s1_dm_hit := wayMap((w: Int) => w.U === s1_direct_map_way_num && tag_resp(w) === get_tag(s1_paddr_dup_lsu) && meta_resp(w).coh.isValid()).asUInt.orR
+  }else{
+    io.dwpu.cfpred(0) := DontCare
   }
+
+  val s1_pred_tag_match_way_dup_dc = Wire(UInt(nWays.W))
+  val s1_wpu_pred_fail = Wire(Bool())
+  val s1_wpu_pred_fail_and_real_hit = Wire(Bool())
+  if (dwpuParam.enWPU) {
+    when(s1_wpu_pred_valid) {
+      s1_pred_tag_match_way_dup_dc := s1_wpu_pred_way_en
+    }.otherwise {
+      s1_pred_tag_match_way_dup_dc := s1_tag_match_way_dup_dc
+    }
+    s1_wpu_pred_fail := s1_valid && s1_tag_match_way_dup_dc =/= s1_pred_tag_match_way_dup_dc
+    s1_wpu_pred_fail_and_real_hit := s1_wpu_pred_fail && s1_tag_match_way_dup_dc.orR
+  } else {
+    s1_pred_tag_match_way_dup_dc := s1_tag_match_way_dup_dc
+    s1_wpu_pred_fail := false.B
+    s1_wpu_pred_fail_and_real_hit := false.B
+  }
+
   val s1_tag_match_dup_dc = s1_tag_match_way_dup_dc.orR
   val s1_tag_match_dup_lsu = s1_tag_match_way_dup_lsu.orR
   assert(RegNext(!s1_valid || PopCount(s1_tag_match_way_dup_dc) <= 1.U), "tag should not match with more than 1 way")
@@ -202,7 +228,7 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
 
   io.replace_way.set.valid := RegNext(s0_fire)
   io.replace_way.set.bits := get_idx(s1_vaddr)
-
+  io.replace_way.dmWay := get_direct_map_way(s1_vaddr)
   val s1_invalid_vec = wayMap(w => !meta_resp(w).coh.isValid())
   val s1_have_invalid_way = s1_invalid_vec.asUInt.orR
   val s1_invalid_way_en = ParallelPriorityMux(s1_invalid_vec.zipWithIndex.map(x => x._1 -> UIntToOH(x._2.U(nWays.W))))
@@ -223,7 +249,7 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   // data read
   io.banked_data_read.valid := s1_fire && !s1_nack
   io.banked_data_read.bits.addr := s1_vaddr
-  io.banked_data_read.bits.way_en := s1_tag_match_way_dup_dc
+  io.banked_data_read.bits.way_en := s1_pred_tag_match_way_dup_dc
   io.banked_data_read.bits.bankMask := s1_bank_oh
   io.is128Req := s1_load128Req
 
@@ -250,6 +276,12 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   val s2_vaddr = RegEnable(s1_vaddr, s1_fire)
   val s2_bank_oh = RegEnable(s1_bank_oh, s1_fire)
   val s2_bank_oh_dup_0 = RegEnable(s1_bank_oh, s1_fire)
+  val s2_wpu_pred_fail = RegEnable(s1_wpu_pred_fail, s1_fire)
+  val s2_real_way_en = RegEnable(s1_tag_match_way_dup_dc, s1_fire)
+  val s2_pred_way_en = RegEnable(s1_pred_tag_match_way_dup_dc, s1_fire)
+  val s2_dm_way_num = RegEnable(s1_direct_map_way_num, s1_fire)
+  val s2_wpu_pred_fail_and_real_hit = RegEnable(s1_wpu_pred_fail_and_real_hit, s1_fire)
+
   s2_ready := true.B
 
   val s2_fire = s2_valid
@@ -314,7 +346,7 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   val s2_can_send_miss_req = RegEnable(s1_will_send_miss_req, s1_fire)
 
   // send load miss to miss queue
-  io.miss_req.valid := s2_valid && s2_can_send_miss_req && !s2_wpu_pred_fail
+  io.miss_req.valid := s2_valid && s2_can_send_miss_req
   io.miss_req.bits := DontCare
   io.miss_req.bits.source := s2_instrtype
   io.miss_req.bits.cmd := s2_req.cmd
@@ -339,18 +371,13 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   // they can sit in load queue and wait for refill
   //
   // * report a miss if bank conflict is detected
-  val real_miss = Wire(Bool())
-  when (wpu.io.resp.valid){
-    real_miss := !s2_real_way_en.orR
-  }.otherwise{
-    real_miss := !s2_hit_dup_lsu
-  }
+  val real_miss = !s2_real_way_en.orR
   // io.debug_s2_cache_miss := real_miss
   resp.bits.miss := real_miss
   io.lsu.s2_first_hit := s2_req.isFirstIssue && s2_hit
   // load pipe need replay when there is a bank conflict or wpu predict fail
   resp.bits.replay := DontCare 
-  resp.bits.replayCarry.valid := resp.bits.miss
+  resp.bits.replayCarry.valid := (resp.bits.miss && (!io.miss_req.fire() || s2_nack)) || io.bank_conflict_slow || s2_wpu_pred_fail
   resp.bits.replayCarry.real_way_en := s2_real_way_en
   resp.bits.meta_prefetch := s2_hit_prefetch
   resp.bits.meta_access := s2_hit_access
@@ -358,8 +385,21 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   resp.bits.mshr_id := io.miss_resp.id
   resp.bits.handled := io.miss_req.fire && !io.miss_req.bits.cancel && io.miss_resp.handled
   resp.bits.debug_robIdx := s2_req.debug_robIdx
+  // debug info
+  io.lsu.s2_first_hit := s2_req.isFirstIssue && s2_hit
+  io.lsu.debug_s2_real_way_num := OneHot.OHToUIntStartOne(s2_real_way_en)
+  if(dwpuParam.enWPU) {
+    io.lsu.debug_s2_pred_way_num := OneHot.OHToUIntStartOne(s2_pred_way_en)
+  }else{
+    io.lsu.debug_s2_pred_way_num := 0.U
+  }
+  if(dwpuParam.enWPU && dwpuParam.enCfPred || !env.FPGAPlatform){
+    io.lsu.debug_s2_dm_way_num :=  s2_dm_way_num + 1.U
+  }else{
+    io.lsu.debug_s2_dm_way_num := 0.U
+  }
+
 
-  XSPerfAccumulate("wpu_pred_fail", s2_wpu_pred_fail && s2_valid)
   XSPerfAccumulate("dcache_read_bank_conflict", io.bank_conflict_slow && s2_valid)
   XSPerfAccumulate("dcache_read_from_prefetched_line", s2_valid && s2_hit_prefetch && !resp.bits.miss)
   XSPerfAccumulate("dcache_first_read_from_prefetched_line", s2_valid && s2_hit_prefetch && !resp.bits.miss && !s2_hit_access)
@@ -375,7 +415,7 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   io.lsu.debug_s1_hit_way := s1_tag_match_way_dup_dc
   io.lsu.s1_disable_fast_wakeup := io.disable_ld_fast_wakeup
   io.lsu.s2_bank_conflict := io.bank_conflict_slow
-  io.lsu.s2_wpu_pred_fail := s2_wpu_pred_fail 
+  io.lsu.s2_wpu_pred_fail := s2_wpu_pred_fail_and_real_hit 
   io.lsu.s2_mq_nack       := (resp.bits.miss && (!io.miss_req.fire() || s2_nack))
   assert(RegNext(s1_ready && s2_ready), "load pipeline should never be blocked")
 
@@ -482,9 +522,10 @@ class LoadPipe(id: Int)(implicit p: Parameters) extends DCacheModule with HasPer
   XSPerfAccumulate("load_s1_kill", s1_fire && io.lsu.s1_kill)
   XSPerfAccumulate("load_hit_way", s1_fire && s1_tag_match_dup_dc)
   XSPerfAccumulate("load_replay", io.lsu.resp.fire() && resp.bits.replay)
-  XSPerfAccumulate("load_replay_for_data_nack", io.lsu.resp.fire() && resp.bits.replay && s2_nack_data)
-  XSPerfAccumulate("load_replay_for_no_mshr", io.lsu.resp.fire() && resp.bits.replay && s2_nack_no_mshr)
-  XSPerfAccumulate("load_replay_for_conflict", io.lsu.resp.fire() && resp.bits.replay && io.bank_conflict_slow)
+  XSPerfAccumulate("load_replay_for_dcache_data_nack", io.lsu.resp.fire() && resp.bits.replay && s2_nack_data)
+  XSPerfAccumulate("load_replay_for_dcache_no_mshr", io.lsu.resp.fire() && resp.bits.replay && s2_nack_no_mshr)
+  XSPerfAccumulate("load_replay_for_dcache_conflict", io.lsu.resp.fire() && resp.bits.replay && io.bank_conflict_slow)
+  XSPerfAccumulate("load_replay_for_dcache_wpu_pred_fail", io.lsu.resp.fire() && resp.bits.replay && s2_wpu_pred_fail)
   XSPerfAccumulate("load_hit", io.lsu.resp.fire() && !real_miss)
   XSPerfAccumulate("load_miss", io.lsu.resp.fire() && real_miss)
   XSPerfAccumulate("load_succeed", io.lsu.resp.fire() && !resp.bits.miss && !resp.bits.replay)
diff --git a/src/main/scala/xiangshan/cache/dcache/mainpipe/MainPipe.scala b/src/main/scala/xiangshan/cache/dcache/mainpipe/MainPipe.scala
index f81b902e830..0b998b07f37 100644
--- a/src/main/scala/xiangshan/cache/dcache/mainpipe/MainPipe.scala
+++ b/src/main/scala/xiangshan/cache/dcache/mainpipe/MainPipe.scala
@@ -268,6 +268,7 @@ class MainPipe(implicit p: Parameters) extends DCacheModule with HasPerfEvents {
   val s1_valid_dup = RegInit(VecInit(Seq.fill(6)(false.B)))
   val s1_req_vaddr_dup_for_data_read = RegEnable(s0_req.vaddr, s0_fire)
   val s1_idx_dup_for_replace_way = RegEnable(get_idx(s0_req.vaddr), s0_fire)
+  val s1_dmWay_dup_for_replace_way = RegEnable(get_direct_map_way(s0_req.vaddr), s0_fire)
 
   val s1_valid_dup_for_status = RegInit(VecInit(Seq.fill(nDupStatus)(false.B)))
 
@@ -1529,6 +1530,7 @@ class MainPipe(implicit p: Parameters) extends DCacheModule with HasPerfEvents {
   io.tag_write.bits.idx := s3_idx_dup(4)
   io.tag_write.bits.way_en := s3_way_en_dup(2)
   io.tag_write.bits.tag := get_tag(s3_req_addr_dup(4))
+  io.tag_write.bits.vaddr := s3_req_vaddr_dup_for_data_write
 
   io.tag_write_intend := s3_req_miss_dup(7) && s3_valid_dup(11)
   XSPerfAccumulate("fake_tag_write_intend", io.tag_write_intend && !io.tag_write.valid)
@@ -1617,6 +1619,7 @@ class MainPipe(implicit p: Parameters) extends DCacheModule with HasPerfEvents {
 
   io.replace_way.set.valid := RegNext(s0_fire)
   io.replace_way.set.bits := s1_idx_dup_for_replace_way
+  io.replace_way.dmWay := s1_dmWay_dup_for_replace_way
 
   // TODO: consider block policy of a finer granularity
   io.status.s0_set.valid := req.valid
diff --git a/src/main/scala/xiangshan/cache/dcache/mainpipe/MissQueue.scala b/src/main/scala/xiangshan/cache/dcache/mainpipe/MissQueue.scala
index 077a3e47888..d1dfcfd77d8 100644
--- a/src/main/scala/xiangshan/cache/dcache/mainpipe/MissQueue.scala
+++ b/src/main/scala/xiangshan/cache/dcache/mainpipe/MissQueue.scala
@@ -630,6 +630,7 @@ class MissEntry(edge: TLEdgeOut)(implicit p: Parameters) extends DCacheModule {
   io.refill_pipe_req.valid := !s_refill && w_replace_resp && w_grantlast
   val refill = io.refill_pipe_req.bits
   refill.source := req.source
+  refill.vaddr := req.vaddr
   refill.addr := req.addr
   refill.way_en := req.way_en
   refill.wmask := Mux(
diff --git a/src/main/scala/xiangshan/cache/dcache/mainpipe/RefillPipe.scala b/src/main/scala/xiangshan/cache/dcache/mainpipe/RefillPipe.scala
index 2968674c5b3..42526b5d9df 100644
--- a/src/main/scala/xiangshan/cache/dcache/mainpipe/RefillPipe.scala
+++ b/src/main/scala/xiangshan/cache/dcache/mainpipe/RefillPipe.scala
@@ -22,6 +22,7 @@ import chisel3.util._
 
 class RefillPipeReqCtrl(implicit p: Parameters) extends DCacheBundle {
   val source = UInt(sourceTypeWidth.W)
+  val vaddr = UInt(VAddrBits.W)
   val addr = UInt(PAddrBits.W)
   val way_en = UInt(DCacheWays.W)
   val alias = UInt(2.W) // TODO: parameterize
@@ -47,6 +48,7 @@ class RefillPipeReq(implicit p: Parameters) extends RefillPipeReqCtrl {
   def getCtrl = {
     val ctrl = Wire(new RefillPipeReqCtrl)
     ctrl.source := source
+    ctrl.vaddr := vaddr
     ctrl.addr := addr
     ctrl.way_en := way_en
     ctrl.alias := alias
@@ -135,6 +137,7 @@ class RefillPipe(implicit p: Parameters) extends DCacheModule {
   io.tag_write.bits.idx := req_dup_for_tag_w.idx
   io.tag_write.bits.way_en := req_dup_for_tag_w.way_en
   io.tag_write.bits.tag := tag
+  io.tag_write.bits.vaddr := refill_w_req.vaddr
 
   io.store_resp.valid := refill_w_valid && refill_w_req.source === STORE_SOURCE.U
   io.store_resp.bits := DontCare
diff --git a/src/main/scala/xiangshan/cache/dcache/meta/TagArray.scala b/src/main/scala/xiangshan/cache/dcache/meta/TagArray.scala
index a5f5ceb1d1c..affb86c35d7 100644
--- a/src/main/scala/xiangshan/cache/dcache/meta/TagArray.scala
+++ b/src/main/scala/xiangshan/cache/dcache/meta/TagArray.scala
@@ -20,6 +20,7 @@ import chipsalliance.rocketchip.config.Parameters
 import chisel3._
 import chisel3.util._
 import utility.SRAMTemplate
+import utils.XSPerfAccumulate
 import xiangshan.cache.CacheInstrucion._
 
 class TagReadReq(implicit p: Parameters) extends DCacheBundle {
@@ -28,6 +29,7 @@ class TagReadReq(implicit p: Parameters) extends DCacheBundle {
 }
 
 class TagWriteReq(implicit p: Parameters) extends TagReadReq {
+  val vaddr = UInt(vtagBits.W)
   val tag = UInt(tagBits.W)
 }
 
@@ -88,6 +90,7 @@ class TagArray(implicit p: Parameters) extends DCacheModule {
   tag_array.io.r.req.valid := ren
   tag_array.io.r.req.bits.apply(setIdx = io.read.bits.idx)
   io.resp := tag_array.io.r.resp.data
+  XSPerfAccumulate("part_tag_read_counter", tag_array.io.r.req.valid)
 
   val ecc_ren = io.ecc_read.fire()
   ecc_array.io.r.req.valid := ecc_ren
@@ -118,6 +121,7 @@ class DuplicatedTagArray(readPorts: Int)(implicit p: Parameters) extends DCacheM
     encTag(encTagBits - 1, tagBits)
   }
 
+  val tag_read_oh = WireInit(VecInit(Seq.fill(readPorts)(0.U(XLEN.W))))
   for (i <- 0 until readPorts) {
     // normal read / write
     array(i).io.write.valid := io.write.valid
@@ -136,7 +140,9 @@ class DuplicatedTagArray(readPorts: Int)(implicit p: Parameters) extends DCacheM
 //    array(i).io.ecc_write.valid := false.B
 //    array(i).io.ecc_write.bits := DontCare
     io.read(i).ready := array(i).io.read.ready && array(i).io.ecc_read.ready
+    tag_read_oh(i) := PopCount(array(i).io.read.fire)
   }
+  XSPerfAccumulate("tag_read_counter", tag_read_oh.reduce(_ + _))
   io.write.ready := true.B
 
   require(nWays <= 32)
diff --git a/src/main/scala/xiangshan/cache/wpu/VictimList.scala b/src/main/scala/xiangshan/cache/wpu/VictimList.scala
new file mode 100644
index 00000000000..2085434818d
--- /dev/null
+++ b/src/main/scala/xiangshan/cache/wpu/VictimList.scala
@@ -0,0 +1,74 @@
+package xiangshan.cache.wpu
+
+import chipsalliance.rocketchip.config.Parameters
+import chisel3._
+import chisel3.util.{Fill, log2Up}
+import xiangshan._
+import xiangshan.cache.HasDCacheParameters
+
+case class VictimList(nSets: Int, width: Int = 2) {
+  val victim_vec = RegInit(VecInit(Seq.fill(nSets)(0.U(width.W))))
+
+  // replace to search
+  def replace(set: UInt) = {
+    when(victim_vec(set) =/= Fill(width, 1.U)) {
+      victim_vec(set) := victim_vec(set) + 1.U
+    }
+  }
+
+  def whether_sa(set:UInt) = victim_vec(set)(width-1)
+}
+
+trait WayConflictPredictParameters extends HasDCacheParameters {
+  val WCPSize = DCacheSets
+  val IdxBits = log2Up(WCPSize)
+  val CounterSize = 2
+  val PCOffBits = 2
+  def get_pc_idx(pc: UInt) = { pc(IdxBits+PCOffBits, PCOffBits)}
+  def get_addr_idx(addr: UInt) = { addr(IdxBits+DCacheSetOffset,DCacheSetOffset)}
+}
+
+abstract class WayConflictPredictorBundle(implicit P: Parameters) extends XSBundle with WayConflictPredictParameters
+abstract class WayConflictPredictorModule(implicit P: Parameters) extends XSModule with WayConflictPredictParameters
+
+class WayConflictPredIO (implicit p: Parameters) extends WayConflictPredictorBundle {
+  val en = Input(Bool())
+  val vaddr = Input(UInt(VAddrBits.W))
+  val way_conflict = Output(Bool())
+}
+
+class WayConflictUpdIO (implicit p: Parameters) extends WayConflictPredictorBundle {
+  val en = Input(Bool())
+  val vaddr = Input(UInt(VAddrBits.W))
+  val dm_hit = Input(Bool())
+  val sa_hit = Input(Bool())
+}
+
+class WayConflictPredictor (nPorts: Int) (implicit p: Parameters) extends WayConflictPredictorModule{
+  val io = IO(new Bundle() {
+    val pred = Vec(nPorts, new WayConflictPredIO)
+    val update = Vec(nPorts, new WayConflictUpdIO)
+  })
+  val PredTable = RegInit(VecInit(Seq.fill(WCPSize)(0.U(CounterSize.W))))
+
+  for (i <- 0 until nPorts){
+    io.pred(i).way_conflict := io.pred(i).en & PredTable(get_addr_idx(io.pred(i).vaddr))(CounterSize-1)
+    // saturation counter
+    when(io.update(i).en && io.update(i).sa_hit) {
+      when(PredTable(get_addr_idx(io.update(i).vaddr)) === Fill(CounterSize, 1.U)) {
+        PredTable(get_addr_idx(io.update(i).vaddr)) := PredTable(get_addr_idx(io.update(i).vaddr))
+      }.otherwise {
+        PredTable(get_addr_idx(io.update(i).vaddr)) := PredTable(get_addr_idx(io.update(i).vaddr)) + 1.U
+      }
+    }.elsewhen(io.update(i).en && io.update(i).dm_hit) {
+      when(PredTable(get_addr_idx(io.update(i).vaddr)) === Fill(CounterSize, 0.U)) {
+        PredTable(get_addr_idx(io.update(i).vaddr)) := PredTable(get_addr_idx(io.update(i).vaddr))
+      }.otherwise {
+        PredTable(get_addr_idx(io.update(i).vaddr)) := PredTable(get_addr_idx(io.update(i).vaddr)) - 1.U
+      }
+    }.otherwise {
+      PredTable(get_addr_idx(io.update(i).vaddr)) := PredTable(get_addr_idx(io.update(i).vaddr))
+    }
+  }
+
+}
\ No newline at end of file
diff --git a/src/main/scala/xiangshan/cache/wpu/WPU.scala b/src/main/scala/xiangshan/cache/wpu/WPU.scala
new file mode 100644
index 00000000000..16fe37aff60
--- /dev/null
+++ b/src/main/scala/xiangshan/cache/wpu/WPU.scala
@@ -0,0 +1,231 @@
+package xiangshan.cache.wpu
+
+import chipsalliance.rocketchip.config.{Field, Parameters}
+import chisel3._
+import chisel3.util._
+import utils.XSPerfAccumulate
+import xiangshan.cache.{HasL1CacheParameters, L1CacheParameters}
+import xiangshan.{XSBundle, XSModule}
+
+/*
+// TODO: need to learn the specific grammar
+abstract class WPUBaseModule[T <: Data](implicit P: Parameters) extends XSModule with HasWPUParameters{
+  def apply[T <: Data]
+  def pred(vaddr: UInt, en: Bool) : T
+  def update(vaddr: UInt, data: T ,en: Bool)
+}
+*/
+
+case object WPUParamsKey extends Field[WPUParameters]
+case class WPUParameters
+(
+  enWPU: Boolean = true,
+  algoName: String = "mru",
+  enCfPred: Boolean = false,
+  isICache: Boolean = false,
+  // how to impelement a extend inlcude hasL1Cache and L2 Cache
+)
+
+trait HasWPUParameters extends HasL1CacheParameters{
+  def AlgoWPUMap(wpuParam: WPUParameters, nPorts: Int): BaseWPU = {
+    wpuParam.algoName.toLowerCase match {
+      case "mru" => Module(new MruWPU(wpuParam, nPorts))
+      case "mmru" => Module(new MmruWPU(wpuParam, nPorts))
+      case "utag" => Module(new UtagWPU(wpuParam, nPorts))
+      case t => throw new IllegalArgumentException(s"unknown WPU Algorithm $t")
+    }
+  }
+}
+
+abstract class BaseWPUBundle(implicit P: Parameters) extends XSBundle
+abstract class WPUModule(implicit P: Parameters) extends XSModule with HasWPUParameters
+
+class BaseWpuUpdateBundle(nWays: Int)(implicit p: Parameters) extends BaseWPUBundle{
+  val en = Bool()
+  val vaddr = UInt(VAddrBits.W)
+  val way_en = UInt(nWays.W)
+}
+
+class LookupWpuUpdateBundle(nWays: Int)(implicit p: Parameters) extends BaseWpuUpdateBundle(nWays){
+  val pred_way_en = UInt(nWays.W)
+}
+
+class BaseWpuPredictIO(nWays: Int)(implicit p: Parameters) extends BaseWPUBundle{
+  val en = Input(Bool())
+  val vaddr = Input(UInt(VAddrBits.W))
+  val way_en = Output(UInt(nWays.W))
+}
+
+class WPUBaseIO(portNum: Int, nWays: Int)(implicit p:Parameters) extends BaseWPUBundle {
+  val predVec = Vec(portNum, new BaseWpuPredictIO(nWays))
+  val updLookup = Input(Vec(portNum, new LookupWpuUpdateBundle(nWays)))
+  val updReplaycarry = Input(Vec(portNum, new BaseWpuUpdateBundle(nWays)))
+  val updTagwrite = Input(Vec(portNum, new BaseWpuUpdateBundle(nWays)))
+}
+
+abstract class BaseWPU(wpuParam: WPUParameters, nPorts: Int)(implicit p:Parameters) extends WPUModule {
+  val cacheParams: L1CacheParameters = if (wpuParam.isICache) icacheParameters else dcacheParameters
+
+  val setSize = nSets
+  val nTagIdx = nWays
+  // auxiliary 1 bit is used to judge whether cache miss
+  val auxWayBits = wayBits + 1
+  val TagIdxBits = log2Up(nTagIdx)
+  val utagBits = 8
+
+  val io = IO(new WPUBaseIO(nPorts, nWays))
+
+  def get_wpu_idx(addr: UInt): UInt = {
+    addr(untagBits - 1, blockOffBits)
+  }
+}
+
+class MruWPU(wpuParam: WPUParameters, nPorts: Int)(implicit p:Parameters) extends BaseWPU(wpuParam, nPorts){
+  println("  WpuType: MruWPU")
+  val predict_regs = RegInit(VecInit(Seq.fill(setSize)(0.U(wayBits.W))))
+
+  def write(upd: BaseWpuUpdateBundle): Unit = {
+    when(upd.en) {
+      val upd_setIdx = get_wpu_idx(upd.vaddr)
+      predict_regs(upd_setIdx) := OHToUInt(upd.way_en)
+    }
+  }
+
+  def predict(pred: BaseWpuPredictIO): Unit = {
+    val predSetIdx = get_wpu_idx(pred.vaddr)
+    when(pred.en) {
+      pred.way_en := UIntToOH(predict_regs(predSetIdx))
+    }.otherwise {
+      pred.way_en := 0.U(nWays.W)
+    }
+  }
+
+  for(i <- 0 until nPorts){
+    predict(io.predVec(i))
+    write(io.updLookup(i))
+    write(io.updReplaycarry(i))
+    write(io.updTagwrite(i))
+  }
+
+}
+
+class MmruWPU(wpuParam: WPUParameters, nPorts: Int)(implicit p:Parameters) extends BaseWPU(wpuParam, nPorts){
+  println("  WpuType: MmruWPU")
+  val predict_regs = RegInit(VecInit(Seq.fill(setSize)(VecInit(Seq.fill(nTagIdx)(0.U(auxWayBits.W))))))
+
+  def write(upd: BaseWpuUpdateBundle): Unit = {
+    when(upd.en) {
+      val updSetIdx = get_wpu_idx(upd.vaddr)
+      val updTagIdx = get_vir_tag(upd.vaddr)
+      predict_regs(updSetIdx)(updTagIdx) := OHToUInt(upd.way_en)
+    }
+  }
+
+  def predict(pred: BaseWpuPredictIO): Unit = {
+    val predSetIdx = get_wpu_idx(pred.vaddr)
+    val predTagIdx = get_vir_tag(pred.vaddr)
+    when(pred.en) {
+      //UIntToOH(8.U(4.W))=100000000.U(16.W)=00000000.U(8.W)
+      //UIntToOH(8.U(4.W), 8)=00000001.U(8.W)
+      pred.way_en := UIntToOH(predict_regs(predSetIdx)(predTagIdx))
+    }.otherwise {
+      pred.way_en := 0.U(nWays.W)
+    }
+  }
+
+  for(i <- 0 until nPorts){
+    predict(io.predVec(i))
+    write(io.updLookup(i))
+    write(io.updReplaycarry(i))
+    write(io.updTagwrite(i))
+  }
+
+}
+
+class UtagWPU(wpuParam: WPUParameters, nPorts: Int)(implicit p:Parameters) extends BaseWPU(wpuParam, nPorts){
+  println("  WpuType: UtagWPU")
+  val utag_regs = RegInit(VecInit(Seq.fill(setSize)(VecInit(Seq.fill(nWays)(0.U(utagBits.W))))))
+  val valid_regs = RegInit(VecInit(Seq.fill(setSize)(VecInit(Seq.fill(nWays)(false.B)))))
+
+  def get_hash_utag(addr: UInt): UInt = {
+    val utagQuotient = vtagBits / utagBits
+    val utagRemainder = vtagBits % utagBits
+    val vtag = get_vir_tag(addr)
+
+    /* old */
+    vtag(utagBits * 2 - 1, utagBits) ^ vtag(utagBits - 1, 0)
+    
+    /* new */
+    // val tmp = vtag(utagQuotient * utagBits - 1, 0).asTypeOf(Vec(utagQuotient, UInt(utagBits.W)))
+    // val res1 = tmp.reduce(_ ^ _)
+    // val res2 = Wire(UInt(utagRemainder.W))
+    // if(utagRemainder!=0){
+    //   res2 := res1(utagRemainder - 1, 0) ^ vtag(vtagBits - 1, utagBits * utagQuotient)
+    //   Cat(res1(utagBits - 1, utagRemainder), res2)
+    // }else{
+    //   res1
+    // }
+  }
+
+  def write_utag(upd: BaseWpuUpdateBundle): Unit = {
+    when(upd.en){
+      val upd_setIdx = get_wpu_idx(upd.vaddr)
+      val upd_utag = get_hash_utag(upd.vaddr)
+      val upd_way = OHToUInt(upd.way_en)
+      utag_regs(upd_setIdx)(upd_way) := upd_utag
+      valid_regs(upd_setIdx)(upd_way) := true.B
+    }
+  }
+
+  def unvalid_utag(upd: LookupWpuUpdateBundle): Unit = {
+    when(upd.en){
+      val upd_setIdx = get_wpu_idx(upd.vaddr)
+      val upd_way = OHToUInt(upd.pred_way_en)
+      valid_regs(upd_setIdx)(upd_way) := false.B
+    }
+  }
+
+  def predict(pred: BaseWpuPredictIO): Unit = {
+    val req_setIdx = get_wpu_idx(pred.vaddr)
+    val req_utag = get_hash_utag(pred.vaddr)
+    val pred_way_en = Wire(UInt(nWays.W))
+    when(pred.en) {
+      pred_way_en := VecInit((0 until nWays).map(i =>
+        req_utag === utag_regs(req_setIdx)(i) && valid_regs(req_setIdx)(i)
+      )).asUInt
+    }.otherwise {
+      pred_way_en := 0.U(nWays.W)
+    }
+    // avoid hash conflict
+    pred.way_en := UIntToOH(OHToUInt(pred_way_en))
+  }
+
+  val hash_conflict = Wire(Vec(nPorts, Bool()))
+  for(i <- 0 until nPorts){
+    predict(io.predVec(i))
+    val real_way_en = io.updLookup(i).way_en
+    val pred_way_en = io.updLookup(i).pred_way_en
+    val pred_miss = io.updLookup(i).en && !pred_way_en.orR
+    val real_miss = io.updLookup(i).en && !real_way_en.orR
+    val way_match = io.updLookup(i).en && pred_way_en === real_way_en
+
+    hash_conflict(i) := !pred_miss && !way_match
+      // look up: vtag miss but tag hit
+    when(pred_miss && !real_miss) {
+      write_utag(io.updLookup(i))
+    }
+    // look up: vtag hit but other tag hit ==> unvalid pred way; write real way
+    when(!pred_miss && !way_match) {
+      unvalid_utag(io.updLookup(i))
+    }
+    when(!pred_miss && !real_miss && !way_match) {
+      write_utag(io.updLookup(i))
+    }
+    // replay carry
+    write_utag(io.updReplaycarry(i))
+    // tag write
+    write_utag(io.updTagwrite(i))
+  }
+
+  XSPerfAccumulate("utag_hash_conflict", PopCount(hash_conflict))
+}
\ No newline at end of file
diff --git a/src/main/scala/xiangshan/cache/wpu/WPUWrapper.scala b/src/main/scala/xiangshan/cache/wpu/WPUWrapper.scala
new file mode 100644
index 00000000000..02c82ded79b
--- /dev/null
+++ b/src/main/scala/xiangshan/cache/wpu/WPUWrapper.scala
@@ -0,0 +1,257 @@
+package xiangshan.cache.wpu
+
+import chipsalliance.rocketchip.config.Parameters
+import chisel3._
+import chisel3.util._
+import utils.XSPerfAccumulate
+import xiangshan._
+import xiangshan.cache.{DCacheModule, HasDCacheParameters}
+import xiangshan.frontend.icache.HasICacheParameters
+
+class ReplayCarry(nWays: Int)(implicit p: Parameters) extends XSBundle {
+  val real_way_en = UInt(nWays.W)
+  val valid = Bool()
+}
+
+object ReplayCarry{
+  def apply(nWays: Int, rwe: UInt = 0.U, v: Bool = false.B)(implicit p: Parameters): ReplayCarry = {
+    val rcry = Wire(new ReplayCarry(nWays))
+    rcry.real_way_en := rwe
+    rcry.valid := v
+    rcry
+  }
+
+  def init(nWays: Int)(implicit p: Parameters): ReplayCarry = {
+    val rcry = Wire(new ReplayCarry(nWays))
+    rcry.real_way_en := 0.U
+    rcry.valid := false.B
+    rcry
+  }
+}
+
+class WPUBaseReq(implicit p: Parameters) extends BaseWPUBundle{
+  val vaddr = UInt(VAddrBits.W)
+}
+
+class WPUReplayedReq(nWays: Int)(implicit p: Parameters) extends WPUBaseReq {
+  val replayCarry = new ReplayCarry(nWays)
+}
+
+class WPUResp(nWays:Int)(implicit p:Parameters) extends BaseWPUBundle{
+  val s0_pred_way_en = UInt(nWays.W)
+}
+
+class WPUUpdate(nWays:Int)(implicit p:Parameters) extends BaseWPUBundle{
+  val vaddr = UInt(VAddrBits.W)
+  val s1_real_way_en = UInt(nWays.W)
+}
+
+class WPUUpdateLookup(nWays:Int)(implicit p:Parameters) extends WPUUpdate(nWays){
+  val s1_pred_way_en = UInt(nWays.W)
+}
+
+class ConflictPredictIO(nWays:Int)(implicit p:Parameters) extends BaseWPUBundle{
+  // pred
+  val s0_vaddr = Input(UInt(VAddrBits.W))
+  // update
+  val s1_vaddr = Input(UInt(VAddrBits.W))
+  val s1_dm_hit = Input(Bool())
+}
+
+class IwpuBaseIO(nWays:Int, nPorts: Int)(implicit p:Parameters) extends BaseWPUBundle{
+  val req = Vec(nPorts, Flipped(Decoupled(new WPUBaseReq)))
+  val resp = Vec(nPorts, ValidIO(new WPUResp(nWays)))
+  val lookup_upd = Vec(nPorts, Flipped(ValidIO(new WPUUpdateLookup(nWays))))
+}
+
+class IwpuIO(nWays:Int, nPorts: Int)(implicit p:Parameters) extends IwpuBaseIO(nWays, nPorts){
+  val tagwrite_upd = Flipped(ValidIO(new WPUUpdate(nWays)))
+}
+
+class DwpuBaseIO(nWays:Int, nPorts: Int)(implicit p:Parameters) extends BaseWPUBundle{
+  val req = Vec(nPorts, Flipped(Decoupled(new WPUReplayedReq(nWays))))
+  val resp = Vec(nPorts, ValidIO(new WPUResp(nWays)))
+  val lookup_upd = Vec(nPorts, Flipped(ValidIO(new WPUUpdateLookup(nWays))))
+  val cfpred = Vec(nPorts, new ConflictPredictIO(nWays))
+}
+
+class DwpuIO(nWays:Int, nPorts:Int)(implicit p:Parameters) extends DwpuBaseIO(nWays, nPorts){
+  val tagwrite_upd = Flipped(ValidIO(new WPUUpdate(nWays)))
+}
+
+class DCacheWpuWrapper (nPorts: Int = 1) (implicit p:Parameters) extends DCacheModule with HasWPUParameters  {
+  val wpu = AlgoWPUMap(dwpuParam, nPorts)
+  val wayConflictPredictor = Module(new WayConflictPredictor(nPorts))
+  val io = IO(new DwpuIO(nWays, nPorts))
+
+  /** pred */
+  val s0_dmSel = Wire(Vec(nPorts, Bool()))
+  val s0_pred_way_conflict = Wire(Vec(nPorts, Bool()))
+  val s0_pred_way_en = Wire(Vec(nPorts, UInt(nWays.W)))
+  val s1_lookup_valid = Wire(Vec(nPorts, Bool()))
+  val s1_dmSel = Wire(Vec(nPorts, Bool()))
+  val s1_pred_way_en = Wire(Vec(nPorts, UInt(nWays.W)))
+  val s1_pred_fail = Wire(Vec(nPorts, Bool()))
+  val s1_hit = Wire(Vec(nPorts, Bool()))
+
+  for(i <- 0 until nPorts){
+    wayConflictPredictor.io.pred(i).en := io.req(i).valid
+    wayConflictPredictor.io.pred(i).vaddr := io.cfpred(i).s0_vaddr
+    s0_pred_way_conflict(i) := wayConflictPredictor.io.pred(i).way_conflict
+
+    s0_dmSel(i) := false.B
+    wpu.io.predVec(i).en := io.req(i).valid
+    wpu.io.predVec(i).vaddr := io.req(i).bits.vaddr
+    when(io.req(i).bits.replayCarry.valid) {
+      // replay carry
+      s0_pred_way_en(i) := io.req(i).bits.replayCarry.real_way_en
+    }.otherwise {
+      // way prediction
+      s0_pred_way_en(i) := wpu.io.predVec(i).way_en
+
+      if (dwpuParam.enCfPred) {
+        // selective direct mapping
+        when(!s0_pred_way_conflict(i)) {
+          s0_pred_way_en(i) := UIntToOH(get_direct_map_way(io.req(i).bits.vaddr))
+          s0_dmSel(i) := true.B
+        }
+      }
+    }
+
+    /** check and update in s1 */
+    s1_lookup_valid(i) := io.lookup_upd(i).valid
+    s1_dmSel(i) := RegNext(s0_dmSel(i))
+    s1_pred_way_en(i) := io.lookup_upd(i).bits.s1_pred_way_en
+    s1_pred_fail(i) := io.lookup_upd(i).valid && s1_pred_way_en(i) =/= io.lookup_upd(i).bits.s1_real_way_en
+    s1_hit(i) := !s1_pred_fail(i) && s1_pred_way_en(i).orR
+
+    val s0_replay_upd = Wire(new BaseWpuUpdateBundle(nWays))
+    s0_replay_upd.en := io.req(i).valid && io.req(i).bits.replayCarry.valid
+    s0_replay_upd.vaddr := io.req(i).bits.vaddr
+    s0_replay_upd.way_en := io.req(i).bits.replayCarry.real_way_en
+    val s1_replay_upd = RegNext(s0_replay_upd)
+
+    wayConflictPredictor.io.update(i).en := io.lookup_upd(i).valid
+    wayConflictPredictor.io.update(i).vaddr := io.cfpred(i).s1_vaddr
+    wayConflictPredictor.io.update(i).dm_hit := s1_dmSel(i) && io.cfpred(i).s1_dm_hit
+    wayConflictPredictor.io.update(i).sa_hit := !s1_dmSel(i) && s1_hit(i)
+
+    // look up res
+    wpu.io.updLookup(i).en := io.lookup_upd(i).valid
+    wpu.io.updLookup(i).vaddr := io.lookup_upd(i).bits.vaddr
+    wpu.io.updLookup(i).way_en := io.lookup_upd(i).bits.s1_real_way_en
+    wpu.io.updLookup(i).pred_way_en := io.lookup_upd(i).bits.s1_pred_way_en
+
+    // which will update in look up pred fail
+    wpu.io.updReplaycarry(i) := s1_replay_upd
+
+    // replace / tag write
+    wpu.io.updTagwrite(i) := DontCare
+
+    /** predict and response in s0 */
+    io.req(i).ready := true.B
+    if (dwpuParam.enWPU) {
+      io.resp(i).valid := io.req(i).valid
+    } else {
+      io.resp(i).valid := false.B
+    }
+    io.resp(i).bits.s0_pred_way_en := s0_pred_way_en(i)
+    assert(PopCount(io.resp(i).bits.s0_pred_way_en) <= 1.U, "tag should not match with more than 1 way")
+  }
+  wpu.io.updTagwrite(0).en := io.tagwrite_upd.valid
+  wpu.io.updTagwrite(0).vaddr := io.tagwrite_upd.bits.vaddr
+  wpu.io.updTagwrite(0).way_en := io.tagwrite_upd.bits.s1_real_way_en
+
+  // PerfLog
+  // pred situation
+  XSPerfAccumulate("wpu_pred_total", PopCount((0 until nPorts).map(i => RegNext(io.req(i).valid) && s1_lookup_valid(i))))
+  XSPerfAccumulate("wpu_pred_succ", PopCount((0 until nPorts).map(i => RegNext(io.req(i).valid) && s1_lookup_valid(i) && !s1_pred_fail(i))))
+  XSPerfAccumulate("wpu_pred_fail", PopCount((0 until nPorts).map(i => RegNext(io.req(i).valid) && s1_lookup_valid(i) && s1_pred_fail(i))))
+  XSPerfAccumulate("wpu_pred_miss", PopCount((0 until nPorts).map(i => RegNext(io.req(i).valid) && s1_lookup_valid(i) && !s1_pred_way_en(i).orR)))
+  XSPerfAccumulate("wpu_real_miss", PopCount((0 until nPorts).map(i => RegNext(io.req(i).valid) && s1_lookup_valid(i) && !io.lookup_upd(i).bits.s1_real_way_en.orR)))
+  // pred component
+  XSPerfAccumulate("wpu_pred_replayCarry", PopCount((0 until nPorts).map(i => io.req(i).valid && io.req(i).bits.replayCarry.valid)))
+  if(!dwpuParam.enCfPred){
+    XSPerfAccumulate("wpu_pred_wayPrediction", PopCount((0 until nPorts).map(i => io.req(i).valid && !io.req(i).bits.replayCarry.valid)))
+  }else{
+    XSPerfAccumulate("wpu_pred_wayPrediction", PopCount((0 until nPorts).map(i => io.req(i).valid && !io.req(i).bits.replayCarry.valid && s0_pred_way_conflict(i))))
+    XSPerfAccumulate("wpu_pred_directMap", PopCount((0 until nPorts).map(i => io.req(i).valid && !io.req(i).bits.replayCarry.valid && !s0_pred_way_conflict(i))))
+    // dm situation
+    XSPerfAccumulate("direct_map_all", PopCount((0 until nPorts).map(i => io.lookup_upd(i).valid)))
+    XSPerfAccumulate("direct_map_ok", PopCount((0 until nPorts).map(i => io.lookup_upd(i).valid && io.cfpred(i).s1_dm_hit)))
+  }
+}
+
+
+class ICacheWpuWrapper (nPorts: Int) (implicit p:Parameters) extends WPUModule with HasICacheParameters {
+  val wpu = AlgoWPUMap(iwpuParam, nPorts)
+  val io = IO(new IwpuIO(nWays, nPorts))
+
+  val s1_pred_fail = Wire(Vec(nPorts, Bool()))
+  val s0_pred_way_en = Wire(Vec(nPorts, UInt(nWays.W)))
+  val s1_pred_way_en = Wire(Vec(nPorts, UInt(nWays.W)))
+  val s1_real_way_en = Wire(Vec(nPorts, UInt(nWays.W)))
+  /** pred in s0*/
+  for (i <- 0 until nPorts){
+    wpu.io.predVec(i).en := io.req(i).valid
+    wpu.io.predVec(i).vaddr := io.req(i).bits.vaddr
+    s0_pred_way_en(i) := wpu.io.predVec(i).way_en
+    // io
+    io.req(i).ready := true.B
+    if (iwpuParam.enWPU) {
+      io.resp(i).valid := io.req(i).valid
+    } else {
+      io.resp(i).valid := false.B
+    }
+    io.resp(i).bits.s0_pred_way_en := s0_pred_way_en(i)
+    assert(PopCount(io.resp(i).bits.s0_pred_way_en) <= 1.U, "tag should not match with more than 1 way")
+
+    /** update in s1 */
+    s1_pred_way_en(i) := io.lookup_upd(i).bits.s1_pred_way_en
+    s1_real_way_en(i) := io.lookup_upd(i).bits.s1_real_way_en
+    s1_pred_fail(i) := io.lookup_upd(i).valid && s1_pred_way_en(i) =/= s1_real_way_en(i)
+    // look up res
+    wpu.io.updLookup(i).en := io.lookup_upd(i).valid
+    wpu.io.updLookup(i).vaddr := io.lookup_upd(i).bits.vaddr
+    wpu.io.updLookup(i).way_en := io.lookup_upd(i).bits.s1_real_way_en
+    wpu.io.updLookup(i).pred_way_en := io.lookup_upd(i).bits.s1_pred_way_en
+    // which will update in look up pred fail
+    wpu.io.updReplaycarry := DontCare
+    // replace / tag write
+    wpu.io.updTagwrite := DontCare
+  }
+  wpu.io.updTagwrite.head.en := io.tagwrite_upd.valid
+  wpu.io.updTagwrite.head.vaddr := io.tagwrite_upd.bits.vaddr
+  wpu.io.updTagwrite.head.way_en := io.tagwrite_upd.bits.s1_real_way_en
+
+  XSPerfAccumulate("wpu_pred_total", PopCount((0 until nPorts).map{i => RegNext(io.req(i).valid) && io.lookup_upd(i).valid}))
+  XSPerfAccumulate("wpu_pred_succ",  PopCount((0 until nPorts).map{i => RegNext(io.req(i).valid) && io.lookup_upd(i).valid && !s1_pred_fail(i)}))
+  XSPerfAccumulate("wpu_pred_fail",  PopCount((0 until nPorts).map{i => RegNext(io.req(i).valid) && io.lookup_upd(i).valid && s1_pred_fail(i)}))
+  XSPerfAccumulate("wpu_pred_miss",  PopCount((0 until nPorts).map{i => RegNext(io.req(i).valid) && io.lookup_upd(i).valid && !RegNext(s0_pred_way_en(i)).orR}))
+  XSPerfAccumulate("wpu_real_miss",  PopCount((0 until nPorts).map{i => RegNext(io.req(i).valid) && io.lookup_upd(i).valid && !RegNext(s1_real_way_en(i)).orR}))
+}
+
+/** IdealWPU:
+  * req in s1 and resp in s1
+  */
+class IdealWPU(implicit p:Parameters) extends WPUModule with HasDCacheParameters {
+  val io = IO(new Bundle{
+    val req = Output(new Bundle {
+      val valid = Bool()
+      val s1_real_way_en = UInt(nWays.W)
+    })
+    val resp = Output(new Bundle{
+      val valid = Bool()
+      val s1_pred_way_en = UInt(nWays.W)
+    })
+  })
+
+  val s1_pred_way_en = io.req.s1_real_way_en
+
+  if(dwpuParam.enWPU){
+    io.resp.valid := io.req.valid
+  }else{
+    io.resp.valid := false.B
+  }
+  io.resp.s1_pred_way_en := s1_pred_way_en
+}
\ No newline at end of file
diff --git a/src/main/scala/xiangshan/mem/MemCommon.scala b/src/main/scala/xiangshan/mem/MemCommon.scala
index 4c67af07147..c8d8f411f87 100644
--- a/src/main/scala/xiangshan/mem/MemCommon.scala
+++ b/src/main/scala/xiangshan/mem/MemCommon.scala
@@ -26,7 +26,7 @@ import utility._
 import xiangshan.backend.rob.RobPtr
 import xiangshan.cache._
 import xiangshan.backend.fu.FenceToSbuffer
-import xiangshan.cache.dcache.ReplayCarry
+import xiangshan.cache.wpu.ReplayCarry
 
 object genWmask {
   def apply(addr: UInt, sizeEncode: UInt): UInt = {
@@ -103,7 +103,7 @@ class LsPipelineBundle(implicit p: Parameters) extends XSBundleWithMicroOp with
   val isLoadReplay = Bool()
   val isFastPath = Bool()
   val isFastReplay = Bool()
-  val replayCarry = new ReplayCarry
+  val replayCarry = new ReplayCarry(nWays)
 
   // For dcache miss load
   val mshrid = UInt(log2Up(cfg.nMissEntries).W)
diff --git a/src/main/scala/xiangshan/mem/lsqueue/LoadExceptionBuffer.scala b/src/main/scala/xiangshan/mem/lsqueue/LoadExceptionBuffer.scala
index c636f127a5c..fb370693f35 100644
--- a/src/main/scala/xiangshan/mem/lsqueue/LoadExceptionBuffer.scala
+++ b/src/main/scala/xiangshan/mem/lsqueue/LoadExceptionBuffer.scala
@@ -27,7 +27,7 @@ import xiangshan.backend.rob.RobLsqIO
 import xiangshan.cache._
 import xiangshan.frontend.FtqPtr
 import xiangshan.ExceptionNO._
-import xiangshan.cache.dcache.ReplayCarry
+import xiangshan.cache.wpu.ReplayCarry
 import xiangshan.backend.rob.RobPtr
 
 class LqExceptionBuffer(implicit p: Parameters) extends XSModule with HasCircularQueuePtrHelper {
diff --git a/src/main/scala/xiangshan/mem/lsqueue/LoadQueue.scala b/src/main/scala/xiangshan/mem/lsqueue/LoadQueue.scala
index 20a27fc28e7..37c252e904d 100644
--- a/src/main/scala/xiangshan/mem/lsqueue/LoadQueue.scala
+++ b/src/main/scala/xiangshan/mem/lsqueue/LoadQueue.scala
@@ -27,7 +27,6 @@ import xiangshan.backend.rob.RobLsqIO
 import xiangshan.cache._
 import xiangshan.frontend.FtqPtr
 import xiangshan.ExceptionNO._
-import xiangshan.cache.dcache.ReplayCarry
 import xiangshan.mem.mdp._
 import xiangshan.backend.rob.RobPtr
 
diff --git a/src/main/scala/xiangshan/mem/lsqueue/LoadQueueReplay.scala b/src/main/scala/xiangshan/mem/lsqueue/LoadQueueReplay.scala
index 6fad878df9d..beb1aa5f961 100644
--- a/src/main/scala/xiangshan/mem/lsqueue/LoadQueueReplay.scala
+++ b/src/main/scala/xiangshan/mem/lsqueue/LoadQueueReplay.scala
@@ -25,7 +25,7 @@ import xiangshan.backend.fu.fpu.FPU
 import xiangshan.cache._
 import xiangshan.frontend.FtqPtr
 import xiangshan.ExceptionNO._
-import xiangshan.cache.dcache.ReplayCarry
+import xiangshan.cache.wpu.ReplayCarry
 import xiangshan.mem.mdp._
 import utils._
 import utility._
@@ -251,7 +251,7 @@ class LoadQueueReplay(implicit p: Parameters) extends XSModule
     creditUpdate(i) := Mux(credit(i) > 0.U(ReSelectLen.W), credit(i)-1.U(ReSelectLen.W), credit(i))
     selBlocked(i) := creditUpdate(i) =/= 0.U(ReSelectLen.W) || credit(i) =/= 0.U(ReSelectLen.W)
   })
-  val replayCarryReg = RegInit(VecInit(List.fill(LoadQueueReplaySize)(ReplayCarry(0.U, false.B))))
+  val replayCarryReg = RegInit(VecInit(List.fill(LoadQueueReplaySize)(ReplayCarry(nWays, 0.U, false.B))))
   val dataInLastBeatReg = RegInit(VecInit(List.fill(LoadQueueReplaySize)(false.B)))
 
   /**
diff --git a/src/main/scala/xiangshan/mem/pipeline/LoadUnit.scala b/src/main/scala/xiangshan/mem/pipeline/LoadUnit.scala
index fcf56089709..20107d839c2 100644
--- a/src/main/scala/xiangshan/mem/pipeline/LoadUnit.scala
+++ b/src/main/scala/xiangshan/mem/pipeline/LoadUnit.scala
@@ -26,7 +26,7 @@ import xiangshan._
 import xiangshan.backend.fu.PMPRespBundle
 import xiangshan.backend.rob.{DebugLsInfoBundle, LsTopdownInfo, RobPtr}
 import xiangshan.cache._
-import xiangshan.cache.dcache.ReplayCarry
+import xiangshan.cache.wpu.ReplayCarry
 import xiangshan.cache.mmu.{TlbCmd, TlbReq, TlbRequestIO, TlbResp}
 import xiangshan.mem.mdp._
 
@@ -40,7 +40,7 @@ class LoadToLsqReplayIO(implicit p: Parameters) extends XSBundle with HasDCacheP
   // wait for address from store queue index
   val addr_inv_sq_idx = new SqPtr
   // replay carry
-  val rep_carry       = new ReplayCarry
+  val rep_carry       = new ReplayCarry(nWays)
   // data in last beat
   val last_beat       = Bool()
   // replay cause
@@ -173,7 +173,7 @@ class LoadUnit(implicit p: Parameters) extends XSModule
   val s0_sqIdx         = Wire(new SqPtr)
   val s0_mshrid        = Wire(UInt())
   val s0_try_l2l       = Wire(Bool())
-  val s0_rep_carry     = Wire(new ReplayCarry)
+  val s0_rep_carry     = Wire(new ReplayCarry(nWays))
   val s0_isFirstIssue  = Wire(Bool())
   val s0_fast_rep      = Wire(Bool())
   val s0_ld_rep        = Wire(Bool())
@@ -922,10 +922,15 @@ class LoadUnit(implicit p: Parameters) extends XSModule
   io.prefetch_train.bits.miss          := io.dcache.resp.bits.miss
   io.prefetch_train.bits.meta_prefetch := io.dcache.resp.bits.meta_prefetch
   io.prefetch_train.bits.meta_access   := io.dcache.resp.bits.meta_access
-  if (env.FPGAPlatform)
+  if (env.FPGAPlatform){
+    io.dcache.s0_pc := DontCare
+    io.dcache.s1_pc := DontCare
     io.dcache.s2_pc := DontCare
-  else
+  }else{
+    io.dcache.s0_pc := s0_out.uop.cf.pc
+    io.dcache.s1_pc := s1_out.uop.cf.pc
     io.dcache.s2_pc := s2_out.uop.cf.pc
+  }
   io.dcache.s2_kill := s2_pmp.ld || s2_pmp.mmio || s2_kill
 
   val s1_ld_left_fire = s1_valid && !s1_kill && !s1_fast_rep_kill && s2_ready
diff --git a/utility b/utility
index 3d812fec993..a15972c023e 160000
--- a/utility
+++ b/utility
@@ -1,1 +1,1 @@
-Subproject commit 3d812fec9936ccd584df7721aa8c2d02e932d325
+Subproject commit a15972c023e22210d401821838e7ed822d21af72

PATCH_EOF
