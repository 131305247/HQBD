#!/bin/bash
set -euo pipefail
cd /home/xiangshan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/Makefile b/Makefile
index 264df1c3990..30b66c200e9 100644
--- a/Makefile
+++ b/Makefile
@@ -54,7 +54,15 @@ SIM_TOP_V = $(BUILD_DIR)/$(SIM_TOP).v
 $(SIM_TOP_V): $(SCALA_FILE) $(TEST_FILE)
 	mkdir -p $(@D)
 	date -R
-	mill XiangShan.test.runMain $(SIMTOP) -X verilog -td $(@D) --full-stacktrace --output-file $(@F) $(SIM_ARGS)
+	mill XiangShan.test.runMain $(SIMTOP) -td $(@D) --full-stacktrace --output-file $(@F) --infer-rw --repl-seq-mem -c:$(SIMTOP):-o:$(@D)/$(@F).conf $(SIM_ARGS)
+	$(MEM_GEN) $(@D)/$(@F).conf --output_file $(@D)/$(@F).sram.v
+	@git log -n 1 >> .__head__
+	@git diff >> .__diff__
+	@sed -i 's/^/\/\// ' .__head__
+	@sed -i 's/^/\/\//' .__diff__
+	@cat .__head__ .__diff__ $@ $(@D)/$(@F).sram.v > .__out__
+	@mv .__out__ $@
+	@rm .__head__ .__diff__
 	sed -i '/module XSSimTop/,/endmodule/d' $(SIM_TOP_V)
 	sed -i -e 's/$$fatal/xs_assert(`__LINE__)/g' $(SIM_TOP_V)
 	date -R
@@ -114,14 +122,17 @@ endif
 
 # --trace
 VERILATOR_FLAGS = --top-module $(EMU_TOP) \
-  +define+VERILATOR=1 \
-  +define+PRINTF_COND=1 \
-  +define+RANDOMIZE_REG_INIT \
-  +define+RANDOMIZE_MEM_INIT \
-  $(VEXTRA_FLAGS) \
-  --assert \
-  --stats-vars \
-  --output-split 30000 \
+  +define+VERILATOR=1                     \
+  +define+PRINTF_COND=1                   \
+  +define+RANDOMIZE_REG_INIT              \
+  +define+RANDOMIZE_MEM_INIT              \
+  +define+RANDOMIZE_GARBAGE_ASSIGN        \
+  +define+RANDOMIZE_DELAY=0               \
+  $(VEXTRA_FLAGS)                         \
+  -Wno-STMTDLY -Wno-WIDTH                 \
+  --assert                                \
+  --stats-vars                            \
+  --output-split 30000                    \
   --output-split-cfuncs 30000
 
 EMU_MK := $(BUILD_DIR)/emu-compile/V$(EMU_TOP).mk
diff --git a/src/main/scala/xiangshan/cache/ICache.scala b/src/main/scala/xiangshan/cache/ICache.scala
index 19a52776d97..0db14450c1a 100644
--- a/src/main/scala/xiangshan/cache/ICache.scala
+++ b/src/main/scala/xiangshan/cache/ICache.scala
@@ -179,6 +179,7 @@ class ICacheMetaArray extends ICacheArray
     set=nSets,
     way=nWays,
     shouldReset = true,
+    holdRead = true,
     singlePort = true
   ))
 
@@ -219,6 +220,7 @@ class ICacheDataArray extends ICacheArray
     UInt(dataEntryBits.W),
     set=nSets,
     way = 1,
+    holdRead = true,
     singlePort = true
   ))}}
 
diff --git a/src/main/scala/xiangshan/cache/L1plusCache.scala b/src/main/scala/xiangshan/cache/L1plusCache.scala
index be693edb648..44acf2610e8 100644
--- a/src/main/scala/xiangshan/cache/L1plusCache.scala
+++ b/src/main/scala/xiangshan/cache/L1plusCache.scala
@@ -145,9 +145,9 @@ class L1plusCacheDataArray extends L1plusCacheModule {
 
   for (w <- 0 until nWays) {
     val array = List.fill(bankNum)(Module(new SRAMTemplate(UInt((bankRows * rowBits).W), set=nSets, way=1,
-      shouldReset=false, holdRead=false, singlePort=singlePort)))
+      shouldReset=false, holdRead=true, singlePort=singlePort)))
     val codeArray = Module(new SRAMTemplate(UInt((blockRows *codeWidth).W), set=nSets, way=1,
-      shouldReset=false, holdRead=false, singlePort=singlePort))
+      shouldReset=false, holdRead=true, singlePort=singlePort))
     // data write
     for (b <- 0 until bankNum){
       val respData = VecInit(io.write.bits.data.map{row => row(rowBits - 1, 0)}).asUInt
@@ -243,7 +243,7 @@ class L1plusCacheMetadataArray extends L1plusCacheModule {
 
   def encTagBits = cacheParams.tagCode.width(tagBits)
   val tag_array = Module(new SRAMTemplate(UInt(encTagBits.W), set=nSets, way=nWays,
-    shouldReset=false, holdRead=false, singlePort=true))
+    shouldReset=false, holdRead=true, singlePort=true))
   val valid_array = Reg(Vec(nSets, UInt(nWays.W)))
   when (reset.toBool || io.flush) {
     for (i <- 0 until nSets) {

PATCH_EOF
