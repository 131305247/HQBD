#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index 5724e63e7..7343a8be4 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-c2ed1bde84b8c27eea5fae2d79f6eb10bc988da8bb30432cd1be47c6a325a09cb071cad71e3536e6ebe5e21ff1c073e2
\ No newline at end of file
+0e57bd572bd172c0c5fa324e2619715cb76c77fb1efcb16e85acac6a3a7f8c2c8b3cd625f87d95cb64f84058c00865d2
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index 1e8830cdc..1af3ae6e4 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1753901782
\ No newline at end of file
+1757114433
\ No newline at end of file
diff --git a/src/aes/rtl/aes_clp_reg.sv b/src/aes/rtl/aes_clp_reg.sv
index 4227cb4e9..1e40a0720 100644
--- a/src/aes/rtl/aes_clp_reg.sv
+++ b/src/aes/rtl/aes_clp_reg.sv
@@ -535,7 +535,7 @@ module aes_clp_reg (
         automatic logic load_next_c;
         next_c = field_storage.AES_KV_RD_KEY_CTRL.read_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.AES_KV_RD_KEY_CTRL.read_en.swwe) begin // SW write
             next_c = (field_storage.AES_KV_RD_KEY_CTRL.read_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.AES_KV_RD_KEY_CTRL.read_en.hwclr) begin // HW Clear
