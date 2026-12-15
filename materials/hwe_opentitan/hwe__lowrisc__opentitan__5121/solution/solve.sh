#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/alert_handler/alert_handler_component.core b/hw/ip/alert_handler/alert_handler_component.core
index 38a33d39bee2f..cbcce68f82494 100644
--- a/hw/ip/alert_handler/alert_handler_component.core
+++ b/hw/ip/alert_handler/alert_handler_component.core
@@ -11,6 +11,7 @@ filesets:
       - lowrisc:ip:tlul
       - lowrisc:prim:all
       - lowrisc:prim:lfsr
+      - lowrisc:prim:edn_req
       - "fileset_topgen ? (lowrisc:systems:topgen-reg-only)"
     files:
       - rtl/alert_pkg.sv
diff --git a/hw/ip/alert_handler/data/alert_handler.hjson b/hw/ip/alert_handler/data/alert_handler.hjson
index 1a048b4c6372c..eae2afe1a424b 100644
--- a/hw/ip/alert_handler/data/alert_handler.hjson
+++ b/hw/ip/alert_handler/data/alert_handler.hjson
@@ -14,6 +14,9 @@
 {
   name: "ALERT_HANDLER",
   clock_primary: "clk_i",
+  other_clock_list: [ "clk_edn_i" ],
+  reset_primary: "rst_ni",
+  other_reset_list: [ "rst_edn_ni" ],
   bus_device: "tlul",
   regwidth: "32",
   hier_path: "i_reg_wrap"
@@ -1347,4 +1350,3 @@
     },
   ],
 }
-
diff --git a/hw/ip/alert_handler/data/alert_handler.hjson.tpl b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
index 082ffc770f286..07b521f0fa01d 100644
--- a/hw/ip/alert_handler/data/alert_handler.hjson.tpl
+++ b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
@@ -17,6 +17,9 @@ chars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
 {
   name: "ALERT_HANDLER",
   clock_primary: "clk_i",
+  other_clock_list: [ "clk_edn_i" ],
+  reset_primary: "rst_ni",
+  other_reset_list: [ "rst_edn_ni" ],
   bus_device: "tlul",
   regwidth: "32",
   hier_path: "i_reg_wrap"
@@ -111,12 +114,12 @@ chars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
       act:     "req",
       package: "alert_pkg"
     },
