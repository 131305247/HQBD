#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.hjson b/hw/ip/flash_ctrl/data/flash_ctrl.hjson
index c9d54f7bf4ae0..4e47f4d834ec5 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.hjson
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.hjson
@@ -32,27 +32,41 @@
       package: "otp_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_provision_wr_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_creator_seed_sw_rw_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_provision_rd_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_owner_seed_sw_rw_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_iso_flash_wr_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_iso_part_sw_rd_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_iso_part_sw_wr_en"
+      act:     "rcv"
+      package: "lc_ctrl_pkg"
+    },
+
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_seed_hw_rd_en"
+      act:     "rcv"
+      package: "lc_ctrl_pkg"
+    }
+
     { struct: "lc_flash",
       type: "req_rsp",
       name: "lc",
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
index a59321c462d3f..7e4b57efbaf4c 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
@@ -32,27 +32,41 @@
       package: "otp_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_provision_wr_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_creator_seed_sw_rw_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_provision_rd_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_owner_seed_sw_rw_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_iso_flash_wr_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_iso_part_sw_rd_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_iso_part_sw_wr_en"
+      act:     "rcv"
+      package: "lc_ctrl_pkg"
+    },
+
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_seed_hw_rd_en"
+      act:     "rcv"
+      package: "lc_ctrl_pkg"
+    }
+
     { struct: "lc_flash",
       type: "req_rsp",
       name: "lc",
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
index 64fec9f0dc78d..e28e46948ce70 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
@@ -19,9 +19,11 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   input        rst_otp_ni,
 
   // life cycle interface
-  lc_ctrl_pkg::lc_tx_t lc_provision_wr_en_i,
-  lc_ctrl_pkg::lc_tx_t lc_provision_rd_en_i,
-  lc_ctrl_pkg::lc_tx_t lc_iso_flash_wr_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_creator_seed_sw_rw_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_owner_seed_sw_rw_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_rd_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_wr_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_seed_hw_rd_en_i,
 
   // Bus Interface
   input        tlul_pkg::tl_h2d_t tl_i,
@@ -176,40 +178,59 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   logic lfsr_en;
 
   // life cycle connections
-  lc_ctrl_pkg::lc_tx_t [FlashWrLcLast-1:0] lc_provision_wr_en;
-  lc_ctrl_pkg::lc_tx_t [FlashRdLcLast-1:0] lc_provision_rd_en;
-  lc_ctrl_pkg::lc_tx_t lc_iso_flash_wr_en;
+  lc_ctrl_pkg::lc_tx_t lc_creator_seed_sw_rw_en;
+  lc_ctrl_pkg::lc_tx_t lc_owner_seed_sw_rw_en;
+  lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_rd_en;
+  lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_wr_en;
+  lc_ctrl_pkg::lc_tx_t lc_seed_hw_rd_en;
 
-  // synchronize provision enable into local domain
+  // synchronize enables into local domain
   prim_lc_sync #(
-    .NumCopies(int'(FlashWrLcLast))
-  ) u_lc_provision_wr_en_sync (
+    .NumCopies(1)
+  ) u_lc_creator_seed_sw_rw_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_provision_wr_en_i),
-    .lc_en_o(lc_provision_wr_en)
+    .lc_en_i(lc_creator_seed_sw_rw_en_i),
+    .lc_en_o(lc_creator_seed_sw_rw_en)
   );
 
   prim_lc_sync #(
-    .NumCopies(int'(FlashRdLcLast))
-  ) u_lc_provision_rd_en_sync (
+    .NumCopies(1)
+  ) u_lc_owner_seed_sw_rw_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_provision_rd_en_i),
-    .lc_en_o(lc_provision_rd_en)
+    .lc_en_i(lc_owner_seed_sw_rw_en_i),
+    .lc_en_o(lc_owner_seed_sw_rw_en)
   );
+
   prim_lc_sync #(
     .NumCopies(1)
-  ) u_lc_iso_flash_en_sync (
+  ) u_lc_iso_part_sw_rd_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_iso_flash_wr_en_i),
-    .lc_en_o(lc_iso_flash_wr_en)
+    .lc_en_i(lc_iso_part_sw_rd_en_i),
+    .lc_en_o(lc_iso_part_sw_rd_en)
   );
 
+  prim_lc_sync #(
+    .NumCopies(1)
+  ) u_lc_iso_part_sw_wr_en_sync (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_iso_part_sw_wr_en_i),
+    .lc_en_o(lc_iso_part_sw_wr_en)
+  );
+
+  prim_lc_sync #(
+    .NumCopies(1)
+  ) u_lc_seed_hw_rd_en_sync (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_seed_hw_rd_en_i),
+    .lc_en_o(lc_seed_hw_rd_en)
+  );
 
   prim_lfsr #(
-    .DefaultSeed(),
     .EntropyDw(4),
     .LfsrDw(LfsrWidth),
     .StateOutDw(LfsrWidth)
@@ -307,23 +328,13 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   assign erase_op      = op_type == FlashOpErase;
   assign sw_sel        = if_sel == SwSel;
 
-  // hardware interface
+  // software privilege to creator seed
+  assign creator_seed_priv = lc_creator_seed_sw_rw_en == lc_ctrl_pkg::On;
 
-  // software only has privilege to change creator seed when provision enable is set and
-  // lc provision write enable is used here as creator assets can only be changed when
-  // creator secrets are not yet locked.
-  assign creator_seed_priv = (lc_provision_wr_en[FlashWrLcCreatorSeedPriv] == lc_ctrl_pkg::On);
-
-  // owner seed is under software control and can be modided whenever provision enable is set
-  // read enable is used here as this is mostly under the control of creator software and just
-  // needs to be locked out from specific life cycle states.
-  assign owner_seed_priv = lc_provision_rd_en[FlashRdLcOwnerSeedPriv] == lc_ctrl_pkg::On;
-
-  // the seed is only readable after it has been written and locked.
-  logic seed_rd_en;
-  assign seed_rd_en = lc_provision_wr_en[FlashWrLcMgrIf] == lc_ctrl_pkg::Off &
-                      lc_provision_rd_en[FlashRdLcMgrIf] == lc_ctrl_pkg::On;
+  // software privilege to owner seed
+  assign owner_seed_priv = lc_owner_seed_sw_rw_en == lc_ctrl_pkg::On;
 
+  // hardware interface
   flash_ctrl_lcmgr #(
     .RndCnstAddrKey(RndCnstAddrKey),
     .RndCnstDataKey(RndCnstDataKey)
