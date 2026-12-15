#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.hjson b/hw/ip/flash_ctrl/data/flash_ctrl.hjson
index 1f75436bb0a1f..edf168952cb6d 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.hjson
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.hjson
@@ -326,6 +326,9 @@
         If the host or controller ever receive an unexpeced transaction acknowledge, it is an error.
       '''
     }
+    { name: "FIFO.CTR.REDUN",
+      desc: "The FIFO pointers of several FIFOs are implemented with duplicate counters."
+    }
   ]
 
   scan: "true",       // Enable `scanmode_i` port
@@ -2130,6 +2133,7 @@
           name: "prog_fifo",
           items: "1",
           validbits: "32",
+          data-intg-passthru: "true",
           byte-write: "false",
           unusual: "false"
           swaccess: "wo",
@@ -2147,6 +2151,7 @@
           name: "rd_fifo",
           items: "1",
           validbits: "32",
+          data-intg-passthru: "true",
           byte-write: "false",
           unusual: "false"
           swaccess: "ro",
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
index 09c3d38e8c583..02f53491c4ded 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
@@ -337,6 +337,9 @@
         If the host or controller ever receive an unexpeced transaction acknowledge, it is an error.
       '''
     }
+    { name: "FIFO.CTR.REDUN",
+      desc: "The FIFO pointers of several FIFOs are implemented with duplicate counters."
+    }
   ]
 
   scan: "true",       // Enable `scanmode_i` port
@@ -1605,6 +1608,7 @@
           name: "prog_fifo",
           items: "1",
           validbits: "32",
+          data-intg-passthru: "true",
           byte-write: "false",
           unusual: "false"
           swaccess: "wo",
@@ -1622,6 +1626,7 @@
           name: "rd_fifo",
           items: "1",
           validbits: "32",
+          data-intg-passthru: "true",
           byte-write: "false",
           unusual: "false"
           swaccess: "ro",
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
index d5c0c9ec8cb3d..3d0cc54a14f3c 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
@@ -607,12 +607,14 @@ module flash_ctrl
   end
 
   // tlul adapter represents software's access interface to flash
+  logic rd_fifo_err;
   tlul_adapter_sram #(
     .SramAw(1),           //address unused
     .SramDw(BusWidth),
     .ByteAccess(0),       //flash may not support byte access
     .ErrOnWrite(1),       //writes not supported
