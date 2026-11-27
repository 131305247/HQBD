#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/ready-to-run b/ready-to-run
index 6b4bcff413d..9dbab209682 160000
--- a/ready-to-run
+++ b/ready-to-run
@@ -1,1 +1,1 @@
-Subproject commit 6b4bcff413dd2f3c091b67f0a81ec15742d765a9
+Subproject commit 9dbab2096828adba27f31ea96e5e89154a68e629
diff --git a/scripts/xiangshan.py b/scripts/xiangshan.py
index dc4774d2772..eedd6397afe 100644
--- a/scripts/xiangshan.py
+++ b/scripts/xiangshan.py
@@ -246,6 +246,7 @@ def __get_ci_misc(self, name=None):
             "pmp/pmp.riscv.bin",
             "asid/asid.bin",
             "isa_misc/xret_clear_mprv.bin",
+            "isa_misc/satp_ppn.bin",
             "cache-management/softprefetch-riscv64-noop.bin"
         ]
         misc_tests = map(lambda x: os.path.join(base_dir, x), workloads)
diff --git a/src/main/scala/xiangshan/backend/fu/CSR.scala b/src/main/scala/xiangshan/backend/fu/CSR.scala
index 7fc68e62d99..304d6aaa06c 100644
--- a/src/main/scala/xiangshan/backend/fu/CSR.scala
+++ b/src/main/scala/xiangshan/backend/fu/CSR.scala
@@ -502,6 +502,7 @@ class CSR(implicit p: Parameters) extends FunctionUnit with HasCSRConst with PMP
     GenMask(XLEN - 2, 36) | // WPRI
     GenMask(35, 32)       | // SXL and UXL cannot be changed
     GenMask(31, 23)       | // WPRI
+    GenMask(16, 15)       | // XS is read-only
     GenMask(10, 9)        | // WPRI
     GenMask(6)            | // WPRI
     GenMask(2)              // WPRI
@@ -546,7 +547,7 @@ class CSR(implicit p: Parameters) extends FunctionUnit with HasCSRConst with PMP
   // val satpMask = "h80000fffffffffff".U(XLEN.W) // disable asid, mode can only be 8 / 0
   // TODO: use config to control the length of asid
   // val satpMask = "h8fffffffffffffff".U(XLEN.W) // enable asid, mode can only be 8 / 0
-  val satpMask = Cat("h8".U(4.W),Asid_true_mask(AsidLength),"hfffffffffff".U((XLEN - 4 - 16).W))
+  val satpMask = Cat("h8".U(Satp_Mode_len.W), satp_part_wmask(Satp_Asid_len, AsidLength), satp_part_wmask(Satp_Addr_len, PAddrBits-12))
   val sepc = RegInit(UInt(XLEN.W), 0.U)
   // Page 60 in riscv-priv: The low bit of sepc (sepc[0]) is always zero.
   val sepcMask = ~(0x1.U(XLEN.W))
diff --git a/src/main/scala/xiangshan/backend/fu/util/CSRConst.scala b/src/main/scala/xiangshan/backend/fu/util/CSRConst.scala
index 19561217cd6..55370368347 100644
--- a/src/main/scala/xiangshan/backend/fu/util/CSRConst.scala
+++ b/src/main/scala/xiangshan/backend/fu/util/CSRConst.scala
@@ -215,20 +215,12 @@ trait HasCSRConst {
 
   def IRQ_DEBUG = 12
 
-  val Asid_true_len = 16
-  
-  def Asid_true_mask(AsidLength : Int) : UInt = {
-    val res = Wire(Vec(Asid_true_len,Bool()))
-    (0 until Asid_true_len).map(i => {
-      res(i) := (i <= AsidLength).B
-  })
-    Cat(res.reverse)
-  // val zero = "h0".U(1.W)
-  // val one = "h1".U(1.W)
-  // val mask_high = Fill(Asid_true_len - AsidLength, zero)
-  // val mask_low  = Fill(AsidLength, one)
-
-  // Cat(mask_high, mask_low)
+  val Satp_Mode_len = 4
+  val Satp_Asid_len = 16
+  val Satp_Addr_len = 44
+  def satp_part_wmask(max_length: Int, length: Int) : UInt = {
+    require(length > 0 && length <= max_length)
+    ((1L << length) - 1).U(max_length.W)
   }
 
   val IntPriority = Seq(

PATCH_EOF