@@ -335,7 +346,7 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
 
     .init_i(pwrmgr_i.flash_init),
     .init_done_o(pwrmgr_o.flash_done),
-    .provision_en_i(seed_rd_en),
+    .provision_en_i(lc_seed_hw_rd_en == lc_ctrl_pkg::On),
 
     // interface to ctrl arb control ports
     .ctrl_o(hw_ctrl),
@@ -601,10 +612,6 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   % endfor
 
   // qualify reg2hw settings with creator / owner privileges
-  logic iso_flash_wr_en;
-  assign iso_flash_wr_en = lc_provision_wr_en[FlashWrLcInfoCfg] == lc_ctrl_pkg::On |
-                           lc_iso_flash_wr_en == lc_ctrl_pkg::On;
-
   for(genvar i = 0; i < NumBanks; i++) begin : gen_info_priv_bank
     for (genvar j = 0; j < InfoTypes; j++) begin : gen_info_priv_type
       flash_ctrl_info_cfg # (
@@ -614,8 +621,8 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
         .cfgs_i(reg2hw_info_page_cfgs[i][j]),
         .creator_seed_priv_i(creator_seed_priv),
         .owner_seed_priv_i(owner_seed_priv),
-        .iso_flash_wr_en_i(iso_flash_wr_en),
-        .iso_flash_rd_en_i(lc_provision_rd_en[FlashRdLcInfoCfg] == lc_ctrl_pkg::On),
+        .iso_flash_wr_en_i(lc_iso_part_sw_wr_en == lc_ctrl_pkg::On),
+        .iso_flash_rd_en_i(lc_iso_part_sw_rd_en == lc_ctrl_pkg::On),
         .cfgs_o(info_page_cfgs[i][j])
       );
     end
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
index af8611ba9f0f9..83680cae2e684 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
@@ -82,22 +82,6 @@ package flash_ctrl_pkg;
 
   typedef logic [KeyWidth-1:0] flash_key_t;
 
-  // life cycle provision write enable usage
-  typedef enum logic [1:0] {
-    FlashWrLcCreatorSeedPriv,
-    FlashWrLcMgrIf,
-    FlashWrLcInfoCfg,
-    FlashWrLcLast
-  } flash_lc_provision_wr_en_e;
-
-  // life cycle provision read enable usage
-  typedef enum logic [1:0] {
-    FlashRdLcOwnerSeedPriv,
-    FlashRdLcMgrIf,
-    FlashRdLcInfoCfg,
-    FlashRdLcLast
-  } flash_lc_provision_rd_en_e;
-
   // lcmgr phase enum
   typedef enum logic [1:0] {
     PhaseSeed,
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
index 3d09949a97044..2ccdca58be3be 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
@@ -19,9 +19,11 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   input        rst_otp_ni,
 
   // life cycle interface
-  lc_ctrl_pkg::lc_tx_t lc_provision_wr_en_i,
-  lc_ctrl_pkg::lc_tx_t lc_provision_rd_en_i,
-  lc_ctrl_pkg::lc_tx_t lc_iso_flash_wr_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_creator_seed_sw_rw_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_owner_seed_sw_rw_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_rd_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_wr_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_seed_hw_rd_en_i,
 
   // Bus Interface
   input        tlul_pkg::tl_h2d_t tl_i,
@@ -176,40 +178,59 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   logic lfsr_en;
 
   // life cycle connections
-  lc_ctrl_pkg::lc_tx_t [FlashWrLcLast-1:0] lc_provision_wr_en;
-  lc_ctrl_pkg::lc_tx_t [FlashRdLcLast-1:0] lc_provision_rd_en;
-  lc_ctrl_pkg::lc_tx_t lc_iso_flash_wr_en;
+  lc_ctrl_pkg::lc_tx_t lc_creator_seed_sw_rw_en;
+  lc_ctrl_pkg::lc_tx_t lc_owner_seed_sw_rw_en;
+  lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_rd_en;
+  lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_wr_en;
+  lc_ctrl_pkg::lc_tx_t lc_seed_hw_rd_en;
 
-  // synchronize provision enable into local domain
+  // synchronize enables into local domain
   prim_lc_sync #(
-    .NumCopies(int'(FlashWrLcLast))
-  ) u_lc_provision_wr_en_sync (
+    .NumCopies(1)
+  ) u_lc_creator_seed_sw_rw_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_provision_wr_en_i),
-    .lc_en_o(lc_provision_wr_en)
+    .lc_en_i(lc_creator_seed_sw_rw_en_i),
+    .lc_en_o(lc_creator_seed_sw_rw_en)
   );
 
   prim_lc_sync #(
-    .NumCopies(int'(FlashRdLcLast))
-  ) u_lc_provision_rd_en_sync (
+    .NumCopies(1)
+  ) u_lc_owner_seed_sw_rw_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_provision_rd_en_i),
-    .lc_en_o(lc_provision_rd_en)
+    .lc_en_i(lc_owner_seed_sw_rw_en_i),
+    .lc_en_o(lc_owner_seed_sw_rw_en)
   );
+
   prim_lc_sync #(
     .NumCopies(1)
-  ) u_lc_iso_flash_en_sync (
+  ) u_lc_iso_part_sw_rd_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_iso_flash_wr_en_i),
-    .lc_en_o(lc_iso_flash_wr_en)
+    .lc_en_i(lc_iso_part_sw_rd_en_i),
+    .lc_en_o(lc_iso_part_sw_rd_en)
   );
 
+  prim_lc_sync #(
+    .NumCopies(1)
+  ) u_lc_iso_part_sw_wr_en_sync (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_iso_part_sw_wr_en_i),
+    .lc_en_o(lc_iso_part_sw_wr_en)
+  );
+
+  prim_lc_sync #(
+    .NumCopies(1)
+  ) u_lc_seed_hw_rd_en_sync (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_seed_hw_rd_en_i),
+    .lc_en_o(lc_seed_hw_rd_en)
+  );
 
   prim_lfsr #(
-    .DefaultSeed(),
     .EntropyDw(4),
     .LfsrDw(LfsrWidth),
     .StateOutDw(LfsrWidth)
@@ -307,23 +328,13 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   assign erase_op      = op_type == FlashOpErase;
   assign sw_sel        = if_sel == SwSel;
 
