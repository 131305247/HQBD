#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl b/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl
index 03ea148a66d24..1dd034e6f2325 100644
--- a/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl
+++ b/hw/ip/pwrmgr/data/pwrmgr.hjson.tpl
@@ -561,5 +561,27 @@
              // by software.
              "excl:CsrNonInitTests:CsrExclCheck"]
     },
+
+    { name: "FAULT_STATUS",
+      desc: "A read only register that shows the existing faults",
+      swaccess: "ro",
+      hwaccess: "hrw",
+      resval: "0"
+      fields: [
+        { bits: "0",
+          name: "REG_INTG_ERR",
+          desc: '''
+            When 1, an integrity error has occurred.
+          ''',
+        },
+
+        { bits: "1",
+          name: "ESC_TIMEOUT",
+          desc: '''
+            When 1, an escalation clock / reset timeout has occurred.
+          ''',
+        },
+      ]
+    },
   ]
 }
diff --git a/hw/ip/pwrmgr/pwrmgr.core b/hw/ip/pwrmgr/pwrmgr.core
index cce53782a4dfe..12b2584746ad8 100644
--- a/hw/ip/pwrmgr/pwrmgr.core
+++ b/hw/ip/pwrmgr/pwrmgr.core
@@ -16,6 +16,8 @@ filesets:
       - lowrisc:ip:lc_ctrl_pkg
       - lowrisc:ip:pwrmgr_pkg
       - lowrisc:prim:mubi
+      - lowrisc:prim:clock_buf
+      - lowrisc:prim:measure
       - lowrisc:ip_interfaces:alert_handler_reg
     files:
       - rtl/pwrmgr.sv
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr.sv b/hw/ip/pwrmgr/rtl/pwrmgr.sv
index 11209c8a140aa..252f62212d3db 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr.sv
@@ -83,19 +83,51 @@ module pwrmgr
   ///  escalation detections
   ////////////////////////////
 
+  logic clk_esc;
+  logic rst_esc_n;
+  prim_clock_buf #(
+    .NoFpgaBuf(1'b1)
+  ) u_esc_clk_buf (
+    .clk_i(clk_esc_i),
+    .clk_o(clk_esc)
+  );
+
+  prim_clock_buf #(
+    .NoFpgaBuf(1'b1)
+  ) u_esc_rst_buf (
+    .clk_i(rst_esc_ni),
+    .clk_o(rst_esc_n)
+  );
+
   logic esc_rst_req;
 
   prim_esc_receiver #(
     .N_ESC_SEV   (alert_handler_reg_pkg::N_ESC_SEV),
     .PING_CNT_DW (alert_handler_reg_pkg::PING_CNT_DW)
   ) u_esc_rx (
-    .clk_i(clk_esc_i),
-    .rst_ni(rst_esc_ni),
+    .clk_i(clk_esc),
+    .rst_ni(rst_esc_n),
     .esc_req_o(esc_rst_req),
     .esc_rx_o(esc_rst_rx_o),
     .esc_tx_i(esc_rst_tx_i)
   );
 
+  localparam int EscTimeOutCnt = 128;
+  logic esc_timeout;
+  prim_clock_timeout #(
+    .TimeOutCnt(EscTimeOutCnt)
+  ) u_esc_timeout (
+    .clk_chk_i(clk_esc),
+    .rst_chk_ni(rst_esc_n),
+    .clk_i,
+    .rst_ni,
+    // if any ip clock enable is turned on, then the escalation
+    // clocks are also enabled.
+    .en_i(|pwr_clk_o),
+    .timeout_o(esc_timeout)
+  );
+
+
   ////////////////////////////
   ///  async declarations
   ////////////////////////////
@@ -105,7 +137,7 @@ module pwrmgr
   assign peri_reqs_raw.wakeups = wakeups_i;
   assign peri_reqs_raw.rstreqs[NumRstReqs-1:0] = rstreqs_i;
   assign peri_reqs_raw.rstreqs[ResetMainPwrIdx] = slow_rst_req;
