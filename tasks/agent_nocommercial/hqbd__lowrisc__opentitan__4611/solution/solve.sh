#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/alert_handler/data/alert_handler.hjson.tpl b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
index 937b5851b0b48..cea2831dda1cd 100644
--- a/hw/ip/alert_handler/data/alert_handler.hjson.tpl
+++ b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
@@ -118,21 +118,20 @@ chars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
       default: " 1'b0",
       act:     "rcv",
     },
-    // TODO: wire up once all endpoints support the intersig feature.
-    // { struct:  "esc_rx"
-    //   type:    "uni"
-    //   name:    "esc_rx"
-    //   act:     "rcv"
-    //   width:   "4", // N_ESC_SEV
-    //   package: "prim_esc_pkg"
-    // },
-    // { struct:  "esc_tx"
-    //   type:    "uni"
-    //   name:    "esc_tx"
-    //   act:     "req"
-    //   width:   "4", // N_ESC_SEV
-    //   package: "prim_esc_pkg"
-    // },
+    { struct:  "esc_rx"
+      type:    "uni"
+      name:    "esc_rx"
+      act:     "rcv"
+      width:   "4", // N_ESC_SEV
+      package: "prim_esc_pkg"
+    },
+    { struct:  "esc_tx"
+      type:    "uni"
+      name:    "esc_tx"
+      act:     "req"
+      width:   "4", // N_ESC_SEV
+      package: "prim_esc_pkg"
+    },
   ]
 ##############################################################################
 # interrupt registers for the classes
diff --git a/hw/ip/nmi_gen/data/nmi_gen.hjson b/hw/ip/nmi_gen/data/nmi_gen.hjson
index e2402d350361a..471b1ac038da6 100644
--- a/hw/ip/nmi_gen/data/nmi_gen.hjson
+++ b/hw/ip/nmi_gen/data/nmi_gen.hjson
@@ -41,6 +41,22 @@
       package: "",
       default: "1'b0"
     },
+
+    { struct:  "esc_tx",
+      type:    "uni",
+      name:    "esc_tx",
+      act:     "rcv",
+      package: "prim_esc_pkg",
+      default: "'{3{prim_esc_pkg::ESC_TX_DEFAULT}}"
+    },
+
+    { struct:  "esc_rx",
+      type:    "uni",
+      name:    "esc_rx",
+      act:     "req",
+      package: "prim_esc_pkg",
+    },
+
   ],
 
   registers: [
diff --git a/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl b/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl
index 6151d559f1159..717280dbb5ec6 100644
--- a/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl
+++ b/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl
@@ -55,6 +55,20 @@
       package: "pwrmgr_pkg",
     },
 
+    { struct:  "esc_tx",
+      type:    "uni",
+      name:    "esc_rst_tx",
+      act:     "rcv",
+      package: "prim_esc_pkg",
+    },
+
+    { struct:  "esc_rx",
+      type:    "uni",
+      name:    "esc_rst_rx",
+      act:     "req",
+      package: "prim_esc_pkg",
+    },
+
     { struct:  "pwr_cpu",
       type:    "uni",
       name:    "pwr_cpu",
@@ -415,6 +429,22 @@
       },
     },
 
+    { name: "ESCALATE_RESET_STATUS",
+      desc: "A read only register of escalation reset request",
+      swaccess: "ro",
+      hwaccess: "hwo",
+      resval: "0"
+      fields: [
+        { bits: "0",
+          name: "VAL",
+          desc: '''
+            When 1, an escalation reset has been seen.
+            When 0, there is no escalation reset.
+          ''',
+        },
+      ]
+    },
+
     { name: "WAKE_INFO_CAPTURE_DIS",
       desc: "Indicates which functions caused the chip to wakeup",
       swaccess: "rw",
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr.sv b/hw/ip/pwrmgr/rtl/pwrmgr.sv
index 361e43fc5b3af..e6c82b7140088 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr.sv
@@ -50,17 +50,35 @@ module pwrmgr import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;
   input  [NumWkups-1:0] wakeups_i,
   input  [NumRstReqs-1:0] rstreqs_i,
 
+  // escalation interface
+  input prim_esc_pkg::esc_tx_t esc_rst_tx_i,
+  output prim_esc_pkg::esc_rx_t esc_rst_rx_o,
+
   output intr_wakeup_o
 
 );
 
+  ////////////////////////////
+  ///  escalation detections
+  ////////////////////////////
+
+  logic esc_rst_req;
+
+  prim_esc_receiver u_esc_rx (
+    .clk_i,
+    .rst_ni,
+    .esc_en_o(esc_rst_req),
+    .esc_rx_o(esc_rst_rx_o),
+    .esc_tx_i(esc_rst_tx_i)
+  );
+
   ////////////////////////////
   ///  async declarations
   ////////////////////////////
   pwr_peri_t peri_reqs_raw;
 
   assign peri_reqs_raw.wakeups = wakeups_i;
-  assign peri_reqs_raw.rstreqs = rstreqs_i;
+  assign peri_reqs_raw.rstreqs = {esc_rst_req, rstreqs_i};
 
   ////////////////////////////
   ///  clk_i domain declarations
@@ -229,7 +247,8 @@ module pwrmgr import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;
   // and that would be very undesirable.
 
   assign slow_peri_reqs_masked.wakeups = slow_peri_reqs.wakeups & slow_wakeup_en;