-  // hardware interface
+  // software privilege to creator seed
+  assign creator_seed_priv = lc_creator_seed_sw_rw_en == lc_ctrl_pkg::On;
 
-  // software only has privilege to change creator seed when provision enable is set and
-  // lc provision write enable is used here as creator assets can only be changed when
-  // creator secrets are not yet locked.
-  assign creator_seed_priv = (lc_provision_wr_en[FlashWrLcCreatorSeedPriv] == lc_ctrl_pkg::On);
-
-  // owner seed is under software control and can be modided whenever provision enable is set
-  // read enable is used here as this is mostly under the control of creator software and just
-  // needs to be locked out from specific life cycle states.
-  assign owner_seed_priv = lc_provision_rd_en[FlashRdLcOwnerSeedPriv] == lc_ctrl_pkg::On;
-
-  // the seed is only readable after it has been written and locked.
-  logic seed_rd_en;
-  assign seed_rd_en = lc_provision_wr_en[FlashWrLcMgrIf] == lc_ctrl_pkg::Off &
-                      lc_provision_rd_en[FlashRdLcMgrIf] == lc_ctrl_pkg::On;
+  // software privilege to owner seed
+  assign owner_seed_priv = lc_owner_seed_sw_rw_en == lc_ctrl_pkg::On;
 
+  // hardware interface
   flash_ctrl_lcmgr #(
     .RndCnstAddrKey(RndCnstAddrKey),
     .RndCnstDataKey(RndCnstDataKey)
@@ -335,7 +346,7 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
 
     .init_i(pwrmgr_i.flash_init),
     .init_done_o(pwrmgr_o.flash_done),
-    .provision_en_i(seed_rd_en),
+    .provision_en_i(lc_seed_hw_rd_en == lc_ctrl_pkg::On),
 
     // interface to ctrl arb control ports
     .ctrl_o(hw_ctrl),
@@ -600,10 +611,6 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   assign reg2hw_info_page_cfgs[1][1] = reg2hw.bank1_info1_page_cfg;
 
   // qualify reg2hw settings with creator / owner privileges
-  logic iso_flash_wr_en;
-  assign iso_flash_wr_en = lc_provision_wr_en[FlashWrLcInfoCfg] == lc_ctrl_pkg::On |
-                           lc_iso_flash_wr_en == lc_ctrl_pkg::On;
-
   for(genvar i = 0; i < NumBanks; i++) begin : gen_info_priv_bank
     for (genvar j = 0; j < InfoTypes; j++) begin : gen_info_priv_type
       flash_ctrl_info_cfg # (
@@ -613,8 +620,8 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
         .cfgs_i(reg2hw_info_page_cfgs[i][j]),
         .creator_seed_priv_i(creator_seed_priv),
         .owner_seed_priv_i(owner_seed_priv),
-        .iso_flash_wr_en_i(iso_flash_wr_en),
-        .iso_flash_rd_en_i(lc_provision_rd_en[FlashRdLcInfoCfg] == lc_ctrl_pkg::On),
+        .iso_flash_wr_en_i(lc_iso_part_sw_wr_en == lc_ctrl_pkg::On),
+        .iso_flash_rd_en_i(lc_iso_part_sw_rd_en == lc_ctrl_pkg::On),
         .cfgs_o(info_page_cfgs[i][j])
       );
     end
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
index 83e931b747531..f76d814d5a191 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
@@ -80,22 +80,6 @@ package flash_ctrl_pkg;
 
   typedef logic [KeyWidth-1:0] flash_key_t;
 
