#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/hmac/dv/env/hmac_scoreboard.sv b/hw/ip/hmac/dv/env/hmac_scoreboard.sv
index a819661f648d4..de35a2a868f16 100644
--- a/hw/ip/hmac/dv/env/hmac_scoreboard.sv
+++ b/hw/ip/hmac/dv/env/hmac_scoreboard.sv
@@ -15,7 +15,6 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
   bit [TL_DW-1:0] key[NUM_KEYS];
   bit [TL_DW-1:0] exp_digest[NUM_DIGESTS];
   bit [3:0]       digest_size, previous_digest_size, expected_digest_size;
-  bit             previous_digest_swap, expected_digest_swap;
   bit [5:0]       key_length;
   bit             invalid_cfg;
   event           sample_cfg;
@@ -60,10 +59,10 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
     if (write && channel == AddrChannel) begin
       // push the msg into msg_fifo
       if ((item.a_addr & addr_mask) inside {[HMAC_MSG_FIFO_BASE : HMAC_MSG_FIFO_LAST_ADDR]}) begin
-        if (!hmac_start) begin
-          update_err_intr_code(SwPushMsgWhenDisallowed);
-        end else if (!sha_en) begin
+        if (!sha_en) begin
           update_err_intr_code(SwHashStartWhenShaDisabled);
+        end else if (!hmac_start) begin
+          update_err_intr_code(SwPushMsgWhenDisallowed);
         end else if (hmac_start && !cfg.under_reset) begin
           bit [7:0] bytes[4];
           bit [7:0] msg[$];
@@ -111,21 +110,18 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
                 `uvm_info(`gfn, $sformatf("invalid config at starting: %1b", invalid_cfg), UVM_LOW)
 
                 if (invalid_cfg) begin
-                  // TODO: check if we need to update_err_intro_code and block hmac_start here
+                  update_err_intr_code(SwInvalidConfig);
                 end else begin
                   check_idle_o(1'b0);
                   msg_q.delete(); // make sure next transaction won't include this msg_q
                   update_wr_msg_length(0);
-                  // update digest size and swap to the new one only at the start signal
+                  // update digest size to the new one only at the start signal
                   previous_digest_size = ral.cfg.digest_size.get_mirrored_value();
-                  previous_digest_swap = ral.cfg.digest_swap.get_mirrored_value();
-
                   `uvm_info(`gfn, $sformatf(
-                            "setting previous digest and digest swap: %4b",
-                            previous_digest_size), UVM_HIGH)
+                            "setting previous digest: %4b", previous_digest_size), UVM_LOW)
                 end
               end
-            end else if (item.a_data[HashStart] == 1) begin
+            end else if (item.a_data[HashStart]) begin
               if (!sha_en) begin
                 update_err_intr_code(SwHashStartWhenShaDisabled);
               end else begin
@@ -200,7 +196,7 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
             // When predicting a new value of the DIGEST registers due to a write, also update
             // `exp_digest` with the prediction.
             int digest_idx = get_digest_index(csr_name);
