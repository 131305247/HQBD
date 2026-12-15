#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/sw/device/lib/dif/dif_aes.c b/sw/device/lib/dif/dif_aes.c
index 8666cc81b5634..b0bc5a61ca7db 100644
--- a/sw/device/lib/dif/dif_aes.c
+++ b/sw/device/lib/dif/dif_aes.c
@@ -16,47 +16,6 @@
  * aes.CTRL.
  */
 
-/*
- * Field to select AES operation.
- *
- * Invalid input values, i.e., value with multiple bits set - are mapped to
- * `kAesOperationFieldValEnc`.
- */
-typedef enum aes_operation_field_val {
-  kAesOperationFieldValInvalid = 0x0,
-  kAesOperationFieldValEnc = 0x1, /**< Enrcyption. */
-  kAesOperationFieldValDec = 0x2, /**< Decryption. */
-} aes_operation_field_val_t;
-
-/*
- * Field to select AES block cipher mode.
- *
- * Invalid input values, i.e., value with multiple bits set - are mapped to
- * `kAesModeFieldValNone`.
- */
-typedef enum aes_mode_field_val {
-  kAesModeFieldValEcb = 0x01,  /**< The Electronic Codebook Mode. */
-  kAesModeFieldValCbc = 0x02,  /**< The Cipher Block Chaining Mode. */
-  kAesModeFieldValCfb = 0x04,  /**< TODO */
-  kAesModeFieldValOfb = 0x08,  /**< TODO */
-  kAesModeFieldValCtr = 0x10,  /**< The Counter Mode. */
-  kAesModeFieldValNone = 0x20, /**< TODO */
-} aes_mode_field_val_t;
-
-/*
- * Field to select AES key length.
- *
- * Invalid input values, i.e., value with multiple bits set, value 3'b000, and
- * value 3'b010 in case 192-bit keys are not supported (disabled at compile
- * time) are mapped to `kAesKeyFieldVal256`.
- */
-typedef enum aes_key_field_val {
-  kAesKeyFieldValInvalid = 0x00,
-  kAesKeyFieldVal128 = 0x01,
-  kAesKeyFieldVal192 = 0x02,
-  kAesKeyFieldVal256 = 0x04,
-} aes_key_field_val_t;
-
 static bool aes_idle(const dif_aes_t *aes) {
   return mmio_region_get_bit32(aes->base_addr, AES_STATUS_REG_OFFSET,
                                AES_STATUS_IDLE_BIT);
@@ -123,101 +82,29 @@ static void aes_clear_internal_state(const dif_aes_t *aes) {
   }
 }
 
-static aes_operation_field_val_t operation_to_field(
-    dif_aes_operation_t operation) {
-  switch (operation) {
-    case kDifAesOperationEncrypt:
-      return kAesOperationFieldValEnc;
-    case kDifAesOperationDecrypt:
-      return kAesOperationFieldValDec;
-    default:
-      return kAesOperationFieldValInvalid;
-  }
-}
-
-// TODO: We should extract the MODE from the transaction using this function and
-// not separately provide it. See
-// https://github.com/lowRISC/opentitan/issues/10487
-// static aes_mode_field_val_t mode_to_field(dif_aes_mode_t mode) {
-//  switch (mode) {
-//    case kDifAesModeEcb:
-//      return kAesModeFieldValEcb;
-//    case kDifAesModeCbc:
-//      return kAesModeFieldValCbc;
-//    case kDifAesModeCfb:
-//      return kAesModeFieldValCfb;
-//    case kDifAesModeOfb:
-//      return kAesModeFieldValOfb;
-//    case kDifAesModeCtr:
-//      return kAesModeFieldValCtr;
-//    default:
-//      return kAesModeFieldValNone;
-//  }
-//}
-
-static aes_key_field_val_t key_to_field(dif_aes_key_length_t key) {
-  switch (key) {
-    case kDifAesKey128:
-      return kAesKeyFieldVal128;
-    case kDifAesKey192:
-      return kAesKeyFieldVal192;
-    case kDifAesKey256:
-      return kAesKeyFieldVal256;
-    default:
-      return kAesKeyFieldValInvalid;
-  }
-}
-
 /**
  * Configures AES. Is used by every `dif_aes_start_<mode>` function.
  *
  * @param aes AES state data.
  * @param transaction Configuration data, common across all Cipher modes.
- * @param mode_val Block cipher mode of operation register write value.
  * @return `dif_result_t`.
  */
 static dif_result_t configure(const dif_aes_t *aes,
-                              const dif_aes_transaction_t *transaction,
-                              aes_mode_field_val_t mode_val) {
-  aes_operation_field_val_t operation_val =
-      operation_to_field(transaction->operation);
-  if (operation_val == kAesOperationFieldValInvalid) {
-    return kDifError;
-  }
-  // TODO: We should extract the mode from the transaction and not separately
-  // provide it. See https://github.com/lowRISC/opentitan/issues/10487
-  // aes_mode_field_val_t mode_val = mode_to_field(transaction->mode);
-  // if (mode_val == kAesModeFieldValNone) {
-  //  return kDifError;
-  //}
-  aes_key_field_val_t key_len_val = key_to_field(transaction->key_len);
-  if (key_len_val == kAesKeyFieldValInvalid) {
-    return kDifError;
-  }
-
+                              const dif_aes_transaction_t *transaction) {
   uint32_t reg = bitfield_field32_write(0, AES_CTRL_SHADOWED_OPERATION_FIELD,
-                                        operation_val);
+                                        transaction->operation);
 