-  // life cycle provision write enable usage
-  typedef enum logic [1:0] {
-    FlashWrLcCreatorSeedPriv,
-    FlashWrLcMgrIf,
-    FlashWrLcInfoCfg,
-    FlashWrLcLast
-  } flash_lc_provision_wr_en_e;
-
-  // life cycle provision read enable usage
-  typedef enum logic [1:0] {
-    FlashRdLcOwnerSeedPriv,
-    FlashRdLcMgrIf,
-    FlashRdLcInfoCfg,
-    FlashRdLcLast
-  } flash_lc_provision_rd_en_e;
-
   // lcmgr phase enum
   typedef enum logic [1:0] {
     PhaseSeed,
diff --git a/hw/ip/lc_ctrl/data/lc_ctrl.hjson b/hw/ip/lc_ctrl/data/lc_ctrl.hjson
index 271d2b45f2f2d..2bb0e1254378f 100644
--- a/hw/ip/lc_ctrl/data/lc_ctrl.hjson
+++ b/hw/ip/lc_ctrl/data/lc_ctrl.hjson
@@ -171,28 +171,49 @@
     }
     { struct:  "lc_tx"
       type:    "uni"
-      name:    "lc_provision_wr_en"
+      name:    "lc_cpu_en"
+      act:     "req"
+      default: "lc_ctrl_pkg::Off"
+      package: "lc_ctrl_pkg"
+    }
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_cpu_en"
+      act:     "req"
+      default: "lc_ctrl_pkg::Off"
+      package: "lc_ctrl_pkg"
+    }
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_creator_seed_sw_rw_en"
+      act:     "req"
+      default: "lc_ctrl_pkg::Off"
+      package: "lc_ctrl_pkg"
+    }
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_owner_seed_sw_rw_en"
       act:     "req"
       default: "lc_ctrl_pkg::Off"
       package: "lc_ctrl_pkg"
     }
     { struct:  "lc_tx"
       type:    "uni"
-      name:    "lc_provision_rd_en"
+      name:    "lc_iso_part_sw_rd_en"
       act:     "req"
       default: "lc_ctrl_pkg::Off"
       package: "lc_ctrl_pkg"
     }
     { struct:  "lc_tx"
       type:    "uni"
-      name:    "lc_iso_flash_wr_en_o"
+      name:    "lc_iso_part_sw_wr_en"
       act:     "req"
       default: "lc_ctrl_pkg::Off"
       package: "lc_ctrl_pkg"
     }
     { struct:  "lc_tx"
       type:    "uni"
-      name:    "lc_keymgr_en"
+      name:    "lc_seed_hw_rd_en"
       act:     "req"
       default: "lc_ctrl_pkg::Off"
       package: "lc_ctrl_pkg"
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
index dfa5d450aad71..14433902637bb 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
@@ -59,9 +59,11 @@ module lc_ctrl
   output lc_tx_t                                     lc_nvm_debug_en_o,
   output lc_tx_t                                     lc_hw_debug_en_o,
   output lc_tx_t                                     lc_cpu_en_o,
-  output lc_tx_t                                     lc_provision_wr_en_o,
-  output lc_tx_t                                     lc_provision_rd_en_o,
-  output lc_tx_t                                     lc_iso_flash_wr_en_o,
+  output lc_tx_t                                     lc_creator_seed_sw_rw_en_o,
+  output lc_tx_t                                     lc_owner_seed_sw_rw_en_o,
+  output lc_tx_t                                     lc_iso_part_sw_rd_en_o,
+  output lc_tx_t                                     lc_iso_part_sw_wr_en_o,
+  output lc_tx_t                                     lc_seed_hw_rd_en_o,
   output lc_tx_t                                     lc_keymgr_en_o,
   output lc_tx_t                                     lc_escalate_en_o,
   // Request and feedback to/from clock manager and AST.
@@ -504,9 +506,11 @@ module lc_ctrl
     .lc_nvm_debug_en_o,
     .lc_hw_debug_en_o,
     .lc_cpu_en_o,
-    .lc_provision_wr_en_o,
-    .lc_provision_rd_en_o,
-    .lc_iso_flash_wr_en_o,
+    .lc_creator_seed_sw_rw_en_o,
+    .lc_owner_seed_sw_rw_en_o,
+    .lc_iso_part_sw_rd_en_o,
+    .lc_iso_part_sw_wr_en_o,
+    .lc_seed_hw_rd_en_o,
     .lc_keymgr_en_o,
     .lc_escalate_en_o,
     .lc_clk_byp_req_o,
@@ -529,9 +533,11 @@ module lc_ctrl
   `ASSERT_KNOWN(LcNvmDebugEnKnown_A,    lc_nvm_debug_en_o    )
   `ASSERT_KNOWN(LcHwDebugEnKnown_A,     lc_hw_debug_en_o     )
   `ASSERT_KNOWN(LcCpuEnKnown_A,         lc_cpu_en_o          )
-  `ASSERT_KNOWN(LcProvisionWrEnKnown_A, lc_provision_wr_en_o )
-  `ASSERT_KNOWN(LcProvisionRdEnKnown_A, lc_provision_rd_en_o )
-  `ASSERT_KNOWN(LcIsoFlashWrEnKnown_A,  lc_iso_flash_wr_en_o )
+  `ASSERT_KNOWN(LcCreatorSwRwEn_A,      lc_creator_seed_sw_rw_en_o)
+  `ASSERT_KNOWN(LcOwnerSwRwEn_A,        lc_owner_seed_sw_rw_en_o)
+  `ASSERT_KNOWN(LcIsoSwRwEn_A,          lc_iso_part_sw_rd_en_o)
+  `ASSERT_KNOWN(LcIsoSwWrEn_A,          lc_iso_part_sw_wr_en_o)
+  `ASSERT_KNOWN(LcSeedHwRdEn_A,         lc_seed_hw_rd_en_o   )
   `ASSERT_KNOWN(LcKeymgrEnKnown_A,      lc_keymgr_en_o       )
   `ASSERT_KNOWN(LcEscalateEnKnown_A,    lc_escalate_en_o     )
   `ASSERT_KNOWN(LcClkBypReqKnown_A,     lc_clk_byp_req_o     )
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
index 249813cb67c6c..a57920ab3836c 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
@@ -61,9 +61,11 @@ module lc_ctrl_fsm
   output lc_tx_t                lc_nvm_debug_en_o,
   output lc_tx_t                lc_hw_debug_en_o,
   output lc_tx_t                lc_cpu_en_o,
-  output lc_tx_t                lc_provision_wr_en_o,
-  output lc_tx_t                lc_provision_rd_en_o,
-  output lc_tx_t                lc_iso_flash_wr_en_o,
+  output lc_tx_t                lc_creator_seed_sw_rw_en_o,
+  output lc_tx_t                lc_owner_seed_sw_rw_en_o,
+  output lc_tx_t                lc_iso_part_sw_rd_en_o,
+  output lc_tx_t                lc_iso_part_sw_wr_en_o,
+  output lc_tx_t                lc_seed_hw_rd_en_o,
   output lc_tx_t                lc_keymgr_en_o,
   output lc_tx_t                lc_escalate_en_o,
     // Request and feedback to/from clock manager and AST.
@@ -436,9 +438,11 @@ module lc_ctrl_fsm
     .lc_nvm_debug_en_o,
     .lc_hw_debug_en_o,
     .lc_cpu_en_o,
-    .lc_provision_wr_en_o,
-    .lc_provision_rd_en_o,
-    .lc_iso_flash_wr_en_o,
+    .lc_creator_seed_sw_rw_en_o,
+    .lc_owner_seed_sw_rw_en_o,
+    .lc_iso_part_sw_rd_en_o,
+    .lc_iso_part_sw_wr_en_o,
+    .lc_seed_hw_rd_en_o,
     .lc_keymgr_en_o,
     .lc_escalate_en_o,
     .lc_keymgr_div_o
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
index 40caf5d33c639..89eea51405bdd 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
@@ -29,9 +29,11 @@ module lc_ctrl_signal_decode
   output lc_tx_t         lc_nvm_debug_en_o,
   output lc_tx_t         lc_hw_debug_en_o,
   output lc_tx_t         lc_cpu_en_o,
-  output lc_tx_t         lc_provision_wr_en_o,
-  output lc_tx_t         lc_provision_rd_en_o,
-  output lc_tx_t         lc_iso_flash_wr_en_o,
+  output lc_tx_t         lc_creator_seed_sw_rw_en_o,
+  output lc_tx_t         lc_owner_seed_sw_rw_en_o,
+  output lc_tx_t         lc_iso_part_sw_rd_en_o,
+  output lc_tx_t         lc_iso_part_sw_wr_en_o,
+  output lc_tx_t         lc_seed_hw_rd_en_o,
   output lc_tx_t         lc_keymgr_en_o,
   output lc_tx_t         lc_escalate_en_o,
   // State group diversification value for keymgr
@@ -46,26 +48,30 @@ module lc_ctrl_signal_decode
   lc_tx_t lc_nvm_debug_en_d, lc_nvm_debug_en_q;
   lc_tx_t lc_hw_debug_en_d, lc_hw_debug_en_q;
   lc_tx_t lc_cpu_en_d, lc_cpu_en_q;
-  lc_tx_t lc_provision_wr_en_d, lc_provision_wr_en_q;
-  lc_tx_t lc_provision_rd_en_d, lc_provision_rd_en_q;
-  lc_tx_t lc_iso_flash_wr_en_d, lc_iso_flash_wr_en_q;
+  lc_tx_t lc_creator_seed_sw_rw_en_d, lc_creator_seed_sw_rw_en_q;
+  lc_tx_t lc_owner_seed_sw_rw_en_d, lc_owner_seed_sw_rw_en_q;
+  lc_tx_t lc_iso_part_sw_rd_en_d, lc_iso_part_sw_rd_en_q;
+  lc_tx_t lc_iso_part_sw_wr_en_d, lc_iso_part_sw_wr_en_q;
+  lc_tx_t lc_seed_hw_rd_en_d, lc_seed_hw_rd_en_q;
   lc_tx_t lc_keymgr_en_d, lc_keymgr_en_q;
   lc_tx_t lc_escalate_en_d, lc_escalate_en_q;
   lc_keymgr_div_t lc_keymgr_div_d, lc_keymgr_div_q;
 
   always_comb begin : p_lc_signal_decode
     // Life cycle control signal defaults
-    lc_dft_en_d          = Off;
-    lc_nvm_debug_en_d    = Off;
-    lc_hw_debug_en_d     = Off;
-    lc_cpu_en_d          = Off;
-    lc_provision_wr_en_d = Off;
-    lc_provision_rd_en_d = Off;
-    lc_iso_flash_wr_en_d = Off;
-    lc_keymgr_en_d       = Off;
-    lc_escalate_en_d     = Off;
+    lc_dft_en_d                = Off;
+    lc_nvm_debug_en_d          = Off;
+    lc_hw_debug_en_d           = Off;
+    lc_cpu_en_d                = Off;
+    lc_creator_seed_sw_rw_en_d = Off;
+    lc_owner_seed_sw_rw_en_d   = Off;
+    lc_iso_part_sw_rd_en_d     = Off;
+    lc_iso_part_sw_wr_en_d     = Off;
+    lc_seed_hw_rd_en_d         = Off;
+    lc_keymgr_en_d             = Off;
+    lc_escalate_en_d           = Off;
     // Set to invalid diversification value by default.
-    lc_keymgr_div_d      = RndCnstLcKeymgrDivInvalid;
+    lc_keymgr_div_d            = RndCnstLcKeymgrDivInvalid;
     // The escalation life cycle signal is always decoded, no matter
     // which state we currently are in.
     if (esc_wipe_secrets_i) begin
@@ -90,52 +96,65 @@ module lc_ctrl_signal_decode
         LcStTestUnlocked1,
         LcStTestUnlocked2,
         LcStTestUnlocked3: begin
-          lc_dft_en_d       = On;
-          lc_nvm_debug_en_d = On;
-          lc_hw_debug_en_d  = On;
-          lc_cpu_en_d       = On;
-          lc_keymgr_div_d      = RndCnstLcKeymgrDivTestDevRma;
-          lc_iso_flash_wr_en_d = On;
+          lc_dft_en_d            = On;
+          lc_nvm_debug_en_d      = On;
+          lc_hw_debug_en_d       = On;
+          lc_cpu_en_d            = On;
+          lc_iso_part_sw_wr_en_d = On;
+          lc_keymgr_div_d        = RndCnstLcKeymgrDivTestDevRma;
         end
         ///////////////////////////////////////////////////////////////////
         // Enable production functions
         LcStProd, LcStProdEnd: begin
-          lc_cpu_en_d          = On;
-          lc_keymgr_en_d       = On;
-          lc_provision_rd_en_d = On;
-          lc_keymgr_div_d      = RndCnstLcKeymgrDivProduction;
-          // Only allow provisioning if the defice has not yet been personalized.
+          lc_cpu_en_d              = On;
+          lc_keymgr_en_d           = On;
+          lc_owner_seed_sw_rw_en_d = On;
+          lc_iso_part_sw_wr_en_d   = On;
+          lc_iso_part_sw_rd_en_d   = On;
+          lc_keymgr_div_d          = RndCnstLcKeymgrDivProduction;
+          // Only allow provisioning if the device has not yet been personalized.
           if (lc_id_state_i == LcIdBlank) begin
-            lc_provision_wr_en_d = On;
+            lc_creator_seed_sw_rw_en_d = On;
           end
+          // Only allow hardware to consume the seeds once personalized.
+          if (lc_id_state_i == LcIdPersonalized) begin
+            lc_seed_hw_rd_en_d = On;
+          end
+
         end
         ///////////////////////////////////////////////////////////////////
         // Same functions as PROD, but with additional debug functionality.
         LcStDev: begin
-          lc_hw_debug_en_d     = On;
-          lc_cpu_en_d          = On;
-          lc_keymgr_en_d       = On;
-          lc_provision_rd_en_d = On;
-          lc_keymgr_div_d      = RndCnstLcKeymgrDivTestDevRma;
-          // Only allow provisioning if the defice has not yet been personalized.
+          lc_hw_debug_en_d         = On;
+          lc_cpu_en_d              = On;
+          lc_keymgr_en_d           = On;
+          lc_owner_seed_sw_rw_en_d = On;
+          lc_iso_part_sw_wr_en_d   = On;
+          lc_iso_part_sw_rd_en_d   = On;
+          lc_keymgr_div_d          = RndCnstLcKeymgrDivTestDevRma;
+          // Only allow provisioning if the device has not yet been personalized.
           if (lc_id_state_i == LcIdBlank) begin
-            lc_provision_wr_en_d = On;
+            lc_creator_seed_sw_rw_en_d = On;
+          end
+          // Only allow hardware to consume the seeds once personalized.
+          if (lc_id_state_i == LcIdPersonalized) begin
+            lc_seed_hw_rd_en_d = On;
           end
         end
         ///////////////////////////////////////////////////////////////////
         // Enable all test and production functions.
         LcStRma: begin
-          lc_dft_en_d          = On;
-          lc_nvm_debug_en_d    = On;
-          lc_hw_debug_en_d     = On;
-          lc_cpu_en_d          = On;
-          lc_keymgr_en_d       = On;
-          lc_provision_rd_en_d = On;
-          lc_keymgr_div_d      = RndCnstLcKeymgrDivTestDevRma;
-          // Only allow provisioning if the defice has not yet been personalized.
-          if (lc_id_state_i == LcIdBlank) begin
-            lc_provision_wr_en_d = On;
-          end
+          lc_dft_en_d                = On;
+          lc_nvm_debug_en_d          = On;
+          lc_hw_debug_en_d           = On;
+          lc_cpu_en_d                = On;
+          lc_keymgr_en_d             = On;
+          lc_creator_seed_sw_rw_en_d = On;
+          lc_owner_seed_sw_rw_en_d   = On;
+          lc_iso_part_sw_wr_en_d     = On;
+          lc_iso_part_sw_rd_en_d     = On;
+          lc_seed_hw_rd_en_d         = On;
+          lc_keymgr_div_d            = RndCnstLcKeymgrDivTestDevRma;
         end
         ///////////////////////////////////////////////////////////////////
         // Invalid or scrapped life cycle state, do not assert
@@ -149,40 +168,46 @@ module lc_ctrl_signal_decode
   // Control signal output flops //
   /////////////////////////////////
 
-  assign lc_dft_en_o          = lc_dft_en_q;
-  assign lc_nvm_debug_en_o    = lc_nvm_debug_en_q;
-  assign lc_hw_debug_en_o     = lc_hw_debug_en_q;
-  assign lc_cpu_en_o          = lc_cpu_en_q;
-  assign lc_provision_wr_en_o = lc_provision_wr_en_q;
-  assign lc_provision_rd_en_o = lc_provision_rd_en_q;
-  assign lc_iso_flash_wr_en_o = lc_iso_flash_wr_en_q;
-  assign lc_keymgr_en_o       = lc_keymgr_en_q;
-  assign lc_escalate_en_o     = lc_escalate_en_q;
-  assign lc_keymgr_div_o      = lc_keymgr_div_q;
+  assign lc_dft_en_o                = lc_dft_en_q;
+  assign lc_nvm_debug_en_o          = lc_nvm_debug_en_q;
+  assign lc_hw_debug_en_o           = lc_hw_debug_en_q;
+  assign lc_cpu_en_o                = lc_cpu_en_q;
+  assign lc_creator_seed_sw_rw_en_o = lc_creator_seed_sw_rw_en_q;
+  assign lc_owner_seed_sw_rw_en_o   = lc_owner_seed_sw_rw_en_q;
+  assign lc_iso_part_sw_rd_en_o     = lc_iso_part_sw_rd_en_q;
+  assign lc_iso_part_sw_wr_en_o     = lc_iso_part_sw_wr_en_q;
+  assign lc_seed_hw_rd_en_o         = lc_seed_hw_rd_en_q;
+  assign lc_keymgr_en_o             = lc_keymgr_en_q;
+  assign lc_escalate_en_o           = lc_escalate_en_q;
+  assign lc_keymgr_div_o            = lc_keymgr_div_q;
 
   always_ff @(posedge clk_i or negedge rst_ni) begin : p_regs
     if (!rst_ni) begin
-      lc_dft_en_q          <= Off;
-      lc_nvm_debug_en_q    <= Off;
-      lc_hw_debug_en_q     <= Off;
-      lc_cpu_en_q          <= Off;
-      lc_provision_wr_en_q <= Off;
-      lc_provision_rd_en_q <= Off;
-      lc_iso_flash_wr_en_q <= Off;
-      lc_keymgr_en_q       <= Off;
-      lc_escalate_en_q     <= Off;
-      lc_keymgr_div_q      <= RndCnstLcKeymgrDivInvalid;
+      lc_dft_en_q                <= Off;
+      lc_nvm_debug_en_q          <= Off;
+      lc_hw_debug_en_q           <= Off;
+      lc_cpu_en_q                <= Off;
+      lc_creator_seed_sw_rw_en_q <= Off;
+      lc_owner_seed_sw_rw_en_q   <= Off;
+      lc_iso_part_sw_rd_en_q     <= Off;
+      lc_iso_part_sw_wr_en_q     <= Off;
+      lc_seed_hw_rd_en_q         <= Off;
+      lc_keymgr_en_q             <= Off;
+      lc_escalate_en_q           <= Off;
+      lc_keymgr_div_q            <= RndCnstLcKeymgrDivInvalid;
     end else begin
-      lc_dft_en_q          <= lc_dft_en_d;
-      lc_nvm_debug_en_q    <= lc_nvm_debug_en_d;
-      lc_hw_debug_en_q     <= lc_hw_debug_en_d;
-      lc_cpu_en_q          <= lc_cpu_en_d;
-      lc_provision_wr_en_q <= lc_provision_wr_en_d;
-      lc_provision_rd_en_q <= lc_provision_rd_en_d;
-      lc_iso_flash_wr_en_q <= lc_iso_flash_wr_en_d;
-      lc_keymgr_en_q       <= lc_keymgr_en_d;
-      lc_escalate_en_q     <= lc_escalate_en_d;
-      lc_keymgr_div_q      <= lc_keymgr_div_d;
+      lc_dft_en_q                <= lc_dft_en_d;
+      lc_nvm_debug_en_q          <= lc_nvm_debug_en_d;
+      lc_hw_debug_en_q           <= lc_hw_debug_en_d;
+      lc_cpu_en_q                <= lc_cpu_en_d;
+      lc_creator_seed_sw_rw_en_q <= lc_creator_seed_sw_rw_en_d;
+      lc_owner_seed_sw_rw_en_q   <= lc_owner_seed_sw_rw_en_d;
+      lc_iso_part_sw_rd_en_q     <= lc_iso_part_sw_rd_en_d;
+      lc_iso_part_sw_wr_en_q     <= lc_iso_part_sw_wr_en_d;
+      lc_seed_hw_rd_en_q         <= lc_seed_hw_rd_en_d;
+      lc_keymgr_en_q             <= lc_keymgr_en_d;
+      lc_escalate_en_q           <= lc_escalate_en_d;
+      lc_keymgr_div_q            <= lc_keymgr_div_d;
     end
   end
 
@@ -204,8 +229,11 @@ module lc_ctrl_signal_decode
       lc_nvm_debug_en_o == Off &&
       lc_hw_debug_en_o == Off &&
       lc_cpu_en_o == Off &&
-      lc_provision_wr_en_o == Off &&
-      lc_provision_rd_en_o == Off &&
+      lc_creator_seed_sw_rw_en_o == Off &&
+      lc_owner_seed_sw_rw_en_o == Off &&
+      lc_iso_part_sw_rd_en_o == Off &&
+      lc_iso_part_sw_wr_en_o == Off &&
+      lc_seed_hw_rd_en_o == Off &&
       lc_keymgr_en_o == Off &&
       lc_dft_en_o == Off &&
       lc_keymgr_div_o == RndCnstLcKeymgrDivInvalid)
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 0e1d0ed8fe682..63f03b6d2ac6f 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -2408,7 +2408,25 @@
         {
           struct: lc_tx
           type: uni
-          name: lc_provision_wr_en
+          name: lc_creator_seed_sw_rw_en
+          act: rcv
+          package: lc_ctrl_pkg
+          inst_name: flash_ctrl
+          index: -1
+        }
+        {
+          struct: lc_tx
+          type: uni
+          name: lc_owner_seed_sw_rw_en
+          act: rcv
+          package: lc_ctrl_pkg
+          inst_name: flash_ctrl
+          index: -1
+        }
+        {
+          struct: lc_tx
+          type: uni
+          name: lc_iso_part_sw_rd_en
           act: rcv
           package: lc_ctrl_pkg
           inst_name: flash_ctrl
@@ -2417,7 +2435,7 @@
         {
           struct: lc_tx
           type: uni
-          name: lc_provision_rd_en
+          name: lc_iso_part_sw_wr_en
           act: rcv
           package: lc_ctrl_pkg
           inst_name: flash_ctrl
@@ -2426,7 +2444,7 @@
         {
           struct: lc_tx
           type: uni
-          name: lc_iso_flash_wr_en
+          name: lc_seed_hw_rd_en
           act: rcv
           package: lc_ctrl_pkg
           inst_name: flash_ctrl
@@ -7896,7 +7914,25 @@
       {
         struct: lc_tx
         type: uni
-        name: lc_provision_wr_en
+        name: lc_creator_seed_sw_rw_en
+        act: rcv
+        package: lc_ctrl_pkg
+        inst_name: flash_ctrl
+        index: -1
+      }
+      {
+        struct: lc_tx
+        type: uni
+        name: lc_owner_seed_sw_rw_en
+        act: rcv
+        package: lc_ctrl_pkg
+        inst_name: flash_ctrl
+        index: -1
+      }
+      {
+        struct: lc_tx
+        type: uni
+        name: lc_iso_part_sw_rd_en
         act: rcv
         package: lc_ctrl_pkg
         inst_name: flash_ctrl
@@ -7905,7 +7941,7 @@
       {
         struct: lc_tx
         type: uni
-        name: lc_provision_rd_en
+        name: lc_iso_part_sw_wr_en
         act: rcv
         package: lc_ctrl_pkg
         inst_name: flash_ctrl
@@ -7914,7 +7950,7 @@
       {
         struct: lc_tx
         type: uni
-        name: lc_iso_flash_wr_en
+        name: lc_seed_hw_rd_en
         act: rcv
         package: lc_ctrl_pkg
         inst_name: flash_ctrl
diff --git a/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson b/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
index a89bfa83627d5..11e5f61488745 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
+++ b/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
@@ -38,27 +38,41 @@
       package: "otp_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_provision_wr_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_creator_seed_sw_rw_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_provision_rd_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_owner_seed_sw_rw_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
-    { struct: "lc_tx",
-      type: "uni",
-      name: "lc_iso_flash_wr_en",
-      act:  "rcv",
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_iso_part_sw_rd_en"
+      act:     "rcv"
       package: "lc_ctrl_pkg"
     },
 
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_iso_part_sw_wr_en"
+      act:     "rcv"
+      package: "lc_ctrl_pkg"
+    },
+
+    { struct:  "lc_tx"
+      type:    "uni"
+      name:    "lc_seed_hw_rd_en"
+      act:     "rcv"
+      package: "lc_ctrl_pkg"
+    }
+
     { struct: "lc_flash",
       type: "req_rsp",
       name: "lc",
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
index 7335494584b84..3817cfc008377 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
@@ -25,9 +25,11 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   input        rst_otp_ni,
 
   // life cycle interface
-  lc_ctrl_pkg::lc_tx_t lc_provision_wr_en_i,
-  lc_ctrl_pkg::lc_tx_t lc_provision_rd_en_i,
-  lc_ctrl_pkg::lc_tx_t lc_iso_flash_wr_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_creator_seed_sw_rw_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_owner_seed_sw_rw_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_rd_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_wr_en_i,
+  input lc_ctrl_pkg::lc_tx_t lc_seed_hw_rd_en_i,
 
   // Bus Interface
   input        tlul_pkg::tl_h2d_t tl_i,
@@ -182,40 +184,59 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   logic lfsr_en;
 
   // life cycle connections
-  lc_ctrl_pkg::lc_tx_t [FlashWrLcLast-1:0] lc_provision_wr_en;
-  lc_ctrl_pkg::lc_tx_t [FlashRdLcLast-1:0] lc_provision_rd_en;
-  lc_ctrl_pkg::lc_tx_t lc_iso_flash_wr_en;
+  lc_ctrl_pkg::lc_tx_t lc_creator_seed_sw_rw_en;
+  lc_ctrl_pkg::lc_tx_t lc_owner_seed_sw_rw_en;
+  lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_rd_en;
+  lc_ctrl_pkg::lc_tx_t lc_iso_part_sw_wr_en;
+  lc_ctrl_pkg::lc_tx_t lc_seed_hw_rd_en;
 
-  // synchronize provision enable into local domain
+  // synchronize enables into local domain
   prim_lc_sync #(
-    .NumCopies(int'(FlashWrLcLast))
-  ) u_lc_provision_wr_en_sync (
+    .NumCopies(1)
+  ) u_lc_creator_seed_sw_rw_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_provision_wr_en_i),
-    .lc_en_o(lc_provision_wr_en)
+    .lc_en_i(lc_creator_seed_sw_rw_en_i),
+    .lc_en_o(lc_creator_seed_sw_rw_en)
   );
 
   prim_lc_sync #(
-    .NumCopies(int'(FlashRdLcLast))
-  ) u_lc_provision_rd_en_sync (
+    .NumCopies(1)
+  ) u_lc_owner_seed_sw_rw_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_provision_rd_en_i),
-    .lc_en_o(lc_provision_rd_en)
+    .lc_en_i(lc_owner_seed_sw_rw_en_i),
+    .lc_en_o(lc_owner_seed_sw_rw_en)
   );
+
   prim_lc_sync #(
     .NumCopies(1)
-  ) u_lc_iso_flash_en_sync (
+  ) u_lc_iso_part_sw_rd_en_sync (
     .clk_i,
     .rst_ni,
-    .lc_en_i(lc_iso_flash_wr_en_i),
-    .lc_en_o(lc_iso_flash_wr_en)
+    .lc_en_i(lc_iso_part_sw_rd_en_i),
+    .lc_en_o(lc_iso_part_sw_rd_en)
   );
 
+  prim_lc_sync #(
+    .NumCopies(1)
+  ) u_lc_iso_part_sw_wr_en_sync (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_iso_part_sw_wr_en_i),
+    .lc_en_o(lc_iso_part_sw_wr_en)
+  );
+
+  prim_lc_sync #(
+    .NumCopies(1)
+  ) u_lc_seed_hw_rd_en_sync (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_seed_hw_rd_en_i),
+    .lc_en_o(lc_seed_hw_rd_en)
+  );
 
   prim_lfsr #(
