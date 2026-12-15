#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/hmac/README.md b/hw/ip/hmac/README.md
index 4b143c39bfecb..6f0b5c37551fe 100644
--- a/hw/ip/hmac/README.md
+++ b/hw/ip/hmac/README.md
@@ -36,7 +36,7 @@ The 1024-bit secret key is written in [`KEY_0`](doc/registers.md#key) to [`KEY_3
 For example, to use a 256-bit secret key, [`CFG.key_length`] should be configured to 0x02 and then only secret key registers [`KEY_0`](doc/registers.md#key) to [`KEY_7`] are read and relevant for the HMAC operation.
 The digest size required is configured in [`CFG.digest_size`].
 The message to authenticate is written to [`MSG_FIFO`](doc/registers.md#msg_fifo) and the HMAC generates a 256/384/512-bit digest value (depending on the digest size configuration provided) which can be read from [`DIGEST_0`](doc/registers.md#digest) to [`DIGEST_7`](doc/registers.md#digest) for SHA-2 256, or from [`DIGEST_0`] to [`DIGEST_12`] for SHA-2 384, or from [`DIGEST_0`] to [`DIGEST_15`] for SHA-2 512.
-The `hash_done` interrupt is raised to report to software that the final digest is available.
+The `hmac_done` interrupt is raised to report to software that the final digest is available.
 
 This module allows software to save and restore the hashing context so that different message streams can be interleaved; please check the [Programmer's Guide](doc/programmers_guide.md#saving-and-restoring-the-context) for more information.
 
diff --git a/hw/ip/hmac/data/hmac.hjson b/hw/ip/hmac/data/hmac.hjson
index beccc37030193..0ea44c34e1eb2 100644
--- a/hw/ip/hmac/data/hmac.hjson
+++ b/hw/ip/hmac/data/hmac.hjson
@@ -195,7 +195,7 @@
           desc: '''SHA-2 enable.
 
                  If 0, the SHA engine will not initiate compression, this is used to stop operation of the SHA-2 engine until configuration has been done.
-                 When the SHA-2 engine is disabled the digest is cleared.'''
+                 When the SHA-2 engine is disabled the digest is cleared, and the digest can be written to from SW which enables restoring context (to support context switching).'''
           tags: [// don't enable hmac and sha data paths - we will do that in functional tests
                  "excl:CsrNonInitTests:CsrExclWrite"]
         }
@@ -440,11 +440,11 @@
 
               If HMAC is disabled, the register shows result of SHA-2 256/384/512.
               Order of the 512-bit digest[511:0] = {DIGEST0, DIGEST1, DIGEST2, ... , DIGEST15}.
-              For SHA-2 256 order of the 256-bit digest[255:0] = {DIGEST0, DIGEST1, DIGEST2, DIGEST3, DIGEST4, DIGEST5, DIGEST6, DIGEST7} and {DIGEST8 - DIGEST15} are all-zero.
-              For SHA-2 384, {DIGEST12-DIGEST15} are truncated and are all-zero.
+              For SHA-2 256 order of the 256-bit digest[255:0] = {DIGEST0, DIGEST1, DIGEST2, DIGEST3, DIGEST4, DIGEST5, DIGEST6, DIGEST7} and {DIGEST8 - DIGEST15} are irrelevant and should not be read out.
+              For SHA-2 384, {DIGEST12-DIGEST15} are truncated; they are irrelevant and should not be read out.
 
               The digest gets cleared when `CFG.sha_en` transitions from 1 to 0.
-              When `CFG.sha_en` is 0, these registers can be written by software.
+              When `CFG.sha_en` is 0, these registers can be written to by software.
               ''',
         count: "NumDigestWords",
         cname: "HMAC",
diff --git a/hw/ip/hmac/doc/programmers_guide.md b/hw/ip/hmac/doc/programmers_guide.md
index 3b3d7ce6f8465..f8f0e8d920764 100644
--- a/hw/ip/hmac/doc/programmers_guide.md
+++ b/hw/ip/hmac/doc/programmers_guide.md
@@ -38,6 +38,9 @@ void hmac_init(unsigned int endianess, unsigned int digest_endian) {
 The following code shows how to send a message to the HMAC, the procedure is the same whether a full HMAC or just a SHA-2 computation is required (choose between them using [`CFG.hmac_en`](registers.md#cfg)).
 In both cases the SHA-2 engine must be enabled using [`CFG.sha_en`](registers.md#cfg) (once all other configuration has been properly set).
 If the message is larger than 512-bit, the software must wait until the FIFO is not full before writing further bits.
+For SHA-2 256, only `DIGEST_0`..`7` should be read out; the redundant digests are irrelevant and would hold irrelevant values.
+For SHA-2 384, only `DIGEST_0`..`11` should be read out, the rest should be truncated out by not being read via SW.
+For SHA-2 512, all `DIGEST_0`..`15` should be read out.
 
 ```c
 void run_hmac(uint32_t *msg, uint32_t msg_len, uint32_t *hash) {
diff --git a/hw/ip/hmac/doc/registers.md b/hw/ip/hmac/doc/registers.md
index aec9b84cbd6a7..69be6eb6e579c 100644
--- a/hw/ip/hmac/doc/registers.md
+++ b/hw/ip/hmac/doc/registers.md
@@ -232,7 +232,7 @@ From a hardware perspective byte swaps are performed on a TL-UL word granularity
 SHA-2 enable.
 
  If 0, the SHA engine will not initiate compression, this is used to stop operation of the SHA-2 engine until configuration has been done.
- When the SHA-2 engine is disabled the digest is cleared.
+ When the SHA-2 engine is disabled the digest is cleared, and the digest can be written to from SW which enables restoring context (to support context switching).
 
 ### CFG . hmac_en
 HMAC datapath enable.
@@ -396,11 +396,11 @@ Digest output.
 
 If HMAC is disabled, the register shows result of SHA-2 256/384/512.
 Order of the 512-bit digest[511:0] = {DIGEST0, DIGEST1, DIGEST2, ... , DIGEST15}.
-For SHA-2 256 order of the 256-bit digest[255:0] = {DIGEST0, DIGEST1, DIGEST2, DIGEST3, DIGEST4, DIGEST5, DIGEST6, DIGEST7} and {DIGEST8 - DIGEST15} are all-zero.
-For SHA-2 384, {DIGEST12-DIGEST15} are truncated and are all-zero.
+For SHA-2 256 order of the 256-bit digest[255:0] = {DIGEST0, DIGEST1, DIGEST2, DIGEST3, DIGEST4, DIGEST5, DIGEST6, DIGEST7} and {DIGEST8 - DIGEST15} are irrelevant and should not be read out.
+For SHA-2 384, {DIGEST12-DIGEST15} are truncated; they are irrelevant and should not be read out.
 
 The digest gets cleared when `CFG.sha_en` transitions from 1 to 0.
-When `CFG.sha_en` is 0, these registers can be written by software.
+When `CFG.sha_en` is 0, these registers can be written to by software.
 - Reset default: `0x0`
 - Reset mask: `0xffffffff`
 
diff --git a/hw/ip/hmac/dv/env/hmac_scoreboard.sv b/hw/ip/hmac/dv/env/hmac_scoreboard.sv
index ab823877eab1b..0a1e855340a16 100644
--- a/hw/ip/hmac/dv/env/hmac_scoreboard.sv
+++ b/hw/ip/hmac/dv/env/hmac_scoreboard.sv
@@ -120,7 +120,7 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
                   previous_digest_swap = ral.cfg.digest_swap.get_mirrored_value();
 
                   `uvm_info(`gfn, $sformatf(
-                            "Setting previous digest and digest swap: %4b",
+                            "setting previous digest and digest swap: %4b",
                             previous_digest_size), UVM_HIGH)
                 end
               end
@@ -268,31 +268,19 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
           // Read and check DIGEST while HMAC is enabled/disabled
           if (cfg.en_cov) cov.rd_digest_during_hmac_en_cg.sample(`gmv(ral.cfg.hmac_en));
 
-          // TODO: will need this chunk of code if we decide to hold the previous digest
-          // value after HMAC is configured with new size etc. when doing DV for
-          // the new digest sizes
-
-          /* if (previous_digest_swap != ral.cfg.digest_swap.get_mirrored_value()) begin
-              expected_digest_swap = previous_digest_swap;
-          end else begin
-              expected_digest_swap = ral.cfg.digest_swap.get_mirrored_value();
-          end */
-
-          // when testing only 256-bit now, digest output is wired directly
-          // to registers and swaps are directly reflected in the CSRs
-          // so do not need to hold previous digest swap cfg
           expected_digest_swap = ral.cfg.digest_swap.get_mirrored_value();
 
           if (expected_digest_swap == 1'b0) begin
             // this only swaps the 32-bit word, but not the full 64-bit digest word for the
-            // extended modes, have to swap checks at the bottom
+            // extended digest sizes, have to swap checks at the bottom
             real_digest_val = {<<8{item.d_data}};
           end else begin
             real_digest_val = item.d_data;
           end
 
           // decide whether to assume previous or new digest size to compare correctly
-          // with the expected digest
+          // with the expected digest, because digests are retained from previous operation
+          // until new configuration is successfully started
           if (previous_digest_size != ral.cfg.digest_size.get_mirrored_value()) begin
             expected_digest_size = previous_digest_size;
           end else begin
@@ -304,50 +292,59 @@ class hmac_scoreboard extends cip_base_scoreboard #(.CFG_T (hmac_env_cfg),
                        previous_digest_size, ral.cfg.digest_size.get_mirrored_value(),
                        expected_digest_size), UVM_HIGH)
 
-          // If wipe_secret is triggered, ensure the predicted value does not match the readout
-          // digest.
+          // If wipe_secret is triggered, ensure the predicted value does not match the read out
+          // digest and update the predicted value with the read out value.
           if (cfg.wipe_secret_triggered) begin
             if (expected_digest_size == SHA2_256) begin
-              if (digest_idx < 8) begin
-                `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx]);
+              `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx])
+              `uvm_info(`gfn, $sformatf("Updating digest to read value after wiping 0x%0h",
+                         exp_digest[digest_idx]), UVM_HIGH)
+              // Update new digest data to the exp_digest variable.
+              exp_digest[digest_idx] = real_digest_val;
+            end else if (expected_digest_size == SHA2_384 || expected_digest_size == SHA2_512) begin
+              if (expected_digest_swap == 1'b0) begin
+                if (digest_idx % 2) begin
+                  `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx-1])
+                  // Update new digest data to the exp_digest variable.
+                  `uvm_info(`gfn, $sformatf("Updating digest to read value after wiping 0x%0h",
+                             exp_digest[digest_idx-1]), UVM_HIGH)
+                  exp_digest[digest_idx-1] = real_digest_val;
+                end else begin
+                  `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx+1])
+                  // Update new digest data to the exp_digest variable.
+                  `uvm_info(`gfn, $sformatf("Updating digest to read value after wiping 0x%0h",
+                             exp_digest[digest_idx+1]), UVM_HIGH)
+                  exp_digest[digest_idx+1] = real_digest_val;
+                end
+              end else begin
+                `DV_CHECK_NE(real_digest_val, exp_digest[digest_idx])
                 // Update new digest data to the exp_digest variable.
-                 exp_digest[digest_idx] = real_digest_val;
                 `uvm_info(`gfn, $sformatf("Updating digest to read value after wiping 0x%0h",
-                          exp_digest[digest_idx]), UVM_HIGH)
+                           exp_digest[digest_idx]), UVM_HIGH)
+                exp_digest[digest_idx] = real_digest_val;
               end
             end
           end else begin
             `uvm_info(`gfn, $sformatf("expected digest[%0d] 0x%0h",
-                      digest_idx, exp_digest[digest_idx]), UVM_LOW)
+                      digest_idx, exp_digest[digest_idx]), UVM_HIGH)
             if (expected_digest_size == SHA2_256) begin
+              // only check till digest_idx = 7.
+              // Digests 8-15 are irrelevant for this digest size.
               if (digest_idx < 8) begin
-                `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx]);
-              end else begin
-                `DV_CHECK_EQ(real_digest_val, '0);
+                `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx])
               end
-            end else if (expected_digest_size == SHA2_512) begin
-                if (expected_digest_swap == 1'b0) begin
-                   if (digest_idx % 2) begin // odd index then compare with smaller index
-                    `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx-1]);
-                   end else begin
-                    `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx+1]);
-                   end
+            end else if (((expected_digest_size == SHA2_384) && (digest_idx < 11)) ||
+                           expected_digest_size == SHA2_512) begin
+              // for SHA-2 384, only check till digest_idx = 11.
+              // Digests 12-15 are irrelevant/truncated for this digest size.
+              if (expected_digest_swap == 1'b0) begin
+                if (digest_idx % 2) begin // odd index then compare with smaller index
+                  `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx-1])
                 end else begin
-                  `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx]);
+                  `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx+1])
                 end
-            end else if (expected_digest_size == SHA2_384) begin
-              if (digest_idx > 11) begin
-                `DV_CHECK_EQ(real_digest_val, '0); // truncated digest words
               end else begin
-                if (expected_digest_swap == 1'b0) begin
-                   if (digest_idx % 2) begin // odd index then compare with smaller index
-                    `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx-1]);
-                   end else begin
-                    `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx+1]);
-                   end
-                end else begin
-                  `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx]);
-                end
+                `DV_CHECK_EQ(real_digest_val, exp_digest[digest_idx])
               end
             end
           end