@@ -559,7 +559,7 @@ module aes_clp_reg (
         automatic logic load_next_c;
         next_c = field_storage.AES_KV_RD_KEY_CTRL.read_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.AES_KV_RD_KEY_CTRL.read_entry.swwe) begin // SW write
             next_c = (field_storage.AES_KV_RD_KEY_CTRL.read_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -580,7 +580,7 @@ module aes_clp_reg (
         automatic logic load_next_c;
         next_c = field_storage.AES_KV_RD_KEY_CTRL.pcr_hash_extend.value;
         load_next_c = '0;
-        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.AES_KV_RD_KEY_CTRL.pcr_hash_extend.swwe) begin // SW write
             next_c = (field_storage.AES_KV_RD_KEY_CTRL.pcr_hash_extend.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -601,7 +601,7 @@ module aes_clp_reg (
         automatic logic load_next_c;
         next_c = field_storage.AES_KV_RD_KEY_CTRL.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.AES_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.AES_KV_RD_KEY_CTRL.rsvd.swwe) begin // SW write
             next_c = (field_storage.AES_KV_RD_KEY_CTRL.rsvd.value & ~decoded_wr_biten[31:7]) | (decoded_wr_data[31:7] & decoded_wr_biten[31:7]);
             load_next_c = '1;
         end
diff --git a/src/aes/rtl/aes_clp_reg_pkg.sv b/src/aes/rtl/aes_clp_reg_pkg.sv
index 9e3595a33..8dbb36ec0 100644
--- a/src/aes/rtl/aes_clp_reg_pkg.sv
+++ b/src/aes/rtl/aes_clp_reg_pkg.sv
@@ -23,11 +23,27 @@ package aes_clp_reg_pkg;
     } aes_clp_reg__AES_VERSION__in_t;
 
     typedef struct packed{
+        logic swwe;
         logic hwclr;
     } kv_read_ctrl_reg__read_en__in_t;
 
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__read_entry__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__pcr_hash_extend__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__rsvd__in_t;
+
     typedef struct packed{
         kv_read_ctrl_reg__read_en__in_t read_en;
+        kv_read_ctrl_reg__read_entry__in_t read_entry;
+        kv_read_ctrl_reg__pcr_hash_extend__in_t pcr_hash_extend;
+        kv_read_ctrl_reg__rsvd__in_t rsvd;
     } kv_read_ctrl_reg__in_t;
 
     typedef struct packed{
diff --git a/src/aes/rtl/aes_clp_wrapper.sv b/src/aes/rtl/aes_clp_wrapper.sv
index c25febdc1..9203d923e 100644
--- a/src/aes/rtl/aes_clp_wrapper.sv
+++ b/src/aes/rtl/aes_clp_wrapper.sv
@@ -254,6 +254,17 @@ always_comb begin
   hwif_in.intr_block_rf.error_internal_intr_r.error3_sts.hwset = 1'b0; // TODO
 end
 
+// Software write-enables to prevent KV reg manipulation mid-operation
+logic status_idle;
+assign status_idle = caliptra_prim_mubi_pkg::mubi4_test_true_loose(aes_idle);
+
+always_comb hwif_in.AES_KV_RD_KEY_CTRL.read_en.swwe         = status_idle && kv_key_ready;
+always_comb hwif_in.AES_KV_RD_KEY_CTRL.read_entry.swwe      = status_idle && kv_key_ready;
+always_comb hwif_in.AES_KV_RD_KEY_CTRL.pcr_hash_extend.swwe = status_idle && kv_key_ready;
+always_comb hwif_in.AES_KV_RD_KEY_CTRL.rsvd.swwe            = status_idle && kv_key_ready;
+
+`CALIPTRA_ASSERT_NEVER(AES_KV_OP_NOT_IDLE, kv_key_read_ctrl_reg.read_en & !status_idle , clk, !reset_n)
+
 //keyault FSM
 //keyvault control reg macros for assigning to struct
 `CALIPTRA_KV_READ_CTRL_REG2STRUCT(kv_key_read_ctrl_reg, AES_KV_RD_KEY_CTRL)
@@ -267,7 +278,7 @@ aes_key_kv_read
 (
     .clk(clk),
     .rst_b(reset_n),
-    .zeroize('0), //FIXME needed?
+    .zeroize(debugUnlock_or_scan_mode_switch), 
 
     //client control register
     .read_ctrl_reg(kv_key_read_ctrl_reg),
@@ -294,11 +305,19 @@ genvar g_dword;
 genvar g_byte;
 generate
   for (g_dword = 0; g_dword < keymgr_pkg::KeyWidth/32; g_dword++) begin
+    logic [$bits(kv_key_write_offset)-1:0] local_g_dword;
+    assign local_g_dword = 3'(g_dword);
     for (g_byte = 0; g_byte < 4; g_byte++) begin
       always_ff @(posedge clk or negedge reset_n) begin
         if (~reset_n) begin
           kv_key_reg[g_dword][g_byte] <= '0;
-        end else if (kv_key_write_en && (kv_key_write_offset == g_dword)) begin
+        end else if(debugUnlock_or_scan_mode_switch) begin
+          kv_key_reg[g_dword][g_byte] <= '0;
+        // zeroize the buffered KeyVault value when reading in a new key
+        // On the first beat, the least-sig dword is set, all other dwords set to 0
+        end else if (kv_key_write_en && |local_g_dword && (kv_key_write_offset <  local_g_dword)) begin
+          kv_key_reg[g_dword][g_byte] <= 0;
+        end else if (kv_key_write_en && (kv_key_write_offset == local_g_dword)) begin
           kv_key_reg[g_dword][g_byte] <= kv_key_write_data[3-g_byte];
         end
       end
@@ -312,7 +331,7 @@ always_ff @(posedge clk or negedge reset_n) begin
     keymgr_key.valid <= '0;
     keymgr_key.key <= '0;
   end
-  else if (kv_key_read_ctrl_reg.read_en || (kv_key_error == KV_READ_FAIL)) begin //new request, invalidate old key
+  else if (kv_key_read_ctrl_reg.read_en || (kv_key_error == KV_READ_FAIL) || debugUnlock_or_scan_mode_switch) begin //new request, invalidate old key
     keymgr_key.valid <= '0;
     keymgr_key.key[0] <= '0;
     keymgr_key.key[1] <= '0;
@@ -403,4 +422,4 @@ u_caliptra_prim_trivium
     .err_o()
 );
 
-endmodule
\ No newline at end of file
+endmodule
diff --git a/src/ecc/coverage/ecc_top_cov_if.sv b/src/ecc/coverage/ecc_top_cov_if.sv
index 359337681..4794d0cc9 100644
--- a/src/ecc/coverage/ecc_top_cov_if.sv
+++ b/src/ecc/coverage/ecc_top_cov_if.sv
@@ -191,4 +191,4 @@ interface ecc_top_cov_if
 
 endinterface
 
-`endif
\ No newline at end of file
+`endif
diff --git a/src/ecc/rtl/ecc_dsa_ctrl.sv b/src/ecc/rtl/ecc_dsa_ctrl.sv
index d8a3b11d5..075b59467 100644
--- a/src/ecc/rtl/ecc_dsa_ctrl.sv
+++ b/src/ecc/rtl/ecc_dsa_ctrl.sv
@@ -433,7 +433,7 @@ module ecc_dsa_ctrl
         end
 
         for (int dword=0; dword < 12; dword++)begin
-            hwif_in.ECC_DH_SHARED_KEY[dword].DH_SHARED_KEY.we = (sharedkey_we_reg & ~(dest_keyvault | kv_seed_data_present)) & !zeroize_reg;
+            hwif_in.ECC_DH_SHARED_KEY[dword].DH_SHARED_KEY.we = (sharedkey_we_reg & ~(dest_keyvault | kv_key_data_present)) & !zeroize_reg;
             hwif_in.ECC_DH_SHARED_KEY[dword].DH_SHARED_KEY.next = read_reg[11-dword];  
             hwif_in.ECC_DH_SHARED_KEY[dword].DH_SHARED_KEY.hwclr = zeroize_reg;
         end
@@ -487,6 +487,30 @@ module ecc_dsa_ctrl
         hwif_in.ecc_kv_wr_pkey_ctrl.write_en.hwclr = ~kv_write_ready;
     end
 
+    // Software write-enables to prevent KV reg manipulation mid-operation
+    always_comb hwif_in.ecc_kv_rd_pkey_ctrl.read_en.swwe         = !kv_key_data_present && ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_rd_pkey_ctrl.read_entry.swwe      = !kv_key_data_present && ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_rd_pkey_ctrl.pcr_hash_extend.swwe = !kv_key_data_present && ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_rd_pkey_ctrl.rsvd.swwe            = !kv_key_data_present && ecc_ready_reg;
+
+    always_comb hwif_in.ecc_kv_rd_seed_ctrl.read_en.swwe         = !kv_seed_data_present && ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_rd_seed_ctrl.read_entry.swwe      = !kv_seed_data_present && ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_rd_seed_ctrl.pcr_hash_extend.swwe = !kv_seed_data_present && ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_rd_seed_ctrl.rsvd.swwe            = !kv_seed_data_present && ecc_ready_reg;
+
+    // KV write control must be written before ECC core operation begins, even though
+    // output isn't written to KV until the end of the operation.
+    // Prevent partial-key attacks by blocking register modifications during core execution.
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.write_en.swwe              = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.write_entry.swwe           = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.hmac_key_dest_valid.swwe   = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.hmac_block_dest_valid.swwe = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.mldsa_seed_dest_valid.swwe = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.ecc_pkey_dest_valid.swwe   = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.ecc_seed_dest_valid.swwe   = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.aes_key_dest_valid.swwe    = ecc_ready_reg;
+    always_comb hwif_in.ecc_kv_wr_pkey_ctrl.rsvd.swwe                  = ecc_ready_reg;
+
     //keyvault control reg macros for assigning to struct
     `CALIPTRA_KV_READ_CTRL_REG2STRUCT(kv_privkey_read_ctrl_reg, ecc_kv_rd_pkey_ctrl)
     `CALIPTRA_KV_READ_CTRL_REG2STRUCT(kv_seed_read_ctrl_reg, ecc_kv_rd_seed_ctrl)
@@ -943,5 +967,6 @@ module ecc_dsa_ctrl
 always_comb busy_o = ~ecc_ready_reg | ~kv_write_ready | ~kv_seed_ready | ~kv_privkey_ready;
     `CALIPTRA_ASSERT_MUTEX(ERR_ECC_PRIVKEY_WE_MUTEX, {hw_privkey_we, privkey_we_reg}, clk, !reset_n)
     `CALIPTRA_ASSERT_MUTEX(ERR_ECC_SHAREDKEY_WE_MUTEX, {hw_sharedkey_we , sharedkey_we_reg}, clk, !reset_n)
-
+    `CALIPTRA_ASSERT_NEVER(ECC_KV_PRIVKEY_OP_NOT_IDLE, kv_privkey_read_ctrl_reg.read_en & !ecc_ready_reg , clk, !reset_n)
+    `CALIPTRA_ASSERT_NEVER(ECC_KV_SEED_OP_NOT_IDLE, kv_seed_read_ctrl_reg.read_en & !ecc_ready_reg , clk, !reset_n)
 endmodule
diff --git a/src/ecc/rtl/ecc_reg.sv b/src/ecc/rtl/ecc_reg.sv
index 2e2a54a8b..337f23427 100644
--- a/src/ecc/rtl/ecc_reg.sv
+++ b/src/ecc/rtl/ecc_reg.sv
@@ -1116,7 +1116,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_pkey_ctrl.read_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_pkey_ctrl.read_en.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_pkey_ctrl.read_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.ecc_kv_rd_pkey_ctrl.read_en.hwclr) begin // HW Clear
@@ -1140,7 +1140,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_pkey_ctrl.read_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_pkey_ctrl.read_entry.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_pkey_ctrl.read_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -1161,7 +1161,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_pkey_ctrl.pcr_hash_extend.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_pkey_ctrl.pcr_hash_extend.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_pkey_ctrl.pcr_hash_extend.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -1182,7 +1182,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_pkey_ctrl.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_pkey_ctrl.rsvd.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_pkey_ctrl.rsvd.value & ~decoded_wr_biten[31:7]) | (decoded_wr_data[31:7] & decoded_wr_biten[31:7]);
             load_next_c = '1;
         end
@@ -1226,7 +1226,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_seed_ctrl.read_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_seed_ctrl.read_en.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_seed_ctrl.read_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.ecc_kv_rd_seed_ctrl.read_en.hwclr) begin // HW Clear
@@ -1250,7 +1250,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_seed_ctrl.read_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_seed_ctrl.read_entry.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_seed_ctrl.read_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -1271,7 +1271,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_seed_ctrl.pcr_hash_extend.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_seed_ctrl.pcr_hash_extend.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_seed_ctrl.pcr_hash_extend.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -1292,7 +1292,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_rd_seed_ctrl.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_rd_seed_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_rd_seed_ctrl.rsvd.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_rd_seed_ctrl.rsvd.value & ~decoded_wr_biten[31:7]) | (decoded_wr_data[31:7] & decoded_wr_biten[31:7]);
             load_next_c = '1;
         end