-  assign slow_peri_reqs_masked.rstreqs = slow_peri_reqs.rstreqs & slow_reset_en;
+  // msb is escalation reset
+  assign slow_peri_reqs_masked.rstreqs = slow_peri_reqs.rstreqs & {1'b1, slow_reset_en};
 
   for (genvar i = 0; i < NumWkups; i++) begin : gen_wakeup_status
     assign hw2reg.wake_status[i].de = 1'b1;
@@ -241,6 +260,8 @@ module pwrmgr import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;
     assign hw2reg.reset_status[i].d  = peri_reqs_masked.rstreqs[i];
   end
 
+  assign hw2reg.escalate_reset_status.de = 1'b1;
+  assign hw2reg.escalate_reset_status.d = peri_reqs_masked.rstreqs[NumRstReqs];
 
 
   ////////////////////////////
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv b/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv
index f3dd194666285..5bb2a0f224c18 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv
@@ -102,7 +102,7 @@ module pwrmgr_cdc import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;
   // So there is no general concern about recombining as there is
   // no intent to use them in a related manner.
   prim_flop_2sync # (
-    .Width(NumRstReqs + NumWkups)
+    .Width($bits(pwr_peri_t))
   ) i_slow_ext_req_sync (
     .clk_i  (clk_slow_i),
     .rst_ni (rst_slow_ni),
@@ -227,7 +227,7 @@ module pwrmgr_cdc import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;
   end
 
   prim_flop_2sync #(
-    .Width(NumRstReqs + NumWkups)
+    .Width($bits(pwr_peri_t))
   ) i_ext_req_sync (
     .clk_i,
     .rst_ni,
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv b/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
index a4166235182e0..ccda09410cac0 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
@@ -19,7 +19,7 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
   input ack_pwrdn_i,
   input low_power_entry_i,
   input main_pd_ni,
-  input [NumRstReqs-1:0] reset_reqs_i,
+  input [NumRstReqs:0] reset_reqs_i,
 
   // consumed in pwrmgr
   output logic wkup_o,        // generate wake interrupt
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr_pkg.sv b/hw/ip/pwrmgr/rtl/pwrmgr_pkg.sv
index c42780d4036ea..e8b995e2e19af 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr_pkg.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr_pkg.sv
@@ -69,7 +69,7 @@ package pwrmgr_pkg;
   typedef struct packed {
     logic [PowerDomains-1:0] rst_lc_req;
     logic [PowerDomains-1:0] rst_sys_req;
-    logic [pwrmgr_reg_pkg::NumRstReqs-1:0] rstreqs;
+    logic [pwrmgr_reg_pkg::NumRstReqs:0] rstreqs;
     reset_cause_e reset_cause;
   } pwr_rst_req_t;
 
@@ -166,7 +166,8 @@ package pwrmgr_pkg;
   // peripherals to pwrmgr
   typedef struct packed {
     logic [pwrmgr_reg_pkg::NumWkups-1:0] wakeups;
-    logic [pwrmgr_reg_pkg::NumRstReqs-1:0] rstreqs;
+    // reset requests include external requests + escalation reset
+    logic [pwrmgr_reg_pkg::NumRstReqs:0] rstreqs;
   } pwr_peri_t;
 
   // power-up causes
diff --git a/hw/ip/rstmgr/data/rstmgr.hjson.tpl b/hw/ip/rstmgr/data/rstmgr.hjson.tpl
index d96b4d8fcb29c..02210bd4a585b 100644
--- a/hw/ip/rstmgr/data/rstmgr.hjson.tpl
+++ b/hw/ip/rstmgr/data/rstmgr.hjson.tpl
@@ -35,12 +35,21 @@
       local: "true"
     },
 
+    { name: "NumHwResets",
+      desc: "Number of hardware reset requests, inclusive of escalation",
+      type: "int",
+      default: "${num_rstreqs+1}",
+      local: "true"
+    },
+
     { name: "NumSwResets",
       desc: "Number of software resets",
       type: "int",
       default: "${len(sw_rsts)}",
       local: "true"
     },
+
+
   ],
 
   // Define rstmgr struct package
@@ -124,7 +133,8 @@
           resval: "0"
         },
 
