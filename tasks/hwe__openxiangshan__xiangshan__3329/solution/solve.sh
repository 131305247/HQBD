#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/scala/xiangshan/frontend/IFU.scala b/src/main/scala/xiangshan/frontend/IFU.scala
index 52af5874e76..16e6a68fddd 100644
--- a/src/main/scala/xiangshan/frontend/IFU.scala
+++ b/src/main/scala/xiangshan/frontend/IFU.scala
@@ -231,9 +231,6 @@ class NewIFU(implicit p: Parameters) extends XSModule
   val frontendTrigger = Module(new FrontendTrigger)
   val (checkerIn, checkerOutStage1, checkerOutStage2)         = (predChecker.io.in, predChecker.io.out.stage1Out,predChecker.io.out.stage2Out)
 
-  io.iTLBInter.req_kill := false.B
-  io.iTLBInter.resp.ready := true.B
-
   /**
     ******************************************************************************
     * IFU Stage 0
@@ -657,48 +654,50 @@ class NewIFU(implicit p: Parameters) extends XSModule
     }
 
     is(m_sendTLB){
-      when( io.iTLBInter.req.valid && !io.iTLBInter.resp.bits.miss ){
-        mmio_state := m_tlbResp
-      }
+      mmio_state := Mux(io.iTLBInter.req.fire, m_tlbResp, m_sendTLB)
     }
 
     is(m_tlbResp){
-      val tlbExept = io.iTLBInter.resp.bits.excp(0).pf.instr ||
-                     io.iTLBInter.resp.bits.excp(0).af.instr ||
-                     io.iTLBInter.resp.bits.excp(0).gpf.instr
-      mmio_state         := Mux(tlbExept, m_waitCommit, m_sendPMP)
-      mmio_resend_addr   := io.iTLBInter.resp.bits.paddr(0)
-      mmio_resend_af     := mmio_resend_af || io.iTLBInter.resp.bits.excp(0).af.instr
-      mmio_resend_pf     := mmio_resend_pf || io.iTLBInter.resp.bits.excp(0).pf.instr
-      mmio_resend_gpf    := mmio_resend_gpf || io.iTLBInter.resp.bits.excp(0).gpf.instr
-      mmio_resend_gpaddr := io.iTLBInter.resp.bits.gpaddr(0)
+      when(io.iTLBInter.resp.fire) {
+        // we are using a blocked tlb, so resp.fire must have !resp.bits.miss
+        assert(!io.iTLBInter.resp.bits.miss, "blocked mode iTLB miss when resp.fire")
+        val tlbExcp = io.iTLBInter.resp.bits.excp(0).pf.instr ||
+                      io.iTLBInter.resp.bits.excp(0).af.instr ||
+                      io.iTLBInter.resp.bits.excp(0).gpf.instr
+        // if tlb has exception, abort checking pmp, just send instr & exception to ibuffer and wait for commit
+        mmio_state         := Mux(tlbExcp, m_waitCommit, m_sendPMP)
+        // also save itlb response
+        mmio_resend_addr   := io.iTLBInter.resp.bits.paddr(0)
+        mmio_resend_af     := mmio_resend_af || io.iTLBInter.resp.bits.excp(0).af.instr
+        mmio_resend_pf     := mmio_resend_pf || io.iTLBInter.resp.bits.excp(0).pf.instr
+        mmio_resend_gpf    := mmio_resend_gpf || io.iTLBInter.resp.bits.excp(0).gpf.instr
+        mmio_resend_gpaddr := io.iTLBInter.resp.bits.gpaddr(0)
+      }
     }
 
     is(m_sendPMP){
       val pmpExcpAF = io.pmp.resp.instr || !io.pmp.resp.mmio
       mmio_state     := Mux(pmpExcpAF, m_waitCommit, m_resendReq)
-      mmio_resend_af := pmpExcpAF
+      mmio_resend_af := mmio_resend_af || pmpExcpAF
     }
 
     is(m_resendReq){
       mmio_state := Mux(toUncache.fire, m_waitResendResp, m_resendReq)
     }
 
-    is(m_waitResendResp){
-      when(fromUncache.fire){
-          mmio_state      := m_waitCommit
-          f3_mmio_data(1) := fromUncache.bits.data(15,0)
+    is(m_waitResendResp) {
+      when(fromUncache.fire) {
+        mmio_state      := m_waitCommit
+        f3_mmio_data(1) := fromUncache.bits.data(15,0)
       }
     }
 
-    is(m_waitCommit){
-      when(mmio_commit){
-          mmio_state := m_commited
-      }
+    is(m_waitCommit) {
+      mmio_state := Mux(mmio_commit, m_commited, m_waitCommit)
     }
 
     //normal mmio instruction
-    is(m_commited){
+    is(m_commited) {
       mmio_state         := m_idle
       mmio_is_RVC        := false.B
       mmio_resend_addr   := 0.U
@@ -711,7 +710,7 @@ class NewIFU(implicit p: Parameters) extends XSModule
 
   // Exception or flush by older branch prediction
   // Condition is from RegNext(fromFtq.redirect), 1 cycle after backend rediect
-  when(f3_ftq_flush_self || f3_ftq_flush_by_older)  {
+  when(f3_ftq_flush_self || f3_ftq_flush_by_older) {
     mmio_state         := m_idle
     mmio_is_RVC        := false.B
     mmio_resend_addr   := 0.U
@@ -722,24 +721,28 @@ class NewIFU(implicit p: Parameters) extends XSModule
     f3_mmio_data.map(_ := 0.U)
   }
 
-  toUncache.valid     :=  ((mmio_state === m_sendReq) || (mmio_state === m_resendReq)) && f3_req_is_mmio
+  toUncache.valid     := ((mmio_state === m_sendReq) || (mmio_state === m_resendReq)) && f3_req_is_mmio
   toUncache.bits.addr := Mux((mmio_state === m_resendReq), mmio_resend_addr, f3_paddrs(0))
   fromUncache.ready   := true.B
 
-  io.iTLBInter.req.valid         := (mmio_state === m_sendTLB) && f3_req_is_mmio
-  io.iTLBInter.req.bits.size     := 3.U
-  io.iTLBInter.req.bits.vaddr    := f3_resend_vaddr
-  io.iTLBInter.req.bits.debug.pc := f3_resend_vaddr
-  io.iTLBInter.req.bits.hyperinst:= DontCare
-  io.iTLBInter.req.bits.hlvx     := DontCare
-
-  io.iTLBInter.req.bits.kill                := false.B // IFU use itlb for mmio, doesn't need sync, set it to false
-  io.iTLBInter.req.bits.cmd                 := TlbCmd.exec
-  io.iTLBInter.req.bits.memidx              := DontCare
-  io.iTLBInter.req.bits.debug.robIdx        := DontCare
-  io.iTLBInter.req.bits.no_translate        := false.B
-  io.iTLBInter.req.bits.debug.isFirstIssue  := DontCare
-  io.iTLBInter.req.bits.pmp_addr            := DontCare
+  // send itlb request in m_sendTLB state
+  io.iTLBInter.req.valid                   := (mmio_state === m_sendTLB) && f3_req_is_mmio
+  io.iTLBInter.req.bits.size               := 3.U
+  io.iTLBInter.req.bits.vaddr              := f3_resend_vaddr
+  io.iTLBInter.req.bits.debug.pc           := f3_resend_vaddr
+  io.iTLBInter.req.bits.cmd                := TlbCmd.exec
+  io.iTLBInter.req.bits.kill               := false.B // IFU use itlb for mmio, doesn't need sync, set it to false
+  io.iTLBInter.req.bits.no_translate       := false.B
+  io.iTLBInter.req.bits.hyperinst          := DontCare
+  io.iTLBInter.req.bits.hlvx               := DontCare
+  io.iTLBInter.req.bits.memidx             := DontCare
+  io.iTLBInter.req.bits.debug.robIdx       := DontCare
+  io.iTLBInter.req.bits.debug.isFirstIssue := DontCare
+  io.iTLBInter.req.bits.pmp_addr           := DontCare
+  // whats the difference between req_kill and req.bits.kill?
+  io.iTLBInter.req_kill := false.B
+  // wait for itlb response in m_tlbResp state
+  io.iTLBInter.resp.ready := (mmio_state === m_tlbResp) && f3_req_is_mmio
 
   io.pmp.req.valid := (mmio_state === m_sendPMP) && f3_req_is_mmio
   io.pmp.req.bits.addr  := mmio_resend_addr

PATCH_EOF