@@ -1336,7 +1336,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.write_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.write_en.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.write_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.ecc_kv_wr_pkey_ctrl.write_en.hwclr) begin // HW Clear
@@ -1360,7 +1360,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.write_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.write_entry.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.write_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -1381,7 +1381,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.hmac_key_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.hmac_key_dest_valid.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.hmac_key_dest_valid.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -1402,7 +1402,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.hmac_block_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.hmac_block_dest_valid.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.hmac_block_dest_valid.value & ~decoded_wr_biten[7:7]) | (decoded_wr_data[7:7] & decoded_wr_biten[7:7]);
             load_next_c = '1;
         end
@@ -1423,7 +1423,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.mldsa_seed_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.mldsa_seed_dest_valid.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.mldsa_seed_dest_valid.value & ~decoded_wr_biten[8:8]) | (decoded_wr_data[8:8] & decoded_wr_biten[8:8]);
             load_next_c = '1;
         end
@@ -1444,7 +1444,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.ecc_pkey_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.ecc_pkey_dest_valid.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.ecc_pkey_dest_valid.value & ~decoded_wr_biten[9:9]) | (decoded_wr_data[9:9] & decoded_wr_biten[9:9]);
             load_next_c = '1;
         end
@@ -1465,7 +1465,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.ecc_seed_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.ecc_seed_dest_valid.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.ecc_seed_dest_valid.value & ~decoded_wr_biten[10:10]) | (decoded_wr_data[10:10] & decoded_wr_biten[10:10]);
             load_next_c = '1;
         end
@@ -1486,7 +1486,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.aes_key_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.aes_key_dest_valid.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.aes_key_dest_valid.value & ~decoded_wr_biten[11:11]) | (decoded_wr_data[11:11] & decoded_wr_biten[11:11]);
             load_next_c = '1;
         end
@@ -1507,7 +1507,7 @@ module ecc_reg (
         automatic logic load_next_c;
         next_c = field_storage.ecc_kv_wr_pkey_ctrl.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.ecc_kv_wr_pkey_ctrl && decoded_req_is_wr && hwif_in.ecc_kv_wr_pkey_ctrl.rsvd.swwe) begin // SW write
             next_c = (field_storage.ecc_kv_wr_pkey_ctrl.rsvd.value & ~decoded_wr_biten[31:12]) | (decoded_wr_data[31:12] & decoded_wr_biten[31:12]);
             load_next_c = '1;
         end