-  assign peri_reqs_raw.rstreqs[ResetEscIdx] = esc_rst_req;
+  assign peri_reqs_raw.rstreqs[ResetEscIdx] = esc_rst_req | esc_timeout;
 
   ////////////////////////////
   ///  Software reset request
@@ -185,13 +217,13 @@ module pwrmgr
   ////////////////////////////
   ///  Register module
   ////////////////////////////
-
   logic [NumAlerts-1:0] alert_test, alerts;
   logic low_power_hint;
   logic lowpwr_cfg_wen;
   logic clr_hint;
   logic wkup;
   logic clr_cfg_lock;
+  logic reg_intg_err;
 
   pwrmgr_reg_top u_reg (
     .clk_i,
@@ -200,7 +232,7 @@ module pwrmgr
     .tl_o,
     .reg2hw,
     .hw2reg,
-    .intg_err_o (alerts[0]),
+    .intg_err_o (reg_intg_err),
     .devmode_i  (1'b1)
   );
 
@@ -220,15 +252,28 @@ module pwrmgr
 
   assign hw2reg.ctrl_cfg_regwen.d = lowpwr_cfg_wen;
 
+  assign hw2reg.fault_status.reg_intg_err.de = reg_intg_err;
+  assign hw2reg.fault_status.reg_intg_err.d  = 1'b1;
+  assign hw2reg.fault_status.esc_timeout.de  = esc_timeout;
+  assign hw2reg.fault_status.esc_timeout.d   = 1'b1;
+
+
   ////////////////////////////
   ///  alerts
   ////////////////////////////
 
+  // the logic below assumes there is only one alert, so make an
+  // explicit assertion check for it.
+  `ASSERT_INIT(AlertNumCheck_A, NumAlerts == 1)
+
   assign alert_test = {
     reg2hw.alert_test.q &
     reg2hw.alert_test.qe
   };
 
+  assign alerts[0] = reg2hw.fault_status.reg_intg_err.q |
+                     reg2hw.fault_status.esc_timeout.q;
+
   for (genvar i = 0; i < NumAlerts; i++) begin : gen_alert_tx
     prim_alert_sender #(
       .AsyncOn(AlertAsyncOn[i]),
@@ -237,7 +282,7 @@ module pwrmgr
       .clk_i,
       .rst_ni,
       .alert_test_i  ( alert_test[i] ),
-      .alert_req_i   ( alerts[0]     ),
+      .alert_req_i   ( alerts[i]     ),
       .alert_ack_o   (               ),
       .alert_state_o (               ),
       .alert_rx_i    ( alert_rx_i[i] ),
@@ -534,5 +579,22 @@ module pwrmgr
   `ASSERT_KNOWN(LcKnownO_A,        pwr_lc_o         )
   `ASSERT_KNOWN(IntrKnownO_A,      intr_wakeup_o    )
 
+  // EscTimeOutCnt also sets the required clock ratios between escalator and local clock
+  // Ie, clk_esc cannot be so slow that the timeout count is reached
+  `ifdef INC_ASSERT
+  logic [31:0] cnt;
+  always_ff @(posedge clk_i or negedge clk_esc_i or negedge rst_ni) begin
+    if (!rst_ni || !clk_esc_i) begin
+      cnt <= '0;
+    end else begin
+      cnt <= cnt + 1'b1;
+    end
+  end
+
+  `ASSERT(ClkRatio_A, cnt < EscTimeOutCnt)
+
+  `endif
+
+
 
 endmodule // pwrmgr
diff --git a/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson b/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson
index dcf7a41d0cb6d..61314891eed2b 100644
--- a/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson
+++ b/hw/top_earlgrey/ip/pwrmgr/data/autogen/pwrmgr.hjson
@@ -600,5 +600,27 @@
              // by software.
              "excl:CsrNonInitTests:CsrExclCheck"]
     },