-    .DefaultSeed(),
     .EntropyDw(4),
     .LfsrDw(LfsrWidth),
     .StateOutDw(LfsrWidth)
@@ -313,23 +334,13 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   assign erase_op      = op_type == FlashOpErase;
   assign sw_sel        = if_sel == SwSel;
 
-  // hardware interface
+  // software privilege to creator seed
+  assign creator_seed_priv = lc_creator_seed_sw_rw_en == lc_ctrl_pkg::On;
 
-  // software only has privilege to change creator seed when provision enable is set and
-  // lc provision write enable is used here as creator assets can only be changed when
-  // creator secrets are not yet locked.
-  assign creator_seed_priv = (lc_provision_wr_en[FlashWrLcCreatorSeedPriv] == lc_ctrl_pkg::On);
-
-  // owner seed is under software control and can be modided whenever provision enable is set
-  // read enable is used here as this is mostly under the control of creator software and just
-  // needs to be locked out from specific life cycle states.
-  assign owner_seed_priv = lc_provision_rd_en[FlashRdLcOwnerSeedPriv] == lc_ctrl_pkg::On;
-
-  // the seed is only readable after it has been written and locked.
-  logic seed_rd_en;
-  assign seed_rd_en = lc_provision_wr_en[FlashWrLcMgrIf] == lc_ctrl_pkg::Off &
-                      lc_provision_rd_en[FlashRdLcMgrIf] == lc_ctrl_pkg::On;
+  // software privilege to owner seed
+  assign owner_seed_priv = lc_owner_seed_sw_rw_en == lc_ctrl_pkg::On;
 