-            if (ral.cfg.digest_swap.get_mirrored_value() == 1'b1) begin
+            if (ral.cfg.digest_swap.get_mirrored_value()) begin
               exp_digest[digest_idx] = {<<8{`gmv(csr)}};
             end else begin
               exp_digest[digest_idx] = `gmv(csr);
@@ -259,7 +255,7 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
               intr = intr.next;
             end while (intr != intr.first);
           end
-          if (item.d_data[HmacDone] == 1) begin
+          if (item.d_data[HmacDone]) begin
             // here check DUT should only trigger hmac_done when sha is enabled, and
             // previously triggered hash_process.
             // future throughput test should check the accurate cycles
@@ -270,8 +266,6 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
             flush();
           end
           if (hmac_start && invalid_cfg) begin // hmac has been triggered and config is invalid
-            void'(ral.intr_state.hmac_err.predict(.value(1),    .kind(UVM_PREDICT_READ)));
-            void'(ral.err_code.predict(.value(SwInvalidConfig), .kind(UVM_PREDICT_READ)));
             hmac_start = 0;
             flush();
           end
@@ -284,18 +278,17 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
         "digest_14", "digest_15": begin
           int digest_idx = get_digest_index(csr_name);
           // By default, the hardware outputs little-endian data for each digest (32 bits). But DPI
-          // functions expect output to be big-endian. Thus we should flip the expected value if
-          // digest_swap is zero.
+          // functions/test vectors from specs expect output to be big-endian.
+          // Therefore we should flip the expected value if digest_swap is zero.
           bit [TL_DW-1:0] real_digest_val;
 
           // Read and check DIGEST while HMAC is enabled/disabled
           if (cfg.en_cov) cov.rd_digest_during_hmac_en_cg.sample(`gmv(ral.cfg.hmac_en));
 
-          expected_digest_swap = ral.cfg.digest_swap.get_mirrored_value();
-
-          if (expected_digest_swap == 1'b0) begin
-            // this only swaps the 32-bit word, but not the full 64-bit digest word for the
-            // extended digest sizes, have to swap checks at the bottom
+          if (!ral.cfg.digest_swap.get_mirrored_value()) begin
+            // digest_swap is set to true to match spec vectors/expected digest word (big-endian)
+            // when digest swap is not true, then we need to swap the digest word
+            // to be able to compare it with the expected digest word (big-endian)
             real_digest_val = {<<8{item.d_data}};
           end else begin
             real_digest_val = item.d_data;
@@ -318,58 +311,18 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
           // If wipe_secret is triggered, ensure the predicted value does not match the read out
           // digest and update the predicted value with the read out value.
           if (cfg.wipe_secret_triggered) begin
-            if (expected_digest_size == SHA2_256) begin
-              `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx]);
-              `uvm_info(`gfn, $sformatf("updating digest to read value after wiping 0x%0h",
-                        exp_digest[digest_idx]), UVM_HIGH)
-              // Update new digest data to the exp_digest variable.
-              exp_digest[digest_idx] = real_digest_val;
-            end else if (expected_digest_size == SHA2_384 || expected_digest_size == SHA2_512) begin
-              if (expected_digest_swap == 1'b0) begin
-                if (digest_idx % 2) begin
-                  `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx-1])
-                  // Update new digest data to the exp_digest variable.
-                  `uvm_info(`gfn, $sformatf("updating digest to read value after wiping 0x%0h",
-                            exp_digest[digest_idx-1]), UVM_HIGH)
-                  exp_digest[digest_idx-1] = real_digest_val;
-                end else begin
-                  `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx+1])
-                  // Update new digest data to the exp_digest variable.
-                  `uvm_info(`gfn, $sformatf("updating digest to read value after wiping 0x%0h",
-                             exp_digest[digest_idx+1]), UVM_HIGH)
-                  exp_digest[digest_idx+1] = real_digest_val;
-                end
-              end else begin
-                `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx]);
-                // Update new digest data to the exp_digest variable.
-                `uvm_info(`gfn, $sformatf("Updating digest to read value after wiping 0x%0h",
-                           exp_digest[digest_idx]), UVM_HIGH)
-                exp_digest[digest_idx] = real_digest_val;
-              end
-            end
-          end else begin // if !cfg.wipe_secret_triggered
-            `uvm_info(`gfn, $sformatf("comparing digests with predicted"), UVM_LOW)
-            `uvm_info(`gfn, $sformatf("expected digest[%0d] 0x%0h",
-                      digest_idx, exp_digest[digest_idx]), UVM_HIGH)
-            if (expected_digest_size == SHA2_256) begin
-              // only check till digest_idx = 7.
-              // Digests 8-15 are irrelevant for this digest size.
-              if (digest_idx < 8) begin
-                `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx])
-              end
-            end else if (((expected_digest_size == SHA2_384) && (digest_idx < 11)) ||
-                           expected_digest_size == SHA2_512) begin
-              // for SHA-2 384, only check till digest_idx = 11.
-              // Digests 12-15 are irrelevant/truncated for this digest size.
-              if (expected_digest_swap == 1'b0) begin
-                if (digest_idx % 2) begin // odd index then compare with smaller index
-                  `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx-1])
-                end else begin
-                  `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx+1])
-                end
-              end else begin
-                `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx])
-              end
+            `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx])
+            `uvm_info(`gfn, $sformatf("updating digest to read value after wiping 0x%0h",
+                       exp_digest[digest_idx]), UVM_HIGH)
+            // update new digest data to the exp_digest variable.
+            exp_digest[digest_idx] = real_digest_val;
+          end else begin // !cfg.wipe_secret_triggered
+            // only check till digest_idx = 7 for SHA-2 256 and till digest_idx = 11 for SHA-2 384
+            // Remaining digest values are irrelevant or truncated for these digest sizes.
+            if (((expected_digest_size == SHA2_256) && (digest_idx < 8))  ||
+                ((expected_digest_size == SHA2_384) && (digest_idx < 11)) ||
+                  expected_digest_size == SHA2_512) begin
+              `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx])
             end
           end
           return;
@@ -504,7 +457,6 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
     fork
       begin : process_hmac_key_pad
         forever begin
-          `uvm_info(`gfn, $sformatf("cfg.under_reset %0b", cfg.under_reset), UVM_LOW)
           wait(!cfg.under_reset);
           // delay 1ps to make sure all variables are being reset, before moving to the next
           // forever loop
@@ -519,6 +471,7 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
                 key_processed = 1;
               end
               while (1) begin
+                // TODO: check if we need the error checking here - might not be necessary
                 // break if hmac is done or if invalid config error is triggered
                 if (ral.intr_state.hmac_done.get_mirrored_value() == 1 ||
                    (ral.intr_state.hmac_err.get_mirrored_value()  == 1 &&
@@ -653,20 +606,21 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
   endfunction
 
   virtual task update_err_intr_code(err_code_e err_code_val);
-    // if (!ral.intr_state.hmac_err.get_mirrored_value()) begin
-    while (ral.intr_state.is_busy()) begin
-      // using cfg.clk_rst_vif.wait_clks(1) instead was still resulting in race conditions with
-      // the incrementing of hmac_rd_cnt and hmac_wr_cnt and a desynchronization
-      #1ps;
-    end
-    void'(ral.intr_state.hmac_err.predict(.value(1), .kind(UVM_PREDICT_DIRECT)));
+    if (!ral.intr_state.hmac_err.get_mirrored_value()) begin
+      while (ral.intr_state.is_busy()) begin
+        // using cfg.clk_rst_vif.wait_clks(1) instead was still resulting in race conditions with
+        // the incrementing of hmac_rd_cnt and hmac_wr_cnt and a desynchronization
+        #1ps;
+      end
+      void'(ral.intr_state.hmac_err.predict(.value(1), .kind(UVM_PREDICT_DIRECT)));
 
-    while (ral.err_code.is_busy()) begin
-      // using cfg.clk_rst_vif.wait_clks(1) instead was still resulting in race conditions with
-      // the incrementing of hmac_rd_cnt and hmac_wr_cnt and a desynchronization
-      #1ps;
+      while (ral.err_code.is_busy()) begin
+        // using cfg.clk_rst_vif.wait_clks(1) instead was still resulting in race conditions with
+        // the incrementing of hmac_rd_cnt and hmac_wr_cnt and a desynchronization
+        #1ps;
+      end
+      void'(ral.err_code.predict(.value(err_code_val), .kind(UVM_PREDICT_DIRECT)));
     end
-    void'(ral.err_code.predict(.value(err_code_val), .kind(UVM_PREDICT_DIRECT)));
   endtask
 
   virtual function void check_idle_o(bit val);
diff --git a/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv b/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv
index 1baf06d8987dc..d6c53224176ba 100644
--- a/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv
+++ b/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv
@@ -13,6 +13,11 @@ class hmac_base_vseq extends cip_base_vseq #(.CFG_T               (hmac_env_cfg)
   bit do_back_pressure = 1'b0;
   bit do_burst_wr      = 1'b0;
 
+  bit       invalid_cfg;
+  bit [5:0] cast_key_length;
+  bit [3:0] cast_digest_size;
+
+
   rand bit [TL_AW-1:0]    wr_addr;
   rand bit [TL_DBW-1:0]   wr_mask;
   rand bit                wr_config_during_hash;
@@ -101,6 +106,21 @@ class hmac_base_vseq extends cip_base_vseq #(.CFG_T               (hmac_env_cfg)
     ral.cfg.key_length.set(key_length);
     csr_update(.csr(ral.cfg));
 
+    // read digest size and key length after casting from CSRs and update mirrored values
+    csr_rd_digest_size(cast_digest_size);
+    csr_rd_key_length(cast_key_length);
+
+    // indicate if config is invalid and would block triggering the hash to start
+    if ((cast_digest_size == SHA2_None) ||
+        ((cast_key_length == Key_None) && hmac_en) ||
+        ((cast_digest_size == SHA2_256) && (cast_key_length == Key_1024) && hmac_en)) begin
+      invalid_cfg = 1;
+    end else begin
+      invalid_cfg = 0;
+    end
+
+    `uvm_info(`gfn, $sformatf("invalid config: %1b", invalid_cfg), UVM_LOW)
+
     // enable interrupts
     interrupts = (intr_hmac_err_en << HmacErr) | (intr_hmac_done_en << HmacDone) |
                  (intr_fifo_empty_en << HmacMsgFifoEmpty);
@@ -135,31 +155,30 @@ class hmac_base_vseq extends cip_base_vseq #(.CFG_T               (hmac_env_cfg)
 
   // start hash computations
   virtual task trigger_hash();
-    csr_wr(.ptr(ral.cmd), .value(1'b1 << HashStart));
-    // If SHA is not enabled, check that an error is signaled.
     `uvm_info(`gfn, "triggering hash to start", UVM_LOW)
-    if (!ral.cfg.sha_en.get_mirrored_value()) check_error_code();
+    csr_wr(.ptr(ral.cmd), .value(1'b1 << HashStart));
+    // If incorrectly configured or SHA is not enabled, check that an error is signaled.
+    if (invalid_cfg || !ral.cfg.sha_en.get_mirrored_value()) check_error_code();
   endtask
 
   // continue hash computations
   virtual task trigger_hash_continue();
-    csr_wr(.ptr(ral.cmd), .value(1'b1 << HashContinue));
     `uvm_info(`gfn, "triggering hash to continue", UVM_LOW)
+    csr_wr(.ptr(ral.cmd), .value(1'b1 << HashContinue));
     // If SHA is not enabled, check that an error is signaled.
     if (!ral.cfg.sha_en.get_mirrored_value()) check_error_code();
   endtask
 
   // stop hash computations
   virtual task trigger_hash_stop();
-    csr_wr(.ptr(ral.cmd), .value(1'b1 << HashStop));
     `uvm_info(`gfn, "triggering hash to stop", UVM_LOW)
+    csr_wr(.ptr(ral.cmd), .value(1'b1 << HashStop));
   endtask
 
   // trigger calculation of digest at the end of a message
   virtual task trigger_process();
-    // read digest size and key length and update their mirrored values
+    `uvm_info(`gfn, "triggering hash to process", UVM_LOW)
     csr_wr(.ptr(ral.cmd), .value(1'b1 << HashProcess));
-   `uvm_info(`gfn, "triggering hash to process", UVM_LOW)
     cfg.hash_process_triggered = 1;
   endtask
 
@@ -379,6 +398,7 @@ class hmac_base_vseq extends cip_base_vseq #(.CFG_T               (hmac_env_cfg)
       csr_wr(.ptr(ral.intr_state), .value(error_code));
     end
     csr_rd(ral.err_code, error_code);
+    `uvm_info(`gfn, $sformatf("Error code: 0x%0h", error_code), UVM_HIGH)
   endtask
 
   // TODO: extend to check for SHA-2 384 and 512 once the hmac_test_vectors_sha_vseq test is
diff --git a/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv b/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv
index cb05aab8dc99e..1d2bc8ad36ef1 100644
--- a/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv
+++ b/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv
@@ -16,9 +16,6 @@ class hmac_smoke_vseq extends hmac_base_vseq;
   rand bit               do_hash_start;
   rand bit               re_enable_sha;
   rand wipe_secret_req_e do_wipe_secret;
-  bit                    invalid_cfg;
-  bit [5:0]              cast_key_length;
-  bit [3:0]              cast_digest_size;
 
   constraint num_trans_c {
     num_trans inside {[1:50]};
@@ -88,21 +85,6 @@ class hmac_smoke_vseq extends hmac_base_vseq;
                 .intr_fifo_empty_en(intr_fifo_empty_en),
                 .intr_hmac_done_en(intr_hmac_done_en), .intr_hmac_err_en(intr_hmac_err_en));
 
-      // read digest size and key length after casting from CSRs and update mirrored values
-      csr_rd_digest_size(cast_digest_size);
-      csr_rd_key_length(cast_key_length);
-
-      // indicate if config is invalid and would block triggering the hash to start
-      if ((cast_digest_size == SHA2_None) ||
-          ((cast_key_length == Key_None) && hmac_en) ||
-          ((cast_digest_size == SHA2_256) && (cast_key_length == Key_1024) && hmac_en)) begin
-        invalid_cfg = 1;
-      end else begin
-        invalid_cfg = 0;
-      end
-
-      `uvm_info(`gfn, $sformatf("invalid config: %1b", invalid_cfg), UVM_LOW)
-
       // can randomly read previous digest
       if (i != 1 && $urandom_range(0, 1)) rd_digest();
 
@@ -133,18 +115,10 @@ class hmac_smoke_vseq extends hmac_base_vseq;
         fork
           begin
             if (do_hash_start) trigger_hash();
-            if (invalid_cfg & do_hash_start) begin // error would only be signalled when started
-              // wait for interrupt to assert, check status and clear it
-              if (intr_hmac_err_en) begin
-                `DV_WAIT(cfg.intr_vif.pins[HmacErr] === 1'b1)
-              end else begin
-                csr_spinwait(.ptr(ral.intr_state.hmac_err), .exp_data(1'b1));
-              end
-              check_error_code();
-            end
             if (do_burst_wr) burst_wr_msg(msg, burst_wr_length);
             else             wr_msg(msg);
           end
+
           begin
             if (do_wipe_secret == WipeSecretBeforeProcess) begin
               `uvm_info(`gfn, $sformatf("wiping before process"), UVM_HIGH)
@@ -152,11 +126,11 @@ class hmac_smoke_vseq extends hmac_base_vseq;
               wipe_secrets();
             end
           end
-          csr_rd(.ptr(ral.intr_state), .value(intr_state_val));
-          csr_wr(.ptr(ral.intr_state), .value(intr_state_val));
         join
 
-        if (!sha_en) begin
+        if (invalid_cfg) begin
+          continue; // discard current transaction
+        end else if (!sha_en) begin
           if (re_enable_sha) begin // restream in the message
             sha_enable();
             if (do_hash_start) trigger_hash();
diff --git a/hw/ip/hmac/rtl/hmac.sv b/hw/ip/hmac/rtl/hmac.sv
index dd5ff77a70590..6f41fbdf4a4d8 100644
--- a/hw/ip/hmac/rtl/hmac.sv
+++ b/hw/ip/hmac/rtl/hmac.sv
@@ -114,7 +114,6 @@ module hmac
 
   sha_word64_t [7:0] digest, digest_sw;
   logic [7:0]        digest_sw_we;
-  sha_word64_t       inter_digest;
 
   digest_mode_e digest_size, digest_size_supplied;
   // this is the digest size captured into HMAC when it gets started
@@ -224,44 +223,49 @@ module hmac
 
   // Retain the previous digest in CSRs until HMAC is actually started with a valid configuration
   always_comb begin : assign_digest_reg
-    for (int i = 0; i < 16; i++) begin
-      // default
-      if (i < 8) begin
+    // default
+    // digest SW -> HW
+    digest_sw     = '0;
+    digest_sw_we  = '0;
+    // digest HW -> SW
+    hw2reg.digest = '0;
+
+    for (int i = 0; i < 8; i++) begin
+      // digest SW -> HW (depends on digest size configured even before starting/enabling)
+      // capturing the intermediate digests written by SW when restoring context into the SHA-2
+      // engine before it is started
+      if (digest_size == SHA2_256) begin
+        // digest SW -> HW
+        digest_sw[i][31:0] = conv_endian32(reg2hw.digest[i].q, digest_swap);
+        digest_sw_we[i]    = reg2hw.digest[i].qe;
+      end else if ((digest_size == SHA2_384) || (digest_size == SHA2_512)) begin
         // digest SW -> HW
-        digest_sw[i]    = '0;
-        digest_sw_we[i] = '0;
+        digest_sw[i][63:32]    = reg2hw.digest[2*i].qe ?
+                                 conv_endian32(reg2hw.digest[2*i].q, digest_swap) :
+                                 digest[i][63:32];
+        digest_sw[i][31:0]     = reg2hw.digest[2*i+1].qe ?
+                                 conv_endian32(reg2hw.digest[2*i+1].q, digest_swap) :
+                                 digest[i][31:0];
+        digest_sw_we[i]        = reg2hw.digest[2*i].qe | reg2hw.digest[2*i+1].qe;
       end
-      // digest HW -> SW
-      hw2reg.digest[i].d = '0;
 
+      // digest HW -> SW (depends on configuration that has been started)
       if (digest_size_started_q == SHA2_256) begin
-        if (i < 8) begin
-          // digest HW -> SW
-          hw2reg.digest[i].d = conv_endian32(digest[i][31:0], digest_swap);
-          // digest SW -> HW
-          digest_sw[i]       = {32'h0, conv_endian32(reg2hw.digest[i].q, digest_swap)};
-          digest_sw_we[i]    = reg2hw.digest[i].qe;
-        end else begin
-          // replicate digest[0..7] into digest[8..15]. Digest[8...15] are irrelevant for SHA2_256,
-          // but this ensures all digest CSRs are wiped out with random value (at wipe_secret)
-          // across different configurations.
-          hw2reg.digest[i].d = conv_endian32(digest[i%8][31:0], digest_swap);
-        end
+        hw2reg.digest[i].d   = conv_endian32(digest[i][31:0], digest_swap);
+        // replicate digest[0..7] into digest[8..15]. Digest[8...15] are irrelevant for SHA2_256,
+        // but this ensures all digest CSRs are wiped out with random value (at wipe_secret)
+        // across different configurations.
+        hw2reg.digest[i+8].d = conv_endian32(digest[i][31:0], digest_swap);
       end else if ((digest_size_started_q == SHA2_384) || (digest_size_started_q == SHA2_512)) begin
-        if (i % 2 == 0 && i < 15) begin // even index
-          // digest HW -> SW
-          inter_digest       = conv_endian64(digest[i/2], digest_swap);
-          hw2reg.digest[i].d = inter_digest[31:0];
-          // digest SW -> HW
-          digest_sw[i/2]    = conv_endian64({reg2hw.digest[i+1].q,reg2hw.digest[i].q}, digest_swap);
-          digest_sw_we[i/2] = reg2hw.digest[i].qe | reg2hw.digest[i+1].qe;
-        end else begin  // odd index
-          inter_digest       = conv_endian64(digest[i/2], digest_swap);
-          hw2reg.digest[i].d = inter_digest[63:32];
-          // digest SW -> HW
-          digest_sw[i/2]    = conv_endian64({reg2hw.digest[i].q,reg2hw.digest[i-1].q}, digest_swap);
-          digest_sw_we[i/2] = reg2hw.digest[i].qe | reg2hw.digest[i-1].qe;
-        end
+        // digest HW -> SW
+        // digest swap only within each 32-bit word of the 64-bit digest word, not digest swap
+        // on the entire 64-bit digest word
+        hw2reg.digest[2*i].d   = conv_endian32(digest[i][63:32], digest_swap);
+        hw2reg.digest[2*i+1].d = conv_endian32(digest[i][31:0], digest_swap);
+      end else begin // for SHA2_None
+        // to ensure secret wiping is always passed to digest CSRs
+        hw2reg.digest[i].d   = conv_endian32(digest[i][31:0], digest_swap);
+        hw2reg.digest[i+8].d = conv_endian32(digest[i][31:0], digest_swap);
       end
     end
   end
@@ -780,8 +784,8 @@ module hmac
                            ((key_length == Key_None) && hmac_en) |
                            ((key_length == Key_1024) && (digest_size == SHA2_256) && hmac_en));
 
-  // invalid_config at reg_hash_start will signal an error to the SW
-  assign invalid_config_atstart = reg_hash_start & invalid_config;
+  // invalid_config at reg_hash_start or reg_hash_continue will signal an error to the SW
+  assign invalid_config_atstart = (reg_hash_start || reg_hash_continue) & invalid_config;
 
   always_comb begin
     update_seckey_inprocess = 1'b0;
@@ -806,13 +810,14 @@ module hmac
 
   always_comb begin
     err_code = NoError;
-    unique case (1'b1)
-      hash_start_sha_disabled: begin
-        err_code = SwHashStartWhenShaDisabled;
+    priority case (1'b1)
+      // SwInvalidConfig has the highest priority: SW configures HMAC incorrectly
+      invalid_config_atstart: begin
+        err_code = SwInvalidConfig;
       end
 
-      update_seckey_inprocess: begin
-        err_code = SwUpdateSecretKeyInProcess;
+      hash_start_sha_disabled: begin
+        err_code = SwHashStartWhenShaDisabled;
       end
 
       hash_start_active: begin
@@ -823,8 +828,8 @@ module hmac
         err_code = SwPushMsgWhenDisallowed;
       end
 
-      invalid_config_atstart: begin
-        err_code = SwInvalidConfig;
+      update_seckey_inprocess: begin
+        err_code = SwUpdateSecretKeyInProcess;
       end
 
       default: begin

PATCH_EOF