+
+    { name: "FAULT_STATUS",
+      desc: "A read only register that shows the existing faults",
+      swaccess: "ro",
+      hwaccess: "hrw",
+      resval: "0"
+      fields: [
+        { bits: "0",
+          name: "REG_INTG_ERR",
+          desc: '''
+            When 1, an integrity error has occurred.
+          ''',
+        },
+
+        { bits: "1",
+          name: "ESC_TIMEOUT",
+          desc: '''
+            When 1, an escalation clock / reset timeout has occurred.
+          ''',
+        },
+      ]
+    },
   ]
 }
diff --git a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv
index 1bced76b1ce32..2b6f757672a3c 100644
--- a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv
+++ b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_pkg.sv
@@ -18,7 +18,7 @@ package pwrmgr_reg_pkg;
   parameter int NumAlerts = 1;
 
   // Address widths within the block
-  parameter int BlockAw = 6;
+  parameter int BlockAw = 7;
 
   ////////////////////////////
   // Typedefs for registers //
@@ -95,6 +95,15 @@ package pwrmgr_reg_pkg;
     } abort;
   } pwrmgr_reg2hw_wake_info_reg_t;
 
+  typedef struct packed {
+    struct packed {
+      logic        q;
+    } reg_intg_err;
+    struct packed {
+      logic        q;
+    } esc_timeout;
+  } pwrmgr_reg2hw_fault_status_reg_t;
+
   typedef struct packed {
     logic        d;
     logic        de;
@@ -143,49 +152,63 @@ package pwrmgr_reg_pkg;
     } abort;
   } pwrmgr_hw2reg_wake_info_reg_t;
 
+  typedef struct packed {
+    struct packed {
+      logic        d;
+      logic        de;
+    } reg_intg_err;
+    struct packed {
+      logic        d;
+      logic        de;
+    } esc_timeout;
+  } pwrmgr_hw2reg_fault_status_reg_t;
+
   // Register -> HW type
   typedef struct packed {
-    pwrmgr_reg2hw_intr_state_reg_t intr_state; // [33:33]
-    pwrmgr_reg2hw_intr_enable_reg_t intr_enable; // [32:32]
-    pwrmgr_reg2hw_intr_test_reg_t intr_test; // [31:30]
-    pwrmgr_reg2hw_alert_test_reg_t alert_test; // [29:28]
-    pwrmgr_reg2hw_control_reg_t control; // [27:22]
-    pwrmgr_reg2hw_cfg_cdc_sync_reg_t cfg_cdc_sync; // [21:20]
-    pwrmgr_reg2hw_wakeup_en_mreg_t [5:0] wakeup_en; // [19:14]
-    pwrmgr_reg2hw_reset_en_mreg_t [1:0] reset_en; // [13:12]
-    pwrmgr_reg2hw_wake_info_capture_dis_reg_t wake_info_capture_dis; // [11:11]
-    pwrmgr_reg2hw_wake_info_reg_t wake_info; // [10:0]
+    pwrmgr_reg2hw_intr_state_reg_t intr_state; // [35:35]
+    pwrmgr_reg2hw_intr_enable_reg_t intr_enable; // [34:34]
+    pwrmgr_reg2hw_intr_test_reg_t intr_test; // [33:32]
+    pwrmgr_reg2hw_alert_test_reg_t alert_test; // [31:30]
+    pwrmgr_reg2hw_control_reg_t control; // [29:24]
+    pwrmgr_reg2hw_cfg_cdc_sync_reg_t cfg_cdc_sync; // [23:22]
+    pwrmgr_reg2hw_wakeup_en_mreg_t [5:0] wakeup_en; // [21:16]
+    pwrmgr_reg2hw_reset_en_mreg_t [1:0] reset_en; // [15:14]
+    pwrmgr_reg2hw_wake_info_capture_dis_reg_t wake_info_capture_dis; // [13:13]
+    pwrmgr_reg2hw_wake_info_reg_t wake_info; // [12:2]
+    pwrmgr_reg2hw_fault_status_reg_t fault_status; // [1:0]
   } pwrmgr_reg2hw_t;
 
   // HW -> register type
   typedef struct packed {
-    pwrmgr_hw2reg_intr_state_reg_t intr_state; // [32:31]
-    pwrmgr_hw2reg_ctrl_cfg_regwen_reg_t ctrl_cfg_regwen; // [30:30]
-    pwrmgr_hw2reg_control_reg_t control; // [29:28]
-    pwrmgr_hw2reg_cfg_cdc_sync_reg_t cfg_cdc_sync; // [27:26]
-    pwrmgr_hw2reg_wake_status_mreg_t [5:0] wake_status; // [25:14]
-    pwrmgr_hw2reg_reset_status_mreg_t [1:0] reset_status; // [13:10]
-    pwrmgr_hw2reg_escalate_reset_status_reg_t escalate_reset_status; // [9:8]
-    pwrmgr_hw2reg_wake_info_reg_t wake_info; // [7:0]
+    pwrmgr_hw2reg_intr_state_reg_t intr_state; // [36:35]
+    pwrmgr_hw2reg_ctrl_cfg_regwen_reg_t ctrl_cfg_regwen; // [34:34]
+    pwrmgr_hw2reg_control_reg_t control; // [33:32]
+    pwrmgr_hw2reg_cfg_cdc_sync_reg_t cfg_cdc_sync; // [31:30]
+    pwrmgr_hw2reg_wake_status_mreg_t [5:0] wake_status; // [29:18]
+    pwrmgr_hw2reg_reset_status_mreg_t [1:0] reset_status; // [17:14]
+    pwrmgr_hw2reg_escalate_reset_status_reg_t escalate_reset_status; // [13:12]
+    pwrmgr_hw2reg_wake_info_reg_t wake_info; // [11:4]
+    pwrmgr_hw2reg_fault_status_reg_t fault_status; // [3:0]
   } pwrmgr_hw2reg_t;
 
   // Register offsets
