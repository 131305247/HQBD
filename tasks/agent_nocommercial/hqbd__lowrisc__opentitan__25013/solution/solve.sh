#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip_templates/pwrmgr/data/pwrmgr.hjson b/hw/ip_templates/pwrmgr/data/pwrmgr.hjson
deleted file mode 100644
index 977e618ef53bb..0000000000000
--- a/hw/ip_templates/pwrmgr/data/pwrmgr.hjson
+++ /dev/null
@@ -1,577 +0,0 @@
-// Copyright lowRISC contributors (OpenTitan project).
-// Licensed under the Apache License, Version 2.0, see LICENSE for details.
-// SPDX-License-Identifier: Apache-2.0
-//
-// ------------------- W A R N I N G: A U T O - G E N E R A T E D   C O D E !! -------------------//
-// PLEASE DO NOT HAND-EDIT THIS FILE. IT HAS BEEN AUTO-GENERATED WITH THE FOLLOWING COMMAND:
-// Copyright lowRISC contributors (OpenTitan project).
-// Licensed under the Apache License, Version 2.0, see LICENSE for details.
-// SPDX-License-Identifier: Apache-2.0
-{
-  name:               "pwrmgr",
-  human_name:         "Power Manager",
-  one_line_desc:      "Sequences on-chip power, clocks, and resets through different reset and power states",
-  one_paragraph_desc: '''
-  Power Manager sequences on-chip power, clocks, and reset signals on power-on reset (aka cold boot), low power entry and exit, and non-power-on resets.
-  To this end, it can turn power domains on and off, control root resets with Reset Manager, and control root clock enables with AST and Clock Manager.
-  During power up, Power Manager is responsible for triggering OTP sensing, initiating Life Cycle Controller, coordinating with ROM Controller for the startup ROM check, and eventually releasing software to execute.
-  It features several countermeasures to deter fault injection (FI) attacks.
-  '''
-  // Unique comportable IP identifier defined under KNOWN_CIP_IDS in the regtool.
-  cip_id:             "20",
-  design_spec:        "../doc",
-  dv_doc:             "../doc/dv",
-  hw_checklist:       "../doc/checklist",
-  sw_checklist:       "/sw/device/lib/dif/dif_pwrmgr",
-  revisions: [
-    {
-      version:            "0.1.0",
-      life_stage:         "L1",
-      design_stage:       "D1",
-      verification_stage: "V0", // this module is not verified at the block level
-      dif_stage:          "S0",
-      commit_id:          "b2abc989498f072d9a5530f8aab9b58c1f92c9fb"
-    }
-    {
-      version:            "1.0.0",
-      life_stage:         "L1",
-      design_stage:       "D2S",
-      verification_stage: "V2S",
-      dif_stage:          "S2",
-    }
-  ]
-  clocking: [
-    {clock: "clk_i", reset: "rst_ni", primary: true},
-    {reset: "rst_main_ni"},
-    {clock: "clk_slow_i", reset: "rst_slow_ni"},
-    {clock: "clk_lc_i", reset: "rst_lc_ni"},
-    {clock: "clk_esc_i", reset: "rst_esc_ni"}
-  ]
-  bus_interfaces: [
-    { protocol: "tlul", direction: "device" }
-  ],
-  interrupt_list: [
-    { name: "wakeup", desc: "Wake from low power state. See wake info for more details" },
-  ],
-
-  inter_signal_list: [
-    { struct:  "pwr_ast",
-      type:    "req_rsp",
-      name:    "pwr_ast",
-      act:     "req",
-      package: "pwrmgr_pkg",
-    },
-
-    { struct:  "pwr_rst",
-      type:    "req_rsp",
-      name:    "pwr_rst",
-      act:     "req",
-      package: "pwrmgr_pkg",
-    },
-
-    { struct:  "pwr_clk",
-      type:    "req_rsp",
-      name:    "pwr_clk",
-      act:     "req",
-      package: "pwrmgr_pkg",
-    },
-
-    { struct:  "pwr_otp",
-      type:    "req_rsp",
-      name:    "pwr_otp",
-      act:     "req",
-      package: "pwrmgr_pkg",
-    },
-
-    { struct:  "pwr_lc",
-      type:    "req_rsp",
-      name:    "pwr_lc",
-      act:     "req",
-      package: "pwrmgr_pkg",
-    },
-
-    { struct:  "pwr_flash",
-      type:    "req_rsp",
-      name:    "pwr_flash",
-      act:     "req",
-      package: "pwrmgr_pkg",
-    },
-
-    { struct:  "esc_tx",
-      type:    "uni",
-      name:    "esc_rst_tx",
-      act:     "rcv",
-      package: "prim_esc_pkg",
-    },
-
-    { struct:  "esc_rx",
-      type:    "uni",
-      name:    "esc_rst_rx",
-      act:     "req",
-      package: "prim_esc_pkg",
-    },
-
-    { struct:  "pwr_cpu",
-      type:    "uni",
-      name:    "pwr_cpu",
-      act:     "rcv",
-      package: "pwrmgr_pkg",
-    },
-
-    { struct:  "logic",
-      width:   1,
-      type:    "uni",
-      name:    "wakeups",
-      act:     "rcv",
-      package: "",
-    },
-
-    { struct:  "logic",
-      width:   1,
-      type:    "uni",
-      name:    "rstreqs",
-      act:     "rcv",
-      package: "",
-    },
-
-  ],
-
-  param_list: [
-    { name: "NumWkups",
-      desc: "Number of wakeups",
-      type: "int",
-      default: "1",
-      local: "true"
-    },
-    { name: "NumRstReqs",
-      desc: "Number of reset requets",
-      type: "int",
-      default: "1",
-      local: "true"
-    },
-  ],
-
-  countermeasures: [
-    { name: "BUS.INTEGRITY",
-      desc: "End-to-end bus integrity scheme."
-    }
-    { name: "LC_CTRL.INTERSIG.MUBI",
-      desc: "life cycle control / debug signals are multibit."
-    }
-    { name: "ROM_CTRL.INTERSIG.MUBI",
-      desc: "rom control done/good signals are multibit."
-    }
-    { name: "RSTMGR.INTERSIG.MUBI",
-      desc: "reset manager software request is multibit."
-    }
-    { name: "ESC_RX.CLK.BKGN_CHK",
-      desc: "Escalation receiver has a background timeout check"
-    }
-    { name: "ESC_RX.CLK.LOCAL_ESC",
-      desc: "Escalation receiver clock timeout has a local reset escalation"
-    }
-    { name: "FSM.SPARSE",
-      desc: "Sparse encoding for slow and fast state machines."
-    }
-    { name: "FSM.TERMINAL",
-      desc: "When FSMs reach a bad state, escalate directly and force user reset."
-    }
-    { name: "CTRL_FLOW.GLOBAL_ESC",
-      desc: "When global escalation is received, proceed directly to reset."
-    }
-    { name: "MAIN_PD.RST.LOCAL_ESC",
-      desc: "When main power domain reset glitches, proceed directly to reset."
-    }
-    { name: "CTRL.CONFIG.REGWEN",
-      desc: "Main control protected by regwen."
-    }
-    { name: "WAKEUP.CONFIG.REGWEN",
-      desc: "Wakeup configuration protected by regwen."
-    }
-    { name: "RESET.CONFIG.REGWEN",
-      desc: "Reset configuration protected by regwen."
-    }
-
-  ]
-
-  regwidth: "32",
-  registers: [
-
-    { name: "CTRL_CFG_REGWEN",
-      swaccess: "ro",
-      hwaccess: "hwo",
-      hqbdxt: "true",
-      desc: '''
-      Controls the configurability of the !!CONTROL register.
-
-      This register ensures the contents do not change once a low power hint and
-      WFI has occurred.
-
-      It unlocks whenever a low power transition has completed (transition back to the
-      ACTIVE state) for any reason.
-      ''',
-
-      fields: [
-        { bits: "0",
-          name: "EN",
-          desc: '''
-            Configuration enable.
-
-            This bit defaults to 1 and is set to 0 by hardware when low power entry is initiated.
-            When the device transitions back from low power state to active state, this bit is set
-            back to 1 to allow software configuration of !!CONTROL
-          ''',
-          resval: "1",
-        },
-      ]
-      tags: [// This regwen is completely under HW management and thus cannot be manipulated
-             // by software.
-             "excl:CsrNonInitTests:CsrExclCheck"]
-    },
-
-
-    { name: "CONTROL",
-      desc: "Control register",
-      swaccess: "rw",
-      hwaccess: "hro",
-      regwen: "CTRL_CFG_REGWEN",
-      fields: [
-        { bits: "0",
-          hwaccess: "hrw",
-          name: "LOW_POWER_HINT",
-          desc: '''
-            The low power hint to power manager.
-            The hint is an indication for how the manager should treat the next WFI.
-            Once the power manager begins a low power transition, or if a valid reset request is registered,
-            this bit is automatically cleared by HW.
-            '''
-          resval: "0"
-          enum: [
-            { value: "0",
-              name: "None",
-              desc: '''
-                No low power intent
-                '''
-            },
-            { value: "1",
-              name: "Low Power",
-              desc: '''
-                Next WFI should trigger low power entry
-                '''
-            },
-          ]
-          tags: [// The regwen for this reg is RO. CSR seq can't support to check this reg
-          "excl:CsrAllTests:CsrExclAll"]
-        },
-
-        { bits: "4",
-          name: "CORE_CLK_EN",
-          desc: "core clock enable during low power state",
-          resval: "0"
-          enum: [
-            { value: "0",
-              name: "Disabled",
-              desc: '''
-                Core clock disabled during low power state
-                '''
-            },
-            { value: "1",
-              name: "Enabled",
-              desc: '''
-                Core clock enabled during low power state
-                '''
-            },
-          ]
-        },
-
-        { bits: "5",
-          name: "IO_CLK_EN",
-          desc: "IO clock enable during low power state",
-          resval: "0"
-          enum: [
-            { value: "0",
-              name: "Disabled",
-              desc: '''
-                IO clock disabled during low power state
-                '''
-            },
-            { value: "1",
-              name: "Enabled",
-              desc: '''
-                IO clock enabled during low power state
-                '''
-            },
-          ]
-        },
-
-        { bits: "6",
-          name: "USB_CLK_EN_LP",
-          desc: "USB clock enable during low power state",
-          resval: "0",
-          enum: [
-            { value: "0",
-              name: "Disabled",
-              desc: '''
-                USB clock disabled during low power state
-                '''
-            },
-            { value: "1",
-              name: "Enabled",
-              desc: '''
-                USB clock enabled during low power state
-                '''
-            },
-          ]
-        },
-
-        { bits: "7",
-          name: "USB_CLK_EN_ACTIVE",
-          desc: "USB clock enable during active power state",
-          resval: "1"
-          enum: [
-            { value: "0",
-              name: "Disabled",
-              desc: '''
-                USB clock disabled during active power state
-                '''
-            },
-            { value: "1",
-              name: "Enabled",
-              desc: '''
-                USB clock enabled during active power state
-                '''
-            },
-          ]
-          tags: [// Turning off USB clock in active state impacts other CSRs
-                 // at the chip level (in other blocks, such as clkmgr).
-                 "excl:CsrNonInitTests:CsrExclWrite"]
-        },
-
-        { bits: "8",
-          name: "MAIN_PD_N",
-          desc: "Active low, main power domain power down",
-          resval: "1"
-          enum: [
-            { value: "0",
-              name: "Power down",
-              desc: '''
-                Main power domain is powered down during low power state
-                '''
-            },
-            { value: "1",
-              name: "Power up",
-              desc: '''
-                Main power domain is kept powered during low power state
-                '''
-            },
-          ]
-        },
-
-
-      ],
-    },
-
-    { name: "CFG_CDC_SYNC",
-      swaccess: "rw",
-      hwaccess: "hrw",
-      hwqe: "true",
-      desc: '''
-      The configuration registers CONTROL, WAKEUP_EN, RESET_EN are all written in the
-      fast clock domain but used in the slow clock domain.
-
-      The configuration are not propogated across the clock boundary until this
-      register is triggered and read.  See fields below for more details
-      ''',
-
-      fields: [
-        { bits: "0",
-          name: "SYNC",
-          desc: '''
-            Configuration sync.  When this bit is written to 1, a sync pulse is generated.  When
-            the sync completes, this bit then self clears.
-
-            Software should write this bit to 1, wait for it to clear, before assuming the slow clock
-            domain has assumed the programmed values.
-          ''',
-          resval: "0",
-        },
-      ]
-      tags: [// This bit triggers a payload synchronization and self clears when complete.
-             // Do not write this bit as there will be side effects and the value will not persist
-             "excl:CsrNonInitTests:CsrExclCheck"]
-    },
-
-    { name: "WAKEUP_EN_REGWEN",
-      desc: "Configuration enable for wakeup_en register",
-      swaccess: "rw0c",
-      hwaccess: "none",
-      fields: [
-        { bits: "0",
-          resval: "1"
-          name: "EN",
-          desc: '''
-            When 1, WAKEUP_EN register can be configured.
-            When 0, WAKEUP_EN register cannot be configured.
-          ''',
-        },
-      ]
-    },
-
-    { multireg:
-      { name: "WAKEUP_EN",
-        desc: "Bit mask for enabled wakeups",
-        swaccess: "rw",
-        hwaccess: "hro",
-        regwen: "WAKEUP_EN_REGWEN",
-        resval: "0"
-        cname: "wakeup_en",
-        count: "NumWkups"
-        fields: [
-          { bits: "0",
-            name: "EN",
-            desc: '''
-              Whenever a particular bit is set to 1, that wakeup is also enabled.
-              Whenever a particular bit is set to 0, that wakeup cannot wake the device from low power.
-            ''',
-          },
-        ]
-      },
-    },
-
-    { multireg:
-      { name: "WAKE_STATUS",
-        desc: "A read only register of all current wake requests post enable mask",
-        swaccess: "ro",
-        hwaccess: "hwo",
-        resval: "0"
-        cname: "wake_status",
-        count: "NumWkups",
-        tags: [// Cannot auto-predict current wake request status
-               "excl:CsrNonInitTests:CsrExclWriteCheck"],
-        fields: [
-          { bits: "0",
-            name: "VAL",
-            desc: '''
-              Current value of wake requests
-            ''',
-          },
-        ]
-      },
-    },
-
-    { name: "RESET_EN_REGWEN",
-      desc: "Configuration enable for reset_en register",
-      swaccess: "rw0c",
-      hwaccess: "none",
-      fields: [
-        { bits: "0",
-          resval: "1"
-          name: "EN",
-          desc: '''
-            When 1, RESET_EN register can be configured.
-            When 0, RESET_EN register cannot be configured.
-          ''',
-        },
-      ]
-    },
-
-    { multireg:
-      { name: "RESET_EN",
-        desc: "Bit mask for enabled reset requests",
-        swaccess: "rw",
-        hwaccess: "hro",
-        regwen: "RESET_EN_REGWEN",
-        resval: "0"
-        cname: "rstreq_en",
-        count: "NumRstReqs"
-        fields: [
-          { bits: "0",
-            name: "EN",
-            desc: '''
-              Whenever a particular bit is set to 1, that reset request is enabled.
-              Whenever a particular bit is set to 0, that reset request cannot reset the device.
-            ''',
-          },
-        ]
-      },
-    },
-
-    { multireg:
-      { name: "RESET_STATUS",
-        desc: "A read only register of all current reset requests post enable mask",
-        swaccess: "ro",
-        hwaccess: "hwo",
-        resval: "0"
-        cname: "reset_status",
-        count: "NumRstReqs",
-        fields: [
-          { bits: "0",
-            name: "VAL",
-            desc: '''
-              Current value of reset request
-            ''',
-          },
-        ]
-      },
-    },
-
-    { name: "WAKE_INFO_CAPTURE_DIS",
-      desc: "Disables capture by WAKE_INFO",
-      swaccess: "rw",
-      hwaccess: "hro",
-      resval: "0"
-      fields: [
-        { bits: "0",
-          name: "VAL",
-          desc: '''
-            When written to 1, WAKE INFO capture is suppressed.
-            When written to 0, WAKE_INFO capture is controlled by HW.
-          ''',
-        },
-      ]
-    },
-
-    { name: "WAKE_INFO",
-      desc: '''
-        Indicates which functions caused the chip to wakeup.
-
-        This register starts recording upon a valid low power entry with WAKE_INFO_CAPTURE_DIS off.
-        Capture continues until it is explicitly disabled by setting WAKE_INFO_CAPTURE_DIS.
-        This means it is possible to capture multiple wakeup reasons.
-      ''',
-      swaccess: "rw1c",
-      hwaccess: "hrw",
-      hqbdxt: "true",
-      hwqe: "true",
-      resval: "0"
-      fields: [
-        { bits: "0:0",
-          name: "REASONS",
-          desc: "Various peripheral wake reasons"
-        },
-        { bits: "1",
-          name: "FALL_THROUGH",
-          desc: '''
-            The fall through wakeup reason indicates that despite setting a WFI and providing a low power
-            hint, an interrupt arrived at just the right time to break the executing core out of WFI.
-
-            The power manager detects this condition, halts low power entry and reports as a wakeup reason
-          ''',
-        },
-        { bits: "2",
-          name: "ABORT",
-          desc: '''
-            The abort wakeup reason indicates that despite setting a WFI and providing a low power
-            hint, an active flash / lifecycle / otp transaction was ongoing when the power controller
-            attempted to initiate low power entry.
-
-            The power manager detects this condition, halts low power entry and reports as a wakeup reason
-          ''',
-        },
-      ]
-      tags: [// This regwen is completely under HW management and thus cannot be manipulated
-             // by software.
-             "excl:CsrNonInitTests:CsrExclCheck"]
-    },
-  ]
-}
diff --git a/hw/ip_templates/pwrmgr/data/pwrmgr.hjson.tpl b/hw/ip_templates/pwrmgr/data/pwrmgr.hjson.tpl
index 19400b1b067c7..e41a54f620fc6 100644
--- a/hw/ip_templates/pwrmgr/data/pwrmgr.hjson.tpl
+++ b/hw/ip_templates/pwrmgr/data/pwrmgr.hjson.tpl
@@ -142,6 +142,14 @@
   ]
 
   inter_signal_list: [
+% if wait_for_external_reset:
+    { struct:  "pwr_boot_status",
+      type:    "uni",
+      name:    "boot_status",
+      act:     "req",
+      package: "pwrmgr_pkg",
+    },
+% endif
     { struct:  "pwr_ast",
       type:    "req_rsp",
       name:    "pwr_ast",
diff --git a/hw/ip_templates/pwrmgr/data/pwrmgr.tpldesc.hjson b/hw/ip_templates/pwrmgr/data/pwrmgr.tpldesc.hjson
index 77ee4416a1d0c..e42d974dda48f 100644
--- a/hw/ip_templates/pwrmgr/data/pwrmgr.tpldesc.hjson
+++ b/hw/ip_templates/pwrmgr/data/pwrmgr.tpldesc.hjson
@@ -52,5 +52,11 @@
       type: "int"
       default: "2"
     }
+    {
+      name: "wait_for_external_reset"
+      desc: "Wait for external reset requests"
+      type: "bool"
+      default: false
+    }
   ]
 }
