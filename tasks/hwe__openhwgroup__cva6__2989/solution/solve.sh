#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/config/gen_from_riscv_config/scripts/libs/utils.py b/config/gen_from_riscv_config/scripts/libs/utils.py
index 796a6057ce..93a57452e6 100644
--- a/config/gen_from_riscv_config/scripts/libs/utils.py
+++ b/config/gen_from_riscv_config/scripts/libs/utils.py
@@ -1273,7 +1273,11 @@ def returnDocument(self):
                     if isinstance(RegElement.get("address", None), str)
                     else hex(RegElement.get("address", None))
                 )
-                reset = hex(RegElement.get("reset-val", ""))
+
+                if RegElement.get("reset-val", "") != "":
+                  reset = hex(RegElement.get("reset-val", ""))
+                else:
+                  print(regName, "reset val not defined")
 
                 access = RegElement.get("priv_mode", "")
                 if Registers.get(register, {}).get("description", "") is not None:
diff --git a/core/cva6_mmu/cva6_mmu.sv b/core/cva6_mmu/cva6_mmu.sv
index 6f9002c6aa..33aeee52d1 100644
--- a/core/cva6_mmu/cva6_mmu.sv
+++ b/core/cva6_mmu/cva6_mmu.sv
@@ -170,7 +170,7 @@ module cva6_mmu
   // Assignments
 
   assign itlb_lu_access = icache_areq_i.fetch_req;
-  assign dtlb_lu_access = lsu_req_i;
+  assign dtlb_lu_access = lsu_req_i & !misaligned_ex_i.valid;
   assign itlb_lu_asid   = v_i ? vs_asid_i : asid_i;
   assign dtlb_lu_asid   = (ld_st_v_i || flush_tlb_vvma_i) ? vs_asid_i : asid_i;
 

PATCH_EOF