diff --git a/src/ecc/rtl/ecc_reg_pkg.sv b/src/ecc/rtl/ecc_reg_pkg.sv
index aed140e1b..7fe241f62 100644
--- a/src/ecc/rtl/ecc_reg_pkg.sv
+++ b/src/ecc/rtl/ecc_reg_pkg.sv
@@ -172,11 +172,27 @@ package ecc_reg_pkg;
     } ecc_reg__ECC_DH_SHARED_KEY__in_t;
 
     typedef struct packed{
+        logic swwe;
         logic hwclr;
     } kv_read_ctrl_reg__read_en__in_t;
 
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__read_entry__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__pcr_hash_extend__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__rsvd__in_t;
+
     typedef struct packed{
         kv_read_ctrl_reg__read_en__in_t read_en;
+        kv_read_ctrl_reg__read_entry__in_t read_entry;
+        kv_read_ctrl_reg__pcr_hash_extend__in_t pcr_hash_extend;
+        kv_read_ctrl_reg__rsvd__in_t rsvd;
     } kv_read_ctrl_reg__in_t;
 
     typedef struct packed{
@@ -199,11 +215,52 @@ package ecc_reg_pkg;
     } kv_status_reg__in_t;
 
     typedef struct packed{
+        logic swwe;
         logic hwclr;
     } kv_write_ctrl_reg__write_en__in_t;
 
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__write_entry__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__hmac_key_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__hmac_block_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__mldsa_seed_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__ecc_pkey_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__ecc_seed_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__aes_key_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__rsvd__in_t;
+
     typedef struct packed{
         kv_write_ctrl_reg__write_en__in_t write_en;
+        kv_write_ctrl_reg__write_entry__in_t write_entry;
+        kv_write_ctrl_reg__hmac_key_dest_valid__in_t hmac_key_dest_valid;
+        kv_write_ctrl_reg__hmac_block_dest_valid__in_t hmac_block_dest_valid;
+        kv_write_ctrl_reg__mldsa_seed_dest_valid__in_t mldsa_seed_dest_valid;
+        kv_write_ctrl_reg__ecc_pkey_dest_valid__in_t ecc_pkey_dest_valid;
+        kv_write_ctrl_reg__ecc_seed_dest_valid__in_t ecc_seed_dest_valid;
+        kv_write_ctrl_reg__aes_key_dest_valid__in_t aes_key_dest_valid;
+        kv_write_ctrl_reg__rsvd__in_t rsvd;
     } kv_write_ctrl_reg__in_t;
 
     typedef struct packed{
diff --git a/src/hmac/coverage/hmac_ctrl_cov_if.sv b/src/hmac/coverage/hmac_ctrl_cov_if.sv
index 621f38ef2..0bc47d3e0 100644
--- a/src/hmac/coverage/hmac_ctrl_cov_if.sv
+++ b/src/hmac/coverage/hmac_ctrl_cov_if.sv
@@ -74,4 +74,4 @@ interface hmac_ctrl_cov_if
 
 endinterface
 
-`endif
\ No newline at end of file
+`endif
diff --git a/src/hmac/rtl/hmac.sv b/src/hmac/rtl/hmac.sv
index 4d0df92da..4a2672f68 100644
--- a/src/hmac/rtl/hmac.sv
+++ b/src/hmac/rtl/hmac.sv
@@ -116,7 +116,8 @@ module hmac
   //KV Read Data Present
   logic kv_key_data_present, kv_key_data_present_set;
   logic [BLOCK_NUM_DWORDS-1:0] block_reg_lock, block_reg_lock_nxt;
-  logic kv_data_present, kv_data_present_set, kv_data_present_reset;
+  logic kv_block_data_present, kv_block_data_present_set;
+  logic kv_data_present, kv_data_present_reset;
 
   logic dest_keyvault;
   kv_error_code_e kv_key_error, kv_block_error, kv_write_error;
@@ -200,7 +201,7 @@ module hmac
           ready_reg       <= '0;
           block_reg_lock  <= '0;
           kv_key_data_present <= '0;
-          kv_data_present <= '0;
+          kv_block_data_present <= '0;
         end
       else if (zeroize_reg)
         begin
@@ -210,7 +211,7 @@ module hmac
           ready_reg       <= '0;
           block_reg_lock  <= '0;
           kv_key_data_present <= '0;
-          kv_data_present <= '0;
+          kv_block_data_present <= '0;
         end
       else
         begin
@@ -226,8 +227,8 @@ module hmac
           block_reg_lock <= block_reg_lock_nxt;
           kv_key_data_present <= kv_key_data_present_set ? '1 :
                                  kv_data_present_reset ? '0 : kv_key_data_present;
-          kv_data_present <= kv_data_present_set ? '1 :
-                             kv_data_present_reset ? '0 : kv_data_present;
+          kv_block_data_present <= kv_block_data_present_set ? '1 :
+                                   kv_data_present_reset ? '0 : kv_block_data_present;
         end
     end // reg_update
 
@@ -327,6 +328,33 @@ always_comb begin
   end
 end
 
+// Software write-enables to prevent KV reg manipulation mid-operation
+always_comb hwif_in.HMAC512_KV_RD_KEY_CTRL.read_en.swwe         = !kv_key_data_present && core_ready;
+always_comb hwif_in.HMAC512_KV_RD_KEY_CTRL.read_entry.swwe      = !kv_key_data_present && core_ready;
+always_comb hwif_in.HMAC512_KV_RD_KEY_CTRL.pcr_hash_extend.swwe = !kv_key_data_present && core_ready;
+always_comb hwif_in.HMAC512_KV_RD_KEY_CTRL.rsvd.swwe            = !kv_key_data_present && core_ready;
+
+always_comb hwif_in.HMAC512_KV_RD_BLOCK_CTRL.read_en.swwe         = !kv_block_data_present && core_ready;
+always_comb hwif_in.HMAC512_KV_RD_BLOCK_CTRL.read_entry.swwe      = !kv_block_data_present && core_ready;
+always_comb hwif_in.HMAC512_KV_RD_BLOCK_CTRL.pcr_hash_extend.swwe = !kv_block_data_present && core_ready;
+always_comb hwif_in.HMAC512_KV_RD_BLOCK_CTRL.rsvd.swwe            = !kv_block_data_present && core_ready;
+
+// KV write control must be written before HMAC core operation begins, even though
+// output isn't written to KV until the end of the operation.
+// Prevent partial-key attacks by blocking register modifications during core execution.
+always_comb hwif_in.HMAC512_KV_WR_CTRL.write_en.swwe              = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.write_entry.swwe           = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.hmac_key_dest_valid.swwe   = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.hmac_block_dest_valid.swwe = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.mldsa_seed_dest_valid.swwe = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.ecc_pkey_dest_valid.swwe   = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.ecc_seed_dest_valid.swwe   = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.aes_key_dest_valid.swwe    = core_ready;
+always_comb hwif_in.HMAC512_KV_WR_CTRL.rsvd.swwe                  = core_ready;
+
+`CALIPTRA_ASSERT_NEVER(EHMAC_KV_KEY_OP_NOT_IDLE, kv_key_read_ctrl_reg.read_en & !core_ready , clk, !reset_n)
+`CALIPTRA_ASSERT_NEVER(HMAC_KV_BLOCK_OP_NOT_IDLE, kv_block_read_ctrl_reg.read_en & !core_ready , clk, !reset_n)
+
 //keyvault control reg macros for assigning to struct
 `CALIPTRA_KV_READ_CTRL_REG2STRUCT(kv_key_read_ctrl_reg, HMAC512_KV_RD_KEY_CTRL)
 `CALIPTRA_KV_READ_CTRL_REG2STRUCT(kv_block_read_ctrl_reg, HMAC512_KV_RD_BLOCK_CTRL)
@@ -334,7 +362,8 @@ end
 
 //Force result into KV reg whenever source came from KV
 always_comb kv_key_data_present_set = kv_key_read_ctrl_reg.read_en;
-always_comb kv_data_present_set = kv_key_read_ctrl_reg.read_en | kv_block_read_ctrl_reg.read_en;
+always_comb kv_block_data_present_set = kv_block_read_ctrl_reg.read_en;
+always_comb kv_data_present = kv_key_data_present | kv_block_data_present;
 always_comb kv_data_present_reset = kv_data_present & core_tag_we;
 
 // Register block
diff --git a/src/hmac/rtl/hmac_reg.sv b/src/hmac/rtl/hmac_reg.sv
index 09eb0dd69..d90d44721 100644
--- a/src/hmac/rtl/hmac_reg.sv
+++ b/src/hmac/rtl/hmac_reg.sv
@@ -977,7 +977,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_KEY_CTRL.read_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_KEY_CTRL.read_en.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_KEY_CTRL.read_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.HMAC512_KV_RD_KEY_CTRL.read_en.hwclr) begin // HW Clear
@@ -1001,7 +1001,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_KEY_CTRL.read_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_KEY_CTRL.read_entry.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_KEY_CTRL.read_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -1022,7 +1022,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_KEY_CTRL.pcr_hash_extend.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_KEY_CTRL.pcr_hash_extend.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_KEY_CTRL.pcr_hash_extend.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -1043,7 +1043,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_KEY_CTRL.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_KEY_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_KEY_CTRL.rsvd.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_KEY_CTRL.rsvd.value & ~decoded_wr_biten[31:7]) | (decoded_wr_data[31:7] & decoded_wr_biten[31:7]);
             load_next_c = '1;
         end
