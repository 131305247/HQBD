#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
index 7e17d2628a227..56ad6490f39b0 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
@@ -164,7 +164,7 @@ package flash_ctrl_pkg;
   };
 
   // hardware interface memory protection rules
-  parameter int HwInfoRules = 3;
+  parameter int HwInfoRules = 5;
   parameter int HwDataRules = 1;
 
   parameter info_page_cfg_t CfgAllowRead = '{
@@ -200,10 +200,22 @@ package flash_ctrl_pkg;
        cfg:   CfgAllowRead
      },
 
+    '{
+       page:  SeedInfoPageSel[CreatorSeedIdx],
+       phase: PhaseRma,
+       cfg:   CfgAllowReadProgErase
+     },
+
     '{
        page:  SeedInfoPageSel[OwnerSeedIdx],
        phase: PhaseRma,
        cfg:   CfgAllowReadProgErase
+     },
+
+    '{
+       page:  IsolatedPageSel,
+       phase: PhaseRma,
+       cfg:   CfgAllowReadProgErase
      }
   };
 
@@ -391,8 +403,16 @@ package flash_ctrl_pkg;
   } rma_wipe_entry_t;
 
   // entries to be wiped
-  parameter int WipeEntries = 3;
+  parameter int WipeEntries = 5;
   parameter rma_wipe_entry_t RmaWipeEntries[WipeEntries] = '{
+    '{
+       bank: SeedBank,
+       part: FlashPartInfo,
+       info_sel: SeedInfoSel,
+       start_page: {1'b0, CreatorInfoPage},
+       num_pages: 1
+     },
+
     '{
        bank: SeedBank,
        part: FlashPartInfo,
@@ -401,6 +421,14 @@ package flash_ctrl_pkg;
        num_pages: 1
      },
 
+    '{
+       bank: SeedBank,
+       part: FlashPartInfo,
+       info_sel: SeedInfoSel,
+       start_page: {1'b0, IsolatedInfoPage},
+       num_pages: 1
+     },
+
     '{
        bank: 0,
        part: FlashPartData,
diff --git a/hw/ip/flash_ctrl/doc/_index.md b/hw/ip/flash_ctrl/doc/_index.md
index 0df2958fb3971..a700b9ded2d64 100644
--- a/hw/ip/flash_ctrl/doc/_index.md
+++ b/hw/ip/flash_ctrl/doc/_index.md
@@ -173,6 +173,15 @@ When an RMA entry request is received from the life cycle manager, the flash con
 The flash controller then initiates RMA entry process and notifies the life cycle controller when it is complete.
 Unlike the seed phase, after the RMA phase, the flash controller does not grant control back to software as the system is expected to reboot after an RMA attempt.
 
+#### RMA Entry
+During RMA entry, the flash controller "wipes" the contents of the following
+- Creator partition
+- Owner partition
+- Isolated partition
+- All data partitions
+
+This process ensures that after RMA there is no sensitive information left that can be made use on the tester.
+
 #### Memory Protection
 
 Flash memory protection is handled differently depending on what type of partition is accessed.
@@ -317,7 +326,7 @@ This sections details the default settings used by the flash controller:
 * Size of information partition type 1: 1 page
 * Size of information partition type 2: 2 pages
 * Secret partition 0 (used for creator): Bank 0, information partition 0, page 1
-* Secret partition 1 (used for creator): Bank 0, information partition 0, page 2
+* Secret partition 1 (used for owner): Bank 0, information partition 0, page 2
 * Isolated partition: Bank 0, information partition 0, page 3
 
 ## Hardware Interfaces
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
index cb066858e79cf..07a941b5a3304 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
@@ -164,7 +164,7 @@ package flash_ctrl_pkg;
   };
 
   // hardware interface memory protection rules
-  parameter int HwInfoRules = 3;
+  parameter int HwInfoRules = 5;
   parameter int HwDataRules = 1;
 
   parameter info_page_cfg_t CfgAllowRead = '{
@@ -200,10 +200,22 @@ package flash_ctrl_pkg;
        cfg:   CfgAllowRead
      },
 
+    '{
+       page:  SeedInfoPageSel[CreatorSeedIdx],
+       phase: PhaseRma,
+       cfg:   CfgAllowReadProgErase
+     },
+
     '{
        page:  SeedInfoPageSel[OwnerSeedIdx],
        phase: PhaseRma,
        cfg:   CfgAllowReadProgErase
+     },
+
+    '{
+       page:  IsolatedPageSel,
+       phase: PhaseRma,
+       cfg:   CfgAllowReadProgErase
      }
   };
 
@@ -391,8 +403,16 @@ package flash_ctrl_pkg;
   } rma_wipe_entry_t;
 
   // entries to be wiped
-  parameter int WipeEntries = 3;
+  parameter int WipeEntries = 5;
   parameter rma_wipe_entry_t RmaWipeEntries[WipeEntries] = '{
+    '{
+       bank: SeedBank,
+       part: FlashPartInfo,
+       info_sel: SeedInfoSel,
+       start_page: {1'b0, CreatorInfoPage},
+       num_pages: 1
+     },
+
     '{
        bank: SeedBank,
        part: FlashPartInfo,
@@ -401,6 +421,14 @@ package flash_ctrl_pkg;
        num_pages: 1
      },
 
+    '{
+       bank: SeedBank,
+       part: FlashPartInfo,
+       info_sel: SeedInfoSel,
+       start_page: {1'b0, IsolatedInfoPage},
+       num_pages: 1
+     },
+
     '{
        bank: 0,
        part: FlashPartData,
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
index 606d0e1c6ec8e..175837a856357 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
@@ -170,7 +170,7 @@ package flash_ctrl_pkg;
   };
 
   // hardware interface memory protection rules
-  parameter int HwInfoRules = 3;
+  parameter int HwInfoRules = 5;
   parameter int HwDataRules = 1;
 
   parameter info_page_cfg_t CfgAllowRead = '{
@@ -206,10 +206,22 @@ package flash_ctrl_pkg;
        cfg:   CfgAllowRead
      },
 
+    '{
+       page:  SeedInfoPageSel[CreatorSeedIdx],
+       phase: PhaseRma,
+       cfg:   CfgAllowReadProgErase
+     },
+
     '{
        page:  SeedInfoPageSel[OwnerSeedIdx],
        phase: PhaseRma,
        cfg:   CfgAllowReadProgErase
+     },
+
+    '{
+       page:  IsolatedPageSel,
+       phase: PhaseRma,
+       cfg:   CfgAllowReadProgErase
      }
   };
 
@@ -397,8 +409,16 @@ package flash_ctrl_pkg;
   } rma_wipe_entry_t;
 
   // entries to be wiped
-  parameter int WipeEntries = 3;
+  parameter int WipeEntries = 5;
   parameter rma_wipe_entry_t RmaWipeEntries[WipeEntries] = '{
+    '{
+       bank: SeedBank,
+       part: FlashPartInfo,
+       info_sel: SeedInfoSel,
+       start_page: {1'b0, CreatorInfoPage},
+       num_pages: 1
+     },
+
     '{
        bank: SeedBank,
        part: FlashPartInfo,
@@ -407,6 +427,14 @@ package flash_ctrl_pkg;
        num_pages: 1
      },
 
+    '{
+       bank: SeedBank,
+       part: FlashPartInfo,
+       info_sel: SeedInfoSel,
+       start_page: {1'b0, IsolatedInfoPage},
+       num_pages: 1
+     },
+
     '{
        bank: 0,
        part: FlashPartData,

PATCH_EOF
