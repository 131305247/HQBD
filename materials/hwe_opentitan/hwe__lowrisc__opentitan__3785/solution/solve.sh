#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/otp_ctrl/rtl/otp_ctrl_scrmbl.sv b/hw/ip/otp_ctrl/rtl/otp_ctrl_scrmbl.sv
index 993262d19b9a6..9b5d617ccf7ab 100644
--- a/hw/ip/otp_ctrl/rtl/otp_ctrl_scrmbl.sv
+++ b/hw/ip/otp_ctrl/rtl/otp_ctrl_scrmbl.sv
@@ -89,26 +89,16 @@ module otp_ctrl_scrmbl import otp_ctrl_pkg::*; (
   // Decryption Key LUT //
   ////////////////////////
 
-  logic [NumPresentRounds-1:0][4:0] present_round_lut;
   logic [NumScrmblKeys-1:0][ScrmblKeyWidth-1:0] otp_dec_key_lut;
 
   // This pre-calculates the inverse scrambling keys at elab time.
-  for (genvar k = 0; k < NumPresentRounds; k++) begin : gen_round_lut
-    assign present_round_lut[k] = 5'(unsigned'(k+1));
-  end
   `ASSERT_INIT(NumMaxPresentRounds_A, NumPresentRounds <= 31)
 
-  always_comb begin : p_inv_keys
-    for (int k = 0; k < NumScrmblKeys; k++) begin
-      // Initialize with encryption key
-      otp_dec_key_lut[k] = OtpKey[k];
-      for (int j = 0; j < NumPresentRounds; j++) begin
-        // Due to the PRESENT key schedule, we have to step the key schedule function by
-        // NumPresentRounds forwards to get the decryption key.
-        otp_dec_key_lut[k] = prim_cipher_pkg::present_update_key128(otp_dec_key_lut[k],
-                                                                    present_round_lut[j]);
-      end
-    end
+  // Due to the PRESENT key schedule, we have to step the key schedule function by
+  // NumPresentRounds forwards to get the decryption key.
+  for (genvar k = 0; k < NumScrmblKeys; k++) begin : gen_dec_key_lut
+    assign otp_dec_key_lut[k] =
+        prim_cipher_pkg::present_get_dec_key128(OtpKey[k], NumPresentRounds);
   end
   `ASSERT_KNOWN(DecKeyLutKnown_A, otp_dec_key_lut)
 