@@ -1087,7 +1087,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_BLOCK_CTRL.read_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_BLOCK_CTRL.read_en.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_BLOCK_CTRL.read_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.HMAC512_KV_RD_BLOCK_CTRL.read_en.hwclr) begin // HW Clear
@@ -1111,7 +1111,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_BLOCK_CTRL.read_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_BLOCK_CTRL.read_entry.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_BLOCK_CTRL.read_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -1132,7 +1132,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_BLOCK_CTRL.pcr_hash_extend.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_BLOCK_CTRL.pcr_hash_extend.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_BLOCK_CTRL.pcr_hash_extend.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -1153,7 +1153,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_RD_BLOCK_CTRL.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_RD_BLOCK_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_RD_BLOCK_CTRL.rsvd.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_RD_BLOCK_CTRL.rsvd.value & ~decoded_wr_biten[31:7]) | (decoded_wr_data[31:7] & decoded_wr_biten[31:7]);
             load_next_c = '1;
         end
@@ -1197,7 +1197,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.write_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.write_en.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.write_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.HMAC512_KV_WR_CTRL.write_en.hwclr) begin // HW Clear
@@ -1221,7 +1221,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.write_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.write_entry.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.write_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -1242,7 +1242,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.hmac_key_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.hmac_key_dest_valid.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.hmac_key_dest_valid.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -1263,7 +1263,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.hmac_block_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.hmac_block_dest_valid.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.hmac_block_dest_valid.value & ~decoded_wr_biten[7:7]) | (decoded_wr_data[7:7] & decoded_wr_biten[7:7]);
             load_next_c = '1;
         end
@@ -1284,7 +1284,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.mldsa_seed_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.mldsa_seed_dest_valid.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.mldsa_seed_dest_valid.value & ~decoded_wr_biten[8:8]) | (decoded_wr_data[8:8] & decoded_wr_biten[8:8]);
             load_next_c = '1;
         end
@@ -1305,7 +1305,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.ecc_pkey_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.ecc_pkey_dest_valid.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.ecc_pkey_dest_valid.value & ~decoded_wr_biten[9:9]) | (decoded_wr_data[9:9] & decoded_wr_biten[9:9]);
             load_next_c = '1;
         end
@@ -1326,7 +1326,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.ecc_seed_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.ecc_seed_dest_valid.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.ecc_seed_dest_valid.value & ~decoded_wr_biten[10:10]) | (decoded_wr_data[10:10] & decoded_wr_biten[10:10]);
             load_next_c = '1;
         end
@@ -1347,7 +1347,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.aes_key_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.aes_key_dest_valid.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.aes_key_dest_valid.value & ~decoded_wr_biten[11:11]) | (decoded_wr_data[11:11] & decoded_wr_biten[11:11]);
             load_next_c = '1;
         end
@@ -1368,7 +1368,7 @@ module hmac_reg (
         automatic logic load_next_c;
         next_c = field_storage.HMAC512_KV_WR_CTRL.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.HMAC512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.HMAC512_KV_WR_CTRL.rsvd.swwe) begin // SW write
             next_c = (field_storage.HMAC512_KV_WR_CTRL.rsvd.value & ~decoded_wr_biten[31:12]) | (decoded_wr_data[31:12] & decoded_wr_biten[31:12]);
             load_next_c = '1;
         end