-        { bits: "${3 + num_rstreqs - 1}:3",
+        // reset requests include escalation reset + peripheral requests
+        { bits: "${3 + num_rstreqs}:3",
           hwaccess: "hrw",
           name: "HW_REQ",
           desc: '''
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 729d36821ac0c..66e0b9b716ae0 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -349,6 +349,40 @@
     ]
   }
   num_cores: "1"
+  host:
+  [
+    {
+      name: rv_core_ibex
+      type: rv_core_ibex
+      inter_signal_list:
+      [
+        {
+          struct: esc_tx
+          type: uni
+          name: esc_nmi_tx
+          act: rcv
+          package: prim_esc_pkg
+          inst_name: rv_core_ibex
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_tx
+          index: 0
+        }
+        {
+          struct: esc_rx
+          type: uni
+          name: esc_nmi_rx
+          act: req
+          package: prim_esc_pkg
+          inst_name: rv_core_ibex
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_rx
+          index: 0
+        }
+      ]
+    }
+  ]
   module:
   [
     {
@@ -1436,7 +1470,10 @@
           act: rcv
           package: prim_esc_pkg
           inst_name: lc_ctrl
-          index: -1
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_tx
+          index: 1
         }
         {
           struct: esc_rx
@@ -1445,7 +1482,10 @@
           act: req
           package: prim_esc_pkg
           inst_name: lc_ctrl
-          index: -1
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_rx
+          index: 1
         }
         {
           struct: esc_tx
@@ -1454,7 +1494,10 @@
           act: rcv
           package: prim_esc_pkg
           inst_name: lc_ctrl
-          index: -1
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_tx
+          index: 2
         }
         {
           struct: esc_rx
@@ -1463,7 +1506,10 @@
           act: req
           package: prim_esc_pkg
           inst_name: lc_ctrl
-          index: -1
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_rx
+          index: 2
         }
         {
           struct: pwr_lc
@@ -1890,6 +1936,32 @@
           inst_name: alert_handler
           index: -1
         }
+        {
+          struct: esc_rx
+          type: uni
+          name: esc_rx
+          act: rcv
+          width: 4
+          package: prim_esc_pkg
+          inst_name: alert_handler
+          default: ""
+          top_type: one-to-N
+          top_signame: alert_handler_esc_rx
+          index: -1
+        }
+        {
+          struct: esc_tx
+          type: uni
+          name: esc_tx
+          act: req
+          width: 4
+          package: prim_esc_pkg
+          inst_name: alert_handler
+          default: ""
+          top_type: one-to-N
+          top_signame: alert_handler_esc_tx
+          index: -1
+        }
         {
           struct: tl
           package: tlul_pkg
@@ -1993,6 +2065,25 @@
           top_signame: pwrmgr_rstreqs
           index: -1
         }
+        {
+          struct: esc_tx
+          type: uni
+          name: esc_tx
+          act: rcv
+          package: prim_esc_pkg
+          default: "'{3{prim_esc_pkg::ESC_TX_DEFAULT}}"
+          inst_name: nmi_gen
+          index: -1
+        }
+        {
+          struct: esc_rx
+          type: uni
+          name: esc_rx
+          act: req
+          package: prim_esc_pkg
+          inst_name: nmi_gen
+          index: -1
+        }
         {
           struct: tl
           package: tlul_pkg
@@ -2132,6 +2223,30 @@
           top_signame: pwrmgr_pwr_flash
           index: -1
         }
+        {
+          struct: esc_tx
+          type: uni
+          name: esc_rst_tx
+          act: rcv
+          package: prim_esc_pkg
+          inst_name: pwrmgr
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_tx
+          index: 3
+        }
+        {
+          struct: esc_rx
+          type: uni
+          name: esc_rst_rx
+          act: req
+          package: prim_esc_pkg
+          inst_name: pwrmgr
+          width: 1
+          default: ""
+          top_signame: alert_handler_esc_rx
+          index: 3
+        }
         {
           struct: pwr_cpu
           type: uni
@@ -5046,6 +5161,20 @@
       [
         rstmgr.alert_dump
       ]
+      alert_handler.esc_rx:
+      [
+        rv_core_ibex.esc_nmi_rx
+        lc_ctrl.esc_wipe_secrets_rx
+        lc_ctrl.esc_scrap_state_rx
+        pwrmgr.esc_rst_rx
+      ]
+      alert_handler.esc_tx:
+      [
+        rv_core_ibex.esc_nmi_tx
+        lc_ctrl.esc_wipe_secrets_tx
+        lc_ctrl.esc_scrap_state_tx
+        pwrmgr.esc_rst_tx
+      ]
       csrng.csrng_cmd:
       [
         edn0.csrng_cmd
@@ -8376,7 +8505,10 @@
         act: rcv
         package: prim_esc_pkg
         inst_name: lc_ctrl
-        index: -1
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_tx
+        index: 1
       }
       {
         struct: esc_rx
@@ -8385,7 +8517,10 @@
         act: req
         package: prim_esc_pkg
         inst_name: lc_ctrl
-        index: -1
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_rx
+        index: 1
       }
       {
         struct: esc_tx
@@ -8394,7 +8529,10 @@
         act: rcv
         package: prim_esc_pkg
         inst_name: lc_ctrl
-        index: -1
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_tx
+        index: 2
       }
       {
         struct: esc_rx
@@ -8403,7 +8541,10 @@
         act: req
         package: prim_esc_pkg
         inst_name: lc_ctrl
-        index: -1
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_rx
+        index: 2
       }
       {
         struct: pwr_lc
@@ -8711,6 +8852,32 @@
         inst_name: alert_handler
         index: -1
       }
+      {
+        struct: esc_rx
+        type: uni
+        name: esc_rx
+        act: rcv
+        width: 4
+        package: prim_esc_pkg
+        inst_name: alert_handler
+        default: ""
+        top_type: one-to-N
+        top_signame: alert_handler_esc_rx
+        index: -1
+      }
+      {
+        struct: esc_tx
+        type: uni
+        name: esc_tx
+        act: req
+        width: 4
+        package: prim_esc_pkg
+        inst_name: alert_handler
+        default: ""
+        top_type: one-to-N
+        top_signame: alert_handler_esc_tx
+        index: -1
+      }
       {
         struct: tl
         package: tlul_pkg
@@ -8735,6 +8902,25 @@
         top_signame: pwrmgr_rstreqs
         index: -1
       }
+      {
+        struct: esc_tx
+        type: uni
+        name: esc_tx
+        act: rcv
+        package: prim_esc_pkg
+        default: "'{3{prim_esc_pkg::ESC_TX_DEFAULT}}"
+        inst_name: nmi_gen
+        index: -1
+      }
+      {
+        struct: esc_rx
+        type: uni
+        name: esc_rx
+        act: req
+        package: prim_esc_pkg
+        inst_name: nmi_gen
+        index: -1
+      }
       {
         struct: tl
         package: tlul_pkg
@@ -8820,6 +9006,30 @@
         top_signame: pwrmgr_pwr_flash
         index: -1
       }
+      {
+        struct: esc_tx
+        type: uni
+        name: esc_rst_tx
+        act: rcv
+        package: prim_esc_pkg
+        inst_name: pwrmgr
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_tx
+        index: 3
+      }
+      {
+        struct: esc_rx
+        type: uni
+        name: esc_rst_rx
+        act: req
+        package: prim_esc_pkg
+        inst_name: pwrmgr
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_rx
+        index: 3
+      }
       {
         struct: pwr_cpu
         type: uni
@@ -10371,6 +10581,30 @@
         top_signame: ast_tl
         index: -1
       }
+      {
+        struct: esc_tx
+        type: uni
+        name: esc_nmi_tx
+        act: rcv
+        package: prim_esc_pkg
+        inst_name: rv_core_ibex
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_tx
+        index: 0
+      }
+      {
+        struct: esc_rx
+        type: uni
+        name: esc_nmi_rx
+        act: req
+        package: prim_esc_pkg
+        inst_name: rv_core_ibex
+        width: 1
+        default: ""
+        top_signame: alert_handler_esc_rx
+        index: 0
+      }
     ]
     external:
     [
@@ -10583,6 +10817,22 @@
         type: uni
         default: ""
       }
+      {
+        package: prim_esc_pkg
+        struct: esc_rx
+        signame: alert_handler_esc_rx
+        width: 4
+        type: uni
+        default: ""
+      }
+      {
+        package: prim_esc_pkg
+        struct: esc_tx
+        signame: alert_handler_esc_tx
+        width: 4
+        type: uni
+        default: ""
+      }
       {
         package: csrng_pkg
         struct: csrng_req
diff --git a/hw/top_earlgrey/data/top_earlgrey.hjson b/hw/top_earlgrey/data/top_earlgrey.hjson
index 158521cd265c1..07a574c1cabc6 100755
--- a/hw/top_earlgrey/data/top_earlgrey.hjson
+++ b/hw/top_earlgrey/data/top_earlgrey.hjson
@@ -162,6 +162,32 @@
   // Number of cores: used in rv_plic and timer
   num_cores: "1",
 
+
+  // `host` defines the host only components in the system (such as processor)
+  // This should eventually be used to cover more functionality, but for now,
+  // it is a temporary solution for top level connectivity
+  host: [
+    { name: "rv_core_ibex",
+      type: "rv_core_ibex",
+      inter_signal_list: [
+        { struct:  "esc_tx",
+          type:    "uni",
+          name:    "esc_nmi_tx",
+          act:     "rcv",
+          package: "prim_esc_pkg",
+        },
+
+        { struct:  "esc_rx",
+          type:    "uni",
+          name:    "esc_nmi_rx",
+          act:     "req",
+          package: "prim_esc_pkg",
+        },
+      ],
+    }
+
+  ]
+
   // `module` defines the peripherals.
   // Details are coming from each modules' config file `ip.hjson`
   // TODO: Define parameter here
@@ -513,14 +539,15 @@
   //  e.g flash_ctrl0.flash: [flash_phy0.flash_ctrl]
   inter_module: {
     'connect': {
-      'alert_handler.crashdump': ['rstmgr.alert_dump'],
-      // TODO: uncomment once NMI gen is removed,
-      // the processor core wrapper supports intermodule signals
-      // and the reset manager has an escalation input.
-      //'alert_handler.esc_rx': ['lc_ctrl.esc_wipe_secrets_rx',
-      //                         'lc_ctrl.esc_scrap_state_rx'],
-      //'alert_handler.esc_tx': ['lc_ctrl.esc_wipe_secrets_tx',
-      //                         'lc_ctrl.esc_scrap_state_tx'],
+      'alert_handler.crashdump' : ['rstmgr.alert_dump'],
+      'alert_handler.esc_rx'    : ['rv_core_ibex.esc_nmi_rx',
+                                   'lc_ctrl.esc_wipe_secrets_rx',
+                                   'lc_ctrl.esc_scrap_state_rx'
+                                   'pwrmgr.esc_rst_rx'],
+      'alert_handler.esc_tx'    : ['rv_core_ibex.esc_nmi_tx',
+                                   'lc_ctrl.esc_wipe_secrets_tx',
+                                   'lc_ctrl.esc_scrap_state_tx',
+                                   'pwrmgr.esc_rst_tx'],
       'csrng.csrng_cmd'         : ['edn0.csrng_cmd', 'edn1.csrng_cmd'],
       'csrng.entropy_src_hw_if' : ['entropy_src.entropy_src_hw_if'],
       'flash_ctrl.flash'        : ['eflash.flash_ctrl'],
diff --git a/hw/top_earlgrey/data/top_earlgrey.sv.tpl b/hw/top_earlgrey/data/top_earlgrey.sv.tpl
index 4896798eac722..36a9a4ae8cd71 100644
--- a/hw/top_earlgrey/data/top_earlgrey.sv.tpl
+++ b/hw/top_earlgrey/data/top_earlgrey.sv.tpl
@@ -167,9 +167,6 @@ module top_${top["name"]} #(
   // Alert list
   prim_alert_pkg::alert_tx_t [alert_pkg::NAlerts-1:0]  alert_tx;
   prim_alert_pkg::alert_rx_t [alert_pkg::NAlerts-1:0]  alert_rx;
-  // Escalation outputs
-  prim_esc_pkg::esc_tx_t [alert_pkg::N_ESC_SEV-1:0]  esc_tx;
-  prim_esc_pkg::esc_rx_t [alert_pkg::N_ESC_SEV-1:0]  esc_rx;
 
 % if not top["alert"]:
   for (genvar k = 0; k < alert_pkg::NAlerts; k++) begin : gen_alert_tie_off
@@ -244,8 +241,8 @@ module top_${top["name"]} #(
     .irq_timer_i          (intr_rv_timer_timer_expired_0_0),
     .irq_external_i       (irq_plic),
     // escalation input from alert handler (NMI)
-    .esc_tx_i             (esc_tx[0]),
-    .esc_rx_o             (esc_rx[0]),
+    .esc_tx_i             (alert_handler_esc_tx[0]),
+    .esc_rx_o             (alert_handler_esc_rx[0]),
     // debug interface
     .debug_req_i          (debug_req),
     // CPU control signals
@@ -615,14 +612,6 @@ slice = str(alert_idx+w-1) + ":" + str(alert_idx)
       // alert signals
       .alert_rx_o  ( alert_rx ),
       .alert_tx_i  ( alert_tx ),
-      // escalation outputs
-      .esc_rx_i    ( esc_rx   ),
-      .esc_tx_o    ( esc_tx   ),
-    % endif
-    % if m["type"] == "nmi_gen":
-      // escalation signal inputs
-      .esc_rx_o    ( esc_rx[3:1] ),
-      .esc_tx_i    ( esc_tx[3:1] ),
     % endif
     % if m["scan"] == "true":
       .scanmode_i   (scanmode_i),
diff --git a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
index 775d8f25ffb8e..542e71a596698 100644
--- a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
+++ b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
@@ -122,21 +122,20 @@
       default: " 1'b0",
       act:     "rcv",
     },
-    // TODO: wire up once all endpoints support the intersig feature.
-    // { struct:  "esc_rx"
-    //   type:    "uni"
-    //   name:    "esc_rx"
-    //   act:     "rcv"
-    //   width:   "4", // N_ESC_SEV
-    //   package: "prim_esc_pkg"
-    // },
-    // { struct:  "esc_tx"
-    //   type:    "uni"
-    //   name:    "esc_tx"
-    //   act:     "req"
-    //   width:   "4", // N_ESC_SEV
-    //   package: "prim_esc_pkg"
-    // },
+    { struct:  "esc_rx"
+      type:    "uni"
+      name:    "esc_rx"
+      act:     "rcv"
+      width:   "4", // N_ESC_SEV
+      package: "prim_esc_pkg"
+    },
+    { struct:  "esc_tx"
+      type:    "uni"
+      name:    "esc_tx"
+      act:     "req"
+      width:   "4", // N_ESC_SEV
+      package: "prim_esc_pkg"
+    },
   ]
 # interrupt registers for the classes
   interrupt_list: [
diff --git a/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson b/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson
index fad07de14d71f..a0d51ed34a3c7 100644
--- a/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson
+++ b/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson
@@ -61,6 +61,20 @@
       package: "pwrmgr_pkg",
     },
 
+    { struct:  "esc_tx",
+      type:    "uni",
+      name:    "esc_rst_tx",
+      act:     "rcv",
+      package: "prim_esc_pkg",
+    },
+
+    { struct:  "esc_rx",
+      type:    "uni",
+      name:    "esc_rst_rx",
+      act:     "req",
+      package: "prim_esc_pkg",
+    },
+
     { struct:  "pwr_cpu",
       type:    "uni",
       name:    "pwr_cpu",
@@ -421,6 +435,22 @@
       },
     },
 
+    { name: "ESCALATE_RESET_STATUS",
+      desc: "A read only register of escalation reset request",
+      swaccess: "ro",
+      hwaccess: "hwo",
+      resval: "0"
+      fields: [
+        { bits: "0",
+          name: "VAL",
+          desc: '''
+            When 1, an escalation reset has been seen.
+            When 0, there is no escalation reset.
+          ''',
+        },
+      ]
+    },
+
     { name: "WAKE_INFO_CAPTURE_DIS",
       desc: "Indicates which functions caused the chip to wakeup",
       swaccess: "rw",
diff --git a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv
index d84df05fc8dd5..5e003050fe39f 100644
--- a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv
+++ b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv
@@ -111,6 +111,11 @@ package pwrmgr_reg_pkg;
     logic        de;
   } pwrmgr_hw2reg_reset_status_mreg_t;
 
+  typedef struct packed {
+    logic        d;
+    logic        de;
+  } pwrmgr_hw2reg_escalate_reset_status_reg_t;
+
   typedef struct packed {
     struct packed {
       logic        d;
@@ -143,12 +148,13 @@ package pwrmgr_reg_pkg;
   // Internal design logic to register //
   ///////////////////////////////////////
   typedef struct packed {
-    pwrmgr_hw2reg_intr_state_reg_t intr_state; // [13:12]
-    pwrmgr_hw2reg_ctrl_cfg_regwen_reg_t ctrl_cfg_regwen; // [11:11]
-    pwrmgr_hw2reg_control_reg_t control; // [10:9]
-    pwrmgr_hw2reg_cfg_cdc_sync_reg_t cfg_cdc_sync; // [8:7]
-    pwrmgr_hw2reg_wake_status_mreg_t [0:0] wake_status; // [6:5]
-    pwrmgr_hw2reg_reset_status_mreg_t [0:0] reset_status; // [4:3]
+    pwrmgr_hw2reg_intr_state_reg_t intr_state; // [15:14]
+    pwrmgr_hw2reg_ctrl_cfg_regwen_reg_t ctrl_cfg_regwen; // [13:13]
+    pwrmgr_hw2reg_control_reg_t control; // [12:11]
+    pwrmgr_hw2reg_cfg_cdc_sync_reg_t cfg_cdc_sync; // [10:9]
+    pwrmgr_hw2reg_wake_status_mreg_t [0:0] wake_status; // [8:7]
+    pwrmgr_hw2reg_reset_status_mreg_t [0:0] reset_status; // [6:5]
+    pwrmgr_hw2reg_escalate_reset_status_reg_t escalate_reset_status; // [4:3]
     pwrmgr_hw2reg_wake_info_reg_t wake_info; // [2:0]
   } pwrmgr_hw2reg_t;
 
@@ -165,8 +171,9 @@ package pwrmgr_reg_pkg;
   parameter logic [5:0] PWRMGR_RESET_EN_REGWEN_OFFSET = 6'h 24;
   parameter logic [5:0] PWRMGR_RESET_EN_OFFSET = 6'h 28;
   parameter logic [5:0] PWRMGR_RESET_STATUS_OFFSET = 6'h 2c;
-  parameter logic [5:0] PWRMGR_WAKE_INFO_CAPTURE_DIS_OFFSET = 6'h 30;
-  parameter logic [5:0] PWRMGR_WAKE_INFO_OFFSET = 6'h 34;
+  parameter logic [5:0] PWRMGR_ESCALATE_RESET_STATUS_OFFSET = 6'h 30;
+  parameter logic [5:0] PWRMGR_WAKE_INFO_CAPTURE_DIS_OFFSET = 6'h 34;
+  parameter logic [5:0] PWRMGR_WAKE_INFO_OFFSET = 6'h 38;
 
 
   // Register Index
@@ -183,12 +190,13 @@ package pwrmgr_reg_pkg;
     PWRMGR_RESET_EN_REGWEN,
     PWRMGR_RESET_EN,
     PWRMGR_RESET_STATUS,
+    PWRMGR_ESCALATE_RESET_STATUS,
     PWRMGR_WAKE_INFO_CAPTURE_DIS,
     PWRMGR_WAKE_INFO
   } pwrmgr_id_e;
 
   // Register width information to check illegal writes
-  parameter logic [3:0] PWRMGR_PERMIT [14] = '{
+  parameter logic [3:0] PWRMGR_PERMIT [15] = '{
     4'b 0001, // index[ 0] PWRMGR_INTR_STATE
     4'b 0001, // index[ 1] PWRMGR_INTR_ENABLE
     4'b 0001, // index[ 2] PWRMGR_INTR_TEST
@@ -201,8 +209,9 @@ package pwrmgr_reg_pkg;
     4'b 0001, // index[ 9] PWRMGR_RESET_EN_REGWEN
     4'b 0001, // index[10] PWRMGR_RESET_EN
     4'b 0001, // index[11] PWRMGR_RESET_STATUS
-    4'b 0001, // index[12] PWRMGR_WAKE_INFO_CAPTURE_DIS
-    4'b 0001  // index[13] PWRMGR_WAKE_INFO
+    4'b 0001, // index[12] PWRMGR_ESCALATE_RESET_STATUS
+    4'b 0001, // index[13] PWRMGR_WAKE_INFO_CAPTURE_DIS
+    4'b 0001  // index[14] PWRMGR_WAKE_INFO
   };
 endpackage
 
diff --git a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv
index 8d0f8a819a5c2..77c0553126d2b 100644
--- a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv
+++ b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv
@@ -116,6 +116,7 @@ module pwrmgr_reg_top (
   logic reset_en_wd;
   logic reset_en_we;
   logic reset_status_qs;
+  logic escalate_reset_status_qs;
   logic wake_info_capture_dis_qs;
   logic wake_info_capture_dis_wd;
   logic wake_info_capture_dis_we;
@@ -572,6 +573,32 @@ module pwrmgr_reg_top (
   );
 
 
+  // R[escalate_reset_status]: V(False)
+
+  prim_subreg #(
+    .DW      (1),
+    .SWACCESS("RO"),
+    .RESVAL  (1'h0)
+  ) u_escalate_reset_status (
+    .clk_i   (clk_i    ),
+    .rst_ni  (rst_ni  ),
+
+    .we     (1'b0),
+    .wd     ('0  ),
+
+    // from internal hardware
+    .de     (hw2reg.escalate_reset_status.de),
+    .d      (hw2reg.escalate_reset_status.d ),
+
+    // to internal hardware
+    .qe     (),
+    .q      (),
+
+    // to register interface (read)
+    .qs     (escalate_reset_status_qs)
+  );
+
+
   // R[wake_info_capture_dis]: V(False)
 
   prim_subreg #(
@@ -648,7 +675,7 @@ module pwrmgr_reg_top (
 
 
 
-  logic [13:0] addr_hit;
+  logic [14:0] addr_hit;
   always_comb begin
     addr_hit = '0;
     addr_hit[ 0] = (reg_addr == PWRMGR_INTR_STATE_OFFSET);
@@ -663,8 +690,9 @@ module pwrmgr_reg_top (
     addr_hit[ 9] = (reg_addr == PWRMGR_RESET_EN_REGWEN_OFFSET);
     addr_hit[10] = (reg_addr == PWRMGR_RESET_EN_OFFSET);
     addr_hit[11] = (reg_addr == PWRMGR_RESET_STATUS_OFFSET);
-    addr_hit[12] = (reg_addr == PWRMGR_WAKE_INFO_CAPTURE_DIS_OFFSET);
-    addr_hit[13] = (reg_addr == PWRMGR_WAKE_INFO_OFFSET);
+    addr_hit[12] = (reg_addr == PWRMGR_ESCALATE_RESET_STATUS_OFFSET);
+    addr_hit[13] = (reg_addr == PWRMGR_WAKE_INFO_CAPTURE_DIS_OFFSET);
+    addr_hit[14] = (reg_addr == PWRMGR_WAKE_INFO_OFFSET);
   end
 
   assign addrmiss = (reg_re || reg_we) ? ~|addr_hit : 1'b0 ;
@@ -686,6 +714,7 @@ module pwrmgr_reg_top (
     if (addr_hit[11] && reg_we && (PWRMGR_PERMIT[11] != (PWRMGR_PERMIT[11] & reg_be))) wr_err = 1'b1 ;
     if (addr_hit[12] && reg_we && (PWRMGR_PERMIT[12] != (PWRMGR_PERMIT[12] & reg_be))) wr_err = 1'b1 ;
     if (addr_hit[13] && reg_we && (PWRMGR_PERMIT[13] != (PWRMGR_PERMIT[13] & reg_be))) wr_err = 1'b1 ;
+    if (addr_hit[14] && reg_we && (PWRMGR_PERMIT[14] != (PWRMGR_PERMIT[14] & reg_be))) wr_err = 1'b1 ;
   end
 
   assign intr_state_we = addr_hit[0] & reg_we & ~wr_err;
@@ -734,20 +763,21 @@ module pwrmgr_reg_top (
   assign reset_en_wd = reg_wdata[0];
 
 
-  assign wake_info_capture_dis_we = addr_hit[12] & reg_we & ~wr_err;
+
+  assign wake_info_capture_dis_we = addr_hit[13] & reg_we & ~wr_err;
   assign wake_info_capture_dis_wd = reg_wdata[0];
 
-  assign wake_info_reasons_we = addr_hit[13] & reg_we & ~wr_err;
+  assign wake_info_reasons_we = addr_hit[14] & reg_we & ~wr_err;
   assign wake_info_reasons_wd = reg_wdata[0];
-  assign wake_info_reasons_re = addr_hit[13] && reg_re;
+  assign wake_info_reasons_re = addr_hit[14] && reg_re;
 
-  assign wake_info_fall_through_we = addr_hit[13] & reg_we & ~wr_err;
+  assign wake_info_fall_through_we = addr_hit[14] & reg_we & ~wr_err;
   assign wake_info_fall_through_wd = reg_wdata[1];
-  assign wake_info_fall_through_re = addr_hit[13] && reg_re;
+  assign wake_info_fall_through_re = addr_hit[14] && reg_re;
 
-  assign wake_info_abort_we = addr_hit[13] & reg_we & ~wr_err;
+  assign wake_info_abort_we = addr_hit[14] & reg_we & ~wr_err;
   assign wake_info_abort_wd = reg_wdata[2];
-  assign wake_info_abort_re = addr_hit[13] && reg_re;
+  assign wake_info_abort_re = addr_hit[14] && reg_re;
 
   // Read data return
   always_comb begin
@@ -807,10 +837,14 @@ module pwrmgr_reg_top (
       end
 
       addr_hit[12]: begin
-        reg_rdata_next[0] = wake_info_capture_dis_qs;
+        reg_rdata_next[0] = escalate_reset_status_qs;
       end
 
       addr_hit[13]: begin
+        reg_rdata_next[0] = wake_info_capture_dis_qs;
+      end
+
+      addr_hit[14]: begin
         reg_rdata_next[0] = wake_info_reasons_qs;
         reg_rdata_next[1] = wake_info_fall_through_qs;
         reg_rdata_next[2] = wake_info_abort_qs;
diff --git a/hw/top_earlgrey/ip/rstmgr/data/autogen/rstmgr.hjson b/hw/top_earlgrey/ip/rstmgr/data/autogen/rstmgr.hjson
index 02773d4d691d8..7ed3da6ec9810 100644
--- a/hw/top_earlgrey/ip/rstmgr/data/autogen/rstmgr.hjson
+++ b/hw/top_earlgrey/ip/rstmgr/data/autogen/rstmgr.hjson
@@ -42,12 +42,21 @@
       local: "true"
     },
 
+    { name: "NumHwResets",
+      desc: "Number of hardware reset requests, inclusive of escalation",
+      type: "int",
+      default: "2",
+      local: "true"
+    },
+
     { name: "NumSwResets",
       desc: "Number of software resets",
       type: "int",
       default: "2",
       local: "true"
     },
+
+
   ],
 
   // Define rstmgr struct package
@@ -129,7 +138,8 @@
           resval: "0"
         },
 
-        { bits: "3:3",
+        // reset requests include escalation reset + peripheral requests
+        { bits: "4:3",
           hwaccess: "hrw",
           name: "HW_REQ",
           desc: '''
diff --git a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_pkg.sv b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_pkg.sv
index cc479ef003fe5..53ebd660697a8 100644
--- a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_pkg.sv
+++ b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_pkg.sv
@@ -9,6 +9,7 @@ package rstmgr_reg_pkg;
   // Param list
   parameter int RdWidth = 32;
   parameter int IdxWidth = 4;
+  parameter int NumHwResets = 2;
   parameter int NumSwResets = 2;
 
   ////////////////////////////
@@ -16,7 +17,7 @@ package rstmgr_reg_pkg;
   ////////////////////////////
   typedef struct packed {
     struct packed {
-      logic        q;
+      logic [1:0]  q;
     } hw_req;
   } rstmgr_reg2hw_reset_info_reg_t;
 
@@ -49,7 +50,7 @@ package rstmgr_reg_pkg;
       logic        de;
     } ndm_reset;
     struct packed {
-      logic        d;
+      logic [1:0]  d;
       logic        de;
     } hw_req;
   } rstmgr_hw2reg_reset_info_reg_t;
