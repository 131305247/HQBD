#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/xiangshan/Bundle.scala b/src/main/scala/xiangshan/Bundle.scala
index b78cf4d9a82..97bcf44f74e 100644
--- a/src/main/scala/xiangshan/Bundle.scala
+++ b/src/main/scala/xiangshan/Bundle.scala
@@ -117,7 +117,7 @@ class CtrlFlow(implicit p: Parameters) extends XSBundle {
   val pred_taken = Bool()
   val crossPageIPFFix = Bool()
   val storeSetHit = Bool() // inst has been allocated an store set
-  val waitForSqIdx = new SqPtr // store set predicted previous store sqIdx
+  val waitForRobIdx = new RobPtr // store set predicted previous store robIdx
   // Load wait is needed
   // load inst will not be executed until former store (predicted by mdp) addr calcuated
   val loadWaitBit = Bool() 
diff --git a/src/main/scala/xiangshan/backend/CtrlBlock.scala b/src/main/scala/xiangshan/backend/CtrlBlock.scala
index e638677b9da..d3c021cbe9f 100644
--- a/src/main/scala/xiangshan/backend/CtrlBlock.scala
+++ b/src/main/scala/xiangshan/backend/CtrlBlock.scala
@@ -26,8 +26,9 @@ import xiangshan.backend.dispatch.{Dispatch, DispatchQueue}
 import xiangshan.backend.rename.{Rename, RenameTableWrapper}
 import xiangshan.backend.rob.{Rob, RobCSRIO, RobLsqIO}
 import xiangshan.backend.fu.{PFEvent}
+import xiangshan.mem.mdp.{SSIT, LFST, WaitTable}
 import xiangshan.frontend.{FtqPtr, FtqRead}
-import xiangshan.mem.LsqEnqIO
+import xiangshan.mem.{LsqEnqIO}
 import difftest._
 
 class CtrlToFtqIO(implicit p: Parameters) extends XSBundle {
@@ -210,6 +211,8 @@ class CtrlBlock(implicit p: Parameters) extends XSModule
 
   val decode = Module(new DecodeStage)
   val rat = Module(new RenameTableWrapper)
+  val ssit = Module(new SSIT)
+  val waittable = Module(new WaitTable)
   val rename = Module(new Rename)
   val dispatch = Module(new Dispatch)
   val intDq = Module(new DispatchQueue(dpParams.IntDqSize, RenameWidth, dpParams.IntDqDeqWidth, "int"))
@@ -271,11 +274,31 @@ class CtrlBlock(implicit p: Parameters) extends XSModule
   io.frontend.toFtq.stage3Redirect := stage3Redirect
 
   decode.io.in <> io.frontend.cfVec
-  // currently, we only update wait table when isReplay
-  decode.io.memPredUpdate(0) <> RegNext(redirectGen.io.memPredUpdate)
-  decode.io.memPredUpdate(1) := DontCare
-  decode.io.memPredUpdate(1).valid := false.B
-  decode.io.csrCtrl := RegNext(io.csrCtrl)
+  decode.io.csrCtrl := io.csrCtrl
+
+  // memory dependency predict
+  // when decode, send fold pc to mdp
+  for (i <- 0 until DecodeWidth) {
+    val mdp_foldpc = Mux(
+      decode.io.out(i).fire(),
+      decode.io.in(i).bits.foldpc,
+      rename.io.in(i).bits.cf.foldpc
+    )
+    ssit.io.raddr(i) := mdp_foldpc
+    waittable.io.raddr(i) := mdp_foldpc
+  }
+  // currently, we only update mdp info when isReplay
+  ssit.io.update <> RegNext(redirectGen.io.memPredUpdate)
+  ssit.io.csrCtrl := RegNext(io.csrCtrl)
+  waittable.io.update <> RegNext(redirectGen.io.memPredUpdate)
+  waittable.io.csrCtrl := RegNext(io.csrCtrl)
+
+  // LFST lookup and update
+  val lfst = Module(new LFST)
+  lfst.io.redirect <> RegNext(io.redirect)
+  lfst.io.storeIssue <> RegNext(io.stIn)
+  lfst.io.csrCtrl <> RegNext(io.csrCtrl)
+  lfst.io.dispatch <> dispatch.io.lfst
 
   rat.io.robCommits := rob.io.commits
   for ((r, i) <- rat.io.intReadPorts.zipWithIndex) {
@@ -303,6 +326,8 @@ class CtrlBlock(implicit p: Parameters) extends XSModule
 
   rename.io.redirect <> stage2Redirect
   rename.io.robCommits <> rob.io.commits
+  rename.io.ssit <> ssit.io.rdata
+  rename.io.waittable <> RegNext(waittable.io.rdata)
 
   // pipeline between rename and dispatch
   for (i <- 0 until RenameWidth) {
@@ -316,8 +341,6 @@ class CtrlBlock(implicit p: Parameters) extends XSModule
   dispatch.io.toFpDq <> fpDq.io.enq
   dispatch.io.toLsDq <> lsDq.io.enq
   dispatch.io.allocPregs <> io.allocPregs
-  dispatch.io.csrCtrl <> io.csrCtrl
-  dispatch.io.storeIssue <> io.stIn
   dispatch.io.singleStep := false.B
 
   intDq.io.redirect <> stage2Redirect
diff --git a/src/main/scala/xiangshan/backend/decode/DecodeStage.scala b/src/main/scala/xiangshan/backend/decode/DecodeStage.scala
index 5859b6a18ba..2faa02f8e6c 100644
--- a/src/main/scala/xiangshan/backend/decode/DecodeStage.scala
+++ b/src/main/scala/xiangshan/backend/decode/DecodeStage.scala
@@ -26,34 +26,17 @@ class DecodeStage(implicit p: Parameters) extends XSModule {
   val io = IO(new Bundle() {
     // from Ibuffer
     val in = Vec(DecodeWidth, Flipped(DecoupledIO(new CtrlFlow)))
-    // from memblock
-    val memPredUpdate = Vec(StorePipelineWidth, Input(new MemPredUpdateReq))
     // to DecBuffer
     val out = Vec(DecodeWidth, DecoupledIO(new CfCtrl))
-    // waitable ctrl
+    // csr control
     val csrCtrl = Input(new CustomCSRCtrlIO)
   })
 
   val decoders = Seq.fill(DecodeWidth)(Module(new DecodeUnit))
 
-  // basic wait table load violation predictor (for debug only)
-  val waittable = Module(new WaitTable)
-  // store set load violation predictor stage 1: SSIT look up
-  val ssit = Module(new SSIT)
-
   for (i <- 0 until DecodeWidth) {
     decoders(i).io.enq.ctrl_flow <> io.in(i).bits
 
-    // read waittable, update loadWaitBit
-    waittable.io.raddr(i) := io.in(i).bits.foldpc
-    decoders(i).io.enq.ctrl_flow.loadWaitBit := waittable.io.rdata(i)
-
-    // read SSIT, get SSID
-    ssit.io.raddr(i) := io.in(i).bits.foldpc
-    decoders(i).io.enq.ctrl_flow.storeSetHit := ssit.io.rdata(i).valid
-    decoders(i).io.enq.ctrl_flow.loadWaitStrict := ssit.io.rdata(i).strict
-    decoders(i).io.enq.ctrl_flow.ssid := ssit.io.rdata(i).ssid
-
     // csr control
     decoders(i).io.csrCtrl := io.csrCtrl
 
@@ -62,13 +45,6 @@ class DecodeStage(implicit p: Parameters) extends XSModule {
     io.in(i).ready       := io.out(i).ready
   }
 
-  for (i <- 0 until StorePipelineWidth) {
-    waittable.io.update(i) <> RegNext(io.memPredUpdate(i))
-  }
-  waittable.io.csrCtrl <> io.csrCtrl
-  ssit.io.update <> RegNext(io.memPredUpdate(0))
-  ssit.io.csrCtrl <> io.csrCtrl
-
   // instruction fusion
   val fusionDecoder = Module(new FusionDecoder())
   fusionDecoder.io.in.zip(io.in).foreach{ case (d, in) =>
@@ -101,26 +77,20 @@ class DecodeStage(implicit p: Parameters) extends XSModule {
     }
   }
 
-  val loadWaitBitSet = PopCount(io.out.map(o => o.fire() && o.bits.cf.loadWaitBit))
-  XSPerfAccumulate("loadWaitBitSet", loadWaitBitSet)
-  val storeSetHit = PopCount(io.out.map(o => o.fire() && o.bits.cf.storeSetHit))
-  XSPerfAccumulate("storeset_ssit_hit", storeSetHit)
-
   val hasValid = VecInit(io.in.map(_.valid)).asUInt.orR
   XSPerfAccumulate("utilization", PopCount(io.in.map(_.valid)))
   XSPerfAccumulate("waitInstr", PopCount((0 until DecodeWidth).map(i => io.in(i).valid && !io.in(i).ready)))
   XSPerfAccumulate("stall_cycle", hasValid && !io.out(0).ready)
-  val perfinfo = IO(new Bundle(){
-    val perfEvents = Output(new PerfEventsBundle(6))
-  })
   val perfEvents = Seq(
     ("decoder_fused_instr          ", PopCount(fusionDecoder.io.out.map(_.fire))                                 ),
     ("decoder_waitInstr            ", PopCount((0 until DecodeWidth).map(i => io.in(i).valid && !io.in(i).ready))),
     ("decoder_stall_cycle          ", hasValid && !io.out(0).ready                                               ),
     ("decoder_utilization          ", PopCount(io.in.map(_.valid))                                               ),
-    ("decoder_loadWaitBitSet       ", loadWaitBitSet                                                             ),
-    ("decoder_storeset_ssit_hit    ", storeSetHit                                                                ),
   )
+  val numPerfEvents = perfEvents.size
+  val perfinfo = IO(new Bundle(){
+    val perfEvents = Output(new PerfEventsBundle(numPerfEvents))
+  })
 
   for (((perf_out,(perf_name,perf)),i) <- perfinfo.perfEvents.perf_events.zip(perfEvents).zipWithIndex) {
     perf_out.incr_step := RegNext(perf)
diff --git a/src/main/scala/xiangshan/backend/decode/StoreSet.scala b/src/main/scala/xiangshan/backend/decode/StoreSet.scala
deleted file mode 100644
index 63a4c419cf6..00000000000
--- a/src/main/scala/xiangshan/backend/decode/StoreSet.scala
+++ /dev/null
@@ -1,266 +0,0 @@
-/***************************************************************************************
-* Copyright (c) 2020-2021 Institute of Computing Technology, Chinese Academy of Sciences
-* Copyright (c) 2020-2021 Peng Cheng Laboratory
-*
-* XiangShan is licensed under Mulan PSL v2.
-* You can use this software according to the terms and conditions of the Mulan PSL v2.
-* You may obtain a copy of Mulan PSL v2 at:
-*          http://license.coscl.org.cn/MulanPSL2
-*
-* THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-* EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-* MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-*
-* See the Mulan PSL v2 for more details.
-***************************************************************************************/
-
-package xiangshan.backend.decode
-
-import chipsalliance.rocketchip.config.Parameters
-import chisel3._
-import chisel3.util._
-import xiangshan._
-import utils._
-import xiangshan.mem.{LqPtr, SqPtr}
-import xiangshan.backend.rob.RobPtr
-
-// store set load violation predictor
-// See "Memory Dependence Prediction using Store Sets" for details
-
-// Store Set Identifier Table Entry
-class SSITEntry(implicit p: Parameters) extends XSBundle {
-  val valid = Bool()
-  val isload = Bool()
-  val ssid = UInt(SSIDWidth.W) // store set identifier
-  val strict = Bool() // strict load wait is needed
-}
-
-// Store Set Identifier Table
-class SSIT(implicit p: Parameters) extends XSModule {
-  val io = IO(new Bundle {
-    val raddr = Vec(DecodeWidth, Input(UInt(MemPredPCWidth.W))) // xor hashed decode pc(VaddrBits-1, 1)
-    val rdata = Vec(DecodeWidth, Output(new SSITEntry))
-    val update = Input(new MemPredUpdateReq) // RegNext should be added outside
-    val csrCtrl = Input(new CustomCSRCtrlIO)
-  })
-
-  // TODO: use MemTemplate
-  val valid = RegInit(VecInit(Seq.fill(SSITSize)(false.B)))
-  val isload = Reg(Vec(SSITSize, Bool()))
-  val ssid = Reg(Vec(SSITSize, UInt(SSIDWidth.W)))
-  val strict = Reg(Vec(SSITSize, Bool()))
-
-  val resetCounter = RegInit(0.U(ResetTimeMax2Pow.W))
-  resetCounter := resetCounter + 1.U
-
-  // read SSIT in decode stage
-  for (i <- 0 until DecodeWidth) {
-    // io.rdata(i) := (data(io.raddr(i))(1) || io.csrCtrl.no_spec_load) && !io.csrCtrl.lvpred_disable
-    io.rdata(i).valid := valid(io.raddr(i))
-    io.rdata(i).isload := isload(io.raddr(i))
-    io.rdata(i).ssid := ssid(io.raddr(i))
-    io.rdata(i).strict := strict(io.raddr(i)) && valid(io.raddr(i))
-  }
-
-  // update SSIT if load violation redirect is detected
-
-  // update stage -1
-  // when io.update.valid, we should RegNext() it for at least 1 cycle
-  // outside of SSIT.
-
-  // update stage 0
-  // RegNext(io.update) while reading SSIT entry for necessary information
-  val memPredUpdateReqValid = RegNext(io.update.valid)
-  val memPredUpdateReqReg = RegEnable(io.update, enable = io.update.valid)
-  // load has already been assigned with a store set
-  val loadAssigned = RegNext(valid(io.update.ldpc))
-  val loadOldSSID = RegNext(ssid(io.update.ldpc))
-  // store has already been assigned with a store set
-  val storeAssigned = RegNext(valid(io.update.stpc))
-  val storeOldSSID = RegNext(ssid(io.update.stpc))
-  // both the load and the store have already been assigned store sets
-  // but load's store set ID is smaller
-  val winnerSSID = Mux(loadOldSSID < storeOldSSID, loadOldSSID, storeOldSSID)
-  val ssidIsSame = loadOldSSID === storeOldSSID
-
-  // for now we just use lowest bits of ldpc as store set id
-  val ssidAllocate = memPredUpdateReqReg.ldpc(SSIDWidth-1, 0)
-
-  // update stage 1
-  when(memPredUpdateReqValid){
-    switch (Cat(loadAssigned, storeAssigned)) {
-      // 1. "If neither the load nor the store has been assigned a store set,
-      // one is allocated and assigned to both instructions."
-      is ("b00".U(2.W)) {
-        valid(memPredUpdateReqReg.ldpc) := true.B
-        isload(memPredUpdateReqReg.ldpc) := true.B
-        ssid(memPredUpdateReqReg.ldpc) := ssidAllocate
-        strict(memPredUpdateReqReg.ldpc) := false.B
-        valid(memPredUpdateReqReg.stpc) := true.B
-        isload(memPredUpdateReqReg.stpc) := false.B
-        ssid(memPredUpdateReqReg.stpc) := ssidAllocate
-        strict(memPredUpdateReqReg.stpc) := false.B
-      }
-      // 2. "If the load has been assigned a store set, but the store has not,
-      // the store is assigned the load’s store set."
-      is ("b10".U(2.W)) {
-        valid(memPredUpdateReqReg.stpc) := true.B
-        isload(memPredUpdateReqReg.stpc) := false.B
-        ssid(memPredUpdateReqReg.stpc) := loadOldSSID
-        strict(memPredUpdateReqReg.stpc) := false.B
-      }
-      // 3. "If the store has been assigned a store set, but the load has not,
-      // the load is assigned the store’s store set."
-      is ("b01".U(2.W)) {
-        valid(memPredUpdateReqReg.ldpc) := true.B
-        isload(memPredUpdateReqReg.ldpc) := true.B
-        ssid(memPredUpdateReqReg.ldpc) := storeOldSSID
-        strict(memPredUpdateReqReg.ldpc) := false.B
-      }
-      // 4. "If both the load and the store have already been assigned store sets,
-      // one of the two store sets is declared the "winner".
-      // The instruction belonging to the loser’s store set is assigned the winner’s store set."
-      is ("b11".U(2.W)) {
-        valid(memPredUpdateReqReg.ldpc) := true.B
-        isload(memPredUpdateReqReg.ldpc) := true.B
-        ssid(memPredUpdateReqReg.ldpc) := winnerSSID
-        valid(memPredUpdateReqReg.stpc) := true.B
-        isload(memPredUpdateReqReg.stpc) := false.B
-        ssid(memPredUpdateReqReg.stpc) := winnerSSID
-        when(ssidIsSame){
-          strict(memPredUpdateReqReg.ldpc) := true.B
-        }
-      }
-    }
-  }
-
-  XSPerfAccumulate("ssit_update_lxsx", memPredUpdateReqValid && !loadAssigned && !storeAssigned)
-  XSPerfAccumulate("ssit_update_lysx", memPredUpdateReqValid && loadAssigned && !storeAssigned)
-  XSPerfAccumulate("ssit_update_lxsy", memPredUpdateReqValid && !loadAssigned && storeAssigned)
-  XSPerfAccumulate("ssit_update_lysy", memPredUpdateReqValid && loadAssigned && storeAssigned)
-  XSPerfAccumulate("ssit_update_should_strict", memPredUpdateReqValid && ssidIsSame && loadAssigned && storeAssigned)
-  XSPerfAccumulate("ssit_update_strict_failed", 
-    memPredUpdateReqValid && ssidIsSame && strict(memPredUpdateReqReg.ldpc) && loadAssigned && storeAssigned
-  ) // should be zero
-
-  // reset period: ResetTimeMax2Pow
-  when(resetCounter(ResetTimeMax2Pow-1, ResetTimeMin2Pow)(RegNext(io.csrCtrl.lvpred_timeout))) {
-    for (j <- 0 until SSITSize) {
-      valid(j) := 0.U
-    }
-    resetCounter:= 0.U
-  }
-
-  // debug
-  for (i <- 0 until StorePipelineWidth) {
-    when (memPredUpdateReqReg.valid) {
-      XSDebug("%d: SSIT update: load pc %x store pc %x\n", GTimer(), memPredUpdateReqReg.ldpc, memPredUpdateReqReg.stpc)
-      XSDebug("%d: SSIT update: load valid %b ssid %x  store valid %b ssid %x\n", GTimer(), loadAssigned, loadOldSSID, storeAssigned,storeOldSSID)
-    }
-  }
-}
-
-
-// Last Fetched Store Table Entry
-class LFSTEntry(implicit p: Parameters) extends XSBundle  {
-  val valid = Bool()
-  val sqIdx = new SqPtr
-  val robIdx = new RobPtr
-}
-
-class DispatchToLFST(implicit p: Parameters) extends XSBundle  {
-  val sqIdx = new SqPtr
-  val robIdx = new RobPtr
-  val ssid = UInt(SSIDWidth.W)
-}
-
-class LookupLFST(implicit p: Parameters) extends XSBundle  {
-  val raddr = Vec(DecodeWidth, Input(UInt(SSIDWidth.W))) // use ssid to llokup LFST
-  val ren = Vec(DecodeWidth, Input(Bool())) // ren iff uop.cf.storeSetHit
-  val rdata = Vec(DecodeWidth, Output(Bool()))
-  val sqIdx = Vec(DecodeWidth, Output(new SqPtr))
-}
-
-// Last Fetched Store Table
-class LFST(implicit p: Parameters) extends XSModule  {
-  val io = IO(new Bundle {
-    val lookup = new LookupLFST
-    // val update = Input(new MemPredUpdateReq) // RegNext should be added outside
-    // when redirect, mark canceled store as invalid
-    val redirect = Input(Valid(new Redirect))
-    // when store is dispatched, mark it as valid
-    val dispatch = Vec(RenameWidth, Flipped(Valid(new DispatchToLFST)))
-    // when store issued, mark store as invalid
-    val storeIssue = Vec(exuParameters.StuCnt, Flipped(Valid(new ExuInput)))
-    val csrCtrl = Input(new CustomCSRCtrlIO)
-  })
-
-  // TODO: use MemTemplate
-  val validVec = RegInit(VecInit(Seq.fill(LFSTSize)(VecInit(Seq.fill(LFSTWidth)(false.B)))))
-  val sqIdxVec = Reg(Vec(LFSTSize, Vec(LFSTWidth, new SqPtr)))
-  val lastSqIdx = Reg(Vec(LFSTSize, new SqPtr))
-  val robIdxVec = Reg(Vec(LFSTSize, Vec(LFSTWidth, new RobPtr)))
-  val allocPtr = RegInit(VecInit(Seq.fill(LFSTSize)(0.U(log2Up(LFSTWidth).W))))
-  val valid = Wire(Vec(LFSTSize, Bool()))
-  (0 until LFSTSize).map(i => {
-    valid(i) := validVec(i).asUInt.orR
-  })
-
-  // read LFST in rename stage
-  for (i <- 0 until DecodeWidth) {
-    // If store-load pair is in the same dispatch bundle, loadWaitBit should also be set for load
-    val hitInDispatchBundleVec = if(i > 0){
-      WireInit(VecInit((0 until i).map(j =>
-        io.dispatch(j).valid && io.dispatch(j).bits.ssid === io.lookup.raddr(i)
-      )))
-    } else {
-      WireInit(VecInit(Seq(false.B))) // DontCare
-    }
-    val hitInDispatchBundle = hitInDispatchBundleVec.asUInt.orR
-    // Check if store set is valid in LFST
-    io.lookup.rdata(i) := (
-        (valid(io.lookup.raddr(i)) || hitInDispatchBundle) && io.lookup.ren(i) ||
-        io.csrCtrl.no_spec_load // set loadWaitBit for all loads
-      ) && !io.csrCtrl.lvpred_disable
-    io.lookup.sqIdx(i) := lastSqIdx(io.lookup.raddr(i))
-    if(i > 0){
-      (0 until i).map(j =>
-        when(hitInDispatchBundleVec(j)){
-          io.lookup.sqIdx(i) := io.dispatch(j).bits.sqIdx
-        }
-      )
-    }
-  }
-
-  // when store is issued, mark it as invalid
-  (0 until exuParameters.StuCnt).map(i => {
-    // TODO: opt timing
-    (0 until LFSTWidth).map(j => {
-      when(io.storeIssue(i).valid && io.storeIssue(i).bits.uop.sqIdx.value === sqIdxVec(io.storeIssue(i).bits.uop.cf.ssid)(j).value){
-        validVec(io.storeIssue(i).bits.uop.cf.ssid)(j) := false.B
-      }
-    })
-  })
-
-  // when store is dispatched, mark it as valid
-  (0 until RenameWidth).map(i => {
-    when(io.dispatch(i).valid){
-      val waddr = io.dispatch(i).bits.ssid
-      val wptr = allocPtr(waddr)
-      allocPtr(waddr) := allocPtr(waddr) + 1.U
-      validVec(waddr)(wptr) := true.B
-      sqIdxVec(waddr)(wptr) := io.dispatch(i).bits.sqIdx
-      robIdxVec(waddr)(wptr) := io.dispatch(i).bits.robIdx
-      lastSqIdx(waddr) := io.dispatch(i).bits.sqIdx
-    }
-  })
-
-  // when redirect, cancel store influenced
-  (0 until LFSTSize).map(i => {
-    (0 until LFSTWidth).map(j => {
-      when(robIdxVec(i)(j).needFlush(io.redirect)){
-        validVec(i)(j) := false.B
-      }
-    })
-  })
-}
\ No newline at end of file
diff --git a/src/main/scala/xiangshan/backend/dispatch/Dispatch.scala b/src/main/scala/xiangshan/backend/dispatch/Dispatch.scala
index 511deed1679..9d3b0b2aa7d 100644
--- a/src/main/scala/xiangshan/backend/dispatch/Dispatch.scala
+++ b/src/main/scala/xiangshan/backend/dispatch/Dispatch.scala
@@ -22,10 +22,10 @@ import chisel3.util._
 import utils._
 import xiangshan._
 import difftest._
-import xiangshan.backend.decode.{DispatchToLFST, LFST}
 import xiangshan.backend.fu.HasExceptionNO
 import xiangshan.backend.rob.RobEnqIO
 import xiangshan.mem.LsqEnqIO
+import xiangshan.mem.mdp._
 
 case class DispatchParameters
 (
@@ -64,30 +64,13 @@ class Dispatch(implicit p: Parameters) extends XSModule with HasExceptionNO {
       val needAlloc = Vec(RenameWidth, Output(Bool()))
       val req = Vec(RenameWidth, ValidIO(new MicroOp))
     }
-    // to store set LFST
-    val lfst = Vec(RenameWidth, Valid(new DispatchToLFST))
-    // redirect for LFST
     val redirect = Flipped(ValidIO(new Redirect))
-    // LFST ctrl
-    val csrCtrl = Input(new CustomCSRCtrlIO)
-    // LFST state sync
-    val storeIssue = Vec(StorePipelineWidth, Flipped(Valid(new ExuInput)))
     // singleStep
     val singleStep = Input(Bool())
+    // lfst
+    val lfst = new DispatchLFSTIO
   })
 
-
-  /**
-    * Store set LFST lookup
-    */
-  // store set LFST lookup may start from rename for better timing
-
-  val lfst = Module(new LFST)
-  lfst.io.redirect <> RegNext(io.redirect)
-  lfst.io.storeIssue <> RegNext(io.storeIssue)
-  lfst.io.csrCtrl <> RegNext(io.csrCtrl)
-  lfst.io.dispatch := io.lfst
-
   /**
     * Part 1: choose the target dispatch queue and the corresponding write ports
     */
@@ -134,25 +117,19 @@ class Dispatch(implicit p: Parameters) extends XSModule with HasExceptionNO {
     }.otherwise {
       XSError(io.fromRename(i).valid && updatedCommitType(i) =/= CommitType.NORMAL, "why fused?\n")
     }
-    // lookup store set LFST
-    lfst.io.lookup.raddr(i) := updatedUop(i).cf.ssid
-    lfst.io.lookup.ren(i) := updatedUop(i).cf.storeSetHit
+
+    io.lfst.req(i).valid := io.fromRename(i).fire() && updatedUop(i).cf.storeSetHit
+    io.lfst.req(i).bits.isstore := isStore(i)
+    io.lfst.req(i).bits.ssid := updatedUop(i).cf.ssid
+    io.lfst.req(i).bits.robIdx := updatedUop(i).robIdx // speculatively assigned in rename
 
     // override load delay ctrl signal with store set result
     if(StoreSetEnable) {
-      updatedUop(i).cf.loadWaitBit := lfst.io.lookup.rdata(i) && 
-        (!isStore(i) || io.csrCtrl.storeset_wait_store)
-      updatedUop(i).cf.waitForSqIdx := lfst.io.lookup.sqIdx(i)
+      updatedUop(i).cf.loadWaitBit := io.lfst.resp(i).bits.shouldWait
+      updatedUop(i).cf.waitForRobIdx := io.lfst.resp(i).bits.robIdx
     } else {
-      updatedUop(i).cf.loadWaitBit := io.fromRename(i).bits.cf.loadWaitBit && !isStore(i) // wait table does not require store to be delayed
-      updatedUop(i).cf.waitForSqIdx := DontCare
+      updatedUop(i).cf.loadWaitBit := isLs(i) && !isStore(i) && io.fromRename(i).bits.cf.loadWaitBit
     }
-    // update store set LFST
-    io.lfst(i).valid := io.fromRename(i).fire() && updatedUop(i).cf.storeSetHit && isStore(i)
-    // or io.fromRename(i).ready && updatedUop(i).cf.storeSetHit && isStore(i), which is much slower
-    io.lfst(i).bits.robIdx := updatedUop(i).robIdx
-    io.lfst(i).bits.sqIdx := updatedUop(i).sqIdx
-    io.lfst(i).bits.ssid := updatedUop(i).cf.ssid
 
     // update singleStep
     updatedUop(i).ctrl.singleStep := io.singleStep && (if (i == 0) singleStepStatus else true.B)
@@ -222,22 +199,6 @@ class Dispatch(implicit p: Parameters) extends XSModule with HasExceptionNO {
   XSPerfAccumulate("storeset_store_wait", PopCount((0 until RenameWidth).map(i =>
     io.fromRename(i).fire() && updatedUop(i).cf.loadWaitBit && isStore(i)
   )))
-  // XSPerfAccumulate("loadwait_diffmat_sywy", PopCount((0 until RenameWidth).map(i =>
-  //   io.fromRename(i).fire() && updatedUop(i).cf.loadWaitBit && io.fromRename(i).bits.cf.loadWaitBit &&
-  //   !isStore(i) && isLs(i)
-  // )))
-  // XSPerfAccumulate("loadwait_diffmat_sywx", PopCount((0 until RenameWidth).map(i =>
-  //   io.fromRename(i).fire() && updatedUop(i).cf.loadWaitBit && !io.fromRename(i).bits.cf.loadWaitBit &&
-  //   !isStore(i) && isLs(i)
-  // )))
-  // XSPerfAccumulate("loadwait_diffmat_sxwy", PopCount((0 until RenameWidth).map(i =>
-  //   io.fromRename(i).fire() && !updatedUop(i).cf.loadWaitBit && io.fromRename(i).bits.cf.loadWaitBit &&
-  //   !isStore(i) && isLs(i)
-  // )))
-  // XSPerfAccumulate("loadwait_diffmat_sxwx", PopCount((0 until RenameWidth).map(i =>
-  //   io.fromRename(i).fire() && !updatedUop(i).cf.loadWaitBit && !io.fromRename(i).bits.cf.loadWaitBit &&
-  //   !isStore(i) && isLs(i)
-  // )))
 
   /**
     * Part 3:
diff --git a/src/main/scala/xiangshan/backend/issue/ReservationStation.scala b/src/main/scala/xiangshan/backend/issue/ReservationStation.scala
index 082a134a9b6..e2f72a5f383 100644
--- a/src/main/scala/xiangshan/backend/issue/ReservationStation.scala
+++ b/src/main/scala/xiangshan/backend/issue/ReservationStation.scala
@@ -286,7 +286,8 @@ class ReservationStation(params: RSParams)(implicit p: Parameters) extends XSMod
     statusArray.io.update(i).data.srcType := VecInit(io.fromDispatch(i).bits.ctrl.srcType.take(params.numSrc))
     statusArray.io.update(i).data.robIdx := io.fromDispatch(i).bits.robIdx
     statusArray.io.update(i).data.sqIdx := io.fromDispatch(i).bits.sqIdx
-    statusArray.io.update(i).data.waitForSqIdx := io.fromDispatch(i).bits.cf.waitForSqIdx
+    statusArray.io.update(i).data.waitForSqIdx := DontCare // generated by sq, will be updated later
+    statusArray.io.update(i).data.waitForRobIdx := io.fromDispatch(i).bits.cf.waitForRobIdx // generated by mdp
     statusArray.io.update(i).data.waitForStoreData := false.B
     statusArray.io.update(i).data.strictWait := io.fromDispatch(i).bits.cf.loadWaitStrict
     statusArray.io.update(i).data.isFirstIssue := true.B
diff --git a/src/main/scala/xiangshan/backend/issue/StatusArray.scala b/src/main/scala/xiangshan/backend/issue/StatusArray.scala
index ec71173e890..9730f40164c 100644
--- a/src/main/scala/xiangshan/backend/issue/StatusArray.scala
+++ b/src/main/scala/xiangshan/backend/issue/StatusArray.scala
@@ -50,7 +50,8 @@ class StatusEntry(params: RSParams)(implicit p: Parameters) extends XSBundle {
   val psrc = Vec(params.numSrc, UInt(params.dataIdBits.W))
   val srcType = Vec(params.numSrc, SrcType())
   val robIdx = new RobPtr
-  val waitForSqIdx = new SqPtr // generated by store set
+  val waitForSqIdx = new SqPtr // generated by store data valid check
+  val waitForRobIdx = new RobPtr // generated by store set
   val waitForStoreData = Bool()
   val strictWait = Bool()
   val sqIdx = new SqPtr
@@ -198,7 +199,7 @@ class StatusArray(params: RSParams)(implicit p: Parameters) extends XSModule
       val blockNotReleased = isAfter(statusNext.sqIdx, io.stIssuePtr)
       val storeAddrWaitforIsIssuing = VecInit((0 until StorePipelineWidth).map(i => {
         io.memWaitUpdateReq.staIssue(i).valid && 
-        io.memWaitUpdateReq.staIssue(i).bits.uop.sqIdx.value === statusNext.waitForSqIdx.value
+        io.memWaitUpdateReq.staIssue(i).bits.uop.robIdx.value === statusNext.waitForRobIdx.value
       })).asUInt.orR && !statusNext.waitForStoreData && !statusNext.strictWait // is waiting for store addr ready
       val storeDataWaitforIsIssuing = VecInit((0 until StorePipelineWidth).map(i => {
         io.memWaitUpdateReq.stdIssue(i).valid && 
@@ -211,6 +212,7 @@ class StatusArray(params: RSParams)(implicit p: Parameters) extends XSModule
       when(updateValid(i)) {
         statusNext.strictWait := updateVal(i).strictWait
         statusNext.waitForStoreData := updateVal(i).waitForStoreData
+        statusNext.waitForRobIdx := updateVal(i).waitForRobIdx
         assert(updateVal(i).waitForStoreData === false.B)
       }
       when (deqNotGranted && deqRespType === RSFeedbackType.dataInvalid) {
diff --git a/src/main/scala/xiangshan/backend/rename/Rename.scala b/src/main/scala/xiangshan/backend/rename/Rename.scala
index 907b2220394..99f79922d27 100644
--- a/src/main/scala/xiangshan/backend/rename/Rename.scala
+++ b/src/main/scala/xiangshan/backend/rename/Rename.scala
@@ -23,6 +23,7 @@ import xiangshan._
 import utils._
 import xiangshan.backend.rob.RobPtr
 import xiangshan.backend.rename.freelist._
+import xiangshan.mem.mdp._
 
 class Rename(implicit p: Parameters) extends XSModule {
   val io = IO(new Bundle() {
@@ -30,6 +31,10 @@ class Rename(implicit p: Parameters) extends XSModule {
     val robCommits = Flipped(new RobCommitIO)
     // from decode
     val in = Vec(RenameWidth, Flipped(DecoupledIO(new CfCtrl)))
+    // ssit read result
+    val ssit = Flipped(Vec(RenameWidth, Output(new SSITEntry)))
+    // waittable read result
+    val waittable = Flipped(Vec(RenameWidth, Output(Bool())))
     // to rename table
     val intReadPorts = Vec(RenameWidth, Vec(3, Input(UInt(PhyRegIdxWidth.W))))
     val fpReadPorts = Vec(RenameWidth, Vec(4, Input(UInt(PhyRegIdxWidth.W))))
@@ -109,6 +114,14 @@ class Rename(implicit p: Parameters) extends XSModule {
     uops(i).cf := io.in(i).bits.cf
     uops(i).ctrl := io.in(i).bits.ctrl
 
+    // update cf according to ssit result
+    uops(i).cf.storeSetHit := io.ssit(i).valid
+    uops(i).cf.loadWaitStrict := io.ssit(i).strict && io.ssit(i).valid
+    uops(i).cf.ssid := io.ssit(i).ssid
+
+    // update cf according to waittable result
+    uops(i).cf.loadWaitBit := io.waittable(i)
+
     val inValid = io.in(i).valid
 
     // alloc a new phy reg
diff --git a/src/main/scala/xiangshan/frontend/Ibuffer.scala b/src/main/scala/xiangshan/frontend/Ibuffer.scala
index e979488169c..72eaea7f58e 100644
--- a/src/main/scala/xiangshan/frontend/Ibuffer.scala
+++ b/src/main/scala/xiangshan/frontend/Ibuffer.scala
@@ -132,7 +132,7 @@ class Ibuffer(implicit p: Parameters) extends XSModule with HasCircularQueuePtrH
     io.out(i).bits.crossPageIPFFix := outWire.crossPageIPFFix
     io.out(i).bits.foldpc := outWire.foldpc
     io.out(i).bits.loadWaitBit := DontCare
-    io.out(i).bits.waitForSqIdx := DontCare
+    io.out(i).bits.waitForRobIdx := DontCare
     io.out(i).bits.storeSetHit := DontCare
     io.out(i).bits.loadWaitStrict := DontCare
     io.out(i).bits.ssid := DontCare
diff --git a/src/main/scala/xiangshan/mem/mdp/StoreSet.scala b/src/main/scala/xiangshan/mem/mdp/StoreSet.scala
new file mode 100644
index 00000000000..117c6fb2b19
--- /dev/null
+++ b/src/main/scala/xiangshan/mem/mdp/StoreSet.scala
@@ -0,0 +1,407 @@
+/***************************************************************************************
+* Copyright (c) 2020-2021 Institute of Computing Technology, Chinese Academy of Sciences
+* Copyright (c) 2020-2021 Peng Cheng Laboratory
+*
+* XiangShan is licensed under Mulan PSL v2.
+* You can use this software according to the terms and conditions of the Mulan PSL v2.
+* You may obtain a copy of Mulan PSL v2 at:
+*          http://license.coscl.org.cn/MulanPSL2
+*
+* THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
+* EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
+* MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
+*
+* See the Mulan PSL v2 for more details.
+***************************************************************************************/
+
+package xiangshan.mem.mdp
+
+import chipsalliance.rocketchip.config.Parameters
+import chisel3._
+import chisel3.util._
+import xiangshan._
+import utils._
+import xiangshan.backend.rob.RobPtr
+
+// store set load violation predictor
+// See "Memory Dependence Prediction using Store Sets" for details
+
+// Store Set Identifier Table Entry
+class SSITEntry(implicit p: Parameters) extends XSBundle {
+  val valid = Bool()
+  val ssid = UInt(SSIDWidth.W) // store set identifier
+  val strict = Bool() // strict load wait is needed
+}
+
+// Store Set Identifier Table Entry
+class SSITDataEntry(implicit p: Parameters) extends XSBundle {
+  val ssid = UInt(SSIDWidth.W) // store set identifier
+  val strict = Bool() // strict load wait is needed
+}
+
+// Store Set Identifier Table
+class SSIT(implicit p: Parameters) extends XSModule {
+  val io = IO(new Bundle {
+    // to decode
+    val raddr = Vec(DecodeWidth, Input(UInt(MemPredPCWidth.W))) // xor hashed decode pc(VaddrBits-1, 1)
+    // to rename
+    val rdata = Vec(RenameWidth, Output(new SSITEntry))
+    // misc
+    val update = Input(new MemPredUpdateReq) // RegNext should be added outside
+    val csrCtrl = Input(new CustomCSRCtrlIO)
+  })
+
+  // raddrs are sent to ssit in decode
+  // rdata will be send to rename
+  require(DecodeWidth == RenameWidth)
+
+  // data sram read port allocate 
+  //
+  // SSIT update logic will reuse decode ssit read port.
+  // If io.update.valid, a redirect will be send to frontend,
+  // then decode will not need to read SSIT
+  val SSIT_DECODE_READ_PORT_BASE = 0
+  val SSIT_UPDATE_LOAD_READ_PORT = 0
+  val SSIT_UPDATE_STORE_READ_PORT = 1
+  val SSIT_READ_PORT_NUM = DecodeWidth
+
+  // data sram write port allocate 
+  val SSIT_UPDATE_LOAD_WRITE_PORT = 0
+  val SSIT_UPDATE_STORE_WRITE_PORT = 1
+  val SSIT_MISC_WRITE_PORT = 2
+  val SSIT_WRITE_PORT_NUM = 3
+
+  // TODO: reorg sram size
+  val valid_sram = Module(new SyncDataModuleTemplate(
+    Bool(),
+    SSITSize,
+    SSIT_READ_PORT_NUM,
+    SSIT_WRITE_PORT_NUM
+  ))
+
+  val data_sram = Module(new SyncDataModuleTemplate(
+    new SSITDataEntry,
+    SSITSize,
+    SSIT_READ_PORT_NUM,
+    SSIT_WRITE_PORT_NUM
+  ))
+
+  (0 until SSIT_WRITE_PORT_NUM).map(i => {
+    valid_sram.io.wen(i) := false.B
+    valid_sram.io.waddr(i) := DontCare
+    valid_sram.io.wdata(i) := DontCare
+    data_sram.io.wen(i) := false.B
+    data_sram.io.waddr(i) := DontCare
+    data_sram.io.wdata(i) := DontCare
+  })
+
+  val debug_valid = RegInit(VecInit(Seq.fill(SSITSize)(false.B)))
+  val debug_ssid = Reg(Vec(SSITSize, UInt(SSIDWidth.W)))
+  val debug_strict = Reg(Vec(SSITSize, Bool()))
+  if(!env.FPGAPlatform){
+    dontTouch(debug_valid)
+    dontTouch(debug_ssid)
+    dontTouch(debug_strict)
+  }
+
+  val resetCounter = RegInit(0.U(ResetTimeMax2Pow.W))
+  resetCounter := resetCounter + 1.U
+
+  for (i <- 0 until DecodeWidth) {
+    // io.rdata(i).valid := RegNext(valid(io.raddr(i)))
+    // io.rdata(i).ssid := RegNext(ssid(io.raddr(i)))
+    // io.rdata(i).strict := RegNext(strict(io.raddr(i)) && valid(io.raddr(i)))
+
+    // read SSIT in decode stage
+    valid_sram.io.raddr(i) := io.raddr(i)
+    data_sram.io.raddr(i) := io.raddr(i)
+    
+    // gen result in rename stage
+    io.rdata(i).valid := valid_sram.io.rdata(i)
+    io.rdata(i).ssid := data_sram.io.rdata(i).ssid
+    io.rdata(i).strict := data_sram.io.rdata(i).strict
+  }
+
+  // update SSIT if load violation redirect is detected
+
+  // update stage 0: read ssit
+  val memPredUpdateReqValid = RegNext(io.update.valid)
+  val memPredUpdateReqReg = RegEnable(io.update, enable = io.update.valid)
+
+  // when io.update.valid, take over ssit read port
+  when (io.update.valid) {
+    valid_sram.io.raddr(SSIT_UPDATE_LOAD_READ_PORT) := io.update.ldpc
+    valid_sram.io.raddr(SSIT_UPDATE_STORE_READ_PORT) := io.update.stpc
+    data_sram.io.raddr(SSIT_UPDATE_LOAD_READ_PORT) := io.update.ldpc
+    data_sram.io.raddr(SSIT_UPDATE_STORE_READ_PORT) := io.update.stpc
+  }
+
+  // update stage 1: get ssit read result, update ssit data_sram
+
+  // Read result
+  // load has already been assigned with a store set
+  val loadAssigned = valid_sram.io.rdata(SSIT_UPDATE_LOAD_READ_PORT)
+  val loadOldSSID = data_sram.io.rdata(SSIT_UPDATE_LOAD_READ_PORT).ssid
+  val loadStrict = data_sram.io.rdata(SSIT_UPDATE_LOAD_READ_PORT).strict
+  // store has already been assigned with a store set
+  val storeAssigned = valid_sram.io.rdata(SSIT_UPDATE_STORE_READ_PORT)
+  val storeOldSSID = data_sram.io.rdata(SSIT_UPDATE_STORE_READ_PORT).ssid
+  val storeStrict = data_sram.io.rdata(SSIT_UPDATE_STORE_READ_PORT).strict
+  // both the load and the store have already been assigned store sets
+  // but load's store set ID is smaller
+  val winnerSSID = Mux(loadOldSSID < storeOldSSID, loadOldSSID, storeOldSSID)
+  val ssidIsSame = loadOldSSID === storeOldSSID
+
+  // for now we just use lowest bits of ldpc as store set id
+  val ssidAllocate = memPredUpdateReqReg.ldpc(SSIDWidth-1, 0)
+
+  def update_ld_ssit_entry(pc: UInt, valid: Bool, ssid: UInt, strict: Bool) = {
+    valid_sram.io.wen(SSIT_UPDATE_LOAD_WRITE_PORT) := true.B
+    valid_sram.io.waddr(SSIT_UPDATE_LOAD_WRITE_PORT) := pc
+    valid_sram.io.wdata(SSIT_UPDATE_LOAD_WRITE_PORT) := valid
+    data_sram.io.wen(SSIT_UPDATE_LOAD_WRITE_PORT) := true.B
+    data_sram.io.waddr(SSIT_UPDATE_LOAD_WRITE_PORT) := pc
+    data_sram.io.wdata(SSIT_UPDATE_LOAD_WRITE_PORT).ssid := ssid
+    data_sram.io.wdata(SSIT_UPDATE_LOAD_WRITE_PORT).strict := strict
+    debug_valid(pc) := valid
+    debug_ssid(pc) := ssid
+    debug_strict(pc) := strict 
+  }
+
+  def update_st_ssit_entry(pc: UInt, valid: Bool, ssid: UInt, strict: Bool) = {
+    valid_sram.io.wen(SSIT_UPDATE_STORE_WRITE_PORT) := true.B
+    valid_sram.io.waddr(SSIT_UPDATE_STORE_WRITE_PORT) := pc
+    valid_sram.io.wdata(SSIT_UPDATE_STORE_WRITE_PORT):= valid
+    data_sram.io.wen(SSIT_UPDATE_STORE_WRITE_PORT) := true.B
+    data_sram.io.waddr(SSIT_UPDATE_STORE_WRITE_PORT) := pc
+    data_sram.io.wdata(SSIT_UPDATE_STORE_WRITE_PORT).ssid := ssid
+    data_sram.io.wdata(SSIT_UPDATE_STORE_WRITE_PORT).strict := strict
+    debug_valid(pc) := valid
+    debug_ssid(pc) := ssid
+    debug_strict(pc) := strict 
+  }
+
+  // update stage 1
+  when(memPredUpdateReqValid){
+    switch (Cat(loadAssigned, storeAssigned)) {
+      // 1. "If neither the load nor the store has been assigned a store set,
+      // one is allocated and assigned to both instructions."
+      is ("b00".U(2.W)) {
+        update_ld_ssit_entry(
+          pc = memPredUpdateReqReg.ldpc,
+          valid = true.B,
+          ssid = ssidAllocate,
+          strict = false.B
+        )
+        update_st_ssit_entry(
+          pc = memPredUpdateReqReg.stpc,
+          valid = true.B,
+          ssid = ssidAllocate,
+          strict = false.B
+        )
+      }
+      // 2. "If the load has been assigned a store set, but the store has not,
+      // the store is assigned the load’s store set."
+      is ("b10".U(2.W)) {
+        update_st_ssit_entry(
+          pc = memPredUpdateReqReg.stpc,
+          valid = true.B,
+          ssid = loadOldSSID,
+          strict = false.B
+        )
+      }
+      // 3. "If the store has been assigned a store set, but the load has not,
+      // the load is assigned the store’s store set."
+      is ("b01".U(2.W)) {
+        update_ld_ssit_entry(
+          pc = memPredUpdateReqReg.ldpc,
+          valid = true.B,
+          ssid = storeOldSSID,
+          strict = false.B
+        )
+      }
+      // 4. "If both the load and the store have already been assigned store sets,
+      // one of the two store sets is declared the "winner".
+      // The instruction belonging to the loser’s store set is assigned the winner’s store set."
+      is ("b11".U(2.W)) {
+        update_ld_ssit_entry(
+          pc = memPredUpdateReqReg.ldpc,
+          valid = true.B,
+          ssid = winnerSSID,
+          strict = false.B
+        )
+        update_st_ssit_entry(
+          pc = memPredUpdateReqReg.stpc,
+          valid = true.B,
+          ssid = winnerSSID,
+          strict = false.B
+        )
+        when(ssidIsSame){
+          data_sram.io.wdata(SSIT_UPDATE_LOAD_READ_PORT).strict := true.B
+          debug_strict(memPredUpdateReqReg.ldpc) := false.B
+        }
+      }
+    }
+  }
+
+  XSPerfAccumulate("ssit_update_lxsx", memPredUpdateReqValid && !loadAssigned && !storeAssigned)
+  XSPerfAccumulate("ssit_update_lysx", memPredUpdateReqValid && loadAssigned && !storeAssigned)
+  XSPerfAccumulate("ssit_update_lxsy", memPredUpdateReqValid && !loadAssigned && storeAssigned)
+  XSPerfAccumulate("ssit_update_lysy", memPredUpdateReqValid && loadAssigned && storeAssigned)
+  XSPerfAccumulate("ssit_update_should_strict", memPredUpdateReqValid && ssidIsSame && loadAssigned && storeAssigned)
+  XSPerfAccumulate("ssit_update_strict_failed", 
+    memPredUpdateReqValid && ssidIsSame && loadStrict && loadAssigned && storeAssigned
+  ) // should be zero
+
+  // reset period: ResetTimeMax2Pow
+  val resetStepCounter = RegInit(0.U((log2Up(SSITSize)+1).W))
+  val resetStepCounterFull = resetStepCounter(log2Up(SSITSize))
+  val s_idle :: s_flush :: Nil = Enum(2)
+  val state = RegInit(s_flush)
+
+  switch (state) {
+    is(s_idle) {
+      when(resetCounter(ResetTimeMax2Pow-1, ResetTimeMin2Pow)(RegNext(io.csrCtrl.lvpred_timeout))) {
+        state := s_flush
+        resetCounter := 0.U
+      }
+    }
+    is(s_flush) {
+      when(resetStepCounterFull) {
+        state := s_idle // reset finished
+        resetStepCounter := 0.U
+      }.otherwise{
+        valid_sram.io.wen(SSIT_MISC_WRITE_PORT) := true.B
+        valid_sram.io.waddr(SSIT_MISC_WRITE_PORT) := resetStepCounter
+        valid_sram.io.wdata(SSIT_MISC_WRITE_PORT) := false.B
+        debug_valid(resetStepCounter) := false.B
+        resetStepCounter := resetStepCounter + 1.U
+      }
+    }
+  }
+
+  // debug
+  for (i <- 0 until StorePipelineWidth) {
+    when (memPredUpdateReqReg.valid) {
+      XSDebug("%d: SSIT update: load pc %x store pc %x\n", GTimer(), memPredUpdateReqReg.ldpc, memPredUpdateReqReg.stpc)
+      XSDebug("%d: SSIT update: load valid %b ssid %x  store valid %b ssid %x\n", GTimer(), loadAssigned, loadOldSSID, storeAssigned, storeOldSSID)
+    }
+  }
+}
+
+
+// Last Fetched Store Table Entry
+class LFSTEntry(implicit p: Parameters) extends XSBundle  {
+  val valid = Bool()
+  val robIdx = new RobPtr
+}
+
+class LFSTReq(implicit p: Parameters) extends XSBundle {
+  val isstore = Bool()
+  val ssid = UInt(SSIDWidth.W) // use ssid to lookup LFST
+  val robIdx = new RobPtr
+}
+
+class LFSTResp(implicit p: Parameters) extends XSBundle {
+  val shouldWait = Bool()
+  val robIdx = new RobPtr
+}
+
+class DispatchLFSTIO(implicit p: Parameters) extends XSBundle {
+  val req = Vec(RenameWidth, Valid(new LFSTReq))
+  val resp = Vec(RenameWidth, Flipped(Valid(new LFSTResp)))
+}
+
+// Last Fetched Store Table
+class LFST(implicit p: Parameters) extends XSModule {
+  val io = IO(new Bundle {
+    // when redirect, mark canceled store as invalid
+    val redirect = Input(Valid(new Redirect))
+    val dispatch = Flipped(new DispatchLFSTIO)
+    // when store issued, mark store as invalid
+    val storeIssue = Vec(exuParameters.StuCnt, Flipped(Valid(new ExuInput)))
+    val csrCtrl = Input(new CustomCSRCtrlIO)
+  })
+
+  val validVec = RegInit(VecInit(Seq.fill(LFSTSize)(VecInit(Seq.fill(LFSTWidth)(false.B)))))
+  val robIdxVec = Reg(Vec(LFSTSize, Vec(LFSTWidth, new RobPtr)))
+  val allocPtr = RegInit(VecInit(Seq.fill(LFSTSize)(0.U(log2Up(LFSTWidth).W))))
+  val valid = Wire(Vec(LFSTSize, Bool()))
+  (0 until LFSTSize).map(i => {
+    valid(i) := validVec(i).asUInt.orR
+  })
+
+  // read LFST in rename stage
+  for (i <- 0 until RenameWidth) {
+    io.dispatch.resp(i).valid := io.dispatch.req(i).valid
+
+    // If store-load pair is in the same dispatch bundle, loadWaitBit should also be set for load
+    val hitInDispatchBundleVec = if(i > 0){
+      WireInit(VecInit((0 until i).map(j =>
+        io.dispatch.req(j).valid &&
+        io.dispatch.req(j).bits.isstore &&
+        io.dispatch.req(j).bits.ssid === io.dispatch.req(i).bits.ssid
+      )))
+    } else {
+      WireInit(VecInit(Seq(false.B))) // DontCare
+    }
+    val hitInDispatchBundle = hitInDispatchBundleVec.asUInt.orR
+    // Check if store set is valid in LFST
+    io.dispatch.resp(i).bits.shouldWait := (
+        (valid(io.dispatch.req(i).bits.ssid) || hitInDispatchBundle) && 
+        io.dispatch.req(i).valid &&
+        (!io.dispatch.req(i).bits.isstore || io.csrCtrl.storeset_wait_store)
+      ) && !io.csrCtrl.lvpred_disable || io.csrCtrl.no_spec_load
+    io.dispatch.resp(i).bits.robIdx := robIdxVec(io.dispatch.req(i).bits.ssid)(allocPtr(io.dispatch.req(i).bits.ssid)-1.U)
+    if(i > 0){
+      (0 until i).map(j =>
+        when(hitInDispatchBundleVec(j)){
+          io.dispatch.resp(i).bits.robIdx := io.dispatch.req(i).bits.robIdx
+        }
+      )
+    }
+  }
+
+  // when store is issued, mark it as invalid
+  (0 until exuParameters.StuCnt).map(i => {
+    // TODO: opt timing
+    (0 until LFSTWidth).map(j => {
+      when(io.storeIssue(i).valid && io.storeIssue(i).bits.uop.robIdx.value === robIdxVec(io.storeIssue(i).bits.uop.cf.ssid)(j).value){
+        validVec(io.storeIssue(i).bits.uop.cf.ssid)(j) := false.B
+      }
+    })
+  })
+
+  // when store is dispatched, mark it as valid
+  (0 until RenameWidth).map(i => {
+    when(io.dispatch.req(i).valid && io.dispatch.req(i).bits.isstore){
+      val waddr = io.dispatch.req(i).bits.ssid
+      val wptr = allocPtr(waddr)
+      allocPtr(waddr) := allocPtr(waddr) + 1.U
+      validVec(waddr)(wptr) := true.B
+      robIdxVec(waddr)(wptr) := io.dispatch.req(i).bits.robIdx
+    }
+  })
+
+  // when redirect, cancel store influenced
+  (0 until LFSTSize).map(i => {
+    (0 until LFSTWidth).map(j => {
+      when(robIdxVec(i)(j).needFlush(io.redirect)){
+        validVec(i)(j) := false.B
+      }
+    })
+  })
+
+  // recover robIdx after squash
+  // behavior model, to be refactored later 
+  when(RegNext(io.redirect.fire())) {
+    (0 until LFSTSize).map(i => {
+      (0 until LFSTWidth).map(j => {
+        val check_position = WireInit(allocPtr(i) + (j+1).U)
+        when(!validVec(i)(check_position)){
+          allocPtr(i) := check_position
+        }
+      })
+    })
+  }
+}
\ No newline at end of file
diff --git a/src/main/scala/xiangshan/backend/decode/WaitTable.scala b/src/main/scala/xiangshan/mem/mdp/WaitTable.scala
similarity index 77%
rename from src/main/scala/xiangshan/backend/decode/WaitTable.scala
rename to src/main/scala/xiangshan/mem/mdp/WaitTable.scala
index 9cc12a126e4..9009ce0aba5 100644
--- a/src/main/scala/xiangshan/backend/decode/WaitTable.scala
+++ b/src/main/scala/xiangshan/mem/mdp/WaitTable.scala
@@ -14,7 +14,7 @@
 * See the Mulan PSL v2 for more details.
 ***************************************************************************************/
 
-package xiangshan.backend.decode
+package xiangshan.mem.mdp
 
 import chipsalliance.rocketchip.config.Parameters
 import chisel3._
@@ -22,15 +22,18 @@ import chisel3.util._
 import xiangshan._
 import utils._
 
-// 21264-like wait table
+// 21264-like wait table, uses 2-bit counter
 class WaitTable(implicit p: Parameters) extends XSModule {
   val io = IO(new Bundle {
+    // to decode
     val raddr = Vec(DecodeWidth, Input(UInt(MemPredPCWidth.W))) // decode pc(VaddrBits-1, 1)
     val rdata = Vec(DecodeWidth, Output(Bool())) // loadWaitBit
-    val update = Vec(StorePipelineWidth, Input(new MemPredUpdateReq)) // RegNext should be added outside
+    val update = Input(new MemPredUpdateReq) // RegNext should be added outside
     val csrCtrl = Input(new CustomCSRCtrlIO)
   })
 
+  require(DecodeWidth == RenameWidth)
+
   val data = RegInit(VecInit(Seq.fill(WaitTableSize)(0.U(2.W))))
   val resetCounter = RegInit(0.U(ResetTimeMax2Pow.W))
   resetCounter := resetCounter + 1.U
@@ -40,13 +43,10 @@ class WaitTable(implicit p: Parameters) extends XSModule {
     io.rdata(i) := (data(io.raddr(i))(LWTUse2BitCounter.B.asUInt) || io.csrCtrl.no_spec_load) && !io.csrCtrl.lvpred_disable
   }
 
-  // write ports (with priority)
-  (0 until StorePipelineWidth).map(i => {
-    when(io.update(i).valid){
-      data(io.update(i).waddr) := Cat(data(io.update(i).waddr)(0), true.B)
-    }
-  })
-
+  // write port
+  when(io.update.valid){
+    data(io.update.waddr) := Cat(data(io.update.waddr)(0), true.B)
+  }
 
   // reset period: ResetTimeMax2Pow
   when(resetCounter(ResetTimeMax2Pow-1, ResetTimeMin2Pow)(RegNext(io.csrCtrl.lvpred_timeout))) {
@@ -57,10 +57,8 @@ class WaitTable(implicit p: Parameters) extends XSModule {
   }
 
   // debug
-  for (i <- 0 until StorePipelineWidth) {
-    when (io.update(i).valid) {
-      XSDebug("%d: waittable update: pc %x data: %x\n", GTimer(), io.update(i).waddr, io.update(i).wdata)
-    }
+  when (io.update.valid) {
+    XSDebug("%d: waittable update: pc %x data: %x\n", GTimer(), io.update.waddr, io.update.wdata)
   }
 
   XSPerfAccumulate("wait_table_bit_set", PopCount(data.map(d => d(1))))

PATCH_EOF
