#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/usb_fs_nb_pe/rtl/usb_fs_nb_pe.sv b/hw/ip/usb_fs_nb_pe/rtl/usb_fs_nb_pe.sv
index 9f128a5672501..add1f3ad385c5 100644
--- a/hw/ip/usb_fs_nb_pe/rtl/usb_fs_nb_pe.sv
+++ b/hw/ip/usb_fs_nb_pe/rtl/usb_fs_nb_pe.sv
@@ -14,7 +14,10 @@
 // Based on usb_fs_pe.v from the TinyFPGA-Bootloader project but
 // this version contains no packet buffers
 
+`include "prim_assert.sv"
+
 module usb_fs_nb_pe #(
+  // Currently only accepts NumOutEps == NumInEps
   parameter int unsigned NumOutEps = 2,
   parameter int unsigned NumInEps = 2,
   parameter int unsigned MaxPktSizeByte = 32,
@@ -98,6 +101,10 @@ module usb_fs_nb_pe #(
 
   import usb_consts_pkg::*;
 
+  // The code below assumes the number of OUT endpoints and IN endpoints are
+  // interchangeable. Require them to be equal.
+  `ASSERT_INIT(NumOutEpsEqualsNumInEps_A, NumOutEps == NumInEps)
+
   // rx interface
   logic bit_strobe;
   logic rx_pkt_start;
@@ -131,6 +138,10 @@ module usb_fs_nb_pe #(
   assign frame_index_o = rx_frame_num;
   assign usb_oe_o = usb_oe;
 
+  // IN ep type configuration
+  logic [NumInEps-1:0] in_ep_iso_not_control;
+  assign in_ep_iso_not_control = in_ep_iso_i & ~out_ep_control_i;
+
   usb_fs_nb_in_pe #(
     .NumInEps           (NumInEps),
     .MaxInPktSizeByte   (MaxPktSizeByte)
@@ -153,7 +164,7 @@ module usb_fs_nb_pe #(
     .in_ep_has_data_i      (in_ep_has_data_i),
     .in_ep_data_i          (in_ep_data_i),
     .in_ep_data_done_i     (in_ep_data_done_i),
-    .in_ep_iso_i           (in_ep_iso_i),
+    .in_ep_iso_i           (in_ep_iso_not_control),
 
     .data_toggle_clear_i   (data_toggle_clear_i),
 