-  parameter logic [BlockAw-1:0] PWRMGR_INTR_STATE_OFFSET = 6'h 0;
-  parameter logic [BlockAw-1:0] PWRMGR_INTR_ENABLE_OFFSET = 6'h 4;
-  parameter logic [BlockAw-1:0] PWRMGR_INTR_TEST_OFFSET = 6'h 8;
-  parameter logic [BlockAw-1:0] PWRMGR_ALERT_TEST_OFFSET = 6'h c;
-  parameter logic [BlockAw-1:0] PWRMGR_CTRL_CFG_REGWEN_OFFSET = 6'h 10;
-  parameter logic [BlockAw-1:0] PWRMGR_CONTROL_OFFSET = 6'h 14;
-  parameter logic [BlockAw-1:0] PWRMGR_CFG_CDC_SYNC_OFFSET = 6'h 18;
-  parameter logic [BlockAw-1:0] PWRMGR_WAKEUP_EN_REGWEN_OFFSET = 6'h 1c;
-  parameter logic [BlockAw-1:0] PWRMGR_WAKEUP_EN_OFFSET = 6'h 20;
-  parameter logic [BlockAw-1:0] PWRMGR_WAKE_STATUS_OFFSET = 6'h 24;
-  parameter logic [BlockAw-1:0] PWRMGR_RESET_EN_REGWEN_OFFSET = 6'h 28;
-  parameter logic [BlockAw-1:0] PWRMGR_RESET_EN_OFFSET = 6'h 2c;
-  parameter logic [BlockAw-1:0] PWRMGR_RESET_STATUS_OFFSET = 6'h 30;
-  parameter logic [BlockAw-1:0] PWRMGR_ESCALATE_RESET_STATUS_OFFSET = 6'h 34;
-  parameter logic [BlockAw-1:0] PWRMGR_WAKE_INFO_CAPTURE_DIS_OFFSET = 6'h 38;
-  parameter logic [BlockAw-1:0] PWRMGR_WAKE_INFO_OFFSET = 6'h 3c;
+  parameter logic [BlockAw-1:0] PWRMGR_INTR_STATE_OFFSET = 7'h 0;
+  parameter logic [BlockAw-1:0] PWRMGR_INTR_ENABLE_OFFSET = 7'h 4;
+  parameter logic [BlockAw-1:0] PWRMGR_INTR_TEST_OFFSET = 7'h 8;
+  parameter logic [BlockAw-1:0] PWRMGR_ALERT_TEST_OFFSET = 7'h c;
+  parameter logic [BlockAw-1:0] PWRMGR_CTRL_CFG_REGWEN_OFFSET = 7'h 10;
+  parameter logic [BlockAw-1:0] PWRMGR_CONTROL_OFFSET = 7'h 14;
+  parameter logic [BlockAw-1:0] PWRMGR_CFG_CDC_SYNC_OFFSET = 7'h 18;
+  parameter logic [BlockAw-1:0] PWRMGR_WAKEUP_EN_REGWEN_OFFSET = 7'h 1c;
+  parameter logic [BlockAw-1:0] PWRMGR_WAKEUP_EN_OFFSET = 7'h 20;
+  parameter logic [BlockAw-1:0] PWRMGR_WAKE_STATUS_OFFSET = 7'h 24;
+  parameter logic [BlockAw-1:0] PWRMGR_RESET_EN_REGWEN_OFFSET = 7'h 28;
+  parameter logic [BlockAw-1:0] PWRMGR_RESET_EN_OFFSET = 7'h 2c;
+  parameter logic [BlockAw-1:0] PWRMGR_RESET_STATUS_OFFSET = 7'h 30;
+  parameter logic [BlockAw-1:0] PWRMGR_ESCALATE_RESET_STATUS_OFFSET = 7'h 34;
+  parameter logic [BlockAw-1:0] PWRMGR_WAKE_INFO_CAPTURE_DIS_OFFSET = 7'h 38;
+  parameter logic [BlockAw-1:0] PWRMGR_WAKE_INFO_OFFSET = 7'h 3c;
+  parameter logic [BlockAw-1:0] PWRMGR_FAULT_STATUS_OFFSET = 7'h 40;
 
   // Reset values for hqbdxt registers and their fields
   parameter logic [0:0] PWRMGR_INTR_TEST_RESVAL = 1'h 0;