+  // hardware interface
   flash_ctrl_lcmgr #(
     .RndCnstAddrKey(RndCnstAddrKey),
     .RndCnstDataKey(RndCnstDataKey)
@@ -341,7 +352,7 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
 
     .init_i(pwrmgr_i.flash_init),
     .init_done_o(pwrmgr_o.flash_done),
-    .provision_en_i(seed_rd_en),
+    .provision_en_i(lc_seed_hw_rd_en == lc_ctrl_pkg::On),
 
     // interface to ctrl arb control ports
     .ctrl_o(hw_ctrl),
@@ -606,10 +617,6 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
   assign reg2hw_info_page_cfgs[1][1] = reg2hw.bank1_info1_page_cfg;
 
   // qualify reg2hw settings with creator / owner privileges
-  logic iso_flash_wr_en;
-  assign iso_flash_wr_en = lc_provision_wr_en[FlashWrLcInfoCfg] == lc_ctrl_pkg::On |
-                           lc_iso_flash_wr_en == lc_ctrl_pkg::On;
-
   for(genvar i = 0; i < NumBanks; i++) begin : gen_info_priv_bank
     for (genvar j = 0; j < InfoTypes; j++) begin : gen_info_priv_type
       flash_ctrl_info_cfg # (
@@ -619,8 +626,8 @@ module flash_ctrl import flash_ctrl_pkg::*; #(
         .cfgs_i(reg2hw_info_page_cfgs[i][j]),
         .creator_seed_priv_i(creator_seed_priv),
         .owner_seed_priv_i(owner_seed_priv),