@@ -116,11 +106,13 @@ module otp_ctrl_scrmbl import otp_ctrl_pkg::*; (
   // Datapath //
   //////////////
 
+  logic [4:0]                   idx_state_d, idx_state_q;
   logic [ScrmblKeyWidth-1:0]    key_state_d, key_state_q;
   logic [ScrmblBlockWidth-1:0]  data_state_d, data_state_q, data_shadow_q;
   logic [ScrmblBlockWidth-1:0]  digest_state_d, digest_state_q;
   logic [ScrmblBlockWidth-1:0]  enc_data_out, dec_data_out;
   logic [ScrmblKeyWidth-1:0]    dec_key_out, enc_key_out;
+  logic [4:0]                   dec_idx_out, enc_idx_out;
   logic [ScrmblKeyWidth-1:0]    otp_digest_const_mux, otp_enc_key_mux, otp_dec_key_mux;
   logic [ScrmblBlockWidth-1:0]  otp_digest_iv_mux;
 
@@ -173,6 +165,11 @@ module otp_ctrl_scrmbl import otp_ctrl_pkg::*; (
                            (key_state_sel == SelDigestChained)  ? {data_state_q, data_shadow_q} :
                                                                   {data_i, data_shadow_q};
 
+  // Initialize the round index state with 1 in all cases, except for the decrypt operation.
+  assign idx_state_d     = (key_state_sel == SelDecKeyOut)      ? dec_idx_out          :
+                           (key_state_sel == SelEncKeyOut)      ? enc_idx_out          :
+                           (key_state_sel == SelDecKeyInit)     ? 5'(NumPresentRounds) : 5'd1;
+
   assign digest_state_d  = enc_data_out;
 
   assign data_o = data_state_q;
@@ -371,8 +368,10 @@ module otp_ctrl_scrmbl import otp_ctrl_pkg::*; (
   ) u_prim_present_enc (
     .data_i ( data_state_q ),
     .key_i  ( key_state_q  ),
+    .idx_i  ( idx_state_q  ),
     .data_o ( enc_data_out ),
-    .key_o  ( enc_key_out  )
+    .key_o  ( enc_key_out  ),
+    .idx_o  ( enc_idx_out  )
   );
 
   prim_present #(
@@ -382,8 +381,10 @@ module otp_ctrl_scrmbl import otp_ctrl_pkg::*; (
   ) u_prim_present_dec (
     .data_i ( data_state_q ),
     .key_i  ( key_state_q  ),
+    .idx_i  ( idx_state_q  ),
     .data_o ( dec_data_out ),
-    .key_o  ( dec_key_out  )
+    .key_o  ( dec_key_out  ),
+    .idx_o  ( dec_idx_out  )
   );
 
   ///////////////
@@ -406,6 +407,7 @@ module otp_ctrl_scrmbl import otp_ctrl_pkg::*; (
     if (!rst_ni) begin
       cnt_q          <= '0;
       key_state_q    <= '0;
+      idx_state_q    <= '0;
       data_state_q   <= '0;
       data_shadow_q  <= '0;
       digest_state_q <= '0;
@@ -423,6 +425,7 @@ module otp_ctrl_scrmbl import otp_ctrl_pkg::*; (
       // enable regs
       if (key_state_en) begin
         key_state_q  <= key_state_d;
+        idx_state_q  <= idx_state_d;
       end
       if (data_state_en) begin
         data_state_q <= data_state_d;
diff --git a/hw/ip/prim/doc/prim_present.md b/hw/ip/prim/doc/prim_present.md
index da7856eed2a3d..e6b0c3805923f 100644
--- a/hw/ip/prim/doc/prim_present.md
+++ b/hw/ip/prim/doc/prim_present.md
@@ -25,17 +25,26 @@ Name         | In/Out | Description
 -------------|--------|---------------------------------
 data_i       | input  | Plaintext input
 key_i        | input  | Key input
+idx_i        | input  | Round index input
 data_o       | output | Output of the ciphertext
+key_o        | output | Key output after keyschedule update
+idx_o        | output | Round index output after keyschedule update
+
+The `key_o` and `idx_o` are useful for iterative implementations where the state of the scheduled key, as well as the current round index have to be registered in between rounds.
+Note that `idx_i` should be initialized to 1 for encryption mode, and to `NumRounds` for decryption mode.
 
 # Theory of Operations
 
 ```
              /---------------\
              |               |
+idx_i        |               | idx_o
+=====/======>|               |=====/======>
+ [5]         |               | [5]
              |    PRESENT    |
-key_i        |               |
-=====/======>|   DataWidth   |
- [KeyWidth]  |   KeyWidth    |
+key_i        |               | key_o
+=====/======>|   DataWidth   |=====/======>
+ [KeyWidth]  |   KeyWidth    | [KeyWidth]
              |   NumRounds   |
 data_i       |               |  data_o
 =====/======>|               |=====/=======>
@@ -49,21 +58,25 @@ The only inputs are the key and the plaintext, and the only output is the cipher
 
 The internal construction follows the the algorithm described in the original [paper](http://www.lightweightcrypto.org/present/present_ches2007.pdf).
 The block size is 64bit and the key size can be either 80bit or 128bit, depending on the security requirements.
-In its original formulation, this cipher has 31 rounds comprised of an XOR operation with a round key, followed by the application of an s-box and a permutation layer:
+In its original formulation, this cipher has 31 rounds comprised of an XOR operation with a round key, followed by the application of an s-box and a permutation layer, as illustrated for the encryption pass below:
 
 ```c++
+NumRounds = 32;
+idx_i = 1;
 
-round_keys = key_derivation(key_i);
+round_keys = key_derivation(key_i, idx_i);
 
 state = data_i;
 
-for (int i=1; i < 32; i++) {
+for (int i=0; i < NumRounds; i++) {
 	state = state ^ round_keys[i];
 	state = sbox4_layer(state);
 	state = perm_layer(state);
 }
 
-data_o = state ^ round_keys[32];
+data_o = state ^ round_keys[NumRounds-1];
+key_o  = round_keys[NumRounds-1];
+idx_o  = idx_i + NumRounds;
 ```
 
 The reduced 32bit block-size variant implemented is non-standard and should only be used for scrambling purposes, since it **is not secure**.
diff --git a/hw/ip/prim/lint/prim.waiver b/hw/ip/prim/lint/prim.waiver
index 0800cac1bf822..edaa71cb9a587 100644
--- a/hw/ip/prim/lint/prim.waiver
+++ b/hw/ip/prim/lint/prim.waiver
@@ -63,3 +63,7 @@ waive -rules {HIER_BRANCH_NOT_READ} -location {tlul_fifo_sync.sv} -regexp {Conne
 # prim_arbiter_fixed
 waive -rules {HIER_BRANCH_NOT_READ INPUT_NOT_READ} -location {prim_arbiter_fixed.sv} -regexp {.*'(clk_i|rst_ni)' is not read from in module 'prim_arbiter_fixed'.*} \
       -comment "clk_ and rst_ni are only used for assertions in this module."
+
+waive -rules {INTEGER} -location{prim_cipher_pkg.sv} -msg {'k' of type int used as a non-constant} \
+      -comment "We need to use the iterator value in the keyschedule function, hence this is ok."
+
diff --git a/hw/ip/prim/rtl/prim_cipher_pkg.sv b/hw/ip/prim/rtl/prim_cipher_pkg.sv
index 0638bd987dde3..742c925363180 100644
--- a/hw/ip/prim/rtl/prim_cipher_pkg.sv
+++ b/hw/ip/prim/rtl/prim_cipher_pkg.sv
@@ -245,12 +245,10 @@ package prim_cipher_pkg;
 
   // inverse key schedule
   function automatic logic [63:0] present_inv_update_key64(logic [63:0] key_in,
-                                                           logic [4:0]  round_idx,
-                                                           // total number of rounds employed
-                                                           logic [4:0]  round_cnt);
+                                                           logic [4:0]  round_idx);
     logic [63:0] key_out = key_in;
     // xor in round counter on bits 19 to 15
-    key_out[19:15] ^= round_cnt + 1 - round_idx;
+    key_out[19:15] ^= round_idx;
     // sbox on uppermost 4 bits
     key_out[63 -: 4] = PRESENT_SBOX4_INV[key_out[63 -: 4]];
     // rotate by 61 to the right
@@ -259,12 +257,10 @@ package prim_cipher_pkg;
   endfunction : present_inv_update_key64
 
   function automatic logic [79:0] present_inv_update_key80(logic [79:0] key_in,
-                                                           logic [4:0]  round_idx,
-                                                           // total number of rounds employed
-                                                           logic [4:0]  round_cnt);
+                                                           logic [4:0]  round_idx);
     logic [79:0] key_out = key_in;
     // xor in round counter on bits 19 to 15
-    key_out[19:15] ^= round_cnt + 1 - round_idx;
+    key_out[19:15] ^= round_idx;
     // sbox on uppermost 4 bits
     key_out[79 -: 4] = PRESENT_SBOX4_INV[key_out[79 -: 4]];
     // rotate by 61 to the right
@@ -273,12 +269,10 @@ package prim_cipher_pkg;
   endfunction : present_inv_update_key80
 
   function automatic logic [127:0] present_inv_update_key128(logic [127:0] key_in,
-                                                             logic [4:0]   round_idx,
-                                                             // total number of rounds employed
-                                                             logic [4:0]   round_cnt);
+                                                             logic [4:0]   round_idx);
     logic [127:0] key_out = key_in;
     // xor in round counter on bits 66 to 62
-    key_out[66:62] ^= round_cnt + 1 - round_idx;
+    key_out[66:62] ^= round_idx;
     // sbox on second highest nibble
     key_out[123 -: 4] = PRESENT_SBOX4_INV[key_out[123 -: 4]];
     // sbox on uppermost 4 bits
@@ -296,7 +290,7 @@ package prim_cipher_pkg;
                                                         logic [4:0]  round_cnt);
     logic [63:0] key_out;
     key_out = key_in;
-    for (int k = 0; k < round_cnt; k++) begin
+    for (int unsigned k = 0; k < round_cnt; k++) begin
       key_out = present_update_key64(key_out, 5'(k + 1));
     end
     return key_out;
@@ -307,7 +301,7 @@ package prim_cipher_pkg;
                                                         logic [4:0]  round_cnt);
     logic [79:0] key_out;
     key_out = key_in;
-    for (int k = 0; k < round_cnt; k++) begin
+    for (int unsigned k = 0; k < round_cnt; k++) begin
       key_out = present_update_key80(key_out, 5'(k + 1));
     end
     return key_out;
@@ -318,7 +312,7 @@ package prim_cipher_pkg;
                                                           logic [4:0]   round_cnt);
     logic [127:0] key_out;
     key_out = key_in;
-    for (int k = 0; k < round_cnt; k++) begin
+    for (int unsigned k = 0; k < round_cnt; k++) begin
       key_out = present_update_key128(key_out, 5'(k + 1));
     end
     return key_out;
diff --git a/hw/ip/prim/rtl/prim_present.sv b/hw/ip/prim/rtl/prim_present.sv
index 7ab029b88f70b..3ee758774fcae 100644
--- a/hw/ip/prim/rtl/prim_present.sv
+++ b/hw/ip/prim/rtl/prim_present.sv
@@ -32,8 +32,14 @@ module prim_present #(
 ) (
   input        [DataWidth-1:0] data_i,
   input        [KeyWidth-1:0]  key_i,
+  // Starting round index for keyschedule [1 ... 31].
+  // Set this to 5'd1 for a fully unrolled encryption, and 5'd31 for a fully unrolled decryption.
+  input        [4:0]           idx_i,
   output logic [DataWidth-1:0] data_o,
-  output logic [KeyWidth-1:0]  key_o
+  output logic [KeyWidth-1:0]  key_o,
+  // Next round index for keyschedule (Enc: idx_i + NumRounds, Dec: idx_i - NumRounds)
+  // Can be ignored for a fully unrolled implementation.
+  output logic [4:0]           idx_o
 );
 
   //////////////
@@ -42,19 +48,22 @@ module prim_present #(
 
   logic [NumRounds:0][DataWidth-1:0] data_state;
   logic [NumRounds:0][KeyWidth-1:0]  round_key;
+  logic [NumRounds:0][4:0]           round_idx;
 
   // initialize
   assign data_state[0] = data_i;
   assign round_key[0]  = key_i;
+  assign round_idx[0]  = idx_i;
 
   for (genvar k = 0; k < NumRounds; k++) begin : gen_round
     logic [DataWidth-1:0] data_state_xor, data_state_sbox;
     // cipher layers
     assign data_state_xor  = data_state[k] ^ round_key[k][KeyWidth-1 : KeyWidth-DataWidth];
-
     ////////////////////////////////
     // decryption pass, performs inverse permutation, sbox and keyschedule
     if (Decrypt) begin : gen_dec
+      // Decrement round count.
+      assign round_idx[k+1] = round_idx[k] - 1'b1;
       // original 64bit variant
       if (DataWidth == 64) begin : gen_d64
         assign data_state_sbox = prim_cipher_pkg::perm_64bit(data_state_xor,
@@ -72,22 +81,21 @@ module prim_present #(
       // original 128bit key variant
       if (KeyWidth == 128) begin : gen_k128
         assign round_key[k+1]  = prim_cipher_pkg::present_inv_update_key128(round_key[k],
-                                                                            5'(k + 1),
-                                                                            5'(NumRounds));
+                                                                            round_idx[k]);
       // original 80bit key variant
       end else if (KeyWidth == 80) begin : gen_k80
         assign round_key[k+1]  = prim_cipher_pkg::present_inv_update_key80(round_key[k],
-                                                                           5'(k + 1),
-                                                                           5'(NumRounds));
+                                                                           round_idx[k]);
       // reduced 64bit key variant
       end else begin : gen_k64
         assign round_key[k+1]  = prim_cipher_pkg::present_inv_update_key64(round_key[k],
-                                                                           5'(k + 1),
-                                                                           5'(NumRounds));
+                                                                           round_idx[k]);
       end
     ////////////////////////////////
     // encryption pass
     end else begin : gen_enc
+      // Increment round count.
+      assign round_idx[k+1] = round_idx[k] + 1'b1;
       // original 64bit variant
       if (DataWidth == 64) begin : gen_d64
         assign data_state_sbox = prim_cipher_pkg::sbox4_64bit(data_state_xor,
@@ -104,13 +112,13 @@ module prim_present #(
       // update round key, count goes from 1 to 31 (max)
       // original 128bit key variant
       if (KeyWidth == 128) begin : gen_k128
-        assign round_key[k+1]  = prim_cipher_pkg::present_update_key128(round_key[k], 5'(k + 1));
+        assign round_key[k+1]  = prim_cipher_pkg::present_update_key128(round_key[k], round_idx[k]);
       // original 80bit key variant
       end else if (KeyWidth == 80) begin : gen_k80
-        assign round_key[k+1]  = prim_cipher_pkg::present_update_key80(round_key[k], 5'(k + 1));
+        assign round_key[k+1]  = prim_cipher_pkg::present_update_key80(round_key[k], round_idx[k]);
       // reduced 64bit key variant
       end else begin : gen_k64
-        assign round_key[k+1]  = prim_cipher_pkg::present_update_key64(round_key[k], 5'(k + 1));
+        assign round_key[k+1]  = prim_cipher_pkg::present_update_key64(round_key[k], round_idx[k]);
       end
     end // gen_enc
     ////////////////////////////////
@@ -119,6 +127,7 @@ module prim_present #(
   // finalize
   assign data_o = data_state[NumRounds] ^ round_key[NumRounds][KeyWidth-1 : KeyWidth-DataWidth];
   assign key_o  = round_key[NumRounds];
+  assign idx_o  = round_idx[NumRounds];
 
   ////////////////
   // assertions //

PATCH_EOF