@@ -216,11 +239,12 @@ package pwrmgr_reg_pkg;
     PWRMGR_RESET_STATUS,
     PWRMGR_ESCALATE_RESET_STATUS,
     PWRMGR_WAKE_INFO_CAPTURE_DIS,
-    PWRMGR_WAKE_INFO
+    PWRMGR_WAKE_INFO,
+    PWRMGR_FAULT_STATUS
   } pwrmgr_id_e;
 
   // Register width information to check illegal writes
-  parameter logic [3:0] PWRMGR_PERMIT [16] = '{
+  parameter logic [3:0] PWRMGR_PERMIT [17] = '{
     4'b 0001, // index[ 0] PWRMGR_INTR_STATE
     4'b 0001, // index[ 1] PWRMGR_INTR_ENABLE
     4'b 0001, // index[ 2] PWRMGR_INTR_TEST
@@ -236,7 +260,8 @@ package pwrmgr_reg_pkg;
     4'b 0001, // index[12] PWRMGR_RESET_STATUS
     4'b 0001, // index[13] PWRMGR_ESCALATE_RESET_STATUS
     4'b 0001, // index[14] PWRMGR_WAKE_INFO_CAPTURE_DIS
-    4'b 0001  // index[15] PWRMGR_WAKE_INFO
+    4'b 0001, // index[15] PWRMGR_WAKE_INFO
+    4'b 0001  // index[16] PWRMGR_FAULT_STATUS
   };
 
 endpackage