diff --git a/src/hmac/rtl/hmac_reg_pkg.sv b/src/hmac/rtl/hmac_reg_pkg.sv
index 67ba3ced8..fbe965758 100644
--- a/src/hmac/rtl/hmac_reg_pkg.sv
+++ b/src/hmac/rtl/hmac_reg_pkg.sv
@@ -90,11 +90,27 @@ package hmac_reg_pkg;
     } hmac_reg__HMAC512_TAG__in_t;
 
     typedef struct packed{
+        logic swwe;
         logic hwclr;
     } kv_read_ctrl_reg__read_en__in_t;
 
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__read_entry__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__pcr_hash_extend__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__rsvd__in_t;
+
     typedef struct packed{
         kv_read_ctrl_reg__read_en__in_t read_en;
+        kv_read_ctrl_reg__read_entry__in_t read_entry;
+        kv_read_ctrl_reg__pcr_hash_extend__in_t pcr_hash_extend;
+        kv_read_ctrl_reg__rsvd__in_t rsvd;
     } kv_read_ctrl_reg__in_t;
 
     typedef struct packed{
@@ -117,11 +133,52 @@ package hmac_reg_pkg;
     } kv_status_reg__in_t;
 
     typedef struct packed{
+        logic swwe;
         logic hwclr;
     } kv_write_ctrl_reg__write_en__in_t;
 
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__write_entry__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__hmac_key_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__hmac_block_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__mldsa_seed_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__ecc_pkey_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__ecc_seed_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__aes_key_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__rsvd__in_t;
+
     typedef struct packed{
         kv_write_ctrl_reg__write_en__in_t write_en;
+        kv_write_ctrl_reg__write_entry__in_t write_entry;
+        kv_write_ctrl_reg__hmac_key_dest_valid__in_t hmac_key_dest_valid;
+        kv_write_ctrl_reg__hmac_block_dest_valid__in_t hmac_block_dest_valid;
+        kv_write_ctrl_reg__mldsa_seed_dest_valid__in_t mldsa_seed_dest_valid;
+        kv_write_ctrl_reg__ecc_pkey_dest_valid__in_t ecc_pkey_dest_valid;
+        kv_write_ctrl_reg__ecc_seed_dest_valid__in_t ecc_seed_dest_valid;
+        kv_write_ctrl_reg__aes_key_dest_valid__in_t aes_key_dest_valid;
+        kv_write_ctrl_reg__rsvd__in_t rsvd;
     } kv_write_ctrl_reg__in_t;
 
     typedef struct packed{
diff --git a/src/integration/asserts/caliptra_top_sva.sv b/src/integration/asserts/caliptra_top_sva.sv
index 08fa6dd7d..a517eb32a 100644
--- a/src/integration/asserts/caliptra_top_sva.sv
+++ b/src/integration/asserts/caliptra_top_sva.sv
@@ -573,7 +573,7 @@ module caliptra_top_sva
       // when (`MLDSA_ZEROIZATION || `MLDSA_SCAN_DEBUG) is active
       ZEROIZE_MEM_DONE_TRANSITION: assert property (
         @(posedge `SVA_RDC_CLK)
-        (`MLDSA_ZEROIZATION || `MLDSA_SCAN_DEBUG) |=> 
+        $rose(`MLDSA_ZEROIZATION || `MLDSA_SCAN_DEBUG) |=> 
         ( !`MLDSA_PATH.zeroize_mem_done )[*0:$] ##1 
         $rose(`MLDSA_PATH.zeroize_mem_done)
       )
@@ -859,12 +859,12 @@ module caliptra_top_sva
                                     )
                         else $display("SVA ERROR: ECC VALID flag mismatch!");
                         
-  MLDSA_valid_flag:     assert property (
-                          @(posedge `SVA_RDC_CLK)
-                          disable iff (`SERVICES_PATH.disable_mldsa_sva)
-                          `MLDSA_PATH.mldsa_valid_reg |-> `MLDSA_PATH.mldsa_ready
-                      )
-                      else $display("SVA ERROR: MLDSA VALID flag mismatch!");
+  // MLDSA_valid_flag:     assert property (
+  //                         @(posedge `SVA_RDC_CLK)
+  //                         disable iff (`SERVICES_PATH.disable_mldsa_sva)
+  //                         `MLDSA_PATH.mldsa_valid_reg |-> `MLDSA_PATH.mldsa_ready
+  //                     )
+  //                     else $display("SVA ERROR: MLDSA VALID flag mismatch!");
 
   //SVA for SHA512 restore
   sha512_restore_cmd:   assert property ( 
diff --git a/src/keyvault/rtl/kv_def.rdl b/src/keyvault/rtl/kv_def.rdl
index 0bae882b5..71fc9200d 100644
--- a/src/keyvault/rtl/kv_def.rdl
+++ b/src/keyvault/rtl/kv_def.rdl
@@ -42,6 +42,7 @@
 
         default sw = rw;
         default hw = r;
+        default swwe = true;
 
         field {desc = "Indicates that the read data is to come from the key vault.
                        Setting this bit to 1 initiates copying of data from the key vault."; hwclr;} read_en = 0;
@@ -57,6 +58,7 @@
 
         default sw = rw;
         default hw = r;
+        default swwe = true;
 
         field {desc = "Indicates that the result is to be stored in the key vault.
                        Setting this bit to 1 will copy the result to the keyvault when it is ready."; hwclr;} write_en = 0;
diff --git a/src/keyvault/rtl/kv_read_client.sv b/src/keyvault/rtl/kv_read_client.sv
index 8e2d52457..98a9debfb 100644
--- a/src/keyvault/rtl/kv_read_client.sv
+++ b/src/keyvault/rtl/kv_read_client.sv
@@ -90,7 +90,11 @@ always_ff @(posedge clk or negedge rst_b) begin
         error_code <= KV_SUCCESS;
     end
     else begin
-        error_code <= read_ctrl_reg.read_en & kv_resp.error ? KV_READ_FAIL : 
+        // On first beat of kv read, latch any error conditions.
+        // On subsequent beats of kv read, preserve any error that was previously
+        // flagged or decode new error conditions
+        error_code <= read_ctrl_reg.read_en && |write_offset && (error_code != KV_SUCCESS) ? error_code :
+                      read_ctrl_reg.read_en & kv_resp.error ? KV_READ_FAIL : 
                       read_ctrl_reg.read_en & ~kv_resp.error ? KV_SUCCESS : error_code;
     end
 end
diff --git a/src/keyvault/rtl/kv_write_client.sv b/src/keyvault/rtl/kv_write_client.sv
index 63a196156..7fa4b4dcb 100644
--- a/src/keyvault/rtl/kv_write_client.sv
+++ b/src/keyvault/rtl/kv_write_client.sv
@@ -94,7 +94,11 @@ always_ff @(posedge clk or negedge rst_b) begin
         error_code <= KV_SUCCESS;
     end
     else begin
-        error_code <= dest_write_en & kv_resp.error ? KV_WRITE_FAIL : 
+        // On first beat of kv write, latch any error conditions.
+        // On subsequent beats of kv write, preserve any error that was previously
+        // flagged or decode new error conditions
+        error_code <= dest_write_en && |dest_write_offset && (error_code != KV_SUCCESS) ? error_code : 
+                      dest_write_en & kv_resp.error ? KV_WRITE_FAIL : 
                       dest_write_en & ~kv_resp.error ? KV_SUCCESS : error_code;
     end
 end
diff --git a/src/sha512/rtl/sha512.sv b/src/sha512/rtl/sha512.sv
index 63f6aa041..90e848ecb 100644
--- a/src/sha512/rtl/sha512.sv
+++ b/src/sha512/rtl/sha512.sv
@@ -328,6 +328,25 @@ module sha512
 
   end
 
+    // Software write-enables to prevent KV reg manipulation mid-operation
+    always_comb hwif_in.SHA512_VAULT_RD_CTRL.read_en.swwe         = !kv_read_data_present && ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_VAULT_RD_CTRL.read_entry.swwe      = !kv_read_data_present && ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_VAULT_RD_CTRL.pcr_hash_extend.swwe = !kv_read_data_present && ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_VAULT_RD_CTRL.rsvd.swwe            = !kv_read_data_present && ready_reg && !gen_hash_ip;
+
+    // KV write control must be written before SHA core operation begins, even though
+    // output isn't written to KV until the end of the operation.
+    // Prevent partial-key attacks by blocking register modifications during core execution.
+    always_comb hwif_in.SHA512_KV_WR_CTRL.write_en.swwe              = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.write_entry.swwe           = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.hmac_key_dest_valid.swwe   = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.hmac_block_dest_valid.swwe = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.mldsa_seed_dest_valid.swwe = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.ecc_pkey_dest_valid.swwe   = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.ecc_seed_dest_valid.swwe   = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.aes_key_dest_valid.swwe    = ready_reg && !gen_hash_ip;
+    always_comb hwif_in.SHA512_KV_WR_CTRL.rsvd.swwe                  = ready_reg && !gen_hash_ip;
+
   `CALIPTRA_KV_WRITE_CTRL_REG2STRUCT(kv_write_ctrl_reg, SHA512_KV_WR_CTRL)
   `CALIPTRA_KV_READ_CTRL_REG2STRUCT(kv_read_ctrl_reg, SHA512_VAULT_RD_CTRL)
 
diff --git a/src/sha512/rtl/sha512_reg.sv b/src/sha512/rtl/sha512_reg.sv
index ce443075a..54c386a1a 100644
--- a/src/sha512/rtl/sha512_reg.sv
+++ b/src/sha512/rtl/sha512_reg.sv
@@ -914,7 +914,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_VAULT_RD_CTRL.read_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr && hwif_in.SHA512_VAULT_RD_CTRL.read_en.swwe) begin // SW write
             next_c = (field_storage.SHA512_VAULT_RD_CTRL.read_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.SHA512_VAULT_RD_CTRL.read_en.hwclr) begin // HW Clear
@@ -938,7 +938,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_VAULT_RD_CTRL.read_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr && hwif_in.SHA512_VAULT_RD_CTRL.read_entry.swwe) begin // SW write
             next_c = (field_storage.SHA512_VAULT_RD_CTRL.read_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -959,7 +959,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_VAULT_RD_CTRL.pcr_hash_extend.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr && hwif_in.SHA512_VAULT_RD_CTRL.pcr_hash_extend.swwe) begin // SW write
             next_c = (field_storage.SHA512_VAULT_RD_CTRL.pcr_hash_extend.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -980,7 +980,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_VAULT_RD_CTRL.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_VAULT_RD_CTRL && decoded_req_is_wr && hwif_in.SHA512_VAULT_RD_CTRL.rsvd.swwe) begin // SW write
             next_c = (field_storage.SHA512_VAULT_RD_CTRL.rsvd.value & ~decoded_wr_biten[31:7]) | (decoded_wr_data[31:7] & decoded_wr_biten[31:7]);
             load_next_c = '1;
         end
@@ -1024,7 +1024,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.write_en.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.write_en.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.write_en.value & ~decoded_wr_biten[0:0]) | (decoded_wr_data[0:0] & decoded_wr_biten[0:0]);
             load_next_c = '1;
         end else if(hwif_in.SHA512_KV_WR_CTRL.write_en.hwclr) begin // HW Clear
@@ -1048,7 +1048,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.write_entry.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.write_entry.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.write_entry.value & ~decoded_wr_biten[5:1]) | (decoded_wr_data[5:1] & decoded_wr_biten[5:1]);
             load_next_c = '1;
         end
@@ -1069,7 +1069,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.hmac_key_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.hmac_key_dest_valid.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.hmac_key_dest_valid.value & ~decoded_wr_biten[6:6]) | (decoded_wr_data[6:6] & decoded_wr_biten[6:6]);
             load_next_c = '1;
         end