diff --git a/hw/ip_templates/pwrmgr/pwrmgr_pkg.core.tpl b/hw/ip_templates/pwrmgr/pwrmgr_pkg.core.tpl
index 42012fa8150a3..cdf252d74038f 100644
--- a/hw/ip_templates/pwrmgr/pwrmgr_pkg.core.tpl
+++ b/hw/ip_templates/pwrmgr/pwrmgr_pkg.core.tpl
@@ -11,6 +11,9 @@ filesets:
   files_rtl:
     depend:
       - ${instance_vlnv("lowrisc:ip:pwrmgr_reg")}
+  % if wait_for_external_reset:
+      - lowrisc:ip:rom_ctrl_pkg
+  % endif
     files:
       - rtl/pwrmgr_pkg.sv
     file_type: systemVerilogSource
diff --git a/hw/ip_templates/pwrmgr/rtl/pwrmgr.sv b/hw/ip_templates/pwrmgr/rtl/pwrmgr.sv.tpl
similarity index 89%
rename from hw/ip_templates/pwrmgr/rtl/pwrmgr.sv
rename to hw/ip_templates/pwrmgr/rtl/pwrmgr.sv.tpl
index 690e690d61690..97a8f86b6465b 100644
--- a/hw/ip_templates/pwrmgr/rtl/pwrmgr.sv
+++ b/hw/ip_templates/pwrmgr/rtl/pwrmgr.sv.tpl
@@ -59,12 +59,14 @@ module pwrmgr
   input  pwr_cpu_t pwr_cpu_i,
   // SEC_CM: LC_CTRL.INTERSIG.MUBI
   output lc_ctrl_pkg::lc_tx_t fetch_en_o,