-    .EnableDataIntgPt(1)
+    .EnableDataIntgPt(1),
+    .SecFifoPtr(1)        // SEC_CM: FIFO.CTR.REDUN
   ) u_to_rd_fifo (
     .clk_i,
     .rst_ni,
@@ -628,7 +630,7 @@ module flash_ctrl
     .addr_o      (),
     .wmask_o     (),
     .wdata_o     (),
-    .intg_error_o(),
+    .intg_error_o(rd_fifo_err),
     .rdata_i     (rd_fifo_rdata),
     .rvalid_i    (adapter_rvalid | rd_no_op_q),
     .rerror_i    ({rd_no_op_q, 1'b0})
@@ -1067,7 +1069,7 @@ module flash_ctrl
   assign hw2reg.std_fault_status.storage_err.de    = storage_err;
   assign hw2reg.std_fault_status.phy_fsm_err.de    = flash_phy_rsp.fsm_err;
   assign hw2reg.std_fault_status.ctrl_cnt_err.de   = rd_cnt_err | prog_cnt_err;
-  assign hw2reg.std_fault_status.fifo_err.de       = flash_phy_rsp.fifo_err;
+  assign hw2reg.std_fault_status.fifo_err.de       = flash_phy_rsp.fifo_err | rd_fifo_err;
 
   // Correctable ECC count / address
   for (genvar i = 0; i < NumBanks; i++) begin : gen_ecc_single_err_reg
@@ -1422,6 +1424,14 @@ module flash_ctrl
    end
    `endif
 
+  `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(RdFifoWptrCheck_A,
+      u_to_rd_fifo.u_rspfifo.gen_normal_fifo.u_fifo_cnt.gen_secure_ptrs.u_wptr,
+      alert_tx_o[1])
+
+  `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(RdFifoRptrCheck_A,
+      u_to_rd_fifo.u_rspfifo.gen_normal_fifo.u_fifo_cnt.gen_secure_ptrs.u_rptr,
+      alert_tx_o[1])
+
   // Alert assertions for reg_we onehot check
   `ASSERT_PRIM_REG_WE_ONEHOT_ERROR_TRIGGER_ALERT(RegWeOnehotCheck_A, u_reg_core, alert_tx_o[1])
 endmodule
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
index ed9236f3b6362..ed16b40f4b791 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
@@ -608,12 +608,14 @@ module flash_ctrl
   end
 
   // tlul adapter represents software's access interface to flash
+  logic rd_fifo_err;
   tlul_adapter_sram #(
     .SramAw(1),           //address unused
     .SramDw(BusWidth),
     .ByteAccess(0),       //flash may not support byte access
     .ErrOnWrite(1),       //writes not supported
-    .EnableDataIntgPt(1)
+    .EnableDataIntgPt(1),
+    .SecFifoPtr(1)        // SEC_CM: FIFO.CTR.REDUN
   ) u_to_rd_fifo (
     .clk_i,
     .rst_ni,
@@ -629,7 +631,7 @@ module flash_ctrl
     .addr_o      (),
     .wmask_o     (),
     .wdata_o     (),
-    .intg_error_o(),
+    .intg_error_o(rd_fifo_err),
     .rdata_i     (rd_fifo_rdata),
     .rvalid_i    (adapter_rvalid | rd_no_op_q),
     .rerror_i    ({rd_no_op_q, 1'b0})
@@ -1068,7 +1070,7 @@ module flash_ctrl
   assign hw2reg.std_fault_status.storage_err.de    = storage_err;
   assign hw2reg.std_fault_status.phy_fsm_err.de    = flash_phy_rsp.fsm_err;
   assign hw2reg.std_fault_status.ctrl_cnt_err.de   = rd_cnt_err | prog_cnt_err;
-  assign hw2reg.std_fault_status.fifo_err.de       = flash_phy_rsp.fifo_err;
+  assign hw2reg.std_fault_status.fifo_err.de       = flash_phy_rsp.fifo_err | rd_fifo_err;
 
   // Correctable ECC count / address
   for (genvar i = 0; i < NumBanks; i++) begin : gen_ecc_single_err_reg
@@ -1423,6 +1425,14 @@ module flash_ctrl
    end
    `endif
 
+  `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(RdFifoWptrCheck_A,
+      u_to_rd_fifo.u_rspfifo.gen_normal_fifo.u_fifo_cnt.gen_secure_ptrs.u_wptr,
+      alert_tx_o[1])
+
+  `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(RdFifoRptrCheck_A,
+      u_to_rd_fifo.u_rspfifo.gen_normal_fifo.u_fifo_cnt.gen_secure_ptrs.u_rptr,
+      alert_tx_o[1])
+
   // Alert assertions for reg_we onehot check
   `ASSERT_PRIM_REG_WE_ONEHOT_ERROR_TRIGGER_ALERT(RegWeOnehotCheck_A, u_reg_core, alert_tx_o[1])
 endmodule
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv
index 00b9633fbd7b2..4a0c53162a5f4 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv
@@ -92,7 +92,7 @@ module flash_ctrl_core_reg_top (
   tlul_pkg::tl_d2h_t tl_o_pre;
   tlul_rsp_intg_gen #(
     .EnableRspIntgGen(1),
-    .EnableDataIntgGen(1)
+    .EnableDataIntgGen(0)
   ) u_rsp_intg_gen (
     .tl_i(tl_o_pre),
     .tl_o(tl_o)
@@ -158,7 +158,7 @@ module flash_ctrl_core_reg_top (
   tlul_adapter_reg #(
     .RegAw(AW),
     .RegDw(DW),
-    .EnableDataIntgGen(0)
+    .EnableDataIntgGen(1)
   ) u_reg_if (
     .clk_i  (clk_i),
     .rst_ni (rst_ni),
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy.sv b/hw/ip/flash_ctrl/rtl/flash_phy.sv
index b5e564b290be7..372881e58cbde 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy.sv
@@ -224,7 +224,7 @@ module flash_phy
       .Width   (BusFullWidth + 1),
       .Pass    (1'b1),
       .Depth   (FlashMacroOustanding),
-      .Secure  (1'b1)
+      .Secure  (1'b1) // SEC_CM: FIFO.CTR.REDUN
     ) u_host_rsp_fifo (
       .clk_i,
       .rst_ni,
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv b/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
index 10e13fe359e9a..1c31601224644 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
@@ -291,7 +291,7 @@ module flash_phy_rd
     .Width  (RspOrderFifoWidth),
     .Pass   (0),
     .Depth  (RspOrderDepth),
-    .Secure (1'b1)
+    .Secure (1'b1) // SEC_CM: FIFO.CTR.REDUN
   ) u_rsp_order_fifo (
     .clk_i,
     .rst_ni,
@@ -462,7 +462,7 @@ module flash_phy_rd
     .Pass    (0),
     .Depth   (2),
     .OutputZeroIfEmpty (1),
-    .Secure  (1'b1)
+    .Secure  (1'b1) // SEC_CM: FIFO.CTR.REDUN
   ) u_rd_storage (
     .clk_i,
     .rst_ni,
diff --git a/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson b/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
index b104b3950feb7..58199d4af4c6d 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
+++ b/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
@@ -332,6 +332,9 @@
         If the host or controller ever receive an unexpeced transaction acknowledge, it is an error.
       '''
     }
+    { name: "FIFO.CTR.REDUN",
+      desc: "The FIFO pointers of several FIFOs are implemented with duplicate counters."
+    }
   ]
 
   scan: "true",       // Enable `scanmode_i` port
@@ -2136,6 +2139,7 @@
           name: "prog_fifo",
           items: "1",
           validbits: "32",
+          data-intg-passthru: "true",
           byte-write: "false",
           unusual: "false"
           swaccess: "wo",
@@ -2153,6 +2157,7 @@
           name: "rd_fifo",
           items: "1",
           validbits: "32",
+          data-intg-passthru: "true",
           byte-write: "false",
           unusual: "false"
           swaccess: "ro",
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
index ce432f0afb51f..0982027d5190d 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
@@ -614,12 +614,14 @@ module flash_ctrl
   end
 
   // tlul adapter represents software's access interface to flash
+  logic rd_fifo_err;
   tlul_adapter_sram #(
     .SramAw(1),           //address unused
     .SramDw(BusWidth),
     .ByteAccess(0),       //flash may not support byte access
     .ErrOnWrite(1),       //writes not supported
-    .EnableDataIntgPt(1)
+    .EnableDataIntgPt(1),
+    .SecFifoPtr(1)        // SEC_CM: FIFO.CTR.REDUN
   ) u_to_rd_fifo (
     .clk_i,
     .rst_ni,
@@ -635,7 +637,7 @@ module flash_ctrl
     .addr_o      (),
     .wmask_o     (),
     .wdata_o     (),
-    .intg_error_o(),
+    .intg_error_o(rd_fifo_err),
     .rdata_i     (rd_fifo_rdata),
     .rvalid_i    (adapter_rvalid | rd_no_op_q),
     .rerror_i    ({rd_no_op_q, 1'b0})
@@ -1074,7 +1076,7 @@ module flash_ctrl
   assign hw2reg.std_fault_status.storage_err.de    = storage_err;
   assign hw2reg.std_fault_status.phy_fsm_err.de    = flash_phy_rsp.fsm_err;
   assign hw2reg.std_fault_status.ctrl_cnt_err.de   = rd_cnt_err | prog_cnt_err;
-  assign hw2reg.std_fault_status.fifo_err.de       = flash_phy_rsp.fifo_err;
+  assign hw2reg.std_fault_status.fifo_err.de       = flash_phy_rsp.fifo_err | rd_fifo_err;
 
   // Correctable ECC count / address
   for (genvar i = 0; i < NumBanks; i++) begin : gen_ecc_single_err_reg
@@ -1429,6 +1431,14 @@ module flash_ctrl
    end
    `endif
 
+  `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(RdFifoWptrCheck_A,
+      u_to_rd_fifo.u_rspfifo.gen_normal_fifo.u_fifo_cnt.gen_secure_ptrs.u_wptr,
+      alert_tx_o[1])
+
+  `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(RdFifoRptrCheck_A,
+      u_to_rd_fifo.u_rspfifo.gen_normal_fifo.u_fifo_cnt.gen_secure_ptrs.u_rptr,
+      alert_tx_o[1])
+
   // Alert assertions for reg_we onehot check
   `ASSERT_PRIM_REG_WE_ONEHOT_ERROR_TRIGGER_ALERT(RegWeOnehotCheck_A, u_reg_core, alert_tx_o[1])
 endmodule
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv
index 00b9633fbd7b2..4a0c53162a5f4 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv
@@ -92,7 +92,7 @@ module flash_ctrl_core_reg_top (
   tlul_pkg::tl_d2h_t tl_o_pre;
   tlul_rsp_intg_gen #(
     .EnableRspIntgGen(1),
-    .EnableDataIntgGen(1)
+    .EnableDataIntgGen(0)
   ) u_rsp_intg_gen (
     .tl_i(tl_o_pre),
     .tl_o(tl_o)
@@ -158,7 +158,7 @@ module flash_ctrl_core_reg_top (
   tlul_adapter_reg #(
     .RegAw(AW),
     .RegDw(DW),
-    .EnableDataIntgGen(0)
+    .EnableDataIntgGen(1)
   ) u_reg_if (
     .clk_i  (clk_i),
     .rst_ni (rst_ni),

PATCH_EOF