diff --git a/hw/ip/usbdev/data/usbdev.hjson b/hw/ip/usbdev/data/usbdev.hjson
index ced07f03a09c1..77b2272de272a 100644
--- a/hw/ip/usbdev/data/usbdev.hjson
+++ b/hw/ip/usbdev/data/usbdev.hjson
@@ -621,10 +621,10 @@
       }
     }
     { multireg: {
-        name: "iso",
+        name: "out_iso",
         count: "NEndpoints"
         cname: "Endpoint"
-        desc: "Endpoint ISO setting",
+        desc: "OUT Endpoint isochronous setting",
         swaccess: "rw",
         hwaccess: "hro",
         fields: [
@@ -632,8 +632,31 @@
             bits: "0",
             name: "iso",
             desc: '''
-                  If this bit is set then the endpoint will be treated as an ISO endpoint.
-                  No handshake packet will be sent for an OUT transaction and no handshake packet will be expected for an IN transaction.
+                  If this bit is set then the endpoint will be treated as an isochronous endpoint.
+                  No handshake packet will be sent for an OUT transaction.
+                  Note that if a rxenable_setup is set for this endpoint's number, this bit will not take effect.
+                  Control endpoint configuration trumps isochronous endpoint configuration.
+                  '''
+          }
+        ]
+      }
+    }
+    { multireg: {
+        name: "in_iso",
+        count: "NEndpoints"
+        cname: "Endpoint"
+        desc: "IN Endpoint isochronous setting",
+        swaccess: "rw",
+        hwaccess: "hro",
+        fields: [
+          {
+            bits: "0",
+            name: "iso",
+            desc: '''
+                  If this bit is set then the endpoint will be treated as an isochronous endpoint.
+                  No handshake packet will be expected for an IN transaction.
+                  Note that if a rxenable_setup is set for this endpoint's number, this bit will not take effect.
+                  Control endpoint configuration trumps isochronous endpoint configuration.
                   '''
           }
         ]
diff --git a/hw/ip/usbdev/rtl/usbdev.sv b/hw/ip/usbdev/rtl/usbdev.sv
index 2716d2dd3aebe..b4f3e9c8ca7f3 100644
--- a/hw/ip/usbdev/rtl/usbdev.sv
+++ b/hw/ip/usbdev/rtl/usbdev.sv
@@ -6,6 +6,7 @@
 //
 //
 
+`include "prim_assert.sv"
 
 module usbdev
   import usbdev_pkg::*;
@@ -268,7 +269,7 @@ module usbdev
   logic [NEndpoints-1:0] usb_in_rdy;
   logic [NEndpoints-1:0] clear_rdybit, set_sentbit, update_pend;
   logic                  usb_setup_received, setup_received, usb_set_sent, set_sent;
-  logic [NEndpoints-1:0] ep_iso;
+  logic [NEndpoints-1:0] ep_out_iso, ep_in_iso;
   logic [NEndpoints-1:0] enable_setup, enable_out, in_ep_stall, out_ep_stall;
   logic [NEndpoints-1:0] usb_enable_setup, usb_enable_out;
   logic [NEndpoints-1:0] usb_in_ep_stall, usb_out_ep_stall;
@@ -322,7 +323,8 @@ module usbdev
   // CDC: ok, quasi-static
   always_comb begin : proc_map_iso
     for (int i = 0; i < NEndpoints; i++) begin
-      ep_iso[i] = reg2hw.iso[i].q;
+      ep_out_iso[i] = reg2hw.out_iso[i].q;
+      ep_in_iso[i] = reg2hw.in_iso[i].q;
     end
   end
 
@@ -580,7 +582,8 @@ module usbdev
     .clr_devaddr_o        (usb_clr_devaddr),
     .in_ep_enabled_i      (usb_ep_in_enable),
     .out_ep_enabled_i     (usb_ep_out_enable),
-    .ep_iso_i             (ep_iso), // cdc ok, quasi-static
+    .out_ep_iso_i         (ep_out_iso), // cdc ok, quasi-static
+    .in_ep_iso_i          (ep_in_iso), // cdc ok, quasi-static
     .cfg_eop_single_bit_i (reg2hw.phy_config.eop_single_bit.q), // cdc ok: quasi-static
     .tx_osc_test_mode_i   (reg2hw.phy_config.tx_osc_test_mode.q), // cdc ok: quasi-static
     .cfg_rx_differential_i (reg2hw.phy_config.rx_differential_mode.q), // cdc ok: quasi-static
diff --git a/hw/ip/usbdev/rtl/usbdev_aon_wake.sv b/hw/ip/usbdev/rtl/usbdev_aon_wake.sv
index e7d66353f4568..be890a0056e3b 100644
--- a/hw/ip/usbdev/rtl/usbdev_aon_wake.sv
+++ b/hw/ip/usbdev/rtl/usbdev_aon_wake.sv
@@ -5,6 +5,8 @@
 // Always On USB wake detect
 //
 
+`include "prim_assert.sv"
+
 module usbdev_aon_wake import usbdev_pkg::*;(
   input  logic clk_aon_i,
   input  logic rst_aon_ni,
diff --git a/hw/ip/usbdev/rtl/usbdev_linkstate.sv b/hw/ip/usbdev/rtl/usbdev_linkstate.sv
index e04fadade569c..410892549685e 100644
--- a/hw/ip/usbdev/rtl/usbdev_linkstate.sv
+++ b/hw/ip/usbdev/rtl/usbdev_linkstate.sv
@@ -5,6 +5,8 @@
 // Link state detection
 //
 
+`include "prim_assert.sv"
+
 module usbdev_linkstate (
   input  logic clk_48mhz_i,
   input  logic rst_ni,
diff --git a/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv b/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv
index c205b3cfe0ef5..3e9f828779ee8 100644
--- a/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv
+++ b/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv
@@ -279,7 +279,11 @@ package usbdev_reg_pkg;
 
   typedef struct packed {
     logic        q;
-  } usbdev_reg2hw_iso_mreg_t;
+  } usbdev_reg2hw_out_iso_mreg_t;
+
+  typedef struct packed {
+    logic        q;
+  } usbdev_reg2hw_in_iso_mreg_t;
 
   typedef struct packed {
     logic        q;
@@ -547,21 +551,22 @@ package usbdev_reg_pkg;
 
   // Register -> HW type
   typedef struct packed {
-    usbdev_reg2hw_intr_state_reg_t intr_state; // [402:386]
-    usbdev_reg2hw_intr_enable_reg_t intr_enable; // [385:369]
-    usbdev_reg2hw_intr_test_reg_t intr_test; // [368:335]
-    usbdev_reg2hw_alert_test_reg_t alert_test; // [334:333]
-    usbdev_reg2hw_usbctrl_reg_t usbctrl; // [332:323]
-    usbdev_reg2hw_ep_out_enable_mreg_t [11:0] ep_out_enable; // [322:311]
-    usbdev_reg2hw_ep_in_enable_mreg_t [11:0] ep_in_enable; // [310:299]
-    usbdev_reg2hw_avbuffer_reg_t avbuffer; // [298:293]
-    usbdev_reg2hw_rxfifo_reg_t rxfifo; // [292:272]
-    usbdev_reg2hw_rxenable_setup_mreg_t [11:0] rxenable_setup; // [271:260]
-    usbdev_reg2hw_rxenable_out_mreg_t [11:0] rxenable_out; // [259:248]
-    usbdev_reg2hw_out_stall_mreg_t [11:0] out_stall; // [247:236]
-    usbdev_reg2hw_in_stall_mreg_t [11:0] in_stall; // [235:224]
-    usbdev_reg2hw_configin_mreg_t [11:0] configin; // [223:56]
-    usbdev_reg2hw_iso_mreg_t [11:0] iso; // [55:44]
+    usbdev_reg2hw_intr_state_reg_t intr_state; // [414:398]
+    usbdev_reg2hw_intr_enable_reg_t intr_enable; // [397:381]
+    usbdev_reg2hw_intr_test_reg_t intr_test; // [380:347]
+    usbdev_reg2hw_alert_test_reg_t alert_test; // [346:345]
+    usbdev_reg2hw_usbctrl_reg_t usbctrl; // [344:335]
+    usbdev_reg2hw_ep_out_enable_mreg_t [11:0] ep_out_enable; // [334:323]
+    usbdev_reg2hw_ep_in_enable_mreg_t [11:0] ep_in_enable; // [322:311]
+    usbdev_reg2hw_avbuffer_reg_t avbuffer; // [310:305]
+    usbdev_reg2hw_rxfifo_reg_t rxfifo; // [304:284]
+    usbdev_reg2hw_rxenable_setup_mreg_t [11:0] rxenable_setup; // [283:272]
+    usbdev_reg2hw_rxenable_out_mreg_t [11:0] rxenable_out; // [271:260]
+    usbdev_reg2hw_out_stall_mreg_t [11:0] out_stall; // [259:248]
+    usbdev_reg2hw_in_stall_mreg_t [11:0] in_stall; // [247:236]
+    usbdev_reg2hw_configin_mreg_t [11:0] configin; // [235:68]
+    usbdev_reg2hw_out_iso_mreg_t [11:0] out_iso; // [67:56]
+    usbdev_reg2hw_in_iso_mreg_t [11:0] in_iso; // [55:44]
     usbdev_reg2hw_data_toggle_clear_mreg_t [11:0] data_toggle_clear; // [43:20]
     usbdev_reg2hw_phy_pins_drive_reg_t phy_pins_drive; // [19:10]
     usbdev_reg2hw_phy_config_reg_t phy_config; // [9:4]
@@ -610,13 +615,14 @@ package usbdev_reg_pkg;
   parameter logic [BlockAw-1:0] USBDEV_CONFIGIN_9_OFFSET = 12'h 60;
   parameter logic [BlockAw-1:0] USBDEV_CONFIGIN_10_OFFSET = 12'h 64;
   parameter logic [BlockAw-1:0] USBDEV_CONFIGIN_11_OFFSET = 12'h 68;
-  parameter logic [BlockAw-1:0] USBDEV_ISO_OFFSET = 12'h 6c;
-  parameter logic [BlockAw-1:0] USBDEV_DATA_TOGGLE_CLEAR_OFFSET = 12'h 70;
-  parameter logic [BlockAw-1:0] USBDEV_PHY_PINS_SENSE_OFFSET = 12'h 74;
-  parameter logic [BlockAw-1:0] USBDEV_PHY_PINS_DRIVE_OFFSET = 12'h 78;
-  parameter logic [BlockAw-1:0] USBDEV_PHY_CONFIG_OFFSET = 12'h 7c;
-  parameter logic [BlockAw-1:0] USBDEV_WAKE_CONFIG_OFFSET = 12'h 80;
-  parameter logic [BlockAw-1:0] USBDEV_WAKE_EVENTS_OFFSET = 12'h 84;
+  parameter logic [BlockAw-1:0] USBDEV_OUT_ISO_OFFSET = 12'h 6c;
+  parameter logic [BlockAw-1:0] USBDEV_IN_ISO_OFFSET = 12'h 70;
+  parameter logic [BlockAw-1:0] USBDEV_DATA_TOGGLE_CLEAR_OFFSET = 12'h 74;
+  parameter logic [BlockAw-1:0] USBDEV_PHY_PINS_SENSE_OFFSET = 12'h 78;
+  parameter logic [BlockAw-1:0] USBDEV_PHY_PINS_DRIVE_OFFSET = 12'h 7c;
+  parameter logic [BlockAw-1:0] USBDEV_PHY_CONFIG_OFFSET = 12'h 80;
+  parameter logic [BlockAw-1:0] USBDEV_WAKE_CONFIG_OFFSET = 12'h 84;
+  parameter logic [BlockAw-1:0] USBDEV_WAKE_EVENTS_OFFSET = 12'h 88;
 
   // Reset values for hqbdxt registers and their fields
   parameter logic [16:0] USBDEV_INTR_TEST_RESVAL = 17'h 0;
@@ -677,7 +683,8 @@ package usbdev_reg_pkg;
     USBDEV_CONFIGIN_9,
     USBDEV_CONFIGIN_10,
     USBDEV_CONFIGIN_11,
-    USBDEV_ISO,
+    USBDEV_OUT_ISO,
+    USBDEV_IN_ISO,
     USBDEV_DATA_TOGGLE_CLEAR,
     USBDEV_PHY_PINS_SENSE,
     USBDEV_PHY_PINS_DRIVE,
@@ -687,7 +694,7 @@ package usbdev_reg_pkg;
   } usbdev_id_e;
 
   // Register width information to check illegal writes
-  parameter logic [3:0] USBDEV_PERMIT [34] = '{
+  parameter logic [3:0] USBDEV_PERMIT [35] = '{
     4'b 0111, // index[ 0] USBDEV_INTR_STATE
     4'b 0111, // index[ 1] USBDEV_INTR_ENABLE
     4'b 0111, // index[ 2] USBDEV_INTR_TEST
@@ -715,13 +722,14 @@ package usbdev_reg_pkg;
     4'b 1111, // index[24] USBDEV_CONFIGIN_9
     4'b 1111, // index[25] USBDEV_CONFIGIN_10
     4'b 1111, // index[26] USBDEV_CONFIGIN_11
-    4'b 0011, // index[27] USBDEV_ISO
-    4'b 0011, // index[28] USBDEV_DATA_TOGGLE_CLEAR
-    4'b 0111, // index[29] USBDEV_PHY_PINS_SENSE
-    4'b 0111, // index[30] USBDEV_PHY_PINS_DRIVE
-    4'b 0001, // index[31] USBDEV_PHY_CONFIG
-    4'b 0001, // index[32] USBDEV_WAKE_CONFIG
-    4'b 0011  // index[33] USBDEV_WAKE_EVENTS
+    4'b 0011, // index[27] USBDEV_OUT_ISO
+    4'b 0011, // index[28] USBDEV_IN_ISO
+    4'b 0011, // index[29] USBDEV_DATA_TOGGLE_CLEAR
+    4'b 0111, // index[30] USBDEV_PHY_PINS_SENSE
+    4'b 0111, // index[31] USBDEV_PHY_PINS_DRIVE
+    4'b 0001, // index[32] USBDEV_PHY_CONFIG
+    4'b 0001, // index[33] USBDEV_WAKE_CONFIG
+    4'b 0011  // index[34] USBDEV_WAKE_EVENTS
   };
 
 endpackage
diff --git a/hw/ip/usbdev/rtl/usbdev_reg_top.sv b/hw/ip/usbdev/rtl/usbdev_reg_top.sv
index 2b7b08db820d9..47c2d905b1abb 100644
--- a/hw/ip/usbdev/rtl/usbdev_reg_top.sv
+++ b/hw/ip/usbdev/rtl/usbdev_reg_top.sv
@@ -582,31 +582,56 @@ module usbdev_reg_top (
   logic configin_11_pend_11_wd;
   logic configin_11_rdy_11_qs;
   logic configin_11_rdy_11_wd;
-  logic iso_we;
-  logic iso_iso_0_qs;
-  logic iso_iso_0_wd;
-  logic iso_iso_1_qs;
-  logic iso_iso_1_wd;
-  logic iso_iso_2_qs;
-  logic iso_iso_2_wd;
-  logic iso_iso_3_qs;
-  logic iso_iso_3_wd;
-  logic iso_iso_4_qs;
-  logic iso_iso_4_wd;
-  logic iso_iso_5_qs;
-  logic iso_iso_5_wd;
-  logic iso_iso_6_qs;
-  logic iso_iso_6_wd;
-  logic iso_iso_7_qs;
-  logic iso_iso_7_wd;
-  logic iso_iso_8_qs;
-  logic iso_iso_8_wd;
-  logic iso_iso_9_qs;
-  logic iso_iso_9_wd;
-  logic iso_iso_10_qs;
-  logic iso_iso_10_wd;
-  logic iso_iso_11_qs;
-  logic iso_iso_11_wd;
+  logic out_iso_we;
+  logic out_iso_iso_0_qs;
+  logic out_iso_iso_0_wd;
+  logic out_iso_iso_1_qs;
+  logic out_iso_iso_1_wd;
+  logic out_iso_iso_2_qs;
+  logic out_iso_iso_2_wd;
+  logic out_iso_iso_3_qs;
+  logic out_iso_iso_3_wd;
+  logic out_iso_iso_4_qs;
+  logic out_iso_iso_4_wd;
+  logic out_iso_iso_5_qs;
+  logic out_iso_iso_5_wd;
+  logic out_iso_iso_6_qs;
+  logic out_iso_iso_6_wd;
+  logic out_iso_iso_7_qs;
+  logic out_iso_iso_7_wd;
+  logic out_iso_iso_8_qs;
+  logic out_iso_iso_8_wd;
+  logic out_iso_iso_9_qs;
+  logic out_iso_iso_9_wd;
+  logic out_iso_iso_10_qs;
+  logic out_iso_iso_10_wd;
+  logic out_iso_iso_11_qs;
+  logic out_iso_iso_11_wd;
+  logic in_iso_we;
+  logic in_iso_iso_0_qs;
+  logic in_iso_iso_0_wd;
+  logic in_iso_iso_1_qs;
+  logic in_iso_iso_1_wd;
+  logic in_iso_iso_2_qs;
+  logic in_iso_iso_2_wd;
+  logic in_iso_iso_3_qs;
+  logic in_iso_iso_3_wd;
+  logic in_iso_iso_4_qs;
+  logic in_iso_iso_4_wd;
+  logic in_iso_iso_5_qs;
+  logic in_iso_iso_5_wd;
+  logic in_iso_iso_6_qs;
+  logic in_iso_iso_6_wd;
+  logic in_iso_iso_7_qs;
+  logic in_iso_iso_7_wd;
+  logic in_iso_iso_8_qs;
+  logic in_iso_iso_8_wd;
+  logic in_iso_iso_9_qs;
+  logic in_iso_iso_9_wd;
+  logic in_iso_iso_10_qs;
+  logic in_iso_iso_10_wd;
+  logic in_iso_iso_11_qs;
+  logic in_iso_iso_11_wd;
   logic data_toggle_clear_we;
   logic data_toggle_clear_clear_0_wd;
   logic data_toggle_clear_clear_1_wd;
@@ -5524,20 +5549,20 @@ module usbdev_reg_top (
   );
 
 
-  // Subregister 0 of Multireg iso
-  // R[iso]: V(False)
+  // Subregister 0 of Multireg out_iso
+  // R[out_iso]: V(False)
   //   F[iso_0]: 0:0
   prim_subreg #(
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_0 (
+  ) u_out_iso_iso_0 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_0_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_0_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5545,10 +5570,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[0].q),
+    .q      (reg2hw.out_iso[0].q),
 
     // to register interface (read)
-    .qs     (iso_iso_0_qs)
+    .qs     (out_iso_iso_0_qs)
   );
 
   //   F[iso_1]: 1:1
@@ -5556,13 +5581,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_1 (
+  ) u_out_iso_iso_1 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_1_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_1_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5570,10 +5595,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[1].q),
+    .q      (reg2hw.out_iso[1].q),
 
     // to register interface (read)
-    .qs     (iso_iso_1_qs)
+    .qs     (out_iso_iso_1_qs)
   );
 
   //   F[iso_2]: 2:2
@@ -5581,13 +5606,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_2 (
+  ) u_out_iso_iso_2 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_2_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_2_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5595,10 +5620,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[2].q),
+    .q      (reg2hw.out_iso[2].q),
 
     // to register interface (read)
-    .qs     (iso_iso_2_qs)
+    .qs     (out_iso_iso_2_qs)
   );
 
   //   F[iso_3]: 3:3
@@ -5606,13 +5631,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_3 (
+  ) u_out_iso_iso_3 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_3_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_3_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5620,10 +5645,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[3].q),
+    .q      (reg2hw.out_iso[3].q),
 
     // to register interface (read)
-    .qs     (iso_iso_3_qs)
+    .qs     (out_iso_iso_3_qs)
   );
 
   //   F[iso_4]: 4:4
@@ -5631,13 +5656,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_4 (
+  ) u_out_iso_iso_4 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_4_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_4_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5645,10 +5670,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[4].q),
+    .q      (reg2hw.out_iso[4].q),
 
     // to register interface (read)
-    .qs     (iso_iso_4_qs)
+    .qs     (out_iso_iso_4_qs)
   );
 
   //   F[iso_5]: 5:5
@@ -5656,13 +5681,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_5 (
+  ) u_out_iso_iso_5 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_5_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_5_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5670,10 +5695,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[5].q),
+    .q      (reg2hw.out_iso[5].q),
 
     // to register interface (read)
-    .qs     (iso_iso_5_qs)
+    .qs     (out_iso_iso_5_qs)
   );
 
   //   F[iso_6]: 6:6
@@ -5681,13 +5706,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_6 (
+  ) u_out_iso_iso_6 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_6_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_6_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5695,10 +5720,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[6].q),
+    .q      (reg2hw.out_iso[6].q),
 
     // to register interface (read)
-    .qs     (iso_iso_6_qs)
+    .qs     (out_iso_iso_6_qs)
   );
 
   //   F[iso_7]: 7:7
@@ -5706,13 +5731,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_7 (
+  ) u_out_iso_iso_7 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_7_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_7_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5720,10 +5745,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[7].q),
+    .q      (reg2hw.out_iso[7].q),
 
     // to register interface (read)
-    .qs     (iso_iso_7_qs)
+    .qs     (out_iso_iso_7_qs)
   );
 
   //   F[iso_8]: 8:8
@@ -5731,13 +5756,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_8 (
+  ) u_out_iso_iso_8 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_8_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_8_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5745,10 +5770,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[8].q),
+    .q      (reg2hw.out_iso[8].q),
 
     // to register interface (read)
-    .qs     (iso_iso_8_qs)
+    .qs     (out_iso_iso_8_qs)
   );
 
   //   F[iso_9]: 9:9
@@ -5756,13 +5781,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_9 (
+  ) u_out_iso_iso_9 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_9_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_9_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5770,10 +5795,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[9].q),
+    .q      (reg2hw.out_iso[9].q),
 
     // to register interface (read)
-    .qs     (iso_iso_9_qs)
+    .qs     (out_iso_iso_9_qs)
   );
 
   //   F[iso_10]: 10:10
@@ -5781,13 +5806,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_10 (
+  ) u_out_iso_iso_10 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_10_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_10_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5795,10 +5820,10 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[10].q),
+    .q      (reg2hw.out_iso[10].q),
 
     // to register interface (read)
-    .qs     (iso_iso_10_qs)
+    .qs     (out_iso_iso_10_qs)
   );
 
   //   F[iso_11]: 11:11
@@ -5806,13 +5831,13 @@ module usbdev_reg_top (
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_iso_iso_11 (
+  ) u_out_iso_iso_11 (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (iso_we),
-    .wd     (iso_iso_11_wd),
+    .we     (out_iso_we),
+    .wd     (out_iso_iso_11_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -5820,10 +5845,313 @@ module usbdev_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.iso[11].q),
+    .q      (reg2hw.out_iso[11].q),
 
     // to register interface (read)
-    .qs     (iso_iso_11_qs)
+    .qs     (out_iso_iso_11_qs)
+  );
+
+
+  // Subregister 0 of Multireg in_iso
+  // R[in_iso]: V(False)
+  //   F[iso_0]: 0:0
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_0 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_0_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[0].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_0_qs)
+  );
+
+  //   F[iso_1]: 1:1
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_1 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_1_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[1].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_1_qs)
+  );
+
+  //   F[iso_2]: 2:2
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_2 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_2_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[2].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_2_qs)
+  );
+
+  //   F[iso_3]: 3:3
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_3 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_3_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[3].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_3_qs)
+  );
+
+  //   F[iso_4]: 4:4
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_4 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_4_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[4].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_4_qs)
+  );
+
+  //   F[iso_5]: 5:5
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_5 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_5_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[5].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_5_qs)
+  );
+
+  //   F[iso_6]: 6:6
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_6 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_6_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[6].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_6_qs)
+  );
+
+  //   F[iso_7]: 7:7
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_7 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_7_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[7].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_7_qs)
+  );
+
+  //   F[iso_8]: 8:8
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_8 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_8_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[8].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_8_qs)
+  );
+
+  //   F[iso_9]: 9:9
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_9 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_9_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[9].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_9_qs)
+  );
+
+  //   F[iso_10]: 10:10
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_10 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_10_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[10].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_10_qs)
+  );
+
+  //   F[iso_11]: 11:11
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0)
+  ) u_in_iso_iso_11 (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (in_iso_we),
+    .wd     (in_iso_iso_11_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.in_iso[11].q),
+
+    // to register interface (read)
+    .qs     (in_iso_iso_11_qs)
   );
 
 
@@ -6806,7 +7134,7 @@ module usbdev_reg_top (
 
 
 
-  logic [33:0] addr_hit;
+  logic [34:0] addr_hit;
   always_comb begin
     addr_hit = '0;
     addr_hit[ 0] = (reg_addr == USBDEV_INTR_STATE_OFFSET);
@@ -6836,13 +7164,14 @@ module usbdev_reg_top (
     addr_hit[24] = (reg_addr == USBDEV_CONFIGIN_9_OFFSET);
     addr_hit[25] = (reg_addr == USBDEV_CONFIGIN_10_OFFSET);
     addr_hit[26] = (reg_addr == USBDEV_CONFIGIN_11_OFFSET);
-    addr_hit[27] = (reg_addr == USBDEV_ISO_OFFSET);
-    addr_hit[28] = (reg_addr == USBDEV_DATA_TOGGLE_CLEAR_OFFSET);
-    addr_hit[29] = (reg_addr == USBDEV_PHY_PINS_SENSE_OFFSET);
-    addr_hit[30] = (reg_addr == USBDEV_PHY_PINS_DRIVE_OFFSET);
-    addr_hit[31] = (reg_addr == USBDEV_PHY_CONFIG_OFFSET);
-    addr_hit[32] = (reg_addr == USBDEV_WAKE_CONFIG_OFFSET);
-    addr_hit[33] = (reg_addr == USBDEV_WAKE_EVENTS_OFFSET);
+    addr_hit[27] = (reg_addr == USBDEV_OUT_ISO_OFFSET);
+    addr_hit[28] = (reg_addr == USBDEV_IN_ISO_OFFSET);
+    addr_hit[29] = (reg_addr == USBDEV_DATA_TOGGLE_CLEAR_OFFSET);
+    addr_hit[30] = (reg_addr == USBDEV_PHY_PINS_SENSE_OFFSET);
+    addr_hit[31] = (reg_addr == USBDEV_PHY_PINS_DRIVE_OFFSET);
+    addr_hit[32] = (reg_addr == USBDEV_PHY_CONFIG_OFFSET);
+    addr_hit[33] = (reg_addr == USBDEV_WAKE_CONFIG_OFFSET);
+    addr_hit[34] = (reg_addr == USBDEV_WAKE_EVENTS_OFFSET);
   end
 
   assign addrmiss = (reg_re || reg_we) ? ~|addr_hit : 1'b0 ;
@@ -6883,7 +7212,8 @@ module usbdev_reg_top (
                (addr_hit[30] & (|(USBDEV_PERMIT[30] & ~reg_be))) |
                (addr_hit[31] & (|(USBDEV_PERMIT[31] & ~reg_be))) |
                (addr_hit[32] & (|(USBDEV_PERMIT[32] & ~reg_be))) |
-               (addr_hit[33] & (|(USBDEV_PERMIT[33] & ~reg_be)))));
+               (addr_hit[33] & (|(USBDEV_PERMIT[33] & ~reg_be))) |
+               (addr_hit[34] & (|(USBDEV_PERMIT[34] & ~reg_be)))));
   end
   assign intr_state_we = addr_hit[0] & reg_we & !reg_error;
 
@@ -7285,32 +7615,57 @@ module usbdev_reg_top (
   assign configin_11_pend_11_wd = reg_wdata[30];
 
   assign configin_11_rdy_11_wd = reg_wdata[31];
-  assign iso_we = addr_hit[27] & reg_we & !reg_error;
+  assign out_iso_we = addr_hit[27] & reg_we & !reg_error;
+
+  assign out_iso_iso_0_wd = reg_wdata[0];
+
+  assign out_iso_iso_1_wd = reg_wdata[1];
+
+  assign out_iso_iso_2_wd = reg_wdata[2];
+
+  assign out_iso_iso_3_wd = reg_wdata[3];
+
+  assign out_iso_iso_4_wd = reg_wdata[4];
+
+  assign out_iso_iso_5_wd = reg_wdata[5];
+
+  assign out_iso_iso_6_wd = reg_wdata[6];
+
+  assign out_iso_iso_7_wd = reg_wdata[7];
+
+  assign out_iso_iso_8_wd = reg_wdata[8];
+
+  assign out_iso_iso_9_wd = reg_wdata[9];
+
+  assign out_iso_iso_10_wd = reg_wdata[10];
 
-  assign iso_iso_0_wd = reg_wdata[0];
+  assign out_iso_iso_11_wd = reg_wdata[11];
+  assign in_iso_we = addr_hit[28] & reg_we & !reg_error;
 
-  assign iso_iso_1_wd = reg_wdata[1];
+  assign in_iso_iso_0_wd = reg_wdata[0];
 
-  assign iso_iso_2_wd = reg_wdata[2];
+  assign in_iso_iso_1_wd = reg_wdata[1];
 
-  assign iso_iso_3_wd = reg_wdata[3];
+  assign in_iso_iso_2_wd = reg_wdata[2];
 
-  assign iso_iso_4_wd = reg_wdata[4];
+  assign in_iso_iso_3_wd = reg_wdata[3];
 
-  assign iso_iso_5_wd = reg_wdata[5];
+  assign in_iso_iso_4_wd = reg_wdata[4];
 
-  assign iso_iso_6_wd = reg_wdata[6];
+  assign in_iso_iso_5_wd = reg_wdata[5];
 
-  assign iso_iso_7_wd = reg_wdata[7];
+  assign in_iso_iso_6_wd = reg_wdata[6];
 
-  assign iso_iso_8_wd = reg_wdata[8];
+  assign in_iso_iso_7_wd = reg_wdata[7];
 
-  assign iso_iso_9_wd = reg_wdata[9];
+  assign in_iso_iso_8_wd = reg_wdata[8];
 
-  assign iso_iso_10_wd = reg_wdata[10];
+  assign in_iso_iso_9_wd = reg_wdata[9];
 
-  assign iso_iso_11_wd = reg_wdata[11];
-  assign data_toggle_clear_we = addr_hit[28] & reg_we & !reg_error;
+  assign in_iso_iso_10_wd = reg_wdata[10];
+
+  assign in_iso_iso_11_wd = reg_wdata[11];
+  assign data_toggle_clear_we = addr_hit[29] & reg_we & !reg_error;
 
   assign data_toggle_clear_clear_0_wd = reg_wdata[0];
 
@@ -7335,8 +7690,8 @@ module usbdev_reg_top (
   assign data_toggle_clear_clear_10_wd = reg_wdata[10];
 
   assign data_toggle_clear_clear_11_wd = reg_wdata[11];
-  assign phy_pins_sense_re = addr_hit[29] & reg_re & !reg_error;
-  assign phy_pins_drive_we = addr_hit[30] & reg_we & !reg_error;
+  assign phy_pins_sense_re = addr_hit[30] & reg_re & !reg_error;
+  assign phy_pins_drive_we = addr_hit[31] & reg_we & !reg_error;
 
   assign phy_pins_drive_dp_o_wd = reg_wdata[0];
 
@@ -7357,7 +7712,7 @@ module usbdev_reg_top (
   assign phy_pins_drive_suspend_o_wd = reg_wdata[8];
 
   assign phy_pins_drive_en_wd = reg_wdata[16];
-  assign phy_config_we = addr_hit[31] & reg_we & !reg_error;
+  assign phy_config_we = addr_hit[32] & reg_we & !reg_error;
 
   assign phy_config_rx_differential_mode_wd = reg_wdata[0];
 
@@ -7370,7 +7725,7 @@ module usbdev_reg_top (
   assign phy_config_usb_ref_disable_wd = reg_wdata[6];
 
   assign phy_config_tx_osc_test_mode_wd = reg_wdata[7];
-  assign wake_config_we = addr_hit[32] & reg_we & !reg_error;
+  assign wake_config_we = addr_hit[33] & reg_we & !reg_error;
 
 
 
@@ -7657,21 +8012,36 @@ module usbdev_reg_top (
       end
 
       addr_hit[27]: begin
-        reg_rdata_next[0] = iso_iso_0_qs;
-        reg_rdata_next[1] = iso_iso_1_qs;
-        reg_rdata_next[2] = iso_iso_2_qs;
-        reg_rdata_next[3] = iso_iso_3_qs;
-        reg_rdata_next[4] = iso_iso_4_qs;
-        reg_rdata_next[5] = iso_iso_5_qs;
-        reg_rdata_next[6] = iso_iso_6_qs;
-        reg_rdata_next[7] = iso_iso_7_qs;
-        reg_rdata_next[8] = iso_iso_8_qs;
-        reg_rdata_next[9] = iso_iso_9_qs;
-        reg_rdata_next[10] = iso_iso_10_qs;
-        reg_rdata_next[11] = iso_iso_11_qs;
+        reg_rdata_next[0] = out_iso_iso_0_qs;
+        reg_rdata_next[1] = out_iso_iso_1_qs;
+        reg_rdata_next[2] = out_iso_iso_2_qs;
+        reg_rdata_next[3] = out_iso_iso_3_qs;
+        reg_rdata_next[4] = out_iso_iso_4_qs;
+        reg_rdata_next[5] = out_iso_iso_5_qs;
+        reg_rdata_next[6] = out_iso_iso_6_qs;
+        reg_rdata_next[7] = out_iso_iso_7_qs;
+        reg_rdata_next[8] = out_iso_iso_8_qs;
+        reg_rdata_next[9] = out_iso_iso_9_qs;
+        reg_rdata_next[10] = out_iso_iso_10_qs;
+        reg_rdata_next[11] = out_iso_iso_11_qs;
       end
 
       addr_hit[28]: begin
+        reg_rdata_next[0] = in_iso_iso_0_qs;
+        reg_rdata_next[1] = in_iso_iso_1_qs;
+        reg_rdata_next[2] = in_iso_iso_2_qs;
+        reg_rdata_next[3] = in_iso_iso_3_qs;
+        reg_rdata_next[4] = in_iso_iso_4_qs;
+        reg_rdata_next[5] = in_iso_iso_5_qs;
+        reg_rdata_next[6] = in_iso_iso_6_qs;
+        reg_rdata_next[7] = in_iso_iso_7_qs;
+        reg_rdata_next[8] = in_iso_iso_8_qs;
+        reg_rdata_next[9] = in_iso_iso_9_qs;
+        reg_rdata_next[10] = in_iso_iso_10_qs;
+        reg_rdata_next[11] = in_iso_iso_11_qs;
+      end
+
+      addr_hit[29]: begin
         reg_rdata_next[0] = '0;
         reg_rdata_next[1] = '0;
         reg_rdata_next[2] = '0;
@@ -7686,7 +8056,7 @@ module usbdev_reg_top (
         reg_rdata_next[11] = '0;
       end
 
-      addr_hit[29]: begin
+      addr_hit[30]: begin
         reg_rdata_next[0] = phy_pins_sense_rx_dp_i_qs;
         reg_rdata_next[1] = phy_pins_sense_rx_dn_i_qs;
         reg_rdata_next[2] = phy_pins_sense_rx_d_i_qs;
@@ -7699,7 +8069,7 @@ module usbdev_reg_top (
         reg_rdata_next[16] = phy_pins_sense_pwr_sense_qs;
       end
 
-      addr_hit[30]: begin
+      addr_hit[31]: begin
         reg_rdata_next[0] = phy_pins_drive_dp_o_qs;
         reg_rdata_next[1] = phy_pins_drive_dn_o_qs;
         reg_rdata_next[2] = phy_pins_drive_d_o_qs;
@@ -7712,7 +8082,7 @@ module usbdev_reg_top (
         reg_rdata_next[16] = phy_pins_drive_en_qs;
       end
 
-      addr_hit[31]: begin
+      addr_hit[32]: begin
         reg_rdata_next[0] = phy_config_rx_differential_mode_qs;
         reg_rdata_next[1] = phy_config_tx_differential_mode_qs;
         reg_rdata_next[2] = phy_config_eop_single_bit_qs;
@@ -7721,10 +8091,10 @@ module usbdev_reg_top (
         reg_rdata_next[7] = phy_config_tx_osc_test_mode_qs;
       end
 
-      addr_hit[32]: begin
+      addr_hit[33]: begin
         reg_rdata_next = DW'(wake_config_qs);
       end
-      addr_hit[33]: begin
+      addr_hit[34]: begin
         reg_rdata_next = DW'(wake_events_qs);
       end
       default: begin
@@ -7746,10 +8116,10 @@ module usbdev_reg_top (
       addr_hit[4]: begin
         reg_busy_sel = usbctrl_busy;
       end
-      addr_hit[32]: begin
+      addr_hit[33]: begin
         reg_busy_sel = wake_config_busy;
       end
-      addr_hit[33]: begin
+      addr_hit[34]: begin
         reg_busy_sel = wake_events_busy;
       end
       default: begin
diff --git a/hw/ip/usbdev/rtl/usbdev_usbif.sv b/hw/ip/usbdev/rtl/usbdev_usbif.sv
index 8a111fb7d3567..2dbe67deb68ac 100644
--- a/hw/ip/usbdev/rtl/usbdev_usbif.sv
+++ b/hw/ip/usbdev/rtl/usbdev_usbif.sv
@@ -73,7 +73,8 @@ module usbdev_usbif  #(
   output logic                     clr_devaddr_o,
   input  logic [NEndpoints-1:0]    in_ep_enabled_i,
   input  logic [NEndpoints-1:0]    out_ep_enabled_i,
-  input  logic [NEndpoints-1:0]    ep_iso_i,
+  input  logic [NEndpoints-1:0]    out_ep_iso_i,
+  input  logic [NEndpoints-1:0]    in_ep_iso_i,
   input  logic                     cfg_eop_single_bit_i, // 1: detect a single SE0 bit as EOP
   input  logic                     cfg_rx_differential_i, // 1: use differential rx data on usb_d_i
   input  logic                     tx_osc_test_mode_i, // Oscillator test mode: constant JK output
@@ -302,7 +303,7 @@ module usbdev_usbif  #(
     .out_ep_control_i      (rx_setup_i),
     .out_ep_full_i         (out_ep_full),
     .out_ep_stall_i        (out_ep_stall),
-    .out_ep_iso_i          (ep_iso_i),
+    .out_ep_iso_i          (out_ep_iso_i),
 
     // in endpoint interfaces
     .in_ep_current_o       (in_ep_current),
@@ -316,7 +317,7 @@ module usbdev_usbif  #(
     .in_ep_has_data_i      (in_rdy_i),
     .in_ep_data_i          (in_ep_data),
     .in_ep_data_done_i     (in_ep_data_done),
-    .in_ep_iso_i           (ep_iso_i),
+    .in_ep_iso_i           (in_ep_iso_i),
 
     // rx status
     .rx_jjj_det_o          (rx_jjj_det),
diff --git a/sw/device/lib/dif/dif_usbdev.c b/sw/device/lib/dif/dif_usbdev.c
index 2aa08aa41e486..5ac75133e50a0 100644
--- a/sw/device/lib/dif/dif_usbdev.c
+++ b/sw/device/lib/dif/dif_usbdev.c
@@ -372,10 +372,13 @@ dif_result_t dif_usbdev_endpoint_stall_get(const dif_usbdev_t *usbdev,
 dif_result_t dif_usbdev_endpoint_iso_enable(const dif_usbdev_t *usbdev,
                                             dif_usbdev_endpoint_id_t endpoint,
                                             dif_toggle_t new_state) {
-  // TODO: Support configuring IN and OUT endpoints independently when the
-  // hardware does.
-  return endpoint_functionality_enable(usbdev, USBDEV_ISO_REG_OFFSET,
-                                       endpoint.number, new_state);
+  if (endpoint.direction == USBDEV_ENDPOINT_DIR_IN) {
+    return endpoint_functionality_enable(usbdev, USBDEV_IN_ISO_REG_OFFSET,
+                                         endpoint.number, new_state);
+  } else {
+    return endpoint_functionality_enable(usbdev, USBDEV_OUT_ISO_REG_OFFSET,
+                                         endpoint.number, new_state);
+  }
 }
 
 dif_result_t dif_usbdev_endpoint_enable(const dif_usbdev_t *usbdev,
diff --git a/sw/device/lib/usbdev.c b/sw/device/lib/usbdev.c
index 7d6ab70c96f24..2471d5e47422e 100644
--- a/sw/device/lib/usbdev.c
+++ b/sw/device/lib/usbdev.c
@@ -216,28 +216,35 @@ void usbdev_set_deviceid(usbdev_ctx_t *ctx, int deviceid) {
 }
 
 void usbdev_halt(usbdev_ctx_t *ctx, int endpoint, int enable) {
-  // FIXME: The two endpoints are supposed to be independent
-  uint32_t epbit = 1 << endpoint;
-  uint32_t stall = REG32(USBDEV_BASE_ADDR + USBDEV_IN_STALL_REG_OFFSET);
+  uint32_t reg_offset = endpoint_is_in(endpoint) ? USBDEV_IN_STALL_REG_OFFSET
+                                                 : USBDEV_OUT_STALL_REG_OFFSET;
+  uint32_t epbit = 1 << endpoint_number(endpoint);
+  uint32_t stall = REG32(USBDEV_BASE_ADDR + reg_offset);
   if (enable) {
     stall |= epbit;
   } else {
     stall &= ~epbit;
   }
-  REG32(USBDEV_BASE_ADDR + USBDEV_IN_STALL_REG_OFFSET) = stall;
-  REG32(USBDEV_BASE_ADDR + USBDEV_OUT_STALL_REG_OFFSET) = stall;
+  REG32(USBDEV_BASE_ADDR + reg_offset) = stall;
   ctx->halted = stall;
   // TODO future addition would be to callback the endpoint driver
   // for now it just sees its traffic has stopped
 }
 
 void usbdev_set_iso(usbdev_ctx_t *ctx, int endpoint, int enable) {
+  uint32_t reg_offset;
+  uint32_t ep_number = endpoint_number(endpoint);
+  if (endpoint_is_in(endpoint)) {
+    reg_offset = USBDEV_IN_ISO_REG_OFFSET;
+  } else {
+    reg_offset = USBDEV_OUT_ISO_REG_OFFSET;
+  }
   if (enable) {
-    REG32(USBDEV_BASE_ADDR + USBDEV_ISO_REG_OFFSET) =
-        SETBIT(REG32(USBDEV_BASE_ADDR + USBDEV_ISO_REG_OFFSET), endpoint);
+    REG32(USBDEV_BASE_ADDR + reg_offset) =
+        SETBIT(REG32(USBDEV_BASE_ADDR + reg_offset), ep_number);
   } else {
-    REG32(USBDEV_BASE_ADDR + USBDEV_ISO_REG_OFFSET) =
-        CLRBIT(REG32(USBDEV_BASE_ADDR + USBDEV_ISO_REG_OFFSET), endpoint);
+    REG32(USBDEV_BASE_ADDR + reg_offset) =
+        CLRBIT(REG32(USBDEV_BASE_ADDR + reg_offset), ep_number);
   }
 }
 

PATCH_EOF