-    // TODO: connect this to EDN
-    { struct:  "logic",
-      type:    "uni",
-      name:    "entropy",
-      default: " 1'b0",
-      act:     "rcv",
+    { struct:  "edn"
+      type:    "req_rsp"
+      name:    "edn"
+      act:     "req"
+      width:   "1"
+      package: "edn_pkg"
     },
     { struct:  "esc_rx"
       type:    "uni"
diff --git a/hw/ip/alert_handler/dv/env/alert_handler_env_cfg.sv b/hw/ip/alert_handler/dv/env/alert_handler_env_cfg.sv
index e5286e3a184ca..769e3ffde76fd 100644
--- a/hw/ip/alert_handler/dv/env/alert_handler_env_cfg.sv
+++ b/hw/ip/alert_handler/dv/env/alert_handler_env_cfg.sv
@@ -18,6 +18,7 @@ class alert_handler_env_cfg extends cip_base_env_cfg #(.RAL_T(alert_handler_reg_
   `uvm_object_new
 
   virtual function void initialize(bit [TL_AW-1:0] csr_base_addr = '1);
+    has_edn = 1;
     super.initialize(csr_base_addr);
 
     // set num_interrupts & num_alerts
diff --git a/hw/ip/alert_handler/rtl/alert_handler.sv b/hw/ip/alert_handler/rtl/alert_handler.sv
index 45bb1a527de53..18d178c45f57c 100644
--- a/hw/ip/alert_handler/rtl/alert_handler.sv
+++ b/hw/ip/alert_handler/rtl/alert_handler.sv
@@ -21,6 +21,8 @@ module alert_handler
 ) (
   input                           clk_i,
   input                           rst_ni,
+  input                           clk_edn_i,
+  input                           rst_edn_ni,
   // Bus Interface (device)
   input  tlul_pkg::tl_h2d_t       tl_i,
   output tlul_pkg::tl_d2h_t       tl_o,
@@ -31,8 +33,9 @@ module alert_handler
   output logic                    intr_classd_o,
   // State information for HW crashdump
   output alert_crashdump_t        crashdump_o,
-  // Entropy Input from TRNG
-  input                           entropy_i,
+  // Entropy Input
+  output edn_pkg::edn_req_t       edn_o,
+  input  edn_pkg::edn_rsp_t       edn_i,
   // Alert Sources
   input  alert_tx_t [NAlerts-1:0] alert_tx_i,
   output alert_rx_t [NAlerts-1:0] alert_rx_o,
@@ -77,13 +80,32 @@ module alert_handler
   logic [N_ESC_SEV-1:0] esc_ping_req;
   logic [N_ESC_SEV-1:0] esc_ping_ok;
 
+  logic entropy;
+
+  // This module pings for entropy excessively at the moment,
+  // but this will be addressed later using a refresh rate
+  prim_edn_req #(
+    .OutWidth(1)
+  ) u_edn_req (
+    .clk_i,
+    .rst_ni,
+    .req_i(1'b0),
+    .ack_o(),
+    .data_o(entropy),
+    .fips_o(),
+    .clk_edn_i,
+    .rst_edn_ni,
+    .edn_o(edn_o),
+    .edn_i(edn_i)
+  );
+
   alert_handler_ping_timer #(
     .RndCnstLfsrSeed(RndCnstLfsrSeed),
     .RndCnstLfsrPerm(RndCnstLfsrPerm)
   ) i_ping_timer (
     .clk_i,
     .rst_ni,
-    .entropy_i,
+    .entropy_i(entropy),
     // we enable ping testing as soon as the config
     // regs have been locked
     .en_i               ( reg2hw_wrap.config_locked    ),
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 9af4c52906b10..cb9db2f2ecf34 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -3438,11 +3438,13 @@
       clock_srcs:
       {
         clk_i: io_div4
+        clk_edn_i: main
       }
       clock_group: timers
       reset_connections:
       {
         rst_ni: rstmgr_aon_resets.rst_sys_io_div4_n[rstmgr_pkg::Domain0Sel]
+        rst_edn_ni: rstmgr_aon_resets.rst_sys_n[rstmgr_pkg::Domain0Sel]
       }
       base_addr: 0x40150000
       generated: "true"
@@ -3455,6 +3457,7 @@
       clock_connections:
       {
         clk_i: clkmgr_aon_clocks.clk_io_div4_timers
+        clk_edn_i: clkmgr_aon_clocks.clk_main_timers
       }
       domain: "0"
       size: 0x1000
@@ -3563,13 +3566,16 @@
           index: -1
         }
         {
-          struct: logic
-          type: uni
-          name: entropy
-          default: " 1'b0"
-          act: rcv
+          struct: edn
+          type: req_rsp
+          name: edn
+          act: req
+          width: 1
+          package: edn_pkg
           inst_name: alert_handler
-          index: -1
+          default: ""
+          top_signame: edn1_edn
+          index: 0
         }
         {
           struct: esc_rx
@@ -5672,10 +5678,12 @@
           type: req_rsp
           name: entropy
           act: req
-          width: "1"
+          width: 1
           package: edn_pkg
           inst_name: kmac
-          index: -1
+          default: ""
+          top_signame: edn0_edn
+          index: 3
         }
         {
           name: idle
@@ -6470,8 +6478,8 @@
             '''
           package: edn_pkg
           inst_name: edn0
-          end_idx: 3
-          top_type: partial-one-to-N
+          end_idx: -1
+          top_type: one-to-N
           top_signame: edn0_edn
           index: -1
         }
@@ -6567,7 +6575,7 @@
           type: req_rsp
           name: edn
           act: rsp
-          width: "4"
+          width: 4
           default: "'0"
           desc:
             '''
@@ -6579,6 +6587,9 @@
             '''
           package: edn_pkg
           inst_name: edn1
+          end_idx: 1
+          top_type: partial-one-to-N
+          top_signame: edn1_edn
           index: -1
         }
         {
@@ -7258,6 +7269,11 @@
         keymgr.edn
         otp_ctrl.edn
         ast_edn.edn
+        kmac.entropy
+      ]
+      edn1.edn:
+      [
+        alert_handler.edn
       ]
       otp_ctrl.otp_keymgr_key:
       [
@@ -12576,13 +12592,16 @@
         index: -1
       }
       {
-        struct: logic
-        type: uni
-        name: entropy
-        default: " 1'b0"
-        act: rcv
+        struct: edn
+        type: req_rsp
+        name: edn
+        act: req
+        width: 1
+        package: edn_pkg
         inst_name: alert_handler
-        index: -1
+        default: ""
+        top_signame: edn1_edn
+        index: 0
       }
       {
         struct: esc_rx
@@ -13564,10 +13583,12 @@
         type: req_rsp
         name: entropy
         act: req
-        width: "1"
+        width: 1
         package: edn_pkg
         inst_name: kmac
-        index: -1
+        default: ""
+        top_signame: edn0_edn
+        index: 3
       }
       {
         name: idle
@@ -13869,8 +13890,8 @@
           '''
         package: edn_pkg
         inst_name: edn0
-        end_idx: 3
-        top_type: partial-one-to-N
+        end_idx: -1
+        top_type: one-to-N
         top_signame: edn0_edn
         index: -1
       }
@@ -13905,7 +13926,7 @@
         type: req_rsp
         name: edn
         act: rsp
-        width: "4"
+        width: 4
         default: "'0"
         desc:
           '''
@@ -13917,6 +13938,9 @@
           '''
         package: edn_pkg
         inst_name: edn1
+        end_idx: 1
+        top_type: partial-one-to-N
+        top_signame: edn1_edn
         index: -1
       }
       {
@@ -15515,7 +15539,7 @@
         signame: edn0_edn_req
         width: 4
         type: req_rsp
-        end_idx: 3
+        end_idx: -1
         act: rsp
         suffix: req
         default: "'0"
@@ -15526,7 +15550,29 @@
         signame: edn0_edn_rsp
         width: 4
         type: req_rsp
-        end_idx: 3
+        end_idx: -1
+        act: rsp
+        suffix: rsp
+        default: "'0"
+      }
+      {
+        package: edn_pkg
+        struct: edn_req
+        signame: edn1_edn_req
+        width: 4
+        type: req_rsp
+        end_idx: 1
+        act: rsp
+        suffix: req
+        default: "'0"
+      }
+      {
+        package: edn_pkg
+        struct: edn_rsp
+        signame: edn1_edn_rsp
+        width: 4
+        type: req_rsp
+        end_idx: 1
         act: rsp
         suffix: rsp
         default: "'0"
diff --git a/hw/top_earlgrey/data/top_earlgrey.hjson b/hw/top_earlgrey/data/top_earlgrey.hjson
index 57e1c3fa5408b..d2b8e893813dd 100644
--- a/hw/top_earlgrey/data/top_earlgrey.hjson
+++ b/hw/top_earlgrey/data/top_earlgrey.hjson
@@ -337,9 +337,9 @@
     },
     { name: "alert_handler",
       type: "alert_handler",
-      clock_srcs: {clk_i: "io_div4"},
+      clock_srcs: {clk_i: "io_div4", clk_edn_i: "main"},
       clock_group: "timers",
-      reset_connections: {rst_ni: "sys_io_div4"},
+      reset_connections: {rst_ni: "sys_io_div4", rst_edn_ni: "sys"},
       base_addr: "0x40150000",
       generated: "true"         // Indicate this module is generated in the topgen
       localparam: {
@@ -716,8 +716,8 @@
       'pinmux_aon.usb_state_debug' : ['usbdev.usb_state_debug'],
 
       // TODO see #4447
-      'edn0.edn'              : ['keymgr.edn', 'otp_ctrl.edn', 'ast_edn.edn'],
-      //'edn1.edn'              : [],
+      'edn0.edn'              : ['keymgr.edn', 'otp_ctrl.edn', 'ast_edn.edn', 'kmac.entropy'],
+      'edn1.edn'              : ['alert_handler.edn'],
 
       // KeyMgr Sideload & KDF function
       'otp_ctrl.otp_keymgr_key' : ['keymgr.otp_key'],
diff --git a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
index 4c7e84686d022..a64251385f280 100644
--- a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
+++ b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
@@ -22,6 +22,9 @@
 {
   name: "ALERT_HANDLER",
   clock_primary: "clk_i",
+  other_clock_list: [ "clk_edn_i" ],
+  reset_primary: "rst_ni",
+  other_reset_list: [ "rst_edn_ni" ],
   bus_device: "tlul",
   regwidth: "32",
   hier_path: "i_reg_wrap"
@@ -115,12 +118,12 @@
       act:     "req",
       package: "alert_pkg"
     },
-    // TODO: connect this to EDN
-    { struct:  "logic",
-      type:    "uni",
-      name:    "entropy",
-      default: " 1'b0",
-      act:     "rcv",
+    { struct:  "edn"
+      type:    "req_rsp"
+      name:    "edn"
+      act:     "req"
+      width:   "1"
+      package: "edn_pkg"
     },
     { struct:  "esc_rx"
       type:    "uni"
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index efcc279e69975..84eae94c2c5bd 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -415,6 +415,8 @@ module top_earlgrey #(
   usbdev_pkg::awk_state_t       pinmux_aon_usb_state_debug;
   edn_pkg::edn_req_t [3:0] edn0_edn_req;
   edn_pkg::edn_rsp_t [3:0] edn0_edn_rsp;
+  edn_pkg::edn_req_t [3:0] edn1_edn_req;
+  edn_pkg::edn_rsp_t [3:0] edn1_edn_rsp;
   otp_ctrl_pkg::otp_keymgr_key_t       otp_ctrl_otp_keymgr_key;
   keymgr_pkg::hw_key_req_t       keymgr_kmac_key;
   keymgr_pkg::kmac_data_req_t       keymgr_kmac_data_req;
@@ -539,11 +541,17 @@ module top_earlgrey #(
   assign ast_edn_edn_rsp_o = edn0_edn_rsp[2];
 
   // define partial inter-module tie-off
-  edn_pkg::edn_rsp_t unused_edn0_edn_rsp3;
+  edn_pkg::edn_rsp_t unused_edn1_edn_rsp1;
+  edn_pkg::edn_rsp_t unused_edn1_edn_rsp2;
+  edn_pkg::edn_rsp_t unused_edn1_edn_rsp3;
 
   // assign partial inter-module tie-off
-  assign unused_edn0_edn_rsp3 = edn0_edn_rsp[3];
-  assign edn0_edn_req[3] = '0;
+  assign unused_edn1_edn_rsp1 = edn1_edn_rsp[1];
+  assign unused_edn1_edn_rsp2 = edn1_edn_rsp[2];
+  assign unused_edn1_edn_rsp3 = edn1_edn_rsp[3];
+  assign edn1_edn_req[1] = '0;
+  assign edn1_edn_req[2] = '0;
+  assign edn1_edn_req[3] = '0;
 
 
   // Unused reset signals
@@ -1394,7 +1402,8 @@ module top_earlgrey #(
 
       // Inter-module signals
       .crashdump_o(alert_handler_crashdump),
-      .entropy_i( 1'b0),
+      .edn_o(edn1_edn_req[0]),
+      .edn_i(edn1_edn_rsp[0]),
       .esc_rx_i(alert_handler_esc_rx),
       .esc_tx_o(alert_handler_esc_tx),
       .tl_i(alert_handler_tl_req),
@@ -1405,7 +1414,9 @@ module top_earlgrey #(
 
       // Clock and reset connections
       .clk_i (clkmgr_aon_clocks.clk_io_div4_timers),
-      .rst_ni (rstmgr_aon_resets.rst_sys_io_div4_n[rstmgr_pkg::Domain0Sel])
+      .clk_edn_i (clkmgr_aon_clocks.clk_main_timers),
+      .rst_ni (rstmgr_aon_resets.rst_sys_io_div4_n[rstmgr_pkg::Domain0Sel]),
+      .rst_edn_ni (rstmgr_aon_resets.rst_sys_n[rstmgr_pkg::Domain0Sel])
   );
 
   nmi_gen u_nmi_gen (
@@ -1740,8 +1751,8 @@ module top_earlgrey #(
       .keymgr_key_i(keymgr_kmac_key),
       .keymgr_kdf_i(keymgr_kmac_data_req),
       .keymgr_kdf_o(keymgr_kmac_data_rsp),
-      .entropy_o(),
-      .entropy_i(edn_pkg::EDN_RSP_DEFAULT),
+      .entropy_o(edn0_edn_req[3]),
+      .entropy_i(edn0_edn_rsp[3]),
       .idle_o(clkmgr_aon_idle[2]),
       .tl_i(kmac_tl_req),
       .tl_o(kmac_tl_rsp),
@@ -1880,8 +1891,8 @@ module top_earlgrey #(
       // Inter-module signals
       .csrng_cmd_o(csrng_csrng_cmd_req[1]),
       .csrng_cmd_i(csrng_csrng_cmd_rsp[1]),
-      .edn_i('0),
-      .edn_o(),
+      .edn_i(edn1_edn_req),
+      .edn_o(edn1_edn_rsp),
       .tl_i(edn1_tl_req),
       .tl_o(edn1_tl_rsp),
 
diff --git a/hw/top_englishbreakfast/data/top_englishbreakfast.hjson b/hw/top_englishbreakfast/data/top_englishbreakfast.hjson
index e856b93ad4764..2efac4122621c 100644
--- a/hw/top_englishbreakfast/data/top_englishbreakfast.hjson
+++ b/hw/top_englishbreakfast/data/top_englishbreakfast.hjson
@@ -256,9 +256,9 @@
     },
     { name: "alert_handler",
       type: "alert_handler",
-      clock_srcs: {clk_i: "io_div4"},
+      clock_srcs: {clk_i: "io_div4", clk_edn_i: "main"},
       clock_group: "timers",
-      reset_connections: {rst_ni: "sys_io_div4"},
+      reset_connections: {rst_ni: "sys_io_div4", rst_edn_ni: "sys"},
       base_addr: "0x40150000",
       generated: "true"         // Indicate this module is generated in the topgen
       localparam: {
diff --git a/util/topgen/intermodule.py b/util/topgen/intermodule.py
index cfa4f0006f8f2..566b8d3f4c641 100644
--- a/util/topgen/intermodule.py
+++ b/util/topgen/intermodule.py
@@ -705,7 +705,7 @@ def check_intermodule(topcfg: Dict, prefix: str) -> int:
         # Determine if broadcast or one-to-N
         log.debug("Handling inter-sig {} {}".format(req_struct['name'], total_width))
         req_struct["end_idx"] = -1
-        if len(rsps) != 1:
+        if req_struct["width"] > 1 or len(rsps) != 1:
             # If req width is same to the every width of rsps ==> broadcast
             if len(rsps) * [req_struct["width"]] == widths:
                 log.debug("broadcast type")

PATCH_EOF