diff --git a/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv b/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv
index 4e0a5553d89d7..f3b5a19205e6e 100644
--- a/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv
+++ b/hw/ip/hmac/dv/env/seq_lib/hmac_base_vseq.sv
@@ -198,7 +198,7 @@ constraint key_digest_c {
     `DV_CHECK_STD_RANDOMIZE_FATAL(secret_val)
     csr_wr(.ptr(ral.wipe_secret), .value(secret_val));
     cfg.wipe_secret_triggered = 1;
-    `uvm_info(`gfn, $sformatf("wipe secret triggered"), UVM_LOW)
+    `uvm_info(`gfn, $sformatf("wiping secret triggered"), UVM_LOW)
   endtask
 
   // write msg to DUT, read status FIFO FULL and check intr FIFO FULL
@@ -359,6 +359,8 @@ constraint key_digest_c {
     csr_rd(ral.err_code, error_code);
   endtask
 
+  // TODO: extend to check for SHA-2 384 and 512 once the hmac_test_vectors_sha_vseq test is
+  // extended for these digest sizes (issue #22932)
   virtual task compare_digest(bit [7:0] exp_digest[]);
     bit [TL_DW-1:0] act_digest[16];
     bit [TL_DW-1:0] packed_exp_digest[8];
@@ -367,19 +369,15 @@ constraint key_digest_c {
     // since HMAC digest size is max 512 bits.
     packed_exp_digest = {>>byte{exp_digest}};
     if (cfg.clk_rst_vif.rst_n) begin
-      // can safely assume that `exp_digest` always has 16 elements
-      // since HMAC output digest size is 512 bits.
       foreach (act_digest[i]) begin
         `uvm_info(`gfn, $sformatf("Actual digest[%0d]: 0x%0h", i, act_digest[i]), UVM_HIGH)
         `uvm_info(`gfn, $sformatf("Expected digest[%0d]: 0x%0h", i, packed_exp_digest[i]), UVM_HIGH)
       end
 
-      // comparing for SHA-2 256
+      // comparing only digest[0] to digest [7] for SHA-2 256
       foreach (act_digest[i]) begin
         if (i < 8) begin
           `DV_CHECK_EQ(act_digest[i], packed_exp_digest[i], $sformatf("for index %0d", i))
-        end else begin
-          `DV_CHECK_EQ(act_digest[i], '0);
         end
       end
     end else begin
diff --git a/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv b/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv
index f5878eb127d6d..72a61b2cddc59 100644
--- a/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv
+++ b/hw/ip/hmac/dv/env/seq_lib/hmac_smoke_vseq.sv
@@ -107,7 +107,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
       if (i != 1 && $urandom_range(0, 1)) rd_digest();
 
       if (do_wipe_secret == WipeSecretBeforeKey) begin
-        `uvm_info(`gfn, $sformatf("wiping before key"), UVM_LOW)
+        `uvm_info(`gfn, $sformatf("wiping before key"), UVM_HIGH)
         wipe_secrets();
         // Check if digest data are corrupted by wiping secrets.
         rd_digest();
@@ -120,7 +120,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
       if (i != 1 && $urandom_range(0, 1)) rd_digest();
 
       if (do_wipe_secret == WipeSecretBeforeStart) begin
-        `uvm_info(`gfn, $sformatf("wiping before start"), UVM_LOW)
+        `uvm_info(`gfn, $sformatf("wiping before start"), UVM_HIGH)
         wipe_secrets();
         // Here the wipe secret will only corrupt secret keys and current digests.
         // If HMAC is not enabled, check if digest is corrupted.
@@ -136,7 +136,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
             if (invalid_cfg & do_hash_start) begin // error would only be signalled when started
               // wait for interrupt to assert, check status and clear it
               if (intr_hmac_err_en) begin
-                `DV_WAIT(cfg.intr_vif.pins[HmacErr] === 1'b1);
+                `DV_WAIT(cfg.intr_vif.pins[HmacErr] === 1'b1)
               end else begin
                 csr_spinwait(.ptr(ral.intr_state.hmac_err), .exp_data(1'b1));
               end
@@ -147,7 +147,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
           end
           begin
             if (do_wipe_secret == WipeSecretBeforeProcess) begin
-              `uvm_info(`gfn, $sformatf("wiping before process"), UVM_LOW)
+              `uvm_info(`gfn, $sformatf("wiping before process"), UVM_HIGH)
               cfg.clk_rst_vif.wait_clks($urandom_range(0, msg.size() * 10));
               wipe_secrets();
             end
@@ -166,7 +166,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
 
         if (do_hash_start_when_active && do_hash_start) begin
           trigger_hash_when_active();
-          `DV_CHECK_MEMBER_RANDOMIZE_FATAL(msg);
+          `DV_CHECK_MEMBER_RANDOMIZE_FATAL(msg)
           wr_msg(msg);
         end
 
@@ -191,7 +191,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
               if (!invalid_cfg) begin
                 // wait for interrupt to assert, check status and clear it
                 if (intr_hmac_done_en) begin
-                  `DV_WAIT(cfg.intr_vif.pins[HmacDone] === 1'b1);
+                  `DV_WAIT(cfg.intr_vif.pins[HmacDone] === 1'b1)
                 end else begin
                   csr_spinwait(.ptr(ral.intr_state.hmac_done), .exp_data(1'b1));
                 end
@@ -199,7 +199,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
             end
             begin
               if (do_wipe_secret == WipeSecretBeforeDone) begin
-                        `uvm_info(`gfn, $sformatf("wiping before done"), UVM_LOW)
+                        `uvm_info(`gfn, $sformatf("wiping before done"), UVM_HIGH)
 
                 cfg.clk_rst_vif.wait_clks($urandom_range(0, 100));
                 wipe_secrets();
@@ -216,7 +216,7 @@ class hmac_smoke_vseq extends hmac_base_vseq;
       if ($urandom_range(0, 1)) rd_msg_length();
 
       // read digest from DUT
-      `uvm_info(`gfn, $sformatf("reading digest now"), UVM_HIGH)
+      `uvm_info(`gfn, $sformatf("reading digest"), UVM_LOW)
       rd_digest();
     end
   endtask : body
diff --git a/hw/ip/hmac/rtl/hmac.sv b/hw/ip/hmac/rtl/hmac.sv
index 316743a4bdb0c..462be01adda48 100644
--- a/hw/ip/hmac/rtl/hmac.sv
+++ b/hw/ip/hmac/rtl/hmac.sv
@@ -240,7 +240,10 @@ module hmac
           digest_sw[i]       = {32'h0, conv_endian32(reg2hw.digest[i].q, digest_swap)};
           digest_sw_we[i]    = reg2hw.digest[i].qe;
         end else begin
-          hw2reg.digest[i].d = '0;
+          // replicate digest[0..7] into digest[8..15]. Digest[8...15] are irrelevant for SHA2_256,
+          // but this ensures all digest CSRs are wiped out with random value (at wipe_secret)
+          // across different configurations.
+          hw2reg.digest[i].d = conv_endian32(digest[i%8][31:0], digest_swap);
         end
       end else if ((digest_size_started_q == SHA2_384) || (digest_size_started_q == SHA2_512)) begin
         if (i % 2 == 0 && i < 15) begin // even index
diff --git a/hw/ip/prim/rtl/prim_sha2.sv b/hw/ip/prim/rtl/prim_sha2.sv
index d6b66160cc6b3..1d7dc7217c70c 100644
--- a/hw/ip/prim/rtl/prim_sha2.sv
+++ b/hw/ip/prim/rtl/prim_sha2.sv
@@ -161,17 +161,6 @@ module prim_sha2 import prim_sha2_pkg::*;
       end else if (update_digest) begin
         for (int i = 0 ; i < 8 ; i++) begin
           digest_d[i] = digest_q[i] + hash_q[i];
-          if (digest_mode_flag_q == SHA2_256) digest_d[i][63:32] = 32'b0;
-        end
-        if (hash_done_o == 1'b1 && digest_mode_flag_q == SHA2_384) begin
-          // final digest truncation for SHA-2 384
-          digest_d[6] = '0;
-          digest_d[7] = '0;
-        end else if (hash_done_o == 1'b1 && digest_mode_flag_q == SHA2_256) begin
-          // make sure to clear out most significant 32-bits of each digest word (zero-padding)
-          for (int i = 0 ; i < 8 ; i++) begin
-            digest_d[i][63:32] = 32'b0;
-          end
         end
       end
     end : compute_digest_multimode

PATCH_EOF