-  input lc_ctrl_pkg::lc_tx_t lc_hw_debug_en_i,
-  input lc_ctrl_pkg::lc_tx_t lc_dft_en_i,
-
+  input  lc_ctrl_pkg::lc_tx_t lc_hw_debug_en_i,
+  input  lc_ctrl_pkg::lc_tx_t lc_dft_en_i,
+% if wait_for_external_reset:
+  output pwr_boot_status_t    boot_status_o,
+% endif
   // peripherals wakeup and reset requests
-  input  [NumWkups-1:0] wakeups_i,
-  input  [NumRstReqs-1:0] rstreqs_i,
+  input  [NumWkups-1:0]       wakeups_i,
+  input  [NumRstReqs-1:0]     rstreqs_i,
 
   // cpu related inputs
   input  ndmreset_req_i,
@@ -154,25 +156,25 @@ module pwrmgr
   // cycles in the fast fsm to generate outputs. However, esc_rst_req_q can be dropped due to
   // rst_lc_n, which will cause slow_peri_reqs_masked.rstreqs[ResetEscIdx] to drop.
   `ASSERT(PwrmgrSecCmEscToSlowResetReq_A,
-          esc_rst_req_q |-> ##[1:5] !esc_rst_req_q || slow_peri_reqs_masked.rstreqs[ResetEscIdx],
+          esc_rst_req_q |-> ${"##"}[1:5] !esc_rst_req_q || slow_peri_reqs_masked.rstreqs[ResetEscIdx],
           clk_slow_i, !rst_slow_ni)
   `ASSERT(PwrmgrSecCmFsmEscToResetReq_A,
           slow_peri_reqs_masked.rstreqs[ResetEscIdx] |->
-          ##[1:4] !slow_peri_reqs_masked.rstreqs[ResetEscIdx] || u_fsm.reset_reqs_i[ResetEscIdx],
+          ${"##"}[1:4] !slow_peri_reqs_masked.rstreqs[ResetEscIdx] || u_fsm.reset_reqs_i[ResetEscIdx],
           clk_i, !rst_ni)
 `else
   `ASSERT(PwrmgrSecCmEscToSlowResetReq_A,
-          esc_rst_req_d |-> ##[2:3] (
+          esc_rst_req_d |-> ${"##"}[2:3] (
               (!esc_rst_req_d && lc_ctrl_pkg::lc_tx_test_false_loose(fetch_en_o)) ||
               slow_peri_reqs_masked.rstreqs[ResetEscIdx]
           ), clk_slow_i, !rst_slow_ni)
   `ASSERT(PwrmgrSlowResetReqToFsmResetReq_A,
-          slow_peri_reqs_masked.rstreqs[ResetEscIdx] |-> ##1 u_fsm.reset_reqs_i[ResetEscIdx],
+          slow_peri_reqs_masked.rstreqs[ResetEscIdx] |-> ${"##"}1 u_fsm.reset_reqs_i[ResetEscIdx],
           clk_i, !rst_ni)
 `endif
 
   `ASSERT(PwrmgrSecCmEscToLCReset_A, u_fsm.reset_reqs_i[ResetEscIdx] &&
-          u_fsm.state_q == FastPwrStateActive |-> ##4 pwr_rst_o.rst_lc_req == 2'b11,
+          u_fsm.state_q == FastPwrStateActive |-> ${"##"}4 pwr_rst_o.rst_lc_req == 2'b11,
           clk_i, !rst_ni)
 
   always_ff @(posedge clk_lc or negedge rst_lc_n) begin
@@ -508,6 +510,26 @@ module pwrmgr
                                           {NumDebugRstReqs{1'b1}},
                                           {NumIntRstReqs{1'b1}},
                                           slow_reset_en};
+% if wait_for_external_reset:
+  // TODO(#22711): Make this work also when `rstreqs` is structured differently.
+  logic strap_sampled;
+  logic internal_reset_req;
+  logic ext_reset_req;
+
+  assign internal_reset_req            =|(
+                                         slow_peri_reqs.rstreqs &
+                                         {{NumSwRstReq{1'b1}},      // SW driven reset
+                                          {NumDebugRstReqs{1'b1}},  // debugger reset
+                                          {NumIntRstReqs{1'b1}},    // {ESC reset, slow_fsm}
+                                          // exclude the external async reset
+                                          {1'b0, slow_reset_en[0]}
+                                         }
+                                        );
+
+  // The MSB of `slow_peri_reqs.rstreqs` is the external reset request. We want it to always
+  // propagate, in order to continue from the Reset Wait state in the fast FSM.
+  assign ext_reset_req              = slow_peri_reqs.rstreqs[NumRstReqs-1];
+% endif
 
   for (genvar i = 0; i < NumWkups; i++) begin : gen_wakeup_status
     assign hw2reg.wake_status[i].de = 1'b1;
@@ -608,6 +630,10 @@ module pwrmgr
     .fall_through_o    (low_power_fall_through),
     .abort_o           (low_power_abort),
     .clr_hint_o        (clr_hint),
+% if wait_for_external_reset:
+    .int_reset_req_i   (internal_reset_req),
+    .ext_reset_req_i   (ext_reset_req),
+% endif
 
     // rstmgr
     .pwr_rst_o         (pwr_rst_o),
@@ -641,6 +667,11 @@ module pwrmgr
 
     // pinmux and other peripherals
     .strap_o,
+  % if wait_for_external_reset:
+    .strap_sampled_o   (strap_sampled),     // to debug monitoring logic
+  % else:
+    .strap_sampled_o   (),
+  % endif
     .low_power_o
   );
 
@@ -691,6 +722,18 @@ module pwrmgr
     .intr_o                 (intr_wakeup_o)
   );
 
+% if wait_for_external_reset:
+  ////////////////////////////////////////////////////
+  // Routing status signal outputs for monitoring
+  ////////////////////////////////////////////////////
+  assign boot_status_o.cpu_fetch_en    = fetch_en_o;
+  assign boot_status_o.rom_ctrl_status = rom_ctrl_i;
+  assign boot_status_o.lc_done         = pwr_lc_i.lc_done;
+  assign boot_status_o.otp_done        = otp_rsp.otp_done;
+  assign boot_status_o.clk_status      = pwr_clk_i;
+  assign boot_status_o.light_reset_req = internal_reset_req;
+  assign boot_status_o.strap_sampled   = strap_sampled;
+% endif
 
   ////////////////////////////
   ///  Assertions
diff --git a/hw/ip_templates/pwrmgr/rtl/pwrmgr_fsm.sv b/hw/ip_templates/pwrmgr/rtl/pwrmgr_fsm.sv.tpl
similarity index 89%
rename from hw/ip_templates/pwrmgr/rtl/pwrmgr_fsm.sv
rename to hw/ip_templates/pwrmgr/rtl/pwrmgr_fsm.sv.tpl
index 1ac7f6b743936..fbb6d63b52bc0 100644
--- a/hw/ip_templates/pwrmgr/rtl/pwrmgr_fsm.sv
+++ b/hw/ip_templates/pwrmgr/rtl/pwrmgr_fsm.sv.tpl
@@ -33,6 +33,11 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
   output logic abort_o,
   output logic clr_hint_o,
   output logic clr_cfg_lock_o,
+% if wait_for_external_reset:
+  input  logic int_reset_req_i, // internally generated reset request.
+                                // Send to platform to assert reset
+  input  logic ext_reset_req_i, // Internal Req held until ext reset deasserts
+% endif
 
   // rstmgr
   output pwr_rst_req_t pwr_rst_o,
@@ -63,6 +68,7 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
 
   // pinmux
   output logic strap_o,
+  output logic strap_sampled_o,
   output logic low_power_o,
 
   // processing elements
@@ -103,7 +109,6 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
 
   // strap sample should only happen on cold boot or when the
   // the system goes through a reset cycle
-  logic strap_sampled;
 
   // disable processing element fetching
   lc_ctrl_pkg::lc_tx_t fetch_en_q, fetch_en_d;
@@ -152,6 +157,37 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
   // when the reset cause is something else, it is invalid
   assign reset_valid = reset_cause_q == LowPwrEntry ? main_pd_ni | pd_n_rsts_asserted :
                        reset_cause_q == HwReq       ? all_rsts_asserted : 1'b0;
+  % if wait_for_external_reset:
+
+  // Provide the ability to control the reset to OpenTitan RoT from an external source.  The logic
+  // below makes sure that when an internal reset request is generated, it is held high until the
+  // external SoC reset logic asserts and then deasserts deasserts the external reset signal.  The
+  // pwrmgr fast FSM is held in FastPwrStateResetWait state until the external reset deasserts.
+  // This ensure that the OT reset exit is synchronized with the rest of the SoC & platform.
+  logic ext_rst_req_d, ext_rst_req_q;
+  logic ext_rst_pending_d, ext_rst_pending_q;
+
+  always_comb begin
+    ext_rst_req_d     = ext_reset_req_i;
+    ext_rst_pending_d = ext_rst_pending_q;
+
+    if (ext_rst_pending_q && !ext_rst_req_d && ext_rst_req_q) begin
+      ext_rst_pending_d = 1'b0;
+    end else if (int_reset_req_i) begin
+      ext_rst_pending_d = 1'b1;
+    end
+  end
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      ext_rst_req_q     <= 1'b0;
+      ext_rst_pending_q <= 1'b0;
+    end else begin
+      ext_rst_req_q     <= ext_rst_req_d;
+      ext_rst_pending_q <= ext_rst_pending_d;
+    end
+  end
+  % endif
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
@@ -180,11 +216,11 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
-      strap_sampled <= 1'b0;
+      strap_sampled_o <= 1'b0;
     end else if (&rst_sys_req_q) begin
-      strap_sampled <= 1'b0;
+      strap_sampled_o <= 1'b0;
     end else if (strap_o) begin
-      strap_sampled <= 1'b1;
+      strap_sampled_o <= 1'b1;
     end
   end
 
@@ -338,7 +374,7 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
       end
 
       FastPwrStateStrap: begin
-        strap_o = ~strap_sampled;
+        strap_o = ~strap_sampled_o;
         state_d =  FastPwrStateRomCheckDone;
       end
 
@@ -471,7 +507,12 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
         // cleared before proceeding.  This also implies if the system is under a persistent
         // glitch, or if someone just turned off the power before pwrmgr turns it off itself,
         // we will stay stuck here and perpetually hold the system in reset.
+% if wait_for_external_reset:
+        // Need to hold in reset until external reset deasserts (i.e. ext_rst_pending_q goes low)
+        if (reset_valid && !reset_reqs_i[ResetMainPwrIdx] && !ext_rst_pending_q) begin
+% else:
         if (reset_valid && !reset_reqs_i[ResetMainPwrIdx]) begin
+% endif
           state_d = FastPwrStateLowPower;
         end
       end
diff --git a/hw/ip_templates/pwrmgr/rtl/pwrmgr_pkg.sv b/hw/ip_templates/pwrmgr/rtl/pwrmgr_pkg.sv.tpl
similarity index 90%
rename from hw/ip_templates/pwrmgr/rtl/pwrmgr_pkg.sv
rename to hw/ip_templates/pwrmgr/rtl/pwrmgr_pkg.sv.tpl
index e52f79aee3de9..366fd911d57fb 100644
--- a/hw/ip_templates/pwrmgr/rtl/pwrmgr_pkg.sv
+++ b/hw/ip_templates/pwrmgr/rtl/pwrmgr_pkg.sv.tpl
@@ -154,6 +154,18 @@ package pwrmgr_pkg;
   typedef struct packed {
     logic ndmreset_req;
   } pwrmgr_cpu_t;
+% if wait_for_external_reset:
+
+  typedef struct packed {
+    lc_ctrl_pkg::lc_tx_t                                           cpu_fetch_en;
+    rom_ctrl_pkg::pwrmgr_data_t [pwrmgr_reg_pkg::NumRomInputs-1:0] rom_ctrl_status;
+    logic                                                          lc_done;
+    logic                                                          otp_done;
+    logic                                                          strap_sampled;
+    logic                                                          light_reset_req;
+    pwr_clk_rsp_t                                                  clk_status;
+  } pwr_boot_status_t;
+% endif
 
   // exported resets
 
@@ -193,7 +205,7 @@ package pwrmgr_pkg;
 
   // fast fsm state enum
   // Encoding generated with:
-  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 19 -n 12 \
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 19 -n 12 ${"\\"}
   //      -s 3096160381 --language=sv
   //
   // Hamming distance histogram:
@@ -241,7 +253,7 @@ package pwrmgr_pkg;
   } fast_pwr_state_e;
 
   // Encoding generated with:
-  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 12 -n 10 \
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 12 -n 10 ${"\\"}
   //      -s 1726685338 --language=sv
   //
   // Hamming distance histogram:
diff --git a/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr.sv b/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr.sv
index 690e690d61690..62d372d3dc131 100644
--- a/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr.sv
+++ b/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr.sv
@@ -59,12 +59,11 @@ module pwrmgr
   input  pwr_cpu_t pwr_cpu_i,
   // SEC_CM: LC_CTRL.INTERSIG.MUBI
   output lc_ctrl_pkg::lc_tx_t fetch_en_o,
-  input lc_ctrl_pkg::lc_tx_t lc_hw_debug_en_i,
-  input lc_ctrl_pkg::lc_tx_t lc_dft_en_i,
-
+  input  lc_ctrl_pkg::lc_tx_t lc_hw_debug_en_i,
+  input  lc_ctrl_pkg::lc_tx_t lc_dft_en_i,
   // peripherals wakeup and reset requests
-  input  [NumWkups-1:0] wakeups_i,
-  input  [NumRstReqs-1:0] rstreqs_i,
+  input  [NumWkups-1:0]       wakeups_i,
+  input  [NumRstReqs-1:0]     rstreqs_i,
 
   // cpu related inputs
   input  ndmreset_req_i,
@@ -641,6 +640,7 @@ module pwrmgr
 
     // pinmux and other peripherals
     .strap_o,
+    .strap_sampled_o   (),
     .low_power_o
   );
 
diff --git a/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr_fsm.sv b/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr_fsm.sv
index 1ac7f6b743936..b1470c3bdef42 100644
--- a/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr_fsm.sv
+++ b/hw/top_earlgrey/ip_autogen/pwrmgr/rtl/pwrmgr_fsm.sv
@@ -63,6 +63,7 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
 
   // pinmux
   output logic strap_o,
+  output logic strap_sampled_o,
   output logic low_power_o,
 
   // processing elements
@@ -103,7 +104,6 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
 
   // strap sample should only happen on cold boot or when the
   // the system goes through a reset cycle
-  logic strap_sampled;
 
   // disable processing element fetching
   lc_ctrl_pkg::lc_tx_t fetch_en_q, fetch_en_d;
@@ -180,11 +180,11 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
-      strap_sampled <= 1'b0;
+      strap_sampled_o <= 1'b0;
     end else if (&rst_sys_req_q) begin
-      strap_sampled <= 1'b0;
+      strap_sampled_o <= 1'b0;
     end else if (strap_o) begin
-      strap_sampled <= 1'b1;
+      strap_sampled_o <= 1'b1;
     end
   end
 
@@ -338,7 +338,7 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
       end
 
       FastPwrStateStrap: begin
-        strap_o = ~strap_sampled;
+        strap_o = ~strap_sampled_o;
         state_d =  FastPwrStateRomCheckDone;
       end
 
diff --git a/util/ipgen/lib.py b/util/ipgen/lib.py
index 665b3b2888814..39115eb3a2434 100644
--- a/util/ipgen/lib.py
+++ b/util/ipgen/lib.py
@@ -6,7 +6,7 @@
 from typing import Any, Dict, Optional, Union
 
 import hjson  # type: ignore
-from reggen.lib import check_int, check_keys, check_list, check_name, check_str
+from reggen.lib import check_bool, check_int, check_keys, check_list, check_name, check_str
 from reggen.params import BaseParam, Params
 
 
@@ -33,6 +33,7 @@ def verbose_str(self) -> str:
 class TemplateParameter(BaseParam):
     """ A template parameter. """
     VALID_PARAM_TYPES = (
+        'bool',
         'int',
         'string',
         'object',
@@ -71,7 +72,9 @@ def _parse_template_parameter(where: str, raw: object) -> TemplateParameter:
                          f'{", ".join(TemplateParameter.VALID_PARAM_TYPES)}.')
 
     r_default = rd.get('default')
-    if param_type == 'int':
+    if param_type == 'bool':
+        default = check_bool(r_default, f'default field of {name}, (a boolean parameter)')
+    elif param_type == 'int':
         default = check_int(
             r_default, f'default field of {name}, (an integer parameter)')
     elif param_type == 'string':
@@ -216,7 +219,7 @@ def _check_param_values(template_params: TemplateParams,
         Returns the parameter values in typed form if successful, and throws
         a ValueError otherwise.
         """
-        VALID_PARAM_TYPES = ('string', 'int', 'object')
+        VALID_PARAM_TYPES = ('bool', 'string', 'int', 'object')
 
         param_values_typed = {}
         for key, value in param_values.items():
@@ -236,7 +239,10 @@ def _check_param_values(template_params: TemplateParams,
                     f"Unknown template parameter type {param_type!r}. "
                     "Allowed types: " + ', '.join(VALID_PARAM_TYPES))
 
-            if param_type == 'string':
+            if param_type == 'bool':
+                param_value_typed = check_bool(
+                    value, f"the key {key} of the IP configuration")
+            elif param_type == 'string':
                 param_value_typed = check_str(
                     value, f"the key {key} of the IP configuration")
             elif param_type == 'int':
diff --git a/util/ipgen/renderer.py b/util/ipgen/renderer.py
index 643a322fd1b73..aa324b7c5e043 100644
--- a/util/ipgen/renderer.py
+++ b/util/ipgen/renderer.py
@@ -61,12 +61,17 @@ def get_template_parameter_values(
             assert template_param.param_type in TemplateParameter.VALID_PARAM_TYPES
             try:
                 if template_param.param_type == 'string':
-                    val_typed = str(val)  # type: Union[int, str, object]
+                    val_typed = str(val)  # type: Union[bool, int, str, object]
                 elif template_param.param_type == 'int':
                     if not isinstance(val, int):
                         val_typed = int(val, 0)
                     else:
                         val_typed = val
+                elif template_param.param_type == 'bool':
+                    if not isinstance(val, bool):
+                        val_typed = bool(val, False)
+                    else:
+                        val_typed = val
                 elif template_param.param_type == 'object':
                     val_typed = val
             except (ValueError, TypeError):

PATCH_EOF