-  reg = bitfield_field32_write(reg, AES_CTRL_SHADOWED_MODE_FIELD, mode_val);
+  reg = bitfield_field32_write(reg, AES_CTRL_SHADOWED_MODE_FIELD,
+                               transaction->mode);
 
-  reg =
-      bitfield_field32_write(reg, AES_CTRL_SHADOWED_KEY_LEN_FIELD, key_len_val);
-
-  if (transaction->manual_operation == kDifAesManualOperationManual) {
-    reg =
-        bitfield_bit32_write(reg, AES_CTRL_SHADOWED_MANUAL_OPERATION_BIT, true);
-  } else {
-    reg = bitfield_bit32_write(reg, AES_CTRL_SHADOWED_MANUAL_OPERATION_BIT,
-                               false);
-  }
+  reg = bitfield_field32_write(reg, AES_CTRL_SHADOWED_KEY_LEN_FIELD,
+                               transaction->key_len);
 
-  if (transaction->masking == kDifAesMaskingForceZero) {
-    reg =
-        bitfield_bit32_write(reg, AES_CTRL_SHADOWED_FORCE_ZERO_MASKS_BIT, true);
-  } else {
-    reg = bitfield_bit32_write(reg, AES_CTRL_SHADOWED_FORCE_ZERO_MASKS_BIT,
-                               false);
-  }
+  bool flag = transaction->manual_operation == kDifAesManualOperationManual;
+  reg = bitfield_bit32_write(reg, AES_CTRL_SHADOWED_MANUAL_OPERATION_BIT, flag);
+
+  flag = transaction->masking == kDifAesMaskingForceZero;
+  reg = bitfield_bit32_write(reg, AES_CTRL_SHADOWED_FORCE_ZERO_MASKS_BIT, flag);
 
   aes_shadowed_write(aes->base_addr, AES_CTRL_SHADOWED_REG_OFFSET, reg);
 
@@ -265,89 +152,11 @@ dif_result_t dif_aes_reset(const dif_aes_t *aes) {
   return kDifOk;
 }
 