@@ -78,7 +79,7 @@ package rstmgr_reg_pkg;
   // Register to internal design logic //
   ///////////////////////////////////////
   typedef struct packed {
-    rstmgr_reg2hw_reset_info_reg_t reset_info; // [11:11]
+    rstmgr_reg2hw_reset_info_reg_t reset_info; // [12:11]
     rstmgr_reg2hw_alert_info_ctrl_reg_t alert_info_ctrl; // [10:6]
     rstmgr_reg2hw_sw_rst_regen_mreg_t [1:0] sw_rst_regen; // [5:4]
     rstmgr_reg2hw_sw_rst_ctrl_n_mreg_t [1:0] sw_rst_ctrl_n; // [3:0]
@@ -88,7 +89,7 @@ package rstmgr_reg_pkg;
   // Internal design logic to register //
   ///////////////////////////////////////
   typedef struct packed {
-    rstmgr_hw2reg_reset_info_reg_t reset_info; // [45:40]
+    rstmgr_hw2reg_reset_info_reg_t reset_info; // [46:40]
     rstmgr_hw2reg_alert_info_ctrl_reg_t alert_info_ctrl; // [39:38]
     rstmgr_hw2reg_alert_info_attr_reg_t alert_info_attr; // [37:34]
     rstmgr_hw2reg_alert_info_reg_t alert_info; // [33:2]
diff --git a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_top.sv b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_top.sv
index c8674101b8390..b972605a76bda 100644
--- a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_top.sv
+++ b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr_reg_top.sv
@@ -80,8 +80,8 @@ module rstmgr_reg_top (
   logic reset_info_ndm_reset_qs;
   logic reset_info_ndm_reset_wd;
   logic reset_info_ndm_reset_we;
-  logic reset_info_hw_req_qs;
-  logic reset_info_hw_req_wd;
+  logic [1:0] reset_info_hw_req_qs;
+  logic [1:0] reset_info_hw_req_wd;
   logic reset_info_hw_req_we;
   logic alert_info_ctrl_en_qs;
   logic alert_info_ctrl_en_wd;
@@ -189,11 +189,11 @@ module rstmgr_reg_top (
   );
 
 
-  //   F[hw_req]: 3:3
+  //   F[hw_req]: 4:3
   prim_subreg #(
-    .DW      (1),
+    .DW      (2),
     .SWACCESS("W1C"),
-    .RESVAL  (1'h0)
+    .RESVAL  (2'h0)
   ) u_reset_info_hw_req (
     .clk_i   (clk_i    ),
     .rst_ni  (rst_ni  ),
@@ -429,7 +429,7 @@ module rstmgr_reg_top (
   assign reset_info_ndm_reset_wd = reg_wdata[2];
 
   assign reset_info_hw_req_we = addr_hit[0] & reg_we & ~wr_err;
-  assign reset_info_hw_req_wd = reg_wdata[3];
+  assign reset_info_hw_req_wd = reg_wdata[4:3];
 
   assign alert_info_ctrl_en_we = addr_hit[1] & reg_we & ~wr_err;
   assign alert_info_ctrl_en_wd = reg_wdata[0];
@@ -463,7 +463,7 @@ module rstmgr_reg_top (
         reg_rdata_next[0] = reset_info_por_qs;
         reg_rdata_next[1] = reset_info_low_power_exit_qs;
         reg_rdata_next[2] = reset_info_ndm_reset_qs;
-        reg_rdata_next[3] = reset_info_hw_req_qs;
+        reg_rdata_next[4:3] = reset_info_hw_req_qs;
       end
 
       addr_hit[1]: begin
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index 45e2c1859474c..ff70a6f55a5cf 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -248,13 +248,12 @@ module top_earlgrey #(
   // Alert list
   prim_alert_pkg::alert_tx_t [alert_pkg::NAlerts-1:0]  alert_tx;
   prim_alert_pkg::alert_rx_t [alert_pkg::NAlerts-1:0]  alert_rx;
-  // Escalation outputs
-  prim_esc_pkg::esc_tx_t [alert_pkg::N_ESC_SEV-1:0]  esc_tx;
-  prim_esc_pkg::esc_rx_t [alert_pkg::N_ESC_SEV-1:0]  esc_rx;
 
 
   // define inter-module signals
   alert_pkg::alert_crashdump_t       alert_handler_crashdump;
+  prim_esc_pkg::esc_rx_t [3:0] alert_handler_esc_rx;
+  prim_esc_pkg::esc_tx_t [3:0] alert_handler_esc_tx;
   csrng_pkg::csrng_req_t [1:0] csrng_csrng_cmd_req;
   csrng_pkg::csrng_rsp_t [1:0] csrng_csrng_cmd_rsp;
   entropy_src_pkg::entropy_src_hw_if_req_t       csrng_entropy_src_hw_if_req;
@@ -449,8 +448,8 @@ module top_earlgrey #(
     .irq_timer_i          (intr_rv_timer_timer_expired_0_0),
     .irq_external_i       (irq_plic),
     // escalation input from alert handler (NMI)
-    .esc_tx_i             (esc_tx[0]),
-    .esc_rx_o             (esc_rx[0]),
+    .esc_tx_i             (alert_handler_esc_tx[0]),
+    .esc_rx_o             (alert_handler_esc_rx[0]),
     // debug interface
     .debug_req_i          (debug_req),
     // CPU control signals
@@ -882,10 +881,10 @@ module top_earlgrey #(
       // Inter-module signals
       .jtag_i(jtag_pkg::JTAG_REQ_DEFAULT),
       .jtag_o(),
-      .esc_wipe_secrets_tx_i(prim_esc_pkg::ESC_TX_DEFAULT),
-      .esc_wipe_secrets_rx_o(),
-      .esc_scrap_state_tx_i(prim_esc_pkg::ESC_TX_DEFAULT),
-      .esc_scrap_state_rx_o(),
+      .esc_wipe_secrets_tx_i(alert_handler_esc_tx[1]),
+      .esc_wipe_secrets_rx_o(alert_handler_esc_rx[1]),
+      .esc_scrap_state_tx_i(alert_handler_esc_tx[2]),
+      .esc_scrap_state_rx_o(alert_handler_esc_rx[2]),
       .pwr_lc_i(pwrmgr_pwr_lc_req),
       .pwr_lc_o(pwrmgr_pwr_lc_rsp),
       .otp_lc_data_i(otp_ctrl_otp_lc_data),
@@ -932,14 +931,13 @@ module top_earlgrey #(
       // Inter-module signals
       .crashdump_o(alert_handler_crashdump),
       .entropy_i( 1'b0),
+      .esc_rx_i(alert_handler_esc_rx),
+      .esc_tx_o(alert_handler_esc_tx),
       .tl_i(alert_handler_tl_req),
       .tl_o(alert_handler_tl_rsp),
       // alert signals
       .alert_rx_o  ( alert_rx ),
       .alert_tx_i  ( alert_tx ),
-      // escalation outputs
-      .esc_rx_i    ( esc_rx   ),
-      .esc_tx_o    ( esc_tx   ),
       .clk_i (clkmgr_clocks.clk_io_div4_timers),
       .rst_ni (rstmgr_resets.rst_sys_io_div4_n[rstmgr_pkg::Domain0Sel])
   );
@@ -953,11 +951,10 @@ module top_earlgrey #(
 
       // Inter-module signals
       .nmi_rst_req_o(pwrmgr_rstreqs),
+      .esc_tx_i('{3{prim_esc_pkg::ESC_TX_DEFAULT}}),
+      .esc_rx_o(),
       .tl_i(nmi_gen_tl_req),
       .tl_o(nmi_gen_tl_rsp),
-      // escalation signal inputs
-      .esc_rx_o    ( esc_rx[3:1] ),
-      .esc_tx_i    ( esc_tx[3:1] ),
       .clk_i (clkmgr_clocks.clk_io_div4_timers),
       .rst_ni (rstmgr_resets.rst_sys_io_div4_n[rstmgr_pkg::Domain0Sel])
   );
@@ -980,6 +977,8 @@ module top_earlgrey #(
       .pwr_lc_i(pwrmgr_pwr_lc_rsp),
       .pwr_flash_o(pwrmgr_pwr_flash_req),
       .pwr_flash_i(pwrmgr_pwr_flash_rsp),
+      .esc_rst_tx_i(alert_handler_esc_tx[3]),
+      .esc_rst_rx_o(alert_handler_esc_rx[3]),
       .pwr_cpu_i(pwrmgr_pwr_cpu),
       .wakeups_i(pwrmgr_wakeups),
       .rstreqs_i(pwrmgr_rstreqs),
diff --git a/sw/device/lib/dif/dif_rstmgr.c b/sw/device/lib/dif/dif_rstmgr.c
index f2908e3a85e34..320a8949fc93c 100644
--- a/sw/device/lib/dif/dif_rstmgr.c
+++ b/sw/device/lib/dif/dif_rstmgr.c
@@ -8,6 +8,7 @@
 
 #include "sw/device/lib/base/bitfield.h"
 #include "sw/device/lib/base/mmio.h"
+
 #include "rstmgr_regs.h"  // Generated.
 
 // This macro simplifies the `_Static_assert` check to make sure that the
@@ -21,10 +22,10 @@
 RSTMGR_RESET_INFO_CHECK(Por, INFO_POR);
 RSTMGR_RESET_INFO_CHECK(LowPowerExit, INFO_LOW_POWER_EXIT);
 RSTMGR_RESET_INFO_CHECK(Ndm, INFO_NDM_RESET);
-RSTMGR_RESET_INFO_CHECK(HwReq, INFO_HW_REQ);
 
-_Static_assert(kDifRstmgrResetInfoLast == kDifRstmgrResetInfoHwReq,
-               "Please add `RSTMGR_RESET_INFO_CHECK` for the new reset type!");
+_Static_assert(kDifRstmgrResetInfoHwReq == (RSTMGR_RESET_INFO_HW_REQ_MASK
+                                            << RSTMGR_RESET_INFO_HW_REQ_OFFSET),
+               "kDifRstmgrResetInfoHwReq must match the register definition!");
 
 _Static_assert(
     RSTMGR_PARAM_NUMSWRESETS == 2,
diff --git a/sw/device/lib/dif/dif_rstmgr.h b/sw/device/lib/dif/dif_rstmgr.h
index 554c203dbecea..c76af5966cad1 100644
--- a/sw/device/lib/dif/dif_rstmgr.h
+++ b/sw/device/lib/dif/dif_rstmgr.h
@@ -86,11 +86,7 @@ typedef enum dif_rstmgr_reset_info {
    * Device has reset due to a peripheral request. This can be an alert
    * escalation, watchdog or anything else.
    */
-  kDifRstmgrResetInfoHwReq = (0x1 << 3),
-  /**
-   * \internal used to catch missing `_Static_assert` for public variants.
-   */
-  kDifRstmgrResetInfoLast = kDifRstmgrResetInfoHwReq,
+  kDifRstmgrResetInfoHwReq = (0x3 << 3),
 } dif_rstmgr_reset_info_t;
 
 /**
@@ -138,7 +134,9 @@ typedef struct dif_rstmgr_params {
  *
  * This type should be treated as opaque by users.
  */
-typedef struct dif_rstmgr { dif_rstmgr_params_t params; } dif_rstmgr_t;
+typedef struct dif_rstmgr {
+  dif_rstmgr_params_t params;
+} dif_rstmgr_t;
 
 /**
  * Creates a new handle for Reset Manager.
diff --git a/util/topgen/intermodule.py b/util/topgen/intermodule.py
index e8fd2cfc1dfb3..7092d7afe2ad0 100644
--- a/util/topgen/intermodule.py
+++ b/util/topgen/intermodule.py
@@ -195,7 +195,8 @@ def elab_intermodule(topcfg: OrderedDict):
         topcfg["inter_signal"] = OrderedDict()
 
     # Gather the inter_signal_list
-    instances = topcfg["module"] + topcfg["memory"] + topcfg["xbar"]
+    instances = topcfg["module"] + topcfg["memory"] + topcfg["xbar"] + \
+        topcfg["host"]
 
     intermodule_instances = [x for x in instances if "inter_signal_list" in x]
 
@@ -687,7 +688,7 @@ def check_intermodule(topcfg: Dict, prefix: str) -> int:
 
             # If not, error
             else:
-                log.error("'uni' type connection {req} should be either"
+                log.error("'uni' type connection {req} should be either "
                           "OneToN or Broadcast".format(req=req))
                 error += 1
         elif req_struct["type"] == "uni":

PATCH_EOF
