#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/csrng/data/csrng.hjson b/hw/ip/csrng/data/csrng.hjson
index 2009b9713ff9c..bd66137cb9913 100644
--- a/hw/ip/csrng/data/csrng.hjson
+++ b/hw/ip/csrng/data/csrng.hjson
@@ -91,6 +91,10 @@
       name:    "cs_aes_halt"
       act:     "rsp"
       package: "entropy_src_pkg"
+      desc:    '''
+               Coordinate activity between CSRNG's AES and Entropy Source's SHA3.
+               When CSRNG gets a request and its AES is not active, it acknowledges and until the request has dropped neither runs its AES nor drops the acknowledge.
+               '''
     }
     { struct:  "mubi8"
       type:    "uni"
diff --git a/hw/ip/csrng/dv/env/csrng_env.sv b/hw/ip/csrng/dv/env/csrng_env.sv
index 105415d1463a0..96b38b254c453 100644
--- a/hw/ip/csrng/dv/env/csrng_env.sv
+++ b/hw/ip/csrng/dv/env/csrng_env.sv
@@ -35,9 +35,10 @@ class csrng_env extends cip_base_env #(
                        ::type_id::create("m_aes_halt_agent", this);
     uvm_config_db#(push_pull_agent_cfg#(.HostDataWidth(1)))
         ::set(this, "m_aes_halt_agent*", "cfg", cfg.m_aes_halt_agent_cfg);
-    cfg.m_aes_halt_agent_cfg.agent_type = push_pull_agent_pkg::PullAgent;
-    cfg.m_aes_halt_agent_cfg.if_mode    = dv_utils_pkg::Host;
-    cfg.m_aes_halt_agent_cfg.en_cov     = cfg.en_cov;
+    cfg.m_aes_halt_agent_cfg.agent_type          = push_pull_agent_pkg::PullAgent;
+    cfg.m_aes_halt_agent_cfg.if_mode             = dv_utils_pkg::Host;
+    cfg.m_aes_halt_agent_cfg.pull_handshake_type = push_pull_agent_pkg::FourPhase;
+    cfg.m_aes_halt_agent_cfg.en_cov              = cfg.en_cov;
 
     for (int i = 0; i < NUM_HW_APPS; i++) begin
       string edn_agent_name = $sformatf("m_edn_agent[%0d]", i);
diff --git a/hw/ip/csrng/rtl/csrng_core.sv b/hw/ip/csrng/rtl/csrng_core.sv
index c3abd9c616982..b3d3273a81136 100644
--- a/hw/ip/csrng/rtl/csrng_core.sv
+++ b/hw/ip/csrng/rtl/csrng_core.sv
@@ -1630,7 +1630,7 @@ module csrng_core import csrng_pkg::*; #(
   // es to cs halt request to reduce power spikes
   assign cs_aes_halt_d =
          (ctr_drbg_upd_es_ack && ctr_drbg_gen_es_ack && block_encrypt_quiet &&
-          cs_aes_halt_i.cs_aes_halt_req && !cs_aes_halt_q);
+          cs_aes_halt_i.cs_aes_halt_req);
 
   assign cs_aes_halt_o.cs_aes_halt_ack = cs_aes_halt_q;
 
@@ -1654,5 +1654,33 @@ module csrng_core import csrng_pkg::*; #(
   assign unused_reg2hw_genbits = (|reg2hw.genbits.q);
   assign unused_int_state_val = (|reg2hw.int_state_val.q);
 
+  //--------------------------------------------
+  // Assertions
+  //--------------------------------------------
+`ifdef INC_ASSERT
+  // Track activity of AES.
+  logic aes_active_d, aes_active_q;
+  assign aes_active_d =
+      (u_csrng_block_encrypt.u_aes_cipher_core.in_valid_i == aes_pkg::SP2V_HIGH &&
+       u_csrng_block_encrypt.u_aes_cipher_core.in_ready_o == aes_pkg::SP2V_HIGH)  ? 1'b1 : // set
+      (u_csrng_block_encrypt.u_aes_cipher_core.out_valid_o == aes_pkg::SP2V_HIGH &&
+       u_csrng_block_encrypt.u_aes_cipher_core.out_ready_i == aes_pkg::SP2V_HIGH) ? 1'b0 : // clear
+      aes_active_q;                                                                        // keep
+
+  // Track state of AES Halt req/ack with entropy_src.
+  logic cs_aes_halt_active;
+  assign cs_aes_halt_active = cs_aes_halt_i.cs_aes_halt_req & cs_aes_halt_o.cs_aes_halt_ack;
+
+  // Assert that when AES Halt is active, AES is not active.
+  `ASSERT(AesNotActiveWhileCsAesHaltActive_A, cs_aes_halt_active |-> !aes_active_d)
+
+  always_ff @(posedge clk_i, negedge rst_ni) begin
+    if (!rst_ni) begin
+      aes_active_q <= '0;
+    end else begin
+      aes_active_q <= aes_active_d;
+    end
+  end
+`endif
 
 endmodule // csrng_core
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 2f34507f540fa..ffc14aa67ff21 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -6517,6 +6517,11 @@
         }
         {
           name: cs_aes_halt
+          desc:
+            '''
+            Coordinate activity between CSRNG's AES and Entropy Source's SHA3.
+            When CSRNG gets a request and its AES is not active, it acknowledges and until the request has dropped neither runs its AES nor drops the acknowledge.
+            '''
           struct: cs_aes_halt
           package: entropy_src_pkg
           type: req_rsp
@@ -18620,6 +18625,11 @@
       }
       {
         name: cs_aes_halt
+        desc:
+          '''
+          Coordinate activity between CSRNG's AES and Entropy Source's SHA3.
+          When CSRNG gets a request and its AES is not active, it acknowledges and until the request has dropped neither runs its AES nor drops the acknowledge.
+          '''
         struct: cs_aes_halt
         package: entropy_src_pkg
         type: req_rsp

PATCH_EOF