-dif_result_t dif_aes_start_ecb(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key) {
-  if (aes == NULL || transaction == NULL) {
-    return kDifBadArg;
-  }
-
-  if (!aes_idle(aes)) {
-    return kDifUnavailable;
-  }
-
-  dif_result_t result = configure(aes, transaction, kAesModeFieldValEcb);
-  if (result != kDifOk) {
-    return result;
-  }
-
-  aes_set_multireg(aes, &key.share0[0], AES_KEY_SHARE0_MULTIREG_COUNT,
-                   AES_KEY_SHARE0_0_REG_OFFSET);
-
-  aes_set_multireg(aes, &key.share1[0], AES_KEY_SHARE1_MULTIREG_COUNT,
-                   AES_KEY_SHARE1_0_REG_OFFSET);
-
-  return kDifOk;
-}
-
-dif_result_t dif_aes_start_cbc(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv) {
-  if (aes == NULL || transaction == NULL) {
-    return kDifBadArg;
-  }
-
-  if (!aes_idle(aes)) {
-    return kDifUnavailable;
-  }
-
-  dif_result_t result = configure(aes, transaction, kAesModeFieldValCbc);
-  if (result != kDifOk) {
-    return result;
-  }
-
-  aes_set_multireg(aes, &key.share0[0], AES_KEY_SHARE0_MULTIREG_COUNT,
-                   AES_KEY_SHARE0_0_REG_OFFSET);
-
-  aes_set_multireg(aes, &key.share1[0], AES_KEY_SHARE1_MULTIREG_COUNT,
-                   AES_KEY_SHARE1_0_REG_OFFSET);
-
-  aes_set_multireg(aes, &iv.iv[0], AES_IV_MULTIREG_COUNT, AES_IV_0_REG_OFFSET);
-
-  return kDifOk;
-}
-
-dif_result_t dif_aes_start_ctr(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv) {
-  if (aes == NULL || transaction == NULL) {
-    return kDifBadArg;
-  }
-
-  if (!aes_idle(aes)) {
-    return kDifUnavailable;
-  }
-
-  dif_result_t result = configure(aes, transaction, kAesModeFieldValCtr);
-  if (result != kDifOk) {
-    return result;
-  }
-
-  aes_set_multireg(aes, &key.share0[0], AES_KEY_SHARE0_MULTIREG_COUNT,
-                   AES_KEY_SHARE0_0_REG_OFFSET);
-
-  aes_set_multireg(aes, &key.share1[0], AES_KEY_SHARE1_MULTIREG_COUNT,
-                   AES_KEY_SHARE1_0_REG_OFFSET);
-
-  aes_set_multireg(aes, &iv.iv[0], AES_IV_MULTIREG_COUNT, AES_IV_0_REG_OFFSET);
-
-  return kDifOk;
-}
-
-dif_result_t dif_aes_start_ofb(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv) {
-  if (aes == NULL || transaction == NULL) {
+dif_result_t dif_aes_start(const dif_aes_t *aes,
+                           const dif_aes_transaction_t *transaction,
+                           dif_aes_key_share_t key, const dif_aes_iv_t *iv) {
+  if (aes == NULL || transaction == NULL ||
+      (iv == NULL && transaction->mode != kDifAesModeEcb)) {
     return kDifBadArg;
   }
 
@@ -355,7 +164,7 @@ dif_result_t dif_aes_start_ofb(const dif_aes_t *aes,
     return kDifUnavailable;
   }
 
-  dif_result_t result = configure(aes, transaction, kAesModeFieldValOfb);
+  dif_result_t result = configure(aes, transaction);
   if (result != kDifOk) {
     return result;
   }
@@ -366,35 +175,11 @@ dif_result_t dif_aes_start_ofb(const dif_aes_t *aes,
   aes_set_multireg(aes, &key.share1[0], AES_KEY_SHARE1_MULTIREG_COUNT,
                    AES_KEY_SHARE1_0_REG_OFFSET);
 
-  aes_set_multireg(aes, &iv.iv[0], AES_IV_MULTIREG_COUNT, AES_IV_0_REG_OFFSET);
-
-  return kDifOk;
-}
-
-dif_result_t dif_aes_start_cfb(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv) {
-  if (aes == NULL || transaction == NULL) {
-    return kDifBadArg;
-  }
-
-  if (!aes_idle(aes)) {
-    return kDifUnavailable;
-  }
-
-  dif_result_t result = configure(aes, transaction, kAesModeFieldValCfb);
-  if (result != kDifOk) {
-    return result;
+  if (transaction->mode != kDifAesModeEcb) {
+    aes_set_multireg(aes, &iv->iv[0], AES_IV_MULTIREG_COUNT,
+                     AES_IV_0_REG_OFFSET);
   }
 
-  aes_set_multireg(aes, &key.share0[0], AES_KEY_SHARE0_MULTIREG_COUNT,
-                   AES_KEY_SHARE0_0_REG_OFFSET);
-
-  aes_set_multireg(aes, &key.share1[0], AES_KEY_SHARE1_MULTIREG_COUNT,
-                   AES_KEY_SHARE1_0_REG_OFFSET);
-
-  aes_set_multireg(aes, &iv.iv[0], AES_IV_MULTIREG_COUNT, AES_IV_0_REG_OFFSET);
-
   return kDifOk;
 }
 
diff --git a/sw/device/lib/dif/dif_aes.h b/sw/device/lib/dif/dif_aes.h
index f75a7cee749eb..df747d734364a 100644
--- a/sw/device/lib/dif/dif_aes.h
+++ b/sw/device/lib/dif/dif_aes.h
@@ -88,11 +88,11 @@ typedef enum dif_aes_operation {
   /**
    * AES encryption.
    */
-  kDifAesOperationEncrypt = 0,
+  kDifAesOperationEncrypt = 1,
   /**
    * AES decryption.
    */
-  kDifAesOperationDecrypt,
+  kDifAesOperationDecrypt = 2,
 } dif_aes_operation_t;
 
 /**
@@ -101,24 +101,73 @@ typedef enum dif_aes_operation {
 typedef enum dif_aes_mode {
   /**
    * The Electronic Codebook Mode.
+   * In ECB cipher mode the key must be changed for every new block of data.
+   * This is the only secure way to use ECB cipher mode.
+   *
+   * Note: The ECB cipher mode doesn't use the iv parameter of the
+   * `dif_aes_start` function.
+   *
+   * Note: it is discouraged to use this cipher mode, due to impractical amount
+   *       of different keys required to encrypt/decrypt multi-block messages.
    */
-  kDifAesModeEcb = 0,
+  kDifAesModeEcb = 1,
+
   /**
    * The Cipher Block Chaining Mode.
+   *
+   * In CBC cipher mode, the same key can be used for all messages, however
+   * new Initialisation Vector (IV) must be generated for any new message. The
+   * following condition must be true:
+   *     The IV must be unpredictable (it must not be possible to predict the IV
+   *     that will be associated to the plaintext in advance of the generation
+   * of the IV).
+   *
+   * With key length less than 256 bits, the excess portion of the `key` can be
+   * written with any data (preferably random).
    */
-  kDifAesModeCbc,
+  kDifAesModeCbc = (1 << 1),
+
   /**
    * The Cipher Feedback Mode.
+   *
+   * In CFB cipher mode, the same key can be used for all messages, however
+   * new Initialisation Vector (IV) must be generated for any new message. The
+   * following condition must be true:
+   *     The IV must be unpredictable (it must not be possible to predict the IV
+   *     that will be associated to the plaintext in advance of the generation
+   * of the IV).
+   *
+   * With key length less than 256 bits, the excess portion of the `key` can be
+   * written with any data (preferably random).
    */
-  kDifAesModeCfb,
+  kDifAesModeCfb = (1 << 2),
+
   /**
    * The Output Feedback Mode.
+   *
+   * In OFB cipher mode, the same key can be used for all messages, and the
+   * Initialization Vector (IV) need NOT be unpredictable. The following
+   * conditions must be true:
+   *     OFB mode requires a unique initialization vector for every message that
+   *     is ever encrypted under a given key, across all messages.
+   *
+   * With key length less than 256 bits, the excess portion of the `key` can be
+   * written with any data (preferably random).
    */
-  kDifAesModeOfb,
+  kDifAesModeOfb = (1 << 3),
+
   /**
    * The Counter Mode.
+   *
+   * In CTR cipher mode, the same key can be used for all messages, if the
+   * following condition is true:
+   *     CTR mode requires a unique counter block for each plaintext block that
+   *     is ever encrypted under a given key, across all messages.
+   *
+   * With key length less than 256 bits, the excess portion of the `key` can be
+   * written with any data (preferably random).
    */
-  kDifAesModeCtr,
+  kDifAesModeCtr = (1 << 4),
 } dif_aes_mode_t;
 
 /**
@@ -128,15 +177,15 @@ typedef enum dif_aes_key_length {
   /**
    * 128 bit wide AES key.
    */
-  kDifAesKey128 = 0,
+  kDifAesKey128 = 1,
   /**
    * 192 bit wide AES key.
    */
-  kDifAesKey192,
+  kDifAesKey192 = (1 << 1),
   /**
    * 256 bit wide AES key.
    */
-  kDifAesKey256,
+  kDifAesKey256 = (1 << 2)
 } dif_aes_key_length_t;
 
 /**
@@ -196,134 +245,24 @@ OT_WARN_UNUSED_RESULT
 dif_result_t dif_aes_reset(const dif_aes_t *aes);
 
 /**
- * Begins an AES transaction in ECB mode.
- *
- * In ECB cipher mode the key must be changed for every new block of data. This
- * is the only secure way to use ECB cipher mode.
+ * Begins an AES transaction in the mode selected by the `transaction->mode`.
  *
  * Each call to this function should be sequenced with a call to
  * `dif_aes_end()`.
  *
- * Note: it is discouraged to use this cipher mode, due to inpractical amount
- *       of different keys required to encrypt/decrypt multi-block messages.
- *
  * The peripheral must be in IDLE state for this operation to take effect, and
  * will return `kDifAesBusy` if this condition is not met.
  *
  * @param aes AES state data.
  * @param transaction Configuration data.
+ * @param iv AES Initialisation Vector. The iv may not be used for some modes,
+ * see `dif_aes_mode_t` for more details.
  * @return The result of the operation.
  */
 OT_WARN_UNUSED_RESULT
-dif_result_t dif_aes_start_ecb(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key);
-
-/**
- * Begins an AES transaction in CBC mode.
- *
- * In CBC cipher mode, the same key can be used for all messages, however
- * new Initialisation Vector (IV) must be generated for any new message. The
- * following condition must be true:
- *     The IV must be unpredictable (it must not be possible to predict the IV
- *     that will be associated to the plaintext in advance of the generation of
- *     the IV).
- *
- * With key length less than 256 bits, the excess portion of the `key` can be
- * written with any data (preferably random).
- *
- * The peripheral must be in IDLE state for this operation to take effect, and
- * will return `kDifAesStartBusy` if this condition is not met.
- *
- * @param aes AES state data.
- * @param transaction Configuration data.
- * @param key Masked AES key.
- * @param iv AES Initialisation Vector.
- * @return The result of the operation.
- */
-OT_WARN_UNUSED_RESULT
-dif_result_t dif_aes_start_cbc(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv);
-
-/**
- * Begins an AES transaction in CTR mode.
- *
- * In CTR cipher mode, the same key can be used for all messages, if the
- * following condition is true:
- *     CTR mode requires a unique counter block for each plaintext block that
- *     is ever encrypted under a given key, across all messages.
- *
- * With key length less than 256 bits, the excess portion of the `key` can be
- * written with any data (preferably random).
- *
- * The peripheral must be in IDLE state for this operation to take effect, and
- * will return `kDifAesStartBusy` if this condition is not met.
- *
- * @param aes AES state data.
- * @param transaction Configuration data.
- * @param key Masked AES key.
- * @param iv AES Initial Counter Value.
- * @return The result of the operation.
- */
-OT_WARN_UNUSED_RESULT
-dif_result_t dif_aes_start_ctr(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv);
-
-/**
- * Begins an AES transaction in OFB mode.
- *
- * In OFB cipher mode, the same key can be used for all messages, and the
- * Initialization Vector (IV) need NOT be unpredictable. The following
- * conditions must be true:
- *     OFB mode requires a unique initialization vector for every message that
- *     is ever encrypted under a given key, across all messages.
- *
- * With key length less than 256 bits, the excess portion of the `key` can be
- * written with any data (preferably random).
- *
- * The peripheral must be in IDLE state for this operation to take effect, and
- * will return `kDifAesStartBusy` if this condition is not met.
- *
- * @param aes AES state data.
- * @param transaction Configuration data.
- * @param key Masked AES key.
- * @param iv AES Initialization vector.
- * @return The result of the operation.
- */
-OT_WARN_UNUSED_RESULT
-dif_result_t dif_aes_start_ofb(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv);
-
-/**
- * Begins an AES transaction in CFB mode.
- *
- * In CFB cipher mode, the same key can be used for all messages, however
- * new Initialisation Vector (IV) must be generated for any new message. The
- * following condition must be true:
- *     The IV must be unpredictable (it must not be possible to predict the IV
- *     that will be associated to the plaintext in advance of the generation of
- *     the IV).
- *
- * With key length less than 256 bits, the excess portion of the `key` can be
- * written with any data (preferably random).
- *
- * The peripheral must be in IDLE state for this operation to take effect, and
- * will return `kDifAesStartBusy` if this condition is not met.
- *
- * @param aes AES state data.
- * @param transaction Configuration data.
- * @param key Masked AES key.
- * @param iv AES Initialization vector.
- * @return The result of the operation.
- */
-OT_WARN_UNUSED_RESULT
-dif_result_t dif_aes_start_cfb(const dif_aes_t *aes,
-                               const dif_aes_transaction_t *transaction,
-                               dif_aes_key_share_t key, dif_aes_iv_t iv);
-
+dif_result_t dif_aes_start(const dif_aes_t *aes,
+                           const dif_aes_transaction_t *transaction,
+                           dif_aes_key_share_t key, const dif_aes_iv_t *iv);
 /**
  * Ends an AES transaction.
  *
diff --git a/sw/device/sca/aes_serial.c b/sw/device/sca/aes_serial.c
index a4d57e1c7b11a..aee8a61f3d42e 100644
--- a/sw/device/sca/aes_serial.c
+++ b/sw/device/sca/aes_serial.c
@@ -63,7 +63,7 @@ static void aes_serial_set_key(const uint8_t *key, size_t key_len) {
   dif_aes_key_share_t key_shares;
   memcpy(key_shares.share0, key, sizeof(key_shares.share0));
   memset(key_shares.share1, 0, sizeof(key_shares.share1));
-  SS_CHECK_DIF_OK(dif_aes_start_ecb(&aes, &transaction, key_shares));
+  SS_CHECK_DIF_OK(dif_aes_start(&aes, &transaction, key_shares, NULL));
 }
 
 /**

PATCH_EOF
