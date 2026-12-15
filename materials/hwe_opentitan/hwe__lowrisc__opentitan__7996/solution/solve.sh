#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/alert_handler/data/alert_handler.hjson b/hw/ip/alert_handler/data/alert_handler.hjson
index f9977c350c979..70166c312c236 100644
--- a/hw/ip/alert_handler/data/alert_handler.hjson
+++ b/hw/ip/alert_handler/data/alert_handler.hjson
@@ -136,10 +136,22 @@
       default: "4",
       local: "true"
     },
+    { name: "LOCAL_ALERT_ID_SHADOW_REG_UPDATE_ERROR",
+      desc: "Local alert ID for shadow register update error.",
+      type: "int",
+      default: "5",
+      local: "true"
+    },
+    { name: "LOCAL_ALERT_ID_SHADOW_REG_STORAGE_ERROR",
+      desc: "Local alert ID for shadow register storage error.",
+      type: "int",
+      default: "6",
+      local: "true"
+    },
     { name: "LOCAL_ALERT_ID_LAST",
       desc: "Last local alert ID.",
       type: "int",
-      default: "4",
+      default: "6",
       local: "true"
     },
   ],
@@ -566,13 +578,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSA_CLR",
+    { name:     "CLASSA_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class A.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSA_CLR_REGWEN",
       fields: [
         { bits: "0",
@@ -869,13 +882,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSB_CLR",
+    { name:     "CLASSB_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class B.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSB_CLR_REGWEN",
       fields: [
         { bits: "0",
@@ -1172,13 +1186,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSC_CLR",
+    { name:     "CLASSC_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class C.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSC_CLR_REGWEN",
       fields: [
         { bits: "0",
@@ -1475,13 +1490,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSD_CLR",
+    { name:     "CLASSD_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class D.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSD_CLR_REGWEN",
       fields: [
         { bits: "0",
diff --git a/hw/ip/alert_handler/data/alert_handler.hjson.tpl b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
index 532951feaa7e0..26e8bd7602e47 100644
--- a/hw/ip/alert_handler/data/alert_handler.hjson.tpl
+++ b/hw/ip/alert_handler/data/alert_handler.hjson.tpl
@@ -140,10 +140,22 @@ chars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
       default: "4",
       local: "true"
     },
+    { name: "LOCAL_ALERT_ID_SHADOW_REG_UPDATE_ERROR",
+      desc: "Local alert ID for shadow register update error.",
+      type: "int",
+      default: "5",
+      local: "true"
+    },
+    { name: "LOCAL_ALERT_ID_SHADOW_REG_STORAGE_ERROR",
+      desc: "Local alert ID for shadow register storage error.",
+      type: "int",
+      default: "6",
+      local: "true"
+    },
     { name: "LOCAL_ALERT_ID_LAST",
       desc: "Last local alert ID.",
       type: "int",
-      default: "4",
+      default: "6",
       local: "true"
     },
   ],
@@ -561,13 +573,14 @@ chars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASS${chars[i]}_CLR",
+    { name:     "CLASS${chars[i]}_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class ${chars[i]}.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASS${chars[i]}_CLR_REGWEN",
       fields: [
         { bits: "0",
diff --git a/hw/ip/alert_handler/dv/env/alert_handler_scoreboard.sv b/hw/ip/alert_handler/dv/env/alert_handler_scoreboard.sv
index 4e87c359b942d..9f389786235c6 100644
--- a/hw/ip/alert_handler/dv/env/alert_handler_scoreboard.sv
+++ b/hw/ip/alert_handler/dv/env/alert_handler_scoreboard.sv
@@ -293,12 +293,21 @@ class alert_handler_scoreboard extends cip_base_scoreboard #(
               if (item.a_data[i] == 0) under_intr_classes[i] = 0;
             end
           end
-          "classa_clr": if (ral.classa_clr_regwen.get_mirrored_value()) clr_reset_esc_class(0);
-          "classb_clr": if (ral.classb_clr_regwen.get_mirrored_value()) clr_reset_esc_class(1);
-          "classc_clr": if (ral.classc_clr_regwen.get_mirrored_value()) clr_reset_esc_class(2);
-          "classd_clr": if (ral.classd_clr_regwen.get_mirrored_value()) clr_reset_esc_class(3);
+          "classa_clr_shadowed": begin
+            if (ral.classa_clr_regwen.get_mirrored_value()) clr_reset_esc_class(0);
+          end
+          "classb_clr_shadowed": begin
+            if (ral.classb_clr_regwen.get_mirrored_value()) clr_reset_esc_class(1);
+          end
+          "classc_clr_shadowed": begin
+            if (ral.classc_clr_regwen.get_mirrored_value()) clr_reset_esc_class(2);
+          end
+          "classd_clr_shadowed": begin
+            if (ral.classd_clr_regwen.get_mirrored_value()) clr_reset_esc_class(3);
+          end
           default: begin
-           //`uvm_fatal(`gfn, $sformatf("invalid csr: %0s", csr.get_full_name()))
+            // TODO: align all names with shadow post_fix and re-enable this check.
+            //`uvm_fatal(`gfn, $sformatf("invalid csr: %0s", csr.get_full_name()))
           end
         endcase
       end
diff --git a/hw/ip/alert_handler/dv/env/seq_lib/alert_handler_base_vseq.sv b/hw/ip/alert_handler/dv/env/seq_lib/alert_handler_base_vseq.sv
index 2452f9739f6fe..22cf97239d1f5 100644
--- a/hw/ip/alert_handler/dv/env/seq_lib/alert_handler_base_vseq.sv
+++ b/hw/ip/alert_handler/dv/env/seq_lib/alert_handler_base_vseq.sv
@@ -140,10 +140,10 @@ class alert_handler_base_vseq extends cip_base_vseq #(
   endtask
 
   virtual task clear_esc();
-    csr_wr(.ptr(ral.classa_clr), .value(1));
-    csr_wr(.ptr(ral.classb_clr), .value(1));
-    csr_wr(.ptr(ral.classc_clr), .value(1));
-    csr_wr(.ptr(ral.classd_clr), .value(1));
+    csr_wr(.ptr(ral.classa_clr_shadowed), .value(1));
+    csr_wr(.ptr(ral.classb_clr_shadowed), .value(1));
+    csr_wr(.ptr(ral.classc_clr_shadowed), .value(1));
+    csr_wr(.ptr(ral.classd_clr_shadowed), .value(1));
   endtask
 
   // checking for csr_rd is done in scb
diff --git a/hw/ip/alert_handler/rtl/alert_handler_reg_pkg.sv b/hw/ip/alert_handler/rtl/alert_handler_reg_pkg.sv
index efc6568fdab41..bf03a2780c26e 100644
--- a/hw/ip/alert_handler/rtl/alert_handler_reg_pkg.sv
+++ b/hw/ip/alert_handler/rtl/alert_handler_reg_pkg.sv
@@ -23,7 +23,9 @@ package alert_handler_reg_pkg;
   parameter int LOCAL_ALERT_ID_ALERT_INTEGFAIL = 2;
   parameter int LOCAL_ALERT_ID_ESC_INTEGFAIL = 3;
   parameter int LOCAL_ALERT_ID_BUS_INTEGFAIL = 4;
-  parameter int LOCAL_ALERT_ID_LAST = 4;
+  parameter int LOCAL_ALERT_ID_SHADOW_REG_UPDATE_ERROR = 5;
+  parameter int LOCAL_ALERT_ID_SHADOW_REG_STORAGE_ERROR = 6;
+  parameter int LOCAL_ALERT_ID_LAST = 6;
 
   // Address widths within the block
   parameter int BlockAw = 9;
@@ -185,7 +187,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classa_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classa_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -285,7 +289,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classb_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classb_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -385,7 +391,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classc_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classc_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -485,7 +493,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classd_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classd_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -642,7 +652,7 @@ package alert_handler_reg_pkg;
         loc_alert_class_shadowed; // [796:783]
     alert_handler_reg2hw_loc_alert_cause_mreg_t [6:0] loc_alert_cause; // [782:776]
     alert_handler_reg2hw_classa_ctrl_shadowed_reg_t classa_ctrl_shadowed; // [775:762]
-    alert_handler_reg2hw_classa_clr_reg_t classa_clr; // [761:760]
+    alert_handler_reg2hw_classa_clr_shadowed_reg_t classa_clr_shadowed; // [761:760]
     alert_handler_reg2hw_classa_accum_thresh_shadowed_reg_t
         classa_accum_thresh_shadowed; // [759:744]
     alert_handler_reg2hw_classa_timeout_cyc_shadowed_reg_t classa_timeout_cyc_shadowed; // [743:712]
@@ -653,7 +663,7 @@ package alert_handler_reg_pkg;
     alert_handler_reg2hw_classa_phase2_cyc_shadowed_reg_t classa_phase2_cyc_shadowed; // [645:614]
     alert_handler_reg2hw_classa_phase3_cyc_shadowed_reg_t classa_phase3_cyc_shadowed; // [613:582]
     alert_handler_reg2hw_classb_ctrl_shadowed_reg_t classb_ctrl_shadowed; // [581:568]
-    alert_handler_reg2hw_classb_clr_reg_t classb_clr; // [567:566]
+    alert_handler_reg2hw_classb_clr_shadowed_reg_t classb_clr_shadowed; // [567:566]
     alert_handler_reg2hw_classb_accum_thresh_shadowed_reg_t
         classb_accum_thresh_shadowed; // [565:550]
     alert_handler_reg2hw_classb_timeout_cyc_shadowed_reg_t classb_timeout_cyc_shadowed; // [549:518]
@@ -664,7 +674,7 @@ package alert_handler_reg_pkg;
     alert_handler_reg2hw_classb_phase2_cyc_shadowed_reg_t classb_phase2_cyc_shadowed; // [451:420]
     alert_handler_reg2hw_classb_phase3_cyc_shadowed_reg_t classb_phase3_cyc_shadowed; // [419:388]
     alert_handler_reg2hw_classc_ctrl_shadowed_reg_t classc_ctrl_shadowed; // [387:374]
-    alert_handler_reg2hw_classc_clr_reg_t classc_clr; // [373:372]
+    alert_handler_reg2hw_classc_clr_shadowed_reg_t classc_clr_shadowed; // [373:372]
     alert_handler_reg2hw_classc_accum_thresh_shadowed_reg_t
         classc_accum_thresh_shadowed; // [371:356]
     alert_handler_reg2hw_classc_timeout_cyc_shadowed_reg_t classc_timeout_cyc_shadowed; // [355:324]
@@ -675,7 +685,7 @@ package alert_handler_reg_pkg;
     alert_handler_reg2hw_classc_phase2_cyc_shadowed_reg_t classc_phase2_cyc_shadowed; // [257:226]
     alert_handler_reg2hw_classc_phase3_cyc_shadowed_reg_t classc_phase3_cyc_shadowed; // [225:194]
     alert_handler_reg2hw_classd_ctrl_shadowed_reg_t classd_ctrl_shadowed; // [193:180]
-    alert_handler_reg2hw_classd_clr_reg_t classd_clr; // [179:178]
+    alert_handler_reg2hw_classd_clr_shadowed_reg_t classd_clr_shadowed; // [179:178]
     alert_handler_reg2hw_classd_accum_thresh_shadowed_reg_t
         classd_accum_thresh_shadowed; // [177:162]
     alert_handler_reg2hw_classd_timeout_cyc_shadowed_reg_t classd_timeout_cyc_shadowed; // [161:130]
@@ -764,7 +774,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_REGWEN_OFFSET = 9'h c8;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CTRL_SHADOWED_OFFSET = 9'h cc;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CLR_REGWEN_OFFSET = 9'h d0;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CLR_OFFSET = 9'h d4;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CLR_SHADOWED_OFFSET = 9'h d4;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_ACCUM_CNT_OFFSET = 9'h d8;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED_OFFSET = 9'h dc;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED_OFFSET = 9'h e0;
@@ -778,7 +788,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_REGWEN_OFFSET = 9'h 100;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CTRL_SHADOWED_OFFSET = 9'h 104;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CLR_REGWEN_OFFSET = 9'h 108;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CLR_OFFSET = 9'h 10c;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CLR_SHADOWED_OFFSET = 9'h 10c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_ACCUM_CNT_OFFSET = 9'h 110;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED_OFFSET = 9'h 114;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED_OFFSET = 9'h 118;
@@ -792,7 +802,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_REGWEN_OFFSET = 9'h 138;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CTRL_SHADOWED_OFFSET = 9'h 13c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CLR_REGWEN_OFFSET = 9'h 140;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CLR_OFFSET = 9'h 144;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CLR_SHADOWED_OFFSET = 9'h 144;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_ACCUM_CNT_OFFSET = 9'h 148;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED_OFFSET = 9'h 14c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED_OFFSET = 9'h 150;
@@ -806,7 +816,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_REGWEN_OFFSET = 9'h 170;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CTRL_SHADOWED_OFFSET = 9'h 174;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CLR_REGWEN_OFFSET = 9'h 178;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CLR_OFFSET = 9'h 17c;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CLR_SHADOWED_OFFSET = 9'h 17c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_ACCUM_CNT_OFFSET = 9'h 180;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED_OFFSET = 9'h 184;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED_OFFSET = 9'h 188;
@@ -892,7 +902,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSA_REGWEN,
     ALERT_HANDLER_CLASSA_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSA_CLR_REGWEN,
-    ALERT_HANDLER_CLASSA_CLR,
+    ALERT_HANDLER_CLASSA_CLR_SHADOWED,
     ALERT_HANDLER_CLASSA_ACCUM_CNT,
     ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED,
@@ -906,7 +916,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSB_REGWEN,
     ALERT_HANDLER_CLASSB_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSB_CLR_REGWEN,
-    ALERT_HANDLER_CLASSB_CLR,
+    ALERT_HANDLER_CLASSB_CLR_SHADOWED,
     ALERT_HANDLER_CLASSB_ACCUM_CNT,
     ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED,
@@ -920,7 +930,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSC_REGWEN,
     ALERT_HANDLER_CLASSC_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSC_CLR_REGWEN,
-    ALERT_HANDLER_CLASSC_CLR,
+    ALERT_HANDLER_CLASSC_CLR_SHADOWED,
     ALERT_HANDLER_CLASSC_ACCUM_CNT,
     ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED,
@@ -934,7 +944,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSD_REGWEN,
     ALERT_HANDLER_CLASSD_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSD_CLR_REGWEN,
-    ALERT_HANDLER_CLASSD_CLR,
+    ALERT_HANDLER_CLASSD_CLR_SHADOWED,
     ALERT_HANDLER_CLASSD_ACCUM_CNT,
     ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED,
@@ -1002,7 +1012,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[ 50] ALERT_HANDLER_CLASSA_REGWEN
     4'b 0011, // index[ 51] ALERT_HANDLER_CLASSA_CTRL_SHADOWED
     4'b 0001, // index[ 52] ALERT_HANDLER_CLASSA_CLR_REGWEN
-    4'b 0001, // index[ 53] ALERT_HANDLER_CLASSA_CLR
+    4'b 0001, // index[ 53] ALERT_HANDLER_CLASSA_CLR_SHADOWED
     4'b 0011, // index[ 54] ALERT_HANDLER_CLASSA_ACCUM_CNT
     4'b 0011, // index[ 55] ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[ 56] ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED
@@ -1016,7 +1026,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[ 64] ALERT_HANDLER_CLASSB_REGWEN
     4'b 0011, // index[ 65] ALERT_HANDLER_CLASSB_CTRL_SHADOWED
     4'b 0001, // index[ 66] ALERT_HANDLER_CLASSB_CLR_REGWEN
-    4'b 0001, // index[ 67] ALERT_HANDLER_CLASSB_CLR
+    4'b 0001, // index[ 67] ALERT_HANDLER_CLASSB_CLR_SHADOWED
     4'b 0011, // index[ 68] ALERT_HANDLER_CLASSB_ACCUM_CNT
     4'b 0011, // index[ 69] ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[ 70] ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED
@@ -1030,7 +1040,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[ 78] ALERT_HANDLER_CLASSC_REGWEN
     4'b 0011, // index[ 79] ALERT_HANDLER_CLASSC_CTRL_SHADOWED
     4'b 0001, // index[ 80] ALERT_HANDLER_CLASSC_CLR_REGWEN
-    4'b 0001, // index[ 81] ALERT_HANDLER_CLASSC_CLR
+    4'b 0001, // index[ 81] ALERT_HANDLER_CLASSC_CLR_SHADOWED
     4'b 0011, // index[ 82] ALERT_HANDLER_CLASSC_ACCUM_CNT
     4'b 0011, // index[ 83] ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[ 84] ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED
@@ -1044,7 +1054,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[ 92] ALERT_HANDLER_CLASSD_REGWEN
     4'b 0011, // index[ 93] ALERT_HANDLER_CLASSD_CTRL_SHADOWED
     4'b 0001, // index[ 94] ALERT_HANDLER_CLASSD_CLR_REGWEN
-    4'b 0001, // index[ 95] ALERT_HANDLER_CLASSD_CLR
+    4'b 0001, // index[ 95] ALERT_HANDLER_CLASSD_CLR_SHADOWED
     4'b 0011, // index[ 96] ALERT_HANDLER_CLASSD_ACCUM_CNT
     4'b 0011, // index[ 97] ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[ 98] ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED
diff --git a/hw/ip/alert_handler/rtl/alert_handler_reg_top.sv b/hw/ip/alert_handler/rtl/alert_handler_reg_top.sv
index b74dd3536c8e0..06f890451d5de 100644
--- a/hw/ip/alert_handler/rtl/alert_handler_reg_top.sv
+++ b/hw/ip/alert_handler/rtl/alert_handler_reg_top.sv
@@ -325,8 +325,10 @@ module alert_handler_reg_top (
   logic classa_clr_regwen_we;
   logic classa_clr_regwen_qs;
   logic classa_clr_regwen_wd;
-  logic classa_clr_we;
-  logic classa_clr_wd;
+  logic classa_clr_shadowed_re;
+  logic classa_clr_shadowed_we;
+  logic classa_clr_shadowed_qs;
+  logic classa_clr_shadowed_wd;
   logic classa_accum_cnt_re;
   logic [15:0] classa_accum_cnt_qs;
   logic classa_accum_thresh_shadowed_re;
@@ -389,8 +391,10 @@ module alert_handler_reg_top (
   logic classb_clr_regwen_we;
   logic classb_clr_regwen_qs;
   logic classb_clr_regwen_wd;
-  logic classb_clr_we;
-  logic classb_clr_wd;
+  logic classb_clr_shadowed_re;
+  logic classb_clr_shadowed_we;
+  logic classb_clr_shadowed_qs;
+  logic classb_clr_shadowed_wd;
   logic classb_accum_cnt_re;
   logic [15:0] classb_accum_cnt_qs;
   logic classb_accum_thresh_shadowed_re;
@@ -453,8 +457,10 @@ module alert_handler_reg_top (
   logic classc_clr_regwen_we;
   logic classc_clr_regwen_qs;
   logic classc_clr_regwen_wd;
-  logic classc_clr_we;
-  logic classc_clr_wd;
+  logic classc_clr_shadowed_re;
+  logic classc_clr_shadowed_we;
+  logic classc_clr_shadowed_qs;
+  logic classc_clr_shadowed_wd;
   logic classc_accum_cnt_re;
   logic [15:0] classc_accum_cnt_qs;
   logic classc_accum_thresh_shadowed_re;
@@ -517,8 +523,10 @@ module alert_handler_reg_top (
   logic classd_clr_regwen_we;
   logic classd_clr_regwen_qs;
   logic classd_clr_regwen_wd;
-  logic classd_clr_we;
-  logic classd_clr_wd;
+  logic classd_clr_shadowed_re;
+  logic classd_clr_shadowed_we;
+  logic classd_clr_shadowed_qs;
+  logic classd_clr_shadowed_wd;
   logic classd_accum_cnt_re;
   logic [15:0] classd_accum_cnt_qs;
   logic classd_accum_thresh_shadowed_re;
@@ -2634,30 +2642,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classa_clr]: V(False)
+  // R[classa_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classa_clr (
+  ) u_classa_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classa_clr_we & classa_clr_regwen_qs),
-    .wd     (classa_clr_wd),
+    .re     (classa_clr_shadowed_re),
+    .we     (classa_clr_shadowed_we & classa_clr_regwen_qs),
+    .wd     (classa_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classa_clr.qe),
-    .q      (reg2hw.classa_clr.q),
+    .qe     (reg2hw.classa_clr_shadowed.qe),
+    .q      (reg2hw.classa_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classa_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classa_clr_shadowed.err_update),
+    .err_storage (reg2hw.classa_clr_shadowed.err_storage)
   );
 
 
@@ -3316,30 +3330,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classb_clr]: V(False)
+  // R[classb_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classb_clr (
+  ) u_classb_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classb_clr_we & classb_clr_regwen_qs),
-    .wd     (classb_clr_wd),
+    .re     (classb_clr_shadowed_re),
+    .we     (classb_clr_shadowed_we & classb_clr_regwen_qs),
+    .wd     (classb_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classb_clr.qe),
-    .q      (reg2hw.classb_clr.q),
+    .qe     (reg2hw.classb_clr_shadowed.qe),
+    .q      (reg2hw.classb_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classb_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classb_clr_shadowed.err_update),
+    .err_storage (reg2hw.classb_clr_shadowed.err_storage)
   );
 
 
@@ -3998,30 +4018,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classc_clr]: V(False)
+  // R[classc_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classc_clr (
+  ) u_classc_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classc_clr_we & classc_clr_regwen_qs),
-    .wd     (classc_clr_wd),
+    .re     (classc_clr_shadowed_re),
+    .we     (classc_clr_shadowed_we & classc_clr_regwen_qs),
+    .wd     (classc_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classc_clr.qe),
-    .q      (reg2hw.classc_clr.q),
+    .qe     (reg2hw.classc_clr_shadowed.qe),
+    .q      (reg2hw.classc_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classc_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classc_clr_shadowed.err_update),
+    .err_storage (reg2hw.classc_clr_shadowed.err_storage)
   );
 
 
@@ -4680,30 +4706,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classd_clr]: V(False)
+  // R[classd_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classd_clr (
+  ) u_classd_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classd_clr_we & classd_clr_regwen_qs),
-    .wd     (classd_clr_wd),
+    .re     (classd_clr_shadowed_re),
+    .we     (classd_clr_shadowed_we & classd_clr_regwen_qs),
+    .wd     (classd_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classd_clr.qe),
-    .q      (reg2hw.classd_clr.q),
+    .qe     (reg2hw.classd_clr_shadowed.qe),
+    .q      (reg2hw.classd_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classd_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classd_clr_shadowed.err_update),
+    .err_storage (reg2hw.classd_clr_shadowed.err_storage)
   );
 
 
@@ -5044,7 +5076,7 @@ module alert_handler_reg_top (
     addr_hit[ 50] = (reg_addr == ALERT_HANDLER_CLASSA_REGWEN_OFFSET);
     addr_hit[ 51] = (reg_addr == ALERT_HANDLER_CLASSA_CTRL_SHADOWED_OFFSET);
     addr_hit[ 52] = (reg_addr == ALERT_HANDLER_CLASSA_CLR_REGWEN_OFFSET);
-    addr_hit[ 53] = (reg_addr == ALERT_HANDLER_CLASSA_CLR_OFFSET);
+    addr_hit[ 53] = (reg_addr == ALERT_HANDLER_CLASSA_CLR_SHADOWED_OFFSET);
     addr_hit[ 54] = (reg_addr == ALERT_HANDLER_CLASSA_ACCUM_CNT_OFFSET);
     addr_hit[ 55] = (reg_addr == ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[ 56] = (reg_addr == ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -5058,7 +5090,7 @@ module alert_handler_reg_top (
     addr_hit[ 64] = (reg_addr == ALERT_HANDLER_CLASSB_REGWEN_OFFSET);
     addr_hit[ 65] = (reg_addr == ALERT_HANDLER_CLASSB_CTRL_SHADOWED_OFFSET);
     addr_hit[ 66] = (reg_addr == ALERT_HANDLER_CLASSB_CLR_REGWEN_OFFSET);
-    addr_hit[ 67] = (reg_addr == ALERT_HANDLER_CLASSB_CLR_OFFSET);
+    addr_hit[ 67] = (reg_addr == ALERT_HANDLER_CLASSB_CLR_SHADOWED_OFFSET);
     addr_hit[ 68] = (reg_addr == ALERT_HANDLER_CLASSB_ACCUM_CNT_OFFSET);
     addr_hit[ 69] = (reg_addr == ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[ 70] = (reg_addr == ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -5072,7 +5104,7 @@ module alert_handler_reg_top (
     addr_hit[ 78] = (reg_addr == ALERT_HANDLER_CLASSC_REGWEN_OFFSET);
     addr_hit[ 79] = (reg_addr == ALERT_HANDLER_CLASSC_CTRL_SHADOWED_OFFSET);
     addr_hit[ 80] = (reg_addr == ALERT_HANDLER_CLASSC_CLR_REGWEN_OFFSET);
-    addr_hit[ 81] = (reg_addr == ALERT_HANDLER_CLASSC_CLR_OFFSET);
+    addr_hit[ 81] = (reg_addr == ALERT_HANDLER_CLASSC_CLR_SHADOWED_OFFSET);
     addr_hit[ 82] = (reg_addr == ALERT_HANDLER_CLASSC_ACCUM_CNT_OFFSET);
     addr_hit[ 83] = (reg_addr == ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[ 84] = (reg_addr == ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -5086,7 +5118,7 @@ module alert_handler_reg_top (
     addr_hit[ 92] = (reg_addr == ALERT_HANDLER_CLASSD_REGWEN_OFFSET);
     addr_hit[ 93] = (reg_addr == ALERT_HANDLER_CLASSD_CTRL_SHADOWED_OFFSET);
     addr_hit[ 94] = (reg_addr == ALERT_HANDLER_CLASSD_CLR_REGWEN_OFFSET);
-    addr_hit[ 95] = (reg_addr == ALERT_HANDLER_CLASSD_CLR_OFFSET);
+    addr_hit[ 95] = (reg_addr == ALERT_HANDLER_CLASSD_CLR_SHADOWED_OFFSET);
     addr_hit[ 96] = (reg_addr == ALERT_HANDLER_CLASSD_ACCUM_CNT_OFFSET);
     addr_hit[ 97] = (reg_addr == ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[ 98] = (reg_addr == ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -5431,9 +5463,10 @@ module alert_handler_reg_top (
   assign classa_clr_regwen_we = addr_hit[52] & reg_we & !reg_error;
 
   assign classa_clr_regwen_wd = reg_wdata[0];
-  assign classa_clr_we = addr_hit[53] & reg_we & !reg_error;
+  assign classa_clr_shadowed_re = addr_hit[53] & reg_re & !reg_error;
+  assign classa_clr_shadowed_we = addr_hit[53] & reg_we & !reg_error;
 
-  assign classa_clr_wd = reg_wdata[0];
+  assign classa_clr_shadowed_wd = reg_wdata[0];
   assign classa_accum_cnt_re = addr_hit[54] & reg_re & !reg_error;
   assign classa_accum_thresh_shadowed_re = addr_hit[55] & reg_re & !reg_error;
   assign classa_accum_thresh_shadowed_we = addr_hit[55] & reg_we & !reg_error;
@@ -5493,9 +5526,10 @@ module alert_handler_reg_top (
   assign classb_clr_regwen_we = addr_hit[66] & reg_we & !reg_error;
 
   assign classb_clr_regwen_wd = reg_wdata[0];
-  assign classb_clr_we = addr_hit[67] & reg_we & !reg_error;
+  assign classb_clr_shadowed_re = addr_hit[67] & reg_re & !reg_error;
+  assign classb_clr_shadowed_we = addr_hit[67] & reg_we & !reg_error;
 
-  assign classb_clr_wd = reg_wdata[0];
+  assign classb_clr_shadowed_wd = reg_wdata[0];
   assign classb_accum_cnt_re = addr_hit[68] & reg_re & !reg_error;
   assign classb_accum_thresh_shadowed_re = addr_hit[69] & reg_re & !reg_error;
   assign classb_accum_thresh_shadowed_we = addr_hit[69] & reg_we & !reg_error;
@@ -5555,9 +5589,10 @@ module alert_handler_reg_top (
   assign classc_clr_regwen_we = addr_hit[80] & reg_we & !reg_error;
 
   assign classc_clr_regwen_wd = reg_wdata[0];
-  assign classc_clr_we = addr_hit[81] & reg_we & !reg_error;
+  assign classc_clr_shadowed_re = addr_hit[81] & reg_re & !reg_error;
+  assign classc_clr_shadowed_we = addr_hit[81] & reg_we & !reg_error;
 
-  assign classc_clr_wd = reg_wdata[0];
+  assign classc_clr_shadowed_wd = reg_wdata[0];
   assign classc_accum_cnt_re = addr_hit[82] & reg_re & !reg_error;
   assign classc_accum_thresh_shadowed_re = addr_hit[83] & reg_re & !reg_error;
   assign classc_accum_thresh_shadowed_we = addr_hit[83] & reg_we & !reg_error;
@@ -5617,9 +5652,10 @@ module alert_handler_reg_top (
   assign classd_clr_regwen_we = addr_hit[94] & reg_we & !reg_error;
 
   assign classd_clr_regwen_wd = reg_wdata[0];
-  assign classd_clr_we = addr_hit[95] & reg_we & !reg_error;
+  assign classd_clr_shadowed_re = addr_hit[95] & reg_re & !reg_error;
+  assign classd_clr_shadowed_we = addr_hit[95] & reg_we & !reg_error;
 
-  assign classd_clr_wd = reg_wdata[0];
+  assign classd_clr_shadowed_wd = reg_wdata[0];
   assign classd_accum_cnt_re = addr_hit[96] & reg_re & !reg_error;
   assign classd_accum_thresh_shadowed_re = addr_hit[97] & reg_re & !reg_error;
   assign classd_accum_thresh_shadowed_we = addr_hit[97] & reg_we & !reg_error;
@@ -5887,7 +5923,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[53]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classa_clr_shadowed_qs;
       end
 
       addr_hit[54]: begin
@@ -5952,7 +5988,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[67]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classb_clr_shadowed_qs;
       end
 
       addr_hit[68]: begin
@@ -6017,7 +6053,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[81]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classc_clr_shadowed_qs;
       end
 
       addr_hit[82]: begin
@@ -6082,7 +6118,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[95]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classd_clr_shadowed_qs;
       end
 
       addr_hit[96]: begin
diff --git a/hw/ip/alert_handler/rtl/alert_handler_reg_wrap.sv b/hw/ip/alert_handler/rtl/alert_handler_reg_wrap.sv
index 5b4a8b482674c..0344e826a2864 100644
--- a/hw/ip/alert_handler/rtl/alert_handler_reg_wrap.sv
+++ b/hw/ip/alert_handler/rtl/alert_handler_reg_wrap.sv
@@ -269,10 +269,11 @@ module alert_handler_reg_wrap import alert_pkg::*; (
 
   // writing 1b1 to a class clr register clears the accumulator and
   // escalation state if autolock is not asserted
-  assign reg2hw_wrap.class_clr = { reg2hw.classd_clr.q & reg2hw.classd_clr.qe,
-                                   reg2hw.classc_clr.q & reg2hw.classc_clr.qe,
-                                   reg2hw.classb_clr.q & reg2hw.classb_clr.qe,
-                                   reg2hw.classa_clr.q & reg2hw.classa_clr.qe };
+  assign reg2hw_wrap.class_clr = { reg2hw.classd_clr_shadowed.q & reg2hw.classd_clr_shadowed.qe,
+                                   reg2hw.classc_clr_shadowed.q & reg2hw.classc_clr_shadowed.qe,
+                                   reg2hw.classb_clr_shadowed.q & reg2hw.classb_clr_shadowed.qe,
+                                   reg2hw.classa_clr_shadowed.q & reg2hw.classa_clr_shadowed.qe };
+
 
   // accumulator thresholds
   assign reg2hw_wrap.class_accum_thresh = { reg2hw.classd_accum_thresh_shadowed.q,
diff --git a/hw/ip/prim/rtl/prim_subreg_shadow.sv b/hw/ip/prim/rtl/prim_subreg_shadow.sv
index f2aa00ee745dd..8a3524a622015 100644
--- a/hw/ip/prim/rtl/prim_subreg_shadow.sv
+++ b/hw/ip/prim/rtl/prim_subreg_shadow.sv
@@ -51,7 +51,7 @@ module prim_subreg_shadow
   logic          staged_de, shadow_de, committed_de;
 
   // Subreg status and data signals
-  logic          staged_qe, shadow_qe, committed_qe;
+  logic          committed_qe;
   logic [DW-1:0] staged_q,  shadow_q,  committed_q;
   logic [DW-1:0] committed_qs;
 
@@ -108,7 +108,7 @@ module prim_subreg_shadow
     .wd       ( ~wr_data  ),
     .de       ( staged_de ),
     .d        ( ~d        ),
-    .qe       ( staged_qe ),
+    .qe       (           ),
     .q        ( staged_q  ),
     .qs       (           )
   );
@@ -132,7 +132,7 @@ module prim_subreg_shadow
     .wd       ( staged_q        ),
     .de       ( shadow_de       ),
     .d        ( staged_q        ),
-    .qe       ( shadow_qe       ),
+    .qe       (                 ),
     .q        ( shadow_q        ),
     .qs       (                 )
   );
@@ -163,7 +163,7 @@ module prim_subreg_shadow
   assign err_storage = (~shadow_q != committed_q);
 
   // Remaining output assignments
-  assign qe = staged_qe | shadow_qe | committed_qe;
+  assign qe = committed_qe;
   assign q  = committed_q;
   assign qs = committed_qs;
 
diff --git a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
index a071875432573..e07c6815eb412 100644
--- a/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
+++ b/hw/top_earlgrey/ip/alert_handler/data/autogen/alert_handler.hjson
@@ -144,10 +144,22 @@
       default: "4",
       local: "true"
     },
+    { name: "LOCAL_ALERT_ID_SHADOW_REG_UPDATE_ERROR",
+      desc: "Local alert ID for shadow register update error.",
+      type: "int",
+      default: "5",
+      local: "true"
+    },
+    { name: "LOCAL_ALERT_ID_SHADOW_REG_STORAGE_ERROR",
+      desc: "Local alert ID for shadow register storage error.",
+      type: "int",
+      default: "6",
+      local: "true"
+    },
     { name: "LOCAL_ALERT_ID_LAST",
       desc: "Last local alert ID.",
       type: "int",
-      default: "4",
+      default: "6",
       local: "true"
     },
   ],
@@ -574,13 +586,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSA_CLR",
+    { name:     "CLASSA_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class A.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSA_CLR_REGWEN",
       fields: [
         { bits: "0",
@@ -877,13 +890,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSB_CLR",
+    { name:     "CLASSB_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class B.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSB_CLR_REGWEN",
       fields: [
         { bits: "0",
@@ -1180,13 +1194,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSC_CLR",
+    { name:     "CLASSC_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class C.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSC_CLR_REGWEN",
       fields: [
         { bits: "0",
@@ -1483,13 +1498,14 @@
              // Cannot not be auto-predicted so it is excluded from read check
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
     },
-    { name:     "CLASSD_CLR",
+    { name:     "CLASSD_CLR_SHADOWED",
       desc:     '''
                 Clear for escalation protocol of Class D.
                 '''
-      swaccess: "wo",
+      swaccess: "rw",
       hwaccess: "hro",
       hwqe:     "true",
+      shadowed: "true",
       regwen:   "CLASSD_CLR_REGWEN",
       fields: [
         { bits: "0",
diff --git a/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_pkg.sv b/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_pkg.sv
index 656127cba6ee7..3d8a20819fb6f 100644
--- a/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_pkg.sv
+++ b/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_pkg.sv
@@ -23,7 +23,9 @@ package alert_handler_reg_pkg;
   parameter int LOCAL_ALERT_ID_ALERT_INTEGFAIL = 2;
   parameter int LOCAL_ALERT_ID_ESC_INTEGFAIL = 3;
   parameter int LOCAL_ALERT_ID_BUS_INTEGFAIL = 4;
-  parameter int LOCAL_ALERT_ID_LAST = 4;
+  parameter int LOCAL_ALERT_ID_SHADOW_REG_UPDATE_ERROR = 5;
+  parameter int LOCAL_ALERT_ID_SHADOW_REG_STORAGE_ERROR = 6;
+  parameter int LOCAL_ALERT_ID_LAST = 6;
 
   // Address widths within the block
   parameter int BlockAw = 11;
@@ -185,7 +187,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classa_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classa_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -285,7 +289,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classb_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classb_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -385,7 +391,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classc_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classc_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -485,7 +493,9 @@ package alert_handler_reg_pkg;
   typedef struct packed {
     logic        q;
     logic        qe;
-  } alert_handler_reg2hw_classd_clr_reg_t;
+    logic        err_update;
+    logic        err_storage;
+  } alert_handler_reg2hw_classd_clr_shadowed_reg_t;
 
   typedef struct packed {
     logic [15:0] q;
@@ -642,7 +652,7 @@ package alert_handler_reg_pkg;
         loc_alert_class_shadowed; // [796:783]
     alert_handler_reg2hw_loc_alert_cause_mreg_t [6:0] loc_alert_cause; // [782:776]
     alert_handler_reg2hw_classa_ctrl_shadowed_reg_t classa_ctrl_shadowed; // [775:762]
-    alert_handler_reg2hw_classa_clr_reg_t classa_clr; // [761:760]
+    alert_handler_reg2hw_classa_clr_shadowed_reg_t classa_clr_shadowed; // [761:760]
     alert_handler_reg2hw_classa_accum_thresh_shadowed_reg_t
         classa_accum_thresh_shadowed; // [759:744]
     alert_handler_reg2hw_classa_timeout_cyc_shadowed_reg_t classa_timeout_cyc_shadowed; // [743:712]
@@ -653,7 +663,7 @@ package alert_handler_reg_pkg;
     alert_handler_reg2hw_classa_phase2_cyc_shadowed_reg_t classa_phase2_cyc_shadowed; // [645:614]
     alert_handler_reg2hw_classa_phase3_cyc_shadowed_reg_t classa_phase3_cyc_shadowed; // [613:582]
     alert_handler_reg2hw_classb_ctrl_shadowed_reg_t classb_ctrl_shadowed; // [581:568]
-    alert_handler_reg2hw_classb_clr_reg_t classb_clr; // [567:566]
+    alert_handler_reg2hw_classb_clr_shadowed_reg_t classb_clr_shadowed; // [567:566]
     alert_handler_reg2hw_classb_accum_thresh_shadowed_reg_t
         classb_accum_thresh_shadowed; // [565:550]
     alert_handler_reg2hw_classb_timeout_cyc_shadowed_reg_t classb_timeout_cyc_shadowed; // [549:518]
@@ -664,7 +674,7 @@ package alert_handler_reg_pkg;
     alert_handler_reg2hw_classb_phase2_cyc_shadowed_reg_t classb_phase2_cyc_shadowed; // [451:420]
     alert_handler_reg2hw_classb_phase3_cyc_shadowed_reg_t classb_phase3_cyc_shadowed; // [419:388]
     alert_handler_reg2hw_classc_ctrl_shadowed_reg_t classc_ctrl_shadowed; // [387:374]
-    alert_handler_reg2hw_classc_clr_reg_t classc_clr; // [373:372]
+    alert_handler_reg2hw_classc_clr_shadowed_reg_t classc_clr_shadowed; // [373:372]
     alert_handler_reg2hw_classc_accum_thresh_shadowed_reg_t
         classc_accum_thresh_shadowed; // [371:356]
     alert_handler_reg2hw_classc_timeout_cyc_shadowed_reg_t classc_timeout_cyc_shadowed; // [355:324]
@@ -675,7 +685,7 @@ package alert_handler_reg_pkg;
     alert_handler_reg2hw_classc_phase2_cyc_shadowed_reg_t classc_phase2_cyc_shadowed; // [257:226]
     alert_handler_reg2hw_classc_phase3_cyc_shadowed_reg_t classc_phase3_cyc_shadowed; // [225:194]
     alert_handler_reg2hw_classd_ctrl_shadowed_reg_t classd_ctrl_shadowed; // [193:180]
-    alert_handler_reg2hw_classd_clr_reg_t classd_clr; // [179:178]
+    alert_handler_reg2hw_classd_clr_shadowed_reg_t classd_clr_shadowed; // [179:178]
     alert_handler_reg2hw_classd_accum_thresh_shadowed_reg_t
         classd_accum_thresh_shadowed; // [177:162]
     alert_handler_reg2hw_classd_timeout_cyc_shadowed_reg_t classd_timeout_cyc_shadowed; // [161:130]
@@ -1028,7 +1038,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_REGWEN_OFFSET = 11'h 4e8;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CTRL_SHADOWED_OFFSET = 11'h 4ec;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CLR_REGWEN_OFFSET = 11'h 4f0;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CLR_OFFSET = 11'h 4f4;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_CLR_SHADOWED_OFFSET = 11'h 4f4;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_ACCUM_CNT_OFFSET = 11'h 4f8;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED_OFFSET = 11'h 4fc;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED_OFFSET = 11'h 500;
@@ -1042,7 +1052,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_REGWEN_OFFSET = 11'h 520;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CTRL_SHADOWED_OFFSET = 11'h 524;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CLR_REGWEN_OFFSET = 11'h 528;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CLR_OFFSET = 11'h 52c;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_CLR_SHADOWED_OFFSET = 11'h 52c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_ACCUM_CNT_OFFSET = 11'h 530;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED_OFFSET = 11'h 534;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED_OFFSET = 11'h 538;
@@ -1056,7 +1066,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_REGWEN_OFFSET = 11'h 558;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CTRL_SHADOWED_OFFSET = 11'h 55c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CLR_REGWEN_OFFSET = 11'h 560;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CLR_OFFSET = 11'h 564;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_CLR_SHADOWED_OFFSET = 11'h 564;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_ACCUM_CNT_OFFSET = 11'h 568;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED_OFFSET = 11'h 56c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED_OFFSET = 11'h 570;
@@ -1070,7 +1080,7 @@ package alert_handler_reg_pkg;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_REGWEN_OFFSET = 11'h 590;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CTRL_SHADOWED_OFFSET = 11'h 594;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CLR_REGWEN_OFFSET = 11'h 598;
-  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CLR_OFFSET = 11'h 59c;
+  parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_CLR_SHADOWED_OFFSET = 11'h 59c;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_ACCUM_CNT_OFFSET = 11'h 5a0;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED_OFFSET = 11'h 5a4;
   parameter logic [BlockAw-1:0] ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED_OFFSET = 11'h 5a8;
@@ -1420,7 +1430,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSA_REGWEN,
     ALERT_HANDLER_CLASSA_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSA_CLR_REGWEN,
-    ALERT_HANDLER_CLASSA_CLR,
+    ALERT_HANDLER_CLASSA_CLR_SHADOWED,
     ALERT_HANDLER_CLASSA_ACCUM_CNT,
     ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED,
@@ -1434,7 +1444,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSB_REGWEN,
     ALERT_HANDLER_CLASSB_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSB_CLR_REGWEN,
-    ALERT_HANDLER_CLASSB_CLR,
+    ALERT_HANDLER_CLASSB_CLR_SHADOWED,
     ALERT_HANDLER_CLASSB_ACCUM_CNT,
     ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED,
@@ -1448,7 +1458,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSC_REGWEN,
     ALERT_HANDLER_CLASSC_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSC_CLR_REGWEN,
-    ALERT_HANDLER_CLASSC_CLR,
+    ALERT_HANDLER_CLASSC_CLR_SHADOWED,
     ALERT_HANDLER_CLASSC_ACCUM_CNT,
     ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED,
@@ -1462,7 +1472,7 @@ package alert_handler_reg_pkg;
     ALERT_HANDLER_CLASSD_REGWEN,
     ALERT_HANDLER_CLASSD_CTRL_SHADOWED,
     ALERT_HANDLER_CLASSD_CLR_REGWEN,
-    ALERT_HANDLER_CLASSD_CLR,
+    ALERT_HANDLER_CLASSD_CLR_SHADOWED,
     ALERT_HANDLER_CLASSD_ACCUM_CNT,
     ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED,
     ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED,
@@ -1794,7 +1804,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[314] ALERT_HANDLER_CLASSA_REGWEN
     4'b 0011, // index[315] ALERT_HANDLER_CLASSA_CTRL_SHADOWED
     4'b 0001, // index[316] ALERT_HANDLER_CLASSA_CLR_REGWEN
-    4'b 0001, // index[317] ALERT_HANDLER_CLASSA_CLR
+    4'b 0001, // index[317] ALERT_HANDLER_CLASSA_CLR_SHADOWED
     4'b 0011, // index[318] ALERT_HANDLER_CLASSA_ACCUM_CNT
     4'b 0011, // index[319] ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[320] ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED
@@ -1808,7 +1818,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[328] ALERT_HANDLER_CLASSB_REGWEN
     4'b 0011, // index[329] ALERT_HANDLER_CLASSB_CTRL_SHADOWED
     4'b 0001, // index[330] ALERT_HANDLER_CLASSB_CLR_REGWEN
-    4'b 0001, // index[331] ALERT_HANDLER_CLASSB_CLR
+    4'b 0001, // index[331] ALERT_HANDLER_CLASSB_CLR_SHADOWED
     4'b 0011, // index[332] ALERT_HANDLER_CLASSB_ACCUM_CNT
     4'b 0011, // index[333] ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[334] ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED
@@ -1822,7 +1832,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[342] ALERT_HANDLER_CLASSC_REGWEN
     4'b 0011, // index[343] ALERT_HANDLER_CLASSC_CTRL_SHADOWED
     4'b 0001, // index[344] ALERT_HANDLER_CLASSC_CLR_REGWEN
-    4'b 0001, // index[345] ALERT_HANDLER_CLASSC_CLR
+    4'b 0001, // index[345] ALERT_HANDLER_CLASSC_CLR_SHADOWED
     4'b 0011, // index[346] ALERT_HANDLER_CLASSC_ACCUM_CNT
     4'b 0011, // index[347] ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[348] ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED
@@ -1836,7 +1846,7 @@ package alert_handler_reg_pkg;
     4'b 0001, // index[356] ALERT_HANDLER_CLASSD_REGWEN
     4'b 0011, // index[357] ALERT_HANDLER_CLASSD_CTRL_SHADOWED
     4'b 0001, // index[358] ALERT_HANDLER_CLASSD_CLR_REGWEN
-    4'b 0001, // index[359] ALERT_HANDLER_CLASSD_CLR
+    4'b 0001, // index[359] ALERT_HANDLER_CLASSD_CLR_SHADOWED
     4'b 0011, // index[360] ALERT_HANDLER_CLASSD_ACCUM_CNT
     4'b 0011, // index[361] ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED
     4'b 1111, // index[362] ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED
diff --git a/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_top.sv b/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_top.sv
index db50d0d33b4e2..dd82981022f67 100644
--- a/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_top.sv
+++ b/hw/top_earlgrey/ip/alert_handler/rtl/autogen/alert_handler_reg_top.sv
@@ -1249,8 +1249,10 @@ module alert_handler_reg_top (
   logic classa_clr_regwen_we;
   logic classa_clr_regwen_qs;
   logic classa_clr_regwen_wd;
-  logic classa_clr_we;
-  logic classa_clr_wd;
+  logic classa_clr_shadowed_re;
+  logic classa_clr_shadowed_we;
+  logic classa_clr_shadowed_qs;
+  logic classa_clr_shadowed_wd;
   logic classa_accum_cnt_re;
   logic [15:0] classa_accum_cnt_qs;
   logic classa_accum_thresh_shadowed_re;
@@ -1313,8 +1315,10 @@ module alert_handler_reg_top (
   logic classb_clr_regwen_we;
   logic classb_clr_regwen_qs;
   logic classb_clr_regwen_wd;
-  logic classb_clr_we;
-  logic classb_clr_wd;
+  logic classb_clr_shadowed_re;
+  logic classb_clr_shadowed_we;
+  logic classb_clr_shadowed_qs;
+  logic classb_clr_shadowed_wd;
   logic classb_accum_cnt_re;
   logic [15:0] classb_accum_cnt_qs;
   logic classb_accum_thresh_shadowed_re;
@@ -1377,8 +1381,10 @@ module alert_handler_reg_top (
   logic classc_clr_regwen_we;
   logic classc_clr_regwen_qs;
   logic classc_clr_regwen_wd;
-  logic classc_clr_we;
-  logic classc_clr_wd;
+  logic classc_clr_shadowed_re;
+  logic classc_clr_shadowed_we;
+  logic classc_clr_shadowed_qs;
+  logic classc_clr_shadowed_wd;
   logic classc_accum_cnt_re;
   logic [15:0] classc_accum_cnt_qs;
   logic classc_accum_thresh_shadowed_re;
@@ -1441,8 +1447,10 @@ module alert_handler_reg_top (
   logic classd_clr_regwen_we;
   logic classd_clr_regwen_qs;
   logic classd_clr_regwen_wd;
-  logic classd_clr_we;
-  logic classd_clr_wd;
+  logic classd_clr_shadowed_re;
+  logic classd_clr_shadowed_we;
+  logic classd_clr_shadowed_qs;
+  logic classd_clr_shadowed_wd;
   logic classd_accum_cnt_re;
   logic [15:0] classd_accum_cnt_qs;
   logic classd_accum_thresh_shadowed_re;
@@ -11478,30 +11486,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classa_clr]: V(False)
+  // R[classa_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classa_clr (
+  ) u_classa_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classa_clr_we & classa_clr_regwen_qs),
-    .wd     (classa_clr_wd),
+    .re     (classa_clr_shadowed_re),
+    .we     (classa_clr_shadowed_we & classa_clr_regwen_qs),
+    .wd     (classa_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classa_clr.qe),
-    .q      (reg2hw.classa_clr.q),
+    .qe     (reg2hw.classa_clr_shadowed.qe),
+    .q      (reg2hw.classa_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classa_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classa_clr_shadowed.err_update),
+    .err_storage (reg2hw.classa_clr_shadowed.err_storage)
   );
 
 
@@ -12160,30 +12174,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classb_clr]: V(False)
+  // R[classb_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classb_clr (
+  ) u_classb_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classb_clr_we & classb_clr_regwen_qs),
-    .wd     (classb_clr_wd),
+    .re     (classb_clr_shadowed_re),
+    .we     (classb_clr_shadowed_we & classb_clr_regwen_qs),
+    .wd     (classb_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classb_clr.qe),
-    .q      (reg2hw.classb_clr.q),
+    .qe     (reg2hw.classb_clr_shadowed.qe),
+    .q      (reg2hw.classb_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classb_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classb_clr_shadowed.err_update),
+    .err_storage (reg2hw.classb_clr_shadowed.err_storage)
   );
 
 
@@ -12842,30 +12862,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classc_clr]: V(False)
+  // R[classc_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classc_clr (
+  ) u_classc_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classc_clr_we & classc_clr_regwen_qs),
-    .wd     (classc_clr_wd),
+    .re     (classc_clr_shadowed_re),
+    .we     (classc_clr_shadowed_we & classc_clr_regwen_qs),
+    .wd     (classc_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classc_clr.qe),
-    .q      (reg2hw.classc_clr.q),
+    .qe     (reg2hw.classc_clr_shadowed.qe),
+    .q      (reg2hw.classc_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classc_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classc_clr_shadowed.err_update),
+    .err_storage (reg2hw.classc_clr_shadowed.err_storage)
   );
 
 
@@ -13524,30 +13550,36 @@ module alert_handler_reg_top (
   );
 
 
-  // R[classd_clr]: V(False)
+  // R[classd_clr_shadowed]: V(False)
 
-  prim_subreg #(
+  prim_subreg_shadow #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessWO),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (1'h0)
-  ) u_classd_clr (
+  ) u_classd_clr_shadowed (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
+    .rst_shadowed_ni (rst_shadowed_ni),
 
     // from register interface
-    .we     (classd_clr_we & classd_clr_regwen_qs),
-    .wd     (classd_clr_wd),
+    .re     (classd_clr_shadowed_re),
+    .we     (classd_clr_shadowed_we & classd_clr_regwen_qs),
+    .wd     (classd_clr_shadowed_wd),
 
     // from internal hardware
     .de     (1'b0),
     .d      ('0),
 
     // to internal hardware
-    .qe     (reg2hw.classd_clr.qe),
-    .q      (reg2hw.classd_clr.q),
+    .qe     (reg2hw.classd_clr_shadowed.qe),
+    .q      (reg2hw.classd_clr_shadowed.q),
 
     // to register interface (read)
-    .qs     ()
+    .qs     (classd_clr_shadowed_qs),
+
+    // Shadow register error conditions
+    .err_update  (reg2hw.classd_clr_shadowed.err_update),
+    .err_storage (reg2hw.classd_clr_shadowed.err_storage)
   );
 
 
@@ -14152,7 +14184,7 @@ module alert_handler_reg_top (
     addr_hit[314] = (reg_addr == ALERT_HANDLER_CLASSA_REGWEN_OFFSET);
     addr_hit[315] = (reg_addr == ALERT_HANDLER_CLASSA_CTRL_SHADOWED_OFFSET);
     addr_hit[316] = (reg_addr == ALERT_HANDLER_CLASSA_CLR_REGWEN_OFFSET);
-    addr_hit[317] = (reg_addr == ALERT_HANDLER_CLASSA_CLR_OFFSET);
+    addr_hit[317] = (reg_addr == ALERT_HANDLER_CLASSA_CLR_SHADOWED_OFFSET);
     addr_hit[318] = (reg_addr == ALERT_HANDLER_CLASSA_ACCUM_CNT_OFFSET);
     addr_hit[319] = (reg_addr == ALERT_HANDLER_CLASSA_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[320] = (reg_addr == ALERT_HANDLER_CLASSA_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -14166,7 +14198,7 @@ module alert_handler_reg_top (
     addr_hit[328] = (reg_addr == ALERT_HANDLER_CLASSB_REGWEN_OFFSET);
     addr_hit[329] = (reg_addr == ALERT_HANDLER_CLASSB_CTRL_SHADOWED_OFFSET);
     addr_hit[330] = (reg_addr == ALERT_HANDLER_CLASSB_CLR_REGWEN_OFFSET);
-    addr_hit[331] = (reg_addr == ALERT_HANDLER_CLASSB_CLR_OFFSET);
+    addr_hit[331] = (reg_addr == ALERT_HANDLER_CLASSB_CLR_SHADOWED_OFFSET);
     addr_hit[332] = (reg_addr == ALERT_HANDLER_CLASSB_ACCUM_CNT_OFFSET);
     addr_hit[333] = (reg_addr == ALERT_HANDLER_CLASSB_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[334] = (reg_addr == ALERT_HANDLER_CLASSB_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -14180,7 +14212,7 @@ module alert_handler_reg_top (
     addr_hit[342] = (reg_addr == ALERT_HANDLER_CLASSC_REGWEN_OFFSET);
     addr_hit[343] = (reg_addr == ALERT_HANDLER_CLASSC_CTRL_SHADOWED_OFFSET);
     addr_hit[344] = (reg_addr == ALERT_HANDLER_CLASSC_CLR_REGWEN_OFFSET);
-    addr_hit[345] = (reg_addr == ALERT_HANDLER_CLASSC_CLR_OFFSET);
+    addr_hit[345] = (reg_addr == ALERT_HANDLER_CLASSC_CLR_SHADOWED_OFFSET);
     addr_hit[346] = (reg_addr == ALERT_HANDLER_CLASSC_ACCUM_CNT_OFFSET);
     addr_hit[347] = (reg_addr == ALERT_HANDLER_CLASSC_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[348] = (reg_addr == ALERT_HANDLER_CLASSC_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -14194,7 +14226,7 @@ module alert_handler_reg_top (
     addr_hit[356] = (reg_addr == ALERT_HANDLER_CLASSD_REGWEN_OFFSET);
     addr_hit[357] = (reg_addr == ALERT_HANDLER_CLASSD_CTRL_SHADOWED_OFFSET);
     addr_hit[358] = (reg_addr == ALERT_HANDLER_CLASSD_CLR_REGWEN_OFFSET);
-    addr_hit[359] = (reg_addr == ALERT_HANDLER_CLASSD_CLR_OFFSET);
+    addr_hit[359] = (reg_addr == ALERT_HANDLER_CLASSD_CLR_SHADOWED_OFFSET);
     addr_hit[360] = (reg_addr == ALERT_HANDLER_CLASSD_ACCUM_CNT_OFFSET);
     addr_hit[361] = (reg_addr == ALERT_HANDLER_CLASSD_ACCUM_THRESH_SHADOWED_OFFSET);
     addr_hit[362] = (reg_addr == ALERT_HANDLER_CLASSD_TIMEOUT_CYC_SHADOWED_OFFSET);
@@ -15727,9 +15759,10 @@ module alert_handler_reg_top (
   assign classa_clr_regwen_we = addr_hit[316] & reg_we & !reg_error;
 
   assign classa_clr_regwen_wd = reg_wdata[0];
-  assign classa_clr_we = addr_hit[317] & reg_we & !reg_error;
+  assign classa_clr_shadowed_re = addr_hit[317] & reg_re & !reg_error;
+  assign classa_clr_shadowed_we = addr_hit[317] & reg_we & !reg_error;
 
-  assign classa_clr_wd = reg_wdata[0];
+  assign classa_clr_shadowed_wd = reg_wdata[0];
   assign classa_accum_cnt_re = addr_hit[318] & reg_re & !reg_error;
   assign classa_accum_thresh_shadowed_re = addr_hit[319] & reg_re & !reg_error;
   assign classa_accum_thresh_shadowed_we = addr_hit[319] & reg_we & !reg_error;
@@ -15789,9 +15822,10 @@ module alert_handler_reg_top (
   assign classb_clr_regwen_we = addr_hit[330] & reg_we & !reg_error;
 
   assign classb_clr_regwen_wd = reg_wdata[0];
-  assign classb_clr_we = addr_hit[331] & reg_we & !reg_error;
+  assign classb_clr_shadowed_re = addr_hit[331] & reg_re & !reg_error;
+  assign classb_clr_shadowed_we = addr_hit[331] & reg_we & !reg_error;
 
-  assign classb_clr_wd = reg_wdata[0];
+  assign classb_clr_shadowed_wd = reg_wdata[0];
   assign classb_accum_cnt_re = addr_hit[332] & reg_re & !reg_error;
   assign classb_accum_thresh_shadowed_re = addr_hit[333] & reg_re & !reg_error;
   assign classb_accum_thresh_shadowed_we = addr_hit[333] & reg_we & !reg_error;
@@ -15851,9 +15885,10 @@ module alert_handler_reg_top (
   assign classc_clr_regwen_we = addr_hit[344] & reg_we & !reg_error;
 
   assign classc_clr_regwen_wd = reg_wdata[0];
-  assign classc_clr_we = addr_hit[345] & reg_we & !reg_error;
+  assign classc_clr_shadowed_re = addr_hit[345] & reg_re & !reg_error;
+  assign classc_clr_shadowed_we = addr_hit[345] & reg_we & !reg_error;
 
-  assign classc_clr_wd = reg_wdata[0];
+  assign classc_clr_shadowed_wd = reg_wdata[0];
   assign classc_accum_cnt_re = addr_hit[346] & reg_re & !reg_error;
   assign classc_accum_thresh_shadowed_re = addr_hit[347] & reg_re & !reg_error;
   assign classc_accum_thresh_shadowed_we = addr_hit[347] & reg_we & !reg_error;
@@ -15913,9 +15948,10 @@ module alert_handler_reg_top (
   assign classd_clr_regwen_we = addr_hit[358] & reg_we & !reg_error;
 
   assign classd_clr_regwen_wd = reg_wdata[0];
-  assign classd_clr_we = addr_hit[359] & reg_we & !reg_error;
+  assign classd_clr_shadowed_re = addr_hit[359] & reg_re & !reg_error;
+  assign classd_clr_shadowed_we = addr_hit[359] & reg_we & !reg_error;
 
-  assign classd_clr_wd = reg_wdata[0];
+  assign classd_clr_shadowed_wd = reg_wdata[0];
   assign classd_accum_cnt_re = addr_hit[360] & reg_re & !reg_error;
   assign classd_accum_thresh_shadowed_re = addr_hit[361] & reg_re & !reg_error;
   assign classd_accum_thresh_shadowed_we = addr_hit[361] & reg_we & !reg_error;
@@ -17239,7 +17275,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[317]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classa_clr_shadowed_qs;
       end
 
       addr_hit[318]: begin
@@ -17304,7 +17340,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[331]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classb_clr_shadowed_qs;
       end
 
       addr_hit[332]: begin
@@ -17369,7 +17405,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[345]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classc_clr_shadowed_qs;
       end
 
       addr_hit[346]: begin
@@ -17434,7 +17470,7 @@ module alert_handler_reg_top (
       end
 
       addr_hit[359]: begin
-        reg_rdata_next[0] = '0;
+        reg_rdata_next[0] = classd_clr_shadowed_qs;
       end
 
       addr_hit[360]: begin
diff --git a/sw/device/lib/dif/dif_alert_handler.c b/sw/device/lib/dif/dif_alert_handler.c
index 4e488f53c0d05..efcf3b61304aa 100644
--- a/sw/device/lib/dif/dif_alert_handler.c
+++ b/sw/device/lib/dif/dif_alert_handler.c
@@ -902,24 +902,24 @@ dif_alert_handler_result_t dif_alert_handler_escalation_clear(
   ptrdiff_t reg_offset;
   switch (alert_class) {
     case kDifAlertHandlerClassA:
-      reg_offset = ALERT_HANDLER_CLASSA_CLR_REG_OFFSET;
+      reg_offset = ALERT_HANDLER_CLASSA_CLR_SHADOWED_REG_OFFSET;
       break;
     case kDifAlertHandlerClassB:
-      reg_offset = ALERT_HANDLER_CLASSB_CLR_REG_OFFSET;
+      reg_offset = ALERT_HANDLER_CLASSB_CLR_SHADOWED_REG_OFFSET;
       break;
     case kDifAlertHandlerClassC:
-      reg_offset = ALERT_HANDLER_CLASSC_CLR_REG_OFFSET;
+      reg_offset = ALERT_HANDLER_CLASSC_CLR_SHADOWED_REG_OFFSET;
       break;
     case kDifAlertHandlerClassD:
-      reg_offset = ALERT_HANDLER_CLASSD_CLR_REG_OFFSET;
+      reg_offset = ALERT_HANDLER_CLASSD_CLR_SHADOWED_REG_OFFSET;
       break;
     default:
       return kDifAlertHandlerBadArg;
   }
 
-  uint32_t reg =
-      bitfield_bit32_write(0, ALERT_HANDLER_CLASSA_CLR_CLASSA_CLR_BIT, true);
-  mmio_region_write32(handler->params.base_addr, reg_offset, reg);
+  uint32_t reg = bitfield_bit32_write(
+      0, ALERT_HANDLER_CLASSA_CLR_SHADOWED_CLASSA_CLR_SHADOWED_BIT, true);
+  mmio_region_write32_shadowed(handler->params.base_addr, reg_offset, reg);
 
   return kDifAlertHandlerOk;
 }
diff --git a/util/reggen/reg_top.sv.tpl b/util/reggen/reg_top.sv.tpl
index 07cc541c8ac55..3f19505cd4021 100644
--- a/util/reggen/reg_top.sv.tpl
+++ b/util/reggen/reg_top.sv.tpl
@@ -663,7 +663,7 @@ ${bits.msb}\
     reg_name = reg.name.lower()
     clk_expr = reg.async_clk.clock if reg.async_clk else reg_clk_expr
     rst_expr = reg.async_clk.reset if reg.async_clk else reg_rst_expr
-    re_expr = f'{reg_name}_re' if field.swaccess.allows_read() else "1'b0"
+    re_expr = f'{reg_name}_re' if field.swaccess.allows_read() or reg.shadowed else "1'b0"
 
     # software inputs to field instance, write enable, read enable, write data
     if field.swaccess.allows_write():
diff --git a/util/reggen/register.py b/util/reggen/register.py
index ffdc01a4d3d40..2d4f1d304a3d2 100644
--- a/util/reggen/register.py
+++ b/util/reggen/register.py
@@ -341,8 +341,12 @@ def needs_re(self) -> bool:
 
         This is true if any of the following are true:
 
-          - The register is shadowed (because shadow registers need to know
-            about reads)
+          - The register is shadowed, because the read has a side effect.
+            I.e., this puts the register back into Phase 0 (next write will
+            go to the staged register). This is useful for software in case
+            it lost track of the current phase. See comportability spec for
+            more details:
+            https://docs.opentitan.org/doc/rm/register_tool/#shadow-registers
 
           - There's an RC field (where we'll attach the read-enable signal to
             the subreg's we port)

PATCH_EOF
