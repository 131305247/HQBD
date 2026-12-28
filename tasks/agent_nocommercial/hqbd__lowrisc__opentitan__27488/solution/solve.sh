#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/usbdev/data/usbdev.hjson b/hw/ip/usbdev/data/usbdev.hjson
index 3e090fdd7b148..66525a094df08 100644
--- a/hw/ip/usbdev/data/usbdev.hjson
+++ b/hw/ip/usbdev/data/usbdev.hjson
@@ -722,27 +722,38 @@
         ]
       }
     }
-    { multireg: {
-        name: "rxenable_out",
-        count: "NEndpoints"
-        cname: "Endpoint"
-        desc: "Receive OUT transaction enable",
-        swaccess: "rw",
-        hwaccess: "hrw",
-        fields: [
-          {
-            bits: "0",
-            name: "out",
-            desc: '''
-                  This bit must be set to enable OUT transactions to be received on the endpoint.
-                  If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-                  If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-                  Software must set this bit again to receive the next OUT transaction.
-                  Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-                  '''
-          }
-        ]
-      }
+    { name: "rxenable_out",
+      desc: "Receive OUT transaction enable",
+      hqbdxt: "true",
+      hwqe: "true",
+      fields: [
+        {
+          bits: "NEndpoints-1:0",
+          name: "out",
+          desc: '''
+                This bit must be set to enable OUT transactions to be received on the endpoint.
+                If the bit is clear but the endpoint is enabled, then an OUT request will receive a NAK in response.
+                If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
+                Software must set this bit again to receive the next OUT transaction.
+                Until that happens, hardware will continue to NAK any OUT transactions to this endpoint.
+                '''
+          swaccess: "rw",
+          hwaccess: "hrw"
+        }
+        {
+          bits: "NEndpoints+15:16",
+          name: "preserve",
+          desc: '''
+                When writing to this register, only those 'out' bits with a corresponding 'preserve' bit of 0 are updated.
+                The 'preserve' field should therefore normally be set to all '1s', except for those bits that the software wishes to modify.
+                This conditional update facility avoids a race with the hardware when it is clearing the 'out' bit for another enabled endpoint.
+                '''
+          swaccess: "wo",
+          hwaccess: "hro"
+        }
+      ]
+      tags: [// This CSR has mask bits that gate writes.
+             "excl:CsrNonInitTests:CsrExclWrite"]
     }
     { multireg: {
         name: "set_nak_out",
diff --git a/hw/ip/usbdev/doc/registers.md b/hw/ip/usbdev/doc/registers.md
index a959710e5e93f..13eaa429fa306 100644
--- a/hw/ip/usbdev/doc/registers.md
+++ b/hw/ip/usbdev/doc/registers.md
@@ -478,113 +478,32 @@ Receive SETUP transaction enable
 Receive OUT transaction enable
 - Offset: `0x30`
 - Reset default: `0x0`
-- Reset mask: `0xfff`
+- Reset mask: `0xfff0fff`
 
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "out_0", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_1", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_2", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_3", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_4", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_5", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_6", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_7", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_8", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_9", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_10", "bits": 1, "attr": ["rw"], "rotate": -90}, {"name": "out_11", "bits": 1, "attr": ["rw"], "rotate": -90}, {"bits": 20}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
+{"reg": [{"name": "out", "bits": 12, "attr": ["rw"], "rotate": 0}, {"bits": 4}, {"name": "preserve", "bits": 12, "attr": ["wo"], "rotate": 0}, {"bits": 4}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name                            |
-|:------:|:------:|:-------:|:--------------------------------|
-| 31:12  |        |         | Reserved                        |
-|   11   |   rw   |   0x0   | [out_11](#rxenable_out--out_11) |
-|   10   |   rw   |   0x0   | [out_10](#rxenable_out--out_10) |
-|   9    |   rw   |   0x0   | [out_9](#rxenable_out--out_9)   |
-|   8    |   rw   |   0x0   | [out_8](#rxenable_out--out_8)   |
-|   7    |   rw   |   0x0   | [out_7](#rxenable_out--out_7)   |
-|   6    |   rw   |   0x0   | [out_6](#rxenable_out--out_6)   |
-|   5    |   rw   |   0x0   | [out_5](#rxenable_out--out_5)   |
-|   4    |   rw   |   0x0   | [out_4](#rxenable_out--out_4)   |
-|   3    |   rw   |   0x0   | [out_3](#rxenable_out--out_3)   |
-|   2    |   rw   |   0x0   | [out_2](#rxenable_out--out_2)   |
-|   1    |   rw   |   0x0   | [out_1](#rxenable_out--out_1)   |
-|   0    |   rw   |   0x0   | [out_0](#rxenable_out--out_0)   |
-
-### rxenable_out . out_11
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_10
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_9
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_8
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_7
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_6
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_5
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_4
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
+|  Bits  |  Type  |  Reset  | Name                                |
+|:------:|:------:|:-------:|:------------------------------------|
+| 31:28  |        |         | Reserved                            |
+| 27:16  |   wo   |    x    | [preserve](#rxenable_out--preserve) |
+| 15:12  |        |         | Reserved                            |
+|  11:0  |   rw   |    x    | [out](#rxenable_out--out)           |
 
-### rxenable_out . out_3
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_2
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
-
-### rxenable_out . out_1
-This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
-If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
-Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
+### rxenable_out . preserve
+When writing to this register, only those 'out' bits with a corresponding 'preserve' bit of 0 are updated.
+The 'preserve' field should therefore normally be set to all '1s', except for those bits that the software wishes to modify.
+This conditional update facility avoids a race with the hardware when it is clearing the 'out' bit for another enabled endpoint.
 
-### rxenable_out . out_0
+### rxenable_out . out
 This bit must be set to enable OUT transactions to be received on the endpoint.
-If the bit is clear then an OUT request will be responded to with a NAK, if the endpoint is enabled.
+If the bit is clear but the endpoint is enabled, then an OUT request will receive a NAK in response.
 If set_nak_out for this endpoint is set, hardware will clear this bit whenever an OUT transaction is received on this endpoint.
 Software must set this bit again to receive the next OUT transaction.
-Until that happens, hardware will continue to NAK any OUT transaction to this endpoint.
+Until that happens, hardware will continue to NAK any OUT transactions to this endpoint.
 
 ## set_nak_out
 Set NAK after OUT transactions
diff --git a/hw/ip/usbdev/dv/env/seq_lib/usbdev_base_vseq.sv b/hw/ip/usbdev/dv/env/seq_lib/usbdev_base_vseq.sv
index 763368cae16ea..b6d537e6ded33 100644
--- a/hw/ip/usbdev/dv/env/seq_lib/usbdev_base_vseq.sv
+++ b/hw/ip/usbdev/dv/env/seq_lib/usbdev_base_vseq.sv
@@ -996,16 +996,17 @@ endtask
     // Enable OUT endpoints
     csr_wr(.ptr(ral.ep_out_enable[0]), .value({NEndpoints{1'b1}}));
     // Enable rx out
-    csr_wr(.ptr(ral.rxenable_out[0]), .value({NEndpoints{1'b1}}));
+    csr_wr(.ptr(ral.rxenable_out), .value({NEndpoints{1'b1}}));
   endtask
 
   virtual task configure_out_trans(bit [3:0] ep);
+    uvm_reg_data_t out = 1 << ep;
+    uvm_reg_data_t preserve = ~out;
     // Enable endpoint for OUT packet reception.
     csr_wr(.ptr(ral.ep_out_enable[0].enable[ep]), .value(1'b1));
     csr_update(ral.ep_out_enable[0]);
-    // Enable rx out
-    ral.rxenable_out[0].out[ep].set(1'b1);
-    csr_update(ral.rxenable_out[0]);
+    // Enable rx out, leaving all other endpoints unaltered.
+    csr_wr(.ptr(ral.rxenable_out), .value((preserve << 16) | out));
     // Put buffer in Available OUT Buffer _FIFO_, so use csr_wr _not_ csr_update
     csr_wr(.ptr(ral.avoutbuffer.buffer), .value(out_buffer_id));
   endtask
diff --git a/hw/ip/usbdev/dv/env/seq_lib/usbdev_dpi_config_host_vseq.sv b/hw/ip/usbdev/dv/env/seq_lib/usbdev_dpi_config_host_vseq.sv
index 1613ad792b44a..84be4637e6de4 100644
--- a/hw/ip/usbdev/dv/env/seq_lib/usbdev_dpi_config_host_vseq.sv
+++ b/hw/ip/usbdev/dv/env/seq_lib/usbdev_dpi_config_host_vseq.sv
@@ -147,7 +147,7 @@ class usbdev_dpi_config_host_vseq extends usbdev_base_vseq;
     csr_wr(.ptr(ral.ep_out_enable[0]),  .value(1));
     csr_wr(.ptr(ral.ep_in_enable[0]),   .value(1));
     csr_wr(.ptr(ral.rxenable_setup[0]), .value(1));
-    csr_wr(.ptr(ral.rxenable_out[0]),   .value(1));
+    csr_wr(.ptr(ral.rxenable_out),      .value(1));
   endtask
 
   // Wait until the DPI host has issued the normal Control Transfers to set the
diff --git a/hw/ip/usbdev/dv/env/seq_lib/usbdev_link_out_err_vseq.sv b/hw/ip/usbdev/dv/env/seq_lib/usbdev_link_out_err_vseq.sv
index cdad8a987a030..66c0db4ba7bd6 100644
--- a/hw/ip/usbdev/dv/env/seq_lib/usbdev_link_out_err_vseq.sv
+++ b/hw/ip/usbdev/dv/env/seq_lib/usbdev_link_out_err_vseq.sv
@@ -31,7 +31,7 @@ class usbdev_link_out_err_vseq extends usbdev_base_vseq;
 
     // Enable an endpoint for testing, and ensure that there is no buffer available initially.
     csr_wr(.ptr(ral.ep_out_enable[0]), .value(ep_mask));
-    csr_wr(.ptr(ral.rxenable_out[0]), .value(ep_mask));
+    csr_wr(.ptr(ral.rxenable_out), .value(ep_mask));
 
     // This interrupt is heavily overloaded and there are many events that may cause it to be
     // asserted; it is only informative/diagnostic for software, indicating only that an issue
diff --git a/hw/ip/usbdev/dv/env/seq_lib/usbdev_max_usb_traffic_vseq.sv b/hw/ip/usbdev/dv/env/seq_lib/usbdev_max_usb_traffic_vseq.sv
index 5c235b765db11..3999017888ff1 100644
--- a/hw/ip/usbdev/dv/env/seq_lib/usbdev_max_usb_traffic_vseq.sv
+++ b/hw/ip/usbdev/dv/env/seq_lib/usbdev_max_usb_traffic_vseq.sv
@@ -301,7 +301,7 @@ class usbdev_max_usb_traffic_vseq extends usbdev_base_vseq;
     // Configure the endpoints; this should strictly be done on the device side really.
     csr_wr(.ptr(ral.ep_out_enable[0]),  .value(ep_out_enabled));
     csr_wr(.ptr(ral.ep_in_enable[0]),   .value(ep_in_enabled));
-    csr_wr(.ptr(ral.rxenable_out[0]),   .value(ep_out_enabled));
+    csr_wr(.ptr(ral.rxenable_out),      .value(ep_out_enabled));
     csr_wr(.ptr(ral.rxenable_setup[0]), .value(rxenable_setup));
     csr_wr(.ptr(ral.out_iso[0]),        .value(out_iso));
     csr_wr(.ptr(ral.in_iso[0]),         .value(in_iso));
diff --git a/hw/ip/usbdev/dv/env/seq_lib/usbdev_nak_trans_vseq.sv b/hw/ip/usbdev/dv/env/seq_lib/usbdev_nak_trans_vseq.sv
index eac66a187f272..b73614cbd7d74 100644
--- a/hw/ip/usbdev/dv/env/seq_lib/usbdev_nak_trans_vseq.sv
+++ b/hw/ip/usbdev/dv/env/seq_lib/usbdev_nak_trans_vseq.sv
@@ -11,7 +11,7 @@ class usbdev_nak_trans_vseq extends usbdev_base_vseq;
   task body();
     uvm_reg_data_t rx_enable;
     uvm_reg_data_t read_rxfifo;
-    bit            rx_enable_out;
+    uvm_reg_data_t rx_enable_out;
 
     // Configure transaction
     configure_out_trans(ep_default);
@@ -25,12 +25,13 @@ class usbdev_nak_trans_vseq extends usbdev_base_vseq;
     // Check first transaction accuracy
     check_response_matches(PidTypeAck);
 
-    // Read rxenable_out
-    csr_rd(.ptr(ral.rxenable_out[0]), .value(rx_enable));
-    csr_update(ral.rxenable_out[0]);
-    // Get rxenable_out.out[0] status
-    rx_enable_out = bit'(get_field_val(ral.rxenable_out[0].out[0], rx_enable));
-    `DV_CHECK_EQ(rx_enable_out, 0);
+    // Read the `rxenable_out` register.
+    csr_rd(.ptr(ral.rxenable_out), .value(rx_enable));
+    // The rxenable_out.out status for the selected endpoint should have been cleared automatically
+    // by the hardware after accepting the OUT transaction.
+    // Check all OUT reception is disabled on all endpoints, and the `preserve` bits read back
+    // as zero.
+    `DV_CHECK_EQ(rx_enable, 0);
 
     // Read rxfifo reg
     csr_rd(.ptr(ral.rxfifo), .value(read_rxfifo));
diff --git a/hw/ip/usbdev/dv/env/seq_lib/usbdev_out_trans_nak_vseq.sv b/hw/ip/usbdev/dv/env/seq_lib/usbdev_out_trans_nak_vseq.sv
index d871fc108035c..b60d028e02228 100644
--- a/hw/ip/usbdev/dv/env/seq_lib/usbdev_out_trans_nak_vseq.sv
+++ b/hw/ip/usbdev/dv/env/seq_lib/usbdev_out_trans_nak_vseq.sv
@@ -9,11 +9,13 @@ class usbdev_out_trans_nak_vseq extends usbdev_base_vseq;
   `uvm_object_new
 
   task body();
+    uvm_reg_data_t all_endpoints = {NEndpoints{1'b1}};
     // Configure out transaction
     configure_out_trans(ep_default);
-    // Clear RX Out
-    ral.rxenable_out[0].out[ep_default].set(1'b0);
-    csr_update(ral.rxenable_out[0]);
+    // Clear rx_enable_out bit for the selected OUT endpoint; enable OUT packets for all other
+    // endpoints to be a bit more robusy.
+    ral.rxenable_out.out.set(all_endpoints & ~(1 << ep_default));
+    csr_update(ral.rxenable_out);
     // Out token packet followed by a data packet
     send_prnd_out_packet(ep_default, PidTypeData0, .randomize_length(1'b1), .num_of_bytes(0));
     check_response_matches(PidTypeNak);
diff --git a/hw/ip/usbdev/dv/env/seq_lib/usbdev_spray_packets_vseq.sv b/hw/ip/usbdev/dv/env/seq_lib/usbdev_spray_packets_vseq.sv
index 09e5febd7bec6..d5cb42e2d437d 100644
--- a/hw/ip/usbdev/dv/env/seq_lib/usbdev_spray_packets_vseq.sv
+++ b/hw/ip/usbdev/dv/env/seq_lib/usbdev_spray_packets_vseq.sv
@@ -296,7 +296,7 @@ class usbdev_spray_packets_vseq extends usbdev_base_vseq;
     csr_wr(.ptr(ral.out_stall[0]), .value(out_stall));
     csr_wr(.ptr(ral.in_stall[0]), .value(in_stall));
     csr_wr(.ptr(ral.rxenable_setup[0]), .value(rxenable_setup));
-    csr_wr(.ptr(ral.rxenable_out[0]), .value(rxenable_out));
+    csr_wr(.ptr(ral.rxenable_out), .value(rxenable_out));
     csr_wr(.ptr(ral.set_nak_out[0]), .value(set_nak_out));
     csr_wr(.ptr(ral.out_iso[0]), .value(out_iso));
     csr_wr(.ptr(ral.in_iso[0]), .value(in_iso));
diff --git a/hw/ip/usbdev/dv/env/usbdev_scoreboard.sv b/hw/ip/usbdev/dv/env/usbdev_scoreboard.sv
index db965cefeb20a..6fc799c99a3c5 100644
--- a/hw/ip/usbdev/dv/env/usbdev_scoreboard.sv
+++ b/hw/ip/usbdev/dv/env/usbdev_scoreboard.sv
@@ -714,12 +714,18 @@ class usbdev_scoreboard extends cip_base_scoreboard #(
       "ep_out_enable":  bfm.ep_out_enable  = NEndpoints'(wdata);
       "ep_in_enable":   bfm.ep_in_enable   = NEndpoints'(wdata);
       "rxenable_setup": bfm.rxenable_setup = NEndpoints'(wdata);
-      "rxenable_out":   bfm.rxenable_out   = NEndpoints'(wdata);
       "set_nak_out":    bfm.set_nak_out    = NEndpoints'(wdata);
       "out_stall":      bfm.out_stall      = NEndpoints'(wdata);
       "in_stall":       bfm.in_stall       = NEndpoints'(wdata);
       "out_iso":        bfm.out_iso        = NEndpoints'(wdata);
       "in_iso":         bfm.in_iso         = NEndpoints'(wdata);
+      // This one is a little more involved; it offers a conditional update facility to avoid a
+      // software-hardware race when the `set_nak_out` feature is in use.
+      "rxenable_out": begin
+        uvm_reg_data_t preserve = get_field_val(ral.rxenable_out.preserve, wdata);
+        bfm.rxenable_out = (NEndpoints'(bfm.rxenable_out) & preserve) |
+                           (NEndpoints'(wdata) & ~preserve);
+      end
 
       // configin_ registers (of which are there many), specifying IN packets for collection, are
       // more involved.
diff --git a/hw/ip/usbdev/rtl/usbdev.sv b/hw/ip/usbdev/rtl/usbdev.sv
index 164c8b57b1ac8..fda572488983d 100644
--- a/hw/ip/usbdev/rtl/usbdev.sv
+++ b/hw/ip/usbdev/rtl/usbdev.sv
@@ -388,10 +388,11 @@ module usbdev
   end
 
   // RX enables
+  logic [NEndpoints-1:0] rxenable_out;
   always_comb begin : proc_map_rxenable
     for (int i = 0; i < NEndpoints; i++) begin
       enable_setup[i] = reg2hw.rxenable_setup[i].q;
-      enable_out[i]   = reg2hw.rxenable_out[i].q;
+      enable_out[i]   = rxenable_out[i];
       ep_set_nak_on_out[i] = reg2hw.set_nak_out[i].q;
     end
   end
@@ -484,6 +485,30 @@ module usbdev
     end
   end
 
+  // rxenable_out register must be implemented as 'hqbdxt' so that we can treat each endpoint
+  // individually and prevent sw/hw races from inadvertently re-enabling an endpoint that was
+  // recently disabled by the hardware.
+  logic [NEndpoints-1:0] rxenable_out_we;
+  assign rxenable_out_we = {NEndpoints{reg2hw.rxenable_out.out.qe &
+                                       reg2hw.rxenable_out.preserve.qe}} &
+                           ~reg2hw.rxenable_out.preserve.q;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      rxenable_out <= 'b0;
+    end else begin
+      for (int unsigned i = 0; i < NEndpoints; i++) begin
+        if (rxenable_out_we[i]) begin
+          // Software wins for backwards compatibility; an earlier implementation employed the
+          // module `prim_subreg_arb` which exhibits this behavior.
+          rxenable_out[i] <= reg2hw.rxenable_out.out.q[i];
+        end else if (clear_rxenable_out[i]) begin
+          rxenable_out[i] <= 1'b0;
+        end
+      end
+    end
+  end
+  assign hw2reg.rxenable_out.out.d = rxenable_out;
+
   // Clear of rxenable_out bit
   // If so configured, for every received transaction on a given endpoint, clear
   // the rxenable_out bit. In this configuration, hardware defaults to NAKing
@@ -496,13 +521,6 @@ module usbdev
     end
   end
 
-  always_comb begin
-    for (int i = 0; i < NEndpoints; i++) begin
-      hw2reg.rxenable_out[i].d = 1'b0;
-      hw2reg.rxenable_out[i].de = clear_rxenable_out[i];
-    end
-  end
-
   always_comb begin
     clear_rdybit = '0;
     update_pend  = '0;
diff --git a/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv b/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv
index f34a14a40bf0a..e3483b4c12737 100644
--- a/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv
+++ b/hw/ip/usbdev/rtl/usbdev_reg_pkg.sv
@@ -269,8 +269,15 @@ package usbdev_reg_pkg;
   } usbdev_reg2hw_rxenable_setup_mreg_t;
 
   typedef struct packed {
-    logic        q;
-  } usbdev_reg2hw_rxenable_out_mreg_t;
+    struct packed {
+      logic [11:0] q;
+      logic        qe;
+    } preserve;
+    struct packed {
+      logic [11:0] q;
+      logic        qe;
+    } out;
+  } usbdev_reg2hw_rxenable_out_reg_t;
 
   typedef struct packed {
     logic        q;
@@ -625,9 +632,10 @@ package usbdev_reg_pkg;
   } usbdev_hw2reg_rxfifo_reg_t;
 
   typedef struct packed {
-    logic        d;
-    logic        de;
-  } usbdev_hw2reg_rxenable_out_mreg_t;
+    struct packed {
+      logic [11:0] d;
+    } out;
+  } usbdev_hw2reg_rxenable_out_reg_t;
 
   typedef struct packed {
     logic        d;
@@ -794,18 +802,18 @@ package usbdev_reg_pkg;
 
   // Register -> HW type
   typedef struct packed {
-    usbdev_reg2hw_intr_state_reg_t intr_state; // [550:533]
-    usbdev_reg2hw_intr_enable_reg_t intr_enable; // [532:515]
-    usbdev_reg2hw_intr_test_reg_t intr_test; // [514:479]
-    usbdev_reg2hw_alert_test_reg_t alert_test; // [478:477]
-    usbdev_reg2hw_usbctrl_reg_t usbctrl; // [476:467]
-    usbdev_reg2hw_ep_out_enable_mreg_t [11:0] ep_out_enable; // [466:455]
-    usbdev_reg2hw_ep_in_enable_mreg_t [11:0] ep_in_enable; // [454:443]
-    usbdev_reg2hw_avoutbuffer_reg_t avoutbuffer; // [442:437]
-    usbdev_reg2hw_avsetupbuffer_reg_t avsetupbuffer; // [436:431]
-    usbdev_reg2hw_rxfifo_reg_t rxfifo; // [430:410]
-    usbdev_reg2hw_rxenable_setup_mreg_t [11:0] rxenable_setup; // [409:398]
-    usbdev_reg2hw_rxenable_out_mreg_t [11:0] rxenable_out; // [397:386]
+    usbdev_reg2hw_intr_state_reg_t intr_state; // [564:547]
+    usbdev_reg2hw_intr_enable_reg_t intr_enable; // [546:529]
+    usbdev_reg2hw_intr_test_reg_t intr_test; // [528:493]
+    usbdev_reg2hw_alert_test_reg_t alert_test; // [492:491]
+    usbdev_reg2hw_usbctrl_reg_t usbctrl; // [490:481]
+    usbdev_reg2hw_ep_out_enable_mreg_t [11:0] ep_out_enable; // [480:469]
+    usbdev_reg2hw_ep_in_enable_mreg_t [11:0] ep_in_enable; // [468:457]
+    usbdev_reg2hw_avoutbuffer_reg_t avoutbuffer; // [456:451]
+    usbdev_reg2hw_avsetupbuffer_reg_t avsetupbuffer; // [450:445]
+    usbdev_reg2hw_rxfifo_reg_t rxfifo; // [444:424]
+    usbdev_reg2hw_rxenable_setup_mreg_t [11:0] rxenable_setup; // [423:412]
+    usbdev_reg2hw_rxenable_out_reg_t rxenable_out; // [411:386]
     usbdev_reg2hw_set_nak_out_mreg_t [11:0] set_nak_out; // [385:374]
     usbdev_reg2hw_in_sent_mreg_t [11:0] in_sent; // [373:362]
     usbdev_reg2hw_out_stall_mreg_t [11:0] out_stall; // [361:350]
@@ -827,11 +835,11 @@ package usbdev_reg_pkg;
 
   // HW -> register type
   typedef struct packed {
-    usbdev_hw2reg_intr_state_reg_t intr_state; // [402:367]
-    usbdev_hw2reg_usbctrl_reg_t usbctrl; // [366:359]
-    usbdev_hw2reg_usbstat_reg_t usbstat; // [358:329]
-    usbdev_hw2reg_rxfifo_reg_t rxfifo; // [328:312]
-    usbdev_hw2reg_rxenable_out_mreg_t [11:0] rxenable_out; // [311:288]
+    usbdev_hw2reg_intr_state_reg_t intr_state; // [390:355]
+    usbdev_hw2reg_usbctrl_reg_t usbctrl; // [354:347]
+    usbdev_hw2reg_usbstat_reg_t usbstat; // [346:317]
+    usbdev_hw2reg_rxfifo_reg_t rxfifo; // [316:300]
+    usbdev_hw2reg_rxenable_out_reg_t rxenable_out; // [299:288]
     usbdev_hw2reg_in_sent_mreg_t [11:0] in_sent; // [287:264]
     usbdev_hw2reg_out_stall_mreg_t [11:0] out_stall; // [263:240]
     usbdev_hw2reg_in_stall_mreg_t [11:0] in_stall; // [239:216]
@@ -918,6 +926,7 @@ package usbdev_reg_pkg;
   parameter logic [4:0] USBDEV_AVOUTBUFFER_RESVAL = 5'h 0;
   parameter logic [4:0] USBDEV_AVSETUPBUFFER_RESVAL = 5'h 0;
   parameter logic [23:0] USBDEV_RXFIFO_RESVAL = 24'h 0;
+  parameter logic [27:0] USBDEV_RXENABLE_OUT_RESVAL = 28'h 0;
   parameter logic [27:0] USBDEV_OUT_DATA_TOGGLE_RESVAL = 28'h 0;
   parameter logic [27:0] USBDEV_IN_DATA_TOGGLE_RESVAL = 28'h 0;
   parameter logic [16:0] USBDEV_PHY_PINS_SENSE_RESVAL = 17'h 0;
@@ -1017,7 +1026,7 @@ package usbdev_reg_pkg;
     4'b 0001, // index[ 9] USBDEV_AVSETUPBUFFER
     4'b 0111, // index[10] USBDEV_RXFIFO
     4'b 0011, // index[11] USBDEV_RXENABLE_SETUP
-    4'b 0011, // index[12] USBDEV_RXENABLE_OUT
+    4'b 1111, // index[12] USBDEV_RXENABLE_OUT
     4'b 0011, // index[13] USBDEV_SET_NAK_OUT
     4'b 0011, // index[14] USBDEV_IN_SENT
     4'b 0011, // index[15] USBDEV_OUT_STALL
diff --git a/hw/ip/usbdev/rtl/usbdev_reg_top.sv b/hw/ip/usbdev/rtl/usbdev_reg_top.sv
index fc136f0e0f893..176703fca3809 100644
--- a/hw/ip/usbdev/rtl/usbdev_reg_top.sv
+++ b/hw/ip/usbdev/rtl/usbdev_reg_top.sv
@@ -363,31 +363,11 @@ module usbdev_reg_top (
   logic rxenable_setup_setup_10_wd;
   logic rxenable_setup_setup_11_qs;
   logic rxenable_setup_setup_11_wd;
+  logic rxenable_out_re;
   logic rxenable_out_we;
-  logic rxenable_out_out_0_qs;
-  logic rxenable_out_out_0_wd;
-  logic rxenable_out_out_1_qs;
-  logic rxenable_out_out_1_wd;
-  logic rxenable_out_out_2_qs;
-  logic rxenable_out_out_2_wd;
-  logic rxenable_out_out_3_qs;
-  logic rxenable_out_out_3_wd;
-  logic rxenable_out_out_4_qs;
-  logic rxenable_out_out_4_wd;
-  logic rxenable_out_out_5_qs;
-  logic rxenable_out_out_5_wd;
-  logic rxenable_out_out_6_qs;
-  logic rxenable_out_out_6_wd;
-  logic rxenable_out_out_7_qs;
-  logic rxenable_out_out_7_wd;
-  logic rxenable_out_out_8_qs;
-  logic rxenable_out_out_8_wd;
-  logic rxenable_out_out_9_qs;
-  logic rxenable_out_out_9_wd;
-  logic rxenable_out_out_10_qs;
-  logic rxenable_out_out_10_wd;
-  logic rxenable_out_out_11_qs;
-  logic rxenable_out_out_11_wd;
+  logic [11:0] rxenable_out_out_qs;
+  logic [11:0] rxenable_out_out_wd;
+  logic [11:0] rxenable_out_preserve_wd;
   logic set_nak_out_we;
   logic set_nak_out_enable_0_qs;
   logic set_nak_out_enable_0_wd;
@@ -3486,331 +3466,41 @@ module usbdev_reg_top (
   );
 
 
-  // Subregister 0 of Multireg rxenable_out
-  // R[rxenable_out]: V(False)
-  //   F[out_0]: 0:0
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_0 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_0_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[0].de),
-    .d      (hw2reg.rxenable_out[0].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[0].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_0_qs)
-  );
-
-  //   F[out_1]: 1:1
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_1 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_1_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[1].de),
-    .d      (hw2reg.rxenable_out[1].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[1].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_1_qs)
-  );
-
-  //   F[out_2]: 2:2
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_2 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_2_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[2].de),
-    .d      (hw2reg.rxenable_out[2].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[2].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_2_qs)
-  );
-
-  //   F[out_3]: 3:3
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_3 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_3_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[3].de),
-    .d      (hw2reg.rxenable_out[3].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[3].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_3_qs)
-  );
-
-  //   F[out_4]: 4:4
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_4 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_4_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[4].de),
-    .d      (hw2reg.rxenable_out[4].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[4].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_4_qs)
-  );
-
-  //   F[out_5]: 5:5
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_5 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_5_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[5].de),
-    .d      (hw2reg.rxenable_out[5].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[5].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_5_qs)
-  );
-
-  //   F[out_6]: 6:6
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_6 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_6_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[6].de),
-    .d      (hw2reg.rxenable_out[6].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[6].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_6_qs)
-  );
-
-  //   F[out_7]: 7:7
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_7 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_7_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[7].de),
-    .d      (hw2reg.rxenable_out[7].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[7].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_7_qs)
-  );
-
-  //   F[out_8]: 8:8
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_8 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_8_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[8].de),
-    .d      (hw2reg.rxenable_out[8].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[8].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_8_qs)
-  );
-
-  //   F[out_9]: 9:9
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_9 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
-    .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_9_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[9].de),
-    .d      (hw2reg.rxenable_out[9].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[9].q),
-    .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_9_qs)
-  );
-
-  //   F[out_10]: 10:10
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_10 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
+  // R[rxenable_out]: V(True)
+  logic rxenable_out_qe;
+  logic [1:0] rxenable_out_flds_we;
+  assign rxenable_out_qe = &rxenable_out_flds_we;
+  //   F[out]: 11:0
+  prim_subreg_ext #(
+    .DW    (12)
+  ) u_rxenable_out_out (
+    .re     (rxenable_out_re),
     .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_10_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[10].de),
-    .d      (hw2reg.rxenable_out[10].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[10].q),
+    .wd     (rxenable_out_out_wd),
+    .d      (hw2reg.rxenable_out.out.d),
+    .qre    (),
+    .qe     (rxenable_out_flds_we[0]),
+    .q      (reg2hw.rxenable_out.out.q),
     .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_10_qs)
+    .qs     (rxenable_out_out_qs)
   );
+  assign reg2hw.rxenable_out.out.qe = rxenable_out_qe;
 
-  //   F[out_11]: 11:11
-  prim_subreg #(
-    .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessRW),
-    .RESVAL  (1'h0),
-    .Mubi    (1'b0)
-  ) u_rxenable_out_out_11 (
-    .clk_i   (clk_i),
-    .rst_ni  (rst_ni),
-
-    // from register interface
+  //   F[preserve]: 27:16
+  prim_subreg_ext #(
+    .DW    (12)
+  ) u_rxenable_out_preserve (
+    .re     (1'b0),
     .we     (rxenable_out_we),
-    .wd     (rxenable_out_out_11_wd),
-
-    // from internal hardware
-    .de     (hw2reg.rxenable_out[11].de),
-    .d      (hw2reg.rxenable_out[11].d),
-
-    // to internal hardware
-    .qe     (),
-    .q      (reg2hw.rxenable_out[11].q),
+    .wd     (rxenable_out_preserve_wd),
+    .d      ('0),
+    .qre    (),
+    .qe     (rxenable_out_flds_we[1]),
+    .q      (reg2hw.rxenable_out.preserve.q),
     .ds     (),
-
-    // to register interface (read)
-    .qs     (rxenable_out_out_11_qs)
+    .qs     ()
   );
+  assign reg2hw.rxenable_out.preserve.qe = rxenable_out_qe;
 
 
   // Subregister 0 of Multireg set_nak_out
@@ -8970,31 +8660,12 @@ module usbdev_reg_top (
   assign rxenable_setup_setup_10_wd = reg_wdata[10];
 
   assign rxenable_setup_setup_11_wd = reg_wdata[11];
+  assign rxenable_out_re = addr_hit[12] & reg_re & !reg_error;
   assign rxenable_out_we = addr_hit[12] & reg_we & !reg_error;
 
-  assign rxenable_out_out_0_wd = reg_wdata[0];
-
-  assign rxenable_out_out_1_wd = reg_wdata[1];
-
-  assign rxenable_out_out_2_wd = reg_wdata[2];
-
-  assign rxenable_out_out_3_wd = reg_wdata[3];
-
-  assign rxenable_out_out_4_wd = reg_wdata[4];
-
-  assign rxenable_out_out_5_wd = reg_wdata[5];
-
-  assign rxenable_out_out_6_wd = reg_wdata[6];
-
-  assign rxenable_out_out_7_wd = reg_wdata[7];
-
-  assign rxenable_out_out_8_wd = reg_wdata[8];
-
-  assign rxenable_out_out_9_wd = reg_wdata[9];
-
-  assign rxenable_out_out_10_wd = reg_wdata[10];
+  assign rxenable_out_out_wd = reg_wdata[11:0];
 
-  assign rxenable_out_out_11_wd = reg_wdata[11];
+  assign rxenable_out_preserve_wd = reg_wdata[27:16];
   assign set_nak_out_we = addr_hit[13] & reg_we & !reg_error;
 
   assign set_nak_out_enable_0_wd = reg_wdata[0];
@@ -9575,18 +9246,8 @@ module usbdev_reg_top (
       end
 
       addr_hit[12]: begin
-        reg_rdata_next[0] = rxenable_out_out_0_qs;
-        reg_rdata_next[1] = rxenable_out_out_1_qs;
-        reg_rdata_next[2] = rxenable_out_out_2_qs;
-        reg_rdata_next[3] = rxenable_out_out_3_qs;
-        reg_rdata_next[4] = rxenable_out_out_4_qs;
-        reg_rdata_next[5] = rxenable_out_out_5_qs;
-        reg_rdata_next[6] = rxenable_out_out_6_qs;
-        reg_rdata_next[7] = rxenable_out_out_7_qs;
-        reg_rdata_next[8] = rxenable_out_out_8_qs;
-        reg_rdata_next[9] = rxenable_out_out_9_qs;
-        reg_rdata_next[10] = rxenable_out_out_10_qs;
-        reg_rdata_next[11] = rxenable_out_out_11_qs;
+        reg_rdata_next[11:0] = rxenable_out_out_qs;
+        reg_rdata_next[27:16] = '0;
       end
 
       addr_hit[13]: begin
diff --git a/sw/device/lib/dif/dif_usbdev.c b/sw/device/lib/dif/dif_usbdev.c
index 7e46e358b5fbc..f5871c03e5a16 100644
--- a/sw/device/lib/dif/dif_usbdev.c
+++ b/sw/device/lib/dif/dif_usbdev.c
@@ -309,8 +309,36 @@ dif_result_t dif_usbdev_endpoint_setup_enable(const dif_usbdev_t *usbdev,
 dif_result_t dif_usbdev_endpoint_out_enable(const dif_usbdev_t *usbdev,
                                             uint8_t endpoint,
                                             dif_toggle_t new_state) {
-  return endpoint_functionality_enable(usbdev, USBDEV_RXENABLE_OUT_REG_OFFSET,
-                                       endpoint, new_state);
+  if (usbdev == NULL || !is_valid_endpoint(endpoint) ||
+      !dif_is_valid_toggle(new_state)) {
+    return kDifBadArg;
+  }
+
+  // For compatibility with earlier hardware, we must read back the state of the
+  // other OUT enables because they will _all_ be updated by any write.
+  uint32_t reg_val =
+      mmio_region_read32(usbdev->base_addr, USBDEV_RXENABLE_OUT_REG_OFFSET);
+
+  reg_val = bitfield_bit32_write(reg_val, kEndpointHwInfos[endpoint].bit_index,
+                                 dif_toggle_to_bool(new_state));
+
+  // More recent hardware supports conditional updating of the OUT enables.
+  //
+  // Update only the specified endpoint by setting 'preserve' for all other OUT
+  // endpoints. This avoids a race between firmware and the USB device in the
+  // event of `set_nak_out` functionality being used.
+  bitfield_field32_t preserve_field = {
+      .mask = USBDEV_RXENABLE_OUT_PRESERVE_MASK,
+      .index = USBDEV_RXENABLE_OUT_PRESERVE_OFFSET};
+
+  uint32_t preserved_endpoints = USBDEV_RXENABLE_OUT_PRESERVE_MASK &
+                                 ~(1u << kEndpointHwInfos[endpoint].bit_index);
+
+  reg_val =
+      bitfield_field32_write(reg_val, preserve_field, preserved_endpoints);
+  mmio_region_write32(usbdev->base_addr, USBDEV_RXENABLE_OUT_REG_OFFSET,
+                      reg_val);
+  return kDifOk;
 }
 
 dif_result_t dif_usbdev_endpoint_set_nak_out_enable(const dif_usbdev_t *usbdev,

PATCH_EOF