diff --git a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv
index 771602a1e6d32..ad073a3cb8ad1 100644
--- a/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv
+++ b/hw/top_earlgrey/ip/pwrmgr/rtl/autogen/pwrmgr_reg_top.sv
@@ -24,7 +24,7 @@ module pwrmgr_reg_top (
 
   import pwrmgr_reg_pkg::* ;
 
-  localparam int AW = 6;
+  localparam int AW = 7;
   localparam int DW = 32;
   localparam int DBW = DW/8;                    // Byte Width
 
@@ -180,6 +180,8 @@ module pwrmgr_reg_top (
   logic wake_info_fall_through_wd;
   logic wake_info_abort_qs;
   logic wake_info_abort_wd;
+  logic fault_status_reg_intg_err_qs;
+  logic fault_status_esc_timeout_qs;
 
   // Register instances
   // R[intr_state]: V(False)
@@ -1017,8 +1019,60 @@ module pwrmgr_reg_top (
   );
 
 
+  // R[fault_status]: V(False)
+  //   F[reg_intg_err]: 0:0
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
+    .RESVAL  (1'h0)
+  ) u_fault_status_reg_intg_err (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
 
-  logic [15:0] addr_hit;
+    // from register interface
+    .we     (1'b0),
+    .wd     ('0),
+
+    // from internal hardware
+    .de     (hw2reg.fault_status.reg_intg_err.de),
+    .d      (hw2reg.fault_status.reg_intg_err.d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.fault_status.reg_intg_err.q),
+
+    // to register interface (read)
+    .qs     (fault_status_reg_intg_err_qs)
+  );
+
+  //   F[esc_timeout]: 1:1
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
+    .RESVAL  (1'h0)
+  ) u_fault_status_esc_timeout (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (1'b0),
+    .wd     ('0),
+
+    // from internal hardware
+    .de     (hw2reg.fault_status.esc_timeout.de),
+    .d      (hw2reg.fault_status.esc_timeout.d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.fault_status.esc_timeout.q),
+
+    // to register interface (read)
+    .qs     (fault_status_esc_timeout_qs)
+  );
+
+
+
+  logic [16:0] addr_hit;
   always_comb begin
     addr_hit = '0;
     addr_hit[ 0] = (reg_addr == PWRMGR_INTR_STATE_OFFSET);
@@ -1037,6 +1091,7 @@ module pwrmgr_reg_top (
     addr_hit[13] = (reg_addr == PWRMGR_ESCALATE_RESET_STATUS_OFFSET);
     addr_hit[14] = (reg_addr == PWRMGR_WAKE_INFO_CAPTURE_DIS_OFFSET);
     addr_hit[15] = (reg_addr == PWRMGR_WAKE_INFO_OFFSET);
+    addr_hit[16] = (reg_addr == PWRMGR_FAULT_STATUS_OFFSET);
   end
 
   assign addrmiss = (reg_re || reg_we) ? ~|addr_hit : 1'b0 ;
@@ -1059,7 +1114,8 @@ module pwrmgr_reg_top (
                (addr_hit[12] & (|(PWRMGR_PERMIT[12] & ~reg_be))) |
                (addr_hit[13] & (|(PWRMGR_PERMIT[13] & ~reg_be))) |
                (addr_hit[14] & (|(PWRMGR_PERMIT[14] & ~reg_be))) |
-               (addr_hit[15] & (|(PWRMGR_PERMIT[15] & ~reg_be)))));
+               (addr_hit[15] & (|(PWRMGR_PERMIT[15] & ~reg_be))) |
+               (addr_hit[16] & (|(PWRMGR_PERMIT[16] & ~reg_be)))));
   end
   assign intr_state_we = addr_hit[0] & reg_we & !reg_error;
 
@@ -1213,6 +1269,11 @@ module pwrmgr_reg_top (
         reg_rdata_next[7] = wake_info_abort_qs;
       end
 
+      addr_hit[16]: begin
+        reg_rdata_next[0] = fault_status_reg_intg_err_qs;
+        reg_rdata_next[1] = fault_status_esc_timeout_qs;
+      end
+
       default: begin
         reg_rdata_next = '1;
       end

PATCH_EOF