-        .iso_flash_wr_en_i(iso_flash_wr_en),
-        .iso_flash_rd_en_i(lc_provision_rd_en[FlashRdLcInfoCfg] == lc_ctrl_pkg::On),
+        .iso_flash_wr_en_i(lc_iso_part_sw_wr_en == lc_ctrl_pkg::On),
+        .iso_flash_rd_en_i(lc_iso_part_sw_rd_en == lc_ctrl_pkg::On),
         .cfgs_o(info_page_cfgs[i][j])
       );
     end
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
index 928db0822825a..ada0f0ae4f2ff 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
@@ -86,22 +86,6 @@ package flash_ctrl_pkg;
 
   typedef logic [KeyWidth-1:0] flash_key_t;
 
-  // life cycle provision write enable usage
-  typedef enum logic [1:0] {
-    FlashWrLcCreatorSeedPriv,
-    FlashWrLcMgrIf,
-    FlashWrLcInfoCfg,
-    FlashWrLcLast
-  } flash_lc_provision_wr_en_e;
-
-  // life cycle provision read enable usage
-  typedef enum logic [1:0] {
-    FlashRdLcOwnerSeedPriv,
-    FlashRdLcMgrIf,
-    FlashRdLcInfoCfg,
-    FlashRdLcLast
-  } flash_lc_provision_rd_en_e;
-
   // lcmgr phase enum
   typedef enum logic [1:0] {
     PhaseSeed,
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index fa168a5019a41..b3bd680d2844c 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -1029,9 +1029,11 @@ module top_earlgrey #(
       .flash_i(flash_ctrl_flash_rsp),
       .otp_o(flash_ctrl_otp_req),
       .otp_i(flash_ctrl_otp_rsp),
-      .lc_provision_wr_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
-      .lc_provision_rd_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
-      .lc_iso_flash_wr_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
+      .lc_creator_seed_sw_rw_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
+      .lc_owner_seed_sw_rw_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
+      .lc_iso_part_sw_rd_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
+      .lc_iso_part_sw_wr_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
+      .lc_seed_hw_rd_en_i(lc_ctrl_pkg::LC_TX_DEFAULT),
       .lc_i(flash_ctrl_pkg::LC_FLASH_REQ_DEFAULT),
       .lc_o(),
       .edn_i(flash_ctrl_pkg::EDN_ENTROPY_DEFAULT),

PATCH_EOF