@@ -1090,7 +1090,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.hmac_block_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.hmac_block_dest_valid.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.hmac_block_dest_valid.value & ~decoded_wr_biten[7:7]) | (decoded_wr_data[7:7] & decoded_wr_biten[7:7]);
             load_next_c = '1;
         end
@@ -1111,7 +1111,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.mldsa_seed_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.mldsa_seed_dest_valid.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.mldsa_seed_dest_valid.value & ~decoded_wr_biten[8:8]) | (decoded_wr_data[8:8] & decoded_wr_biten[8:8]);
             load_next_c = '1;
         end
@@ -1132,7 +1132,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.ecc_pkey_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.ecc_pkey_dest_valid.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.ecc_pkey_dest_valid.value & ~decoded_wr_biten[9:9]) | (decoded_wr_data[9:9] & decoded_wr_biten[9:9]);
             load_next_c = '1;
         end
@@ -1153,7 +1153,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.ecc_seed_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.ecc_seed_dest_valid.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.ecc_seed_dest_valid.value & ~decoded_wr_biten[10:10]) | (decoded_wr_data[10:10] & decoded_wr_biten[10:10]);
             load_next_c = '1;
         end
@@ -1174,7 +1174,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.aes_key_dest_valid.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.aes_key_dest_valid.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.aes_key_dest_valid.value & ~decoded_wr_biten[11:11]) | (decoded_wr_data[11:11] & decoded_wr_biten[11:11]);
             load_next_c = '1;
         end
@@ -1195,7 +1195,7 @@ module sha512_reg (
         automatic logic load_next_c;
         next_c = field_storage.SHA512_KV_WR_CTRL.rsvd.value;
         load_next_c = '0;
-        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr) begin // SW write
+        if(decoded_reg_strb.SHA512_KV_WR_CTRL && decoded_req_is_wr && hwif_in.SHA512_KV_WR_CTRL.rsvd.swwe) begin // SW write
             next_c = (field_storage.SHA512_KV_WR_CTRL.rsvd.value & ~decoded_wr_biten[31:12]) | (decoded_wr_data[31:12] & decoded_wr_biten[31:12]);
             load_next_c = '1;
         end
diff --git a/src/sha512/rtl/sha512_reg_pkg.sv b/src/sha512/rtl/sha512_reg_pkg.sv
index bbf019803..5008b624e 100644
--- a/src/sha512/rtl/sha512_reg_pkg.sv
+++ b/src/sha512/rtl/sha512_reg_pkg.sv
@@ -65,11 +65,27 @@ package sha512_reg_pkg;
     } sha512_reg__SHA512_DIGEST__in_t;
 
     typedef struct packed{
+        logic swwe;
         logic hwclr;
     } kv_read_ctrl_reg__read_en__in_t;
 
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__read_entry__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__pcr_hash_extend__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_read_ctrl_reg__rsvd__in_t;
+
     typedef struct packed{
         kv_read_ctrl_reg__read_en__in_t read_en;
+        kv_read_ctrl_reg__read_entry__in_t read_entry;
+        kv_read_ctrl_reg__pcr_hash_extend__in_t pcr_hash_extend;
+        kv_read_ctrl_reg__rsvd__in_t rsvd;
     } kv_read_ctrl_reg__in_t;
 
     typedef struct packed{
@@ -92,11 +108,52 @@ package sha512_reg_pkg;
     } kv_status_reg__in_t;
 
     typedef struct packed{
+        logic swwe;
         logic hwclr;
     } kv_write_ctrl_reg__write_en__in_t;
 
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__write_entry__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__hmac_key_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__hmac_block_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__mldsa_seed_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__ecc_pkey_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__ecc_seed_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__aes_key_dest_valid__in_t;
+
+    typedef struct packed{
+        logic swwe;
+    } kv_write_ctrl_reg__rsvd__in_t;
+
     typedef struct packed{
         kv_write_ctrl_reg__write_en__in_t write_en;
+        kv_write_ctrl_reg__write_entry__in_t write_entry;
+        kv_write_ctrl_reg__hmac_key_dest_valid__in_t hmac_key_dest_valid;
+        kv_write_ctrl_reg__hmac_block_dest_valid__in_t hmac_block_dest_valid;
+        kv_write_ctrl_reg__mldsa_seed_dest_valid__in_t mldsa_seed_dest_valid;
+        kv_write_ctrl_reg__ecc_pkey_dest_valid__in_t ecc_pkey_dest_valid;
+        kv_write_ctrl_reg__ecc_seed_dest_valid__in_t ecc_seed_dest_valid;
+        kv_write_ctrl_reg__aes_key_dest_valid__in_t aes_key_dest_valid;
+        kv_write_ctrl_reg__rsvd__in_t rsvd;
     } kv_write_ctrl_reg__in_t;
 
     typedef struct packed{
diff --git a/src/soc_ifc/rtl/soc_ifc_external_reg.rdl b/src/soc_ifc/rtl/soc_ifc_external_reg.rdl
index f55b7abd0..23c5dddd4 100644
--- a/src/soc_ifc/rtl/soc_ifc_external_reg.rdl
+++ b/src/soc_ifc/rtl/soc_ifc_external_reg.rdl
@@ -314,7 +314,7 @@ reg {
                    [br][lb]15:8[rb] Patch version
                    [br][lb] 7:4[rb] Minor version
                    [br][lb] 3:0[rb] Major version";
-           sw=r; resetsignal = cptra_rst_b;} CPTRA_GENERATION[16]=0x0102;
+           sw=r; resetsignal = cptra_rst_b;} CPTRA_GENERATION[16]=0x0202;
     field {sw=r; hw=w; resetsignal = cptra_rst_b;} SOC_STEPPING_ID[16]=0;
 } CPTRA_HW_REV_ID;
 reg {
diff --git a/src/soc_ifc/rtl/soc_ifc_reg.sv b/src/soc_ifc/rtl/soc_ifc_reg.sv
index 42f79c501..8544eb702 100644
--- a/src/soc_ifc/rtl/soc_ifc_reg.sv
+++ b/src/soc_ifc/rtl/soc_ifc_reg.sv
@@ -7106,7 +7106,7 @@ module soc_ifc_reg (
     for(genvar i0=0; i0<2; i0++) begin
         assign readback_array[i0*1 + 51][31:0] = (decoded_reg_strb.CPTRA_GENERIC_OUTPUT_WIRES[i0] && !decoded_req_is_wr) ? field_storage.CPTRA_GENERIC_OUTPUT_WIRES[i0].generic_wires.value : '0;
     end
-    assign readback_array[53][15:0] = (decoded_reg_strb.CPTRA_HW_REV_ID && !decoded_req_is_wr) ? 16'h102 : '0;
+    assign readback_array[53][15:0] = (decoded_reg_strb.CPTRA_HW_REV_ID && !decoded_req_is_wr) ? 16'h202 : '0;
     assign readback_array[53][31:16] = (decoded_reg_strb.CPTRA_HW_REV_ID && !decoded_req_is_wr) ? hwif_in.CPTRA_HW_REV_ID.SOC_STEPPING_ID.next : '0;
     for(genvar i0=0; i0<2; i0++) begin
         assign readback_array[i0*1 + 54][31:0] = (decoded_reg_strb.CPTRA_FW_REV_ID[i0] && !decoded_req_is_wr) ? field_storage.CPTRA_FW_REV_ID[i0].REV_ID.value : '0;
diff --git a/src/soc_ifc/rtl/soc_ifc_reg_uvm.sv b/src/soc_ifc/rtl/soc_ifc_reg_uvm.sv
index 57833dbab..6a0847819 100644
--- a/src/soc_ifc/rtl/soc_ifc_reg_uvm.sv
+++ b/src/soc_ifc/rtl/soc_ifc_reg_uvm.sv
@@ -867,7 +867,7 @@ package soc_ifc_reg_uvm;
 
         virtual function void build();
             this.CPTRA_GENERATION = new("CPTRA_GENERATION");
-            this.CPTRA_GENERATION.configure(this, 16, 0, "RO", 0, 'h102, 1, 1, 0);
+            this.CPTRA_GENERATION.configure(this, 16, 0, "RO", 0, 'h202, 1, 1, 0);
             this.SOC_STEPPING_ID = new("SOC_STEPPING_ID");
             this.SOC_STEPPING_ID.configure(this, 16, 16, "RO", 1, 'h0, 1, 1, 0);
             if (has_coverage(UVM_CVR_REG_BITS)) begin
diff --git a/submodules/adams-bridge b/submodules/adams-bridge
index 1cad0334e..a0e75846d 160000
--- a/submodules/adams-bridge
+++ b/submodules/adams-bridge
@@ -1,1 +1,1 @@
-Subproject commit 1cad0334eebf66173f80500f4fc0b628f7cf3335
+Subproject commit a0e75846d166870da29ce0f6a45ca8cac9dbc204
diff --git a/tools/scripts/Makefile b/tools/scripts/Makefile
index 804486564..febd29a86 100644
--- a/tools/scripts/Makefile
+++ b/tools/scripts/Makefile
@@ -17,9 +17,9 @@ SHELL = /usr/bin/env bash
 PLAYBOOK_RANDOM_SEED ?= $(shell date +%s)
 BUILD_CFLAGS ?= 
 # Cflags to give fw visibility to expected hw configuration
-# Current release version is 2.0.1 - smoke test uses this value to check HW_REV_ID register
-# Update the value here after 2.0.1
-CALIPTRA_HW_REV_ID=0x0102
+# Current release version is 2.0.2 - smoke test uses this value to check HW_REV_ID register
+# Update the value here after 2.0.2
+CALIPTRA_HW_REV_ID=0x0202
 # After 1.1, LMS accelerator is always available
 HWCFG_CFLAGS ?= -DCALIPTRA_HWCONFIG_LMS_EN -DCALIPTRA_HW_REV_ID=$(CALIPTRA_HW_REV_ID)
 TEST_CFLAGS = -g -O3 -DMY_RANDOM_SEED=$(PLAYBOOK_RANDOM_SEED) $(BUILD_CFLAGS)

PATCH_EOF
