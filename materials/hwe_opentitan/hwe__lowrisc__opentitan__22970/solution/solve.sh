#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/sw/device/silicon_creator/lib/cert/BUILD b/sw/device/silicon_creator/lib/cert/BUILD
index b65e6297e0185..f1b92b5e77799 100644
--- a/sw/device/silicon_creator/lib/cert/BUILD
+++ b/sw/device/silicon_creator/lib/cert/BUILD
@@ -75,7 +75,6 @@ cc_library(
     deps = [
         ":asn1",
         "//sw/device/lib/base:hardened",
-        "//sw/device/silicon_creator/lib:dbg_print",
         "//sw/device/silicon_creator/lib:error",
         "//sw/device/silicon_creator/lib/drivers:flash_ctrl",
     ],
diff --git a/sw/device/silicon_creator/lib/cert/cert.c b/sw/device/silicon_creator/lib/cert/cert.c
index e9ab0e503d393..978fc84cee552 100644
--- a/sw/device/silicon_creator/lib/cert/cert.c
+++ b/sw/device/silicon_creator/lib/cert/cert.c
@@ -9,10 +9,12 @@
 #include "sw/device/silicon_creator/lib/drivers/flash_ctrl.h"
 #include "sw/device/silicon_creator/lib/error.h"
 
+static uint8_t actual_serial_number[kCertX509Asn1SerialNumberSizeInBytes] = {0};
+
 rom_error_t cert_x509_asn1_check_serial_number(
-    const flash_ctrl_info_page_t *info_page, uint32_t *expected_sn_words,
+    const flash_ctrl_info_page_t *info_page, uint8_t *expected_sn_bytes,
     hardened_bool_t *matches) {
-  if (info_page == NULL || expected_sn_words == NULL || matches == NULL) {
+  if (info_page == NULL || expected_sn_bytes == NULL || matches == NULL) {
     return kErrorCertInvalidArgument;
   }
   *matches = kHardenedBoolFalse;
@@ -52,38 +54,48 @@ rom_error_t cert_x509_asn1_check_serial_number(
 
   // Extract tag and length.
   unsigned char *cert_bytes = (unsigned char *)cert_words;
-  uint8_t asn1_tag = cert_bytes[kCertX509Asn1SerialNumberByteOffset];
+  uint8_t asn1_tag = cert_bytes[kCertX509Asn1SerialNumberTagByteOffset];
   size_t asn1_integer_length =
-      cert_bytes[kCertX509Asn1SerialNumberByteOffset + 1];
+      cert_bytes[kCertX509Asn1SerialNumberLengthByteOffset];
 
   // Validate tag and length values.
   // Tag should be 0x2 (the ASN.1 tag for an INTEGER).
   HARDENED_CHECK_EQ(asn1_tag, kAsn1TagNumberInteger);
-  // Length should be 20 or 21 bytes (depending on if the MSb of the measurement
-  // is 1 since the value is unsigned), as specified in IETF RFC 5280, and
-  // hardcoded in the certificate HJSON specifications.
-  HARDENED_CHECK_GE(asn1_integer_length, kCertX509Asn1SerialNumberSizeInBytes);
+  // Length should be less than or equal to 21 bytes (if the MSb of the
+  // measurement is 1, a zero is added during ASN.1 encoding since the value is
+  // unsigned), as specified in IETF RFC 5280, and hardcoded in the certificate
+  // HJSON specifications.
   HARDENED_CHECK_LE(asn1_integer_length,
                     kCertX509Asn1SerialNumberSizeInBytes + 1);
 
-  // Check the serial number in the certificate matches what was expected.
-  size_t sn_bytes_offset = kCertX509Asn1SerialNumberByteOffset + 2;
+  // If the length is 21 bytes, we skip the first 0 pad byte.
+  size_t sn_bytes_offset = kCertX509Asn1SerialNumberLengthByteOffset + 1;
   if (launder32(asn1_integer_length) ==
       kCertX509Asn1SerialNumberSizeInBytes + 1) {
     HARDENED_CHECK_EQ(asn1_integer_length,
                       kCertX509Asn1SerialNumberSizeInBytes + 1);
     sn_bytes_offset++;
+    asn1_integer_length--;
   }
-  uint32_t curr_sn_word = 0;
-  for (size_t i = 0; i < kCertX509Asn1SerialNumberSizeIn32BitWords; ++i) {
-    curr_sn_word = 0;
-    for (size_t j = 0; j < sizeof(uint32_t); ++j) {
-      curr_sn_word |=
-          (uint32_t)cert_bytes[sn_bytes_offset + (i * sizeof(uint32_t)) + j]
-          << (8 * j);
-    }
-    if (launder32(curr_sn_word) != expected_sn_words[i]) {
-      HARDENED_CHECK_NE(curr_sn_word, expected_sn_words[i]);
+
+  // Extract serial number bytes from the certificate into a 20-byte array as
+  // this is the full size of the serial number integer.
+  //
+  // We fill the end of the array to ensure we maintain any prefix zero padding.
+  //
+  // We make sure to clear out the staging buffer before copying the actual cert
+  // bytes in case this function was previously called on a cert that had a
+  // larger serial number than currently present.
+  memset(actual_serial_number, 0, kCertX509Asn1SerialNumberSizeInBytes);
+  memcpy(&actual_serial_number[kCertX509Asn1SerialNumberSizeInBytes -
+                               asn1_integer_length],
+         &cert_bytes[sn_bytes_offset], asn1_integer_length);
+
+  // Check the serial number in the certificate matches what was expected.
+  *matches = kHardenedBoolFalse;
+  for (size_t i = 0; i < kCertX509Asn1SerialNumberSizeInBytes; ++i) {
+    if (launder32(actual_serial_number[i]) != expected_sn_bytes[i]) {
+      HARDENED_CHECK_NE(actual_serial_number[i], expected_sn_bytes[i]);
       return kErrorOk;
     }
   }
diff --git a/sw/device/silicon_creator/lib/cert/cert.h b/sw/device/silicon_creator/lib/cert/cert.h
index f6cc0e1e5ffc2..5f219668e5e5d 100644
--- a/sw/device/silicon_creator/lib/cert/cert.h
+++ b/sw/device/silicon_creator/lib/cert/cert.h
@@ -17,7 +17,11 @@ enum {
   /**
    * Offset to the ASN.1 DER encoded serial number of an X.509 certificate.
    */
-  kCertX509Asn1SerialNumberByteOffset = 13,
+  kCertX509Asn1SerialNumberFieldByteOffset = 13,
+  kCertX509Asn1SerialNumberTagByteOffset =
+      kCertX509Asn1SerialNumberFieldByteOffset,
+  kCertX509Asn1SerialNumberLengthByteOffset =
+      kCertX509Asn1SerialNumberTagByteOffset + 1,
 
   /**
    * Sizes of the ASN.1 DER encoded serial number of an X.509 certificate.
@@ -29,12 +33,19 @@ enum {
   /**
    * Number of words/bytes of an X.509 ASN.1 DER encoded certificate up to, and
    * including, the serial number.
+   *
+   * Offset of ASN.1 tag is 13 plus:
+   *  - 1 byte of tag
+   *  - 1 byte of size
+   *  - (potentially) 1 byte of padding
+   *  - 20 bytes of serial number
    */
   kCertX509Asn1FirstBytesWithSerialNumber =
-      kCertX509Asn1SerialNumberByteOffset +
-      kCertX509Asn1SerialNumberSizeInBytes + sizeof(uint32_t) - 1,
+      kCertX509Asn1SerialNumberFieldByteOffset +
+      kCertX509Asn1SerialNumberSizeInBytes + 3,
   kCertX509Asn1FirstWordsWithSerialNumber =
-      kCertX509Asn1FirstBytesWithSerialNumber / sizeof(uint32_t),
+      (kCertX509Asn1FirstBytesWithSerialNumber + sizeof(uint32_t) - 1) /
+      sizeof(uint32_t),
 };
 
 /**
@@ -42,13 +53,13 @@ enum {
  * and checks if it matches what is expected.
  *
  * @param info_page Pointer to the flash info page the certificate is on.
- * @param expected_sn_words Expected serial number words (in big endian order).
+ * @param expected_sn_bytes Expected serial number bytes (in big endian order).
  * @param[out] matches True if expected serial number found. False otherwise.
  * @return The result of the operation.
  */
 OT_WARN_UNUSED_RESULT
 rom_error_t cert_x509_asn1_check_serial_number(
-    const flash_ctrl_info_page_t *info_page, uint32_t *expected_sn_words,
+    const flash_ctrl_info_page_t *info_page, uint8_t *expected_sn_bytes,
     hardened_bool_t *matches);
 
 #ifdef __cplusplus
diff --git a/sw/device/silicon_creator/lib/dice.c b/sw/device/silicon_creator/lib/dice.c
index 8aff0f57f7bde..e0031e004428c 100644
--- a/sw/device/silicon_creator/lib/dice.c
+++ b/sw/device/silicon_creator/lib/dice.c
@@ -159,7 +159,12 @@ rom_error_t dice_attestation_keygen(dice_key_t desired_key,
   curr_pubkey_le_to_be_convert(pubkey);
 
   // Generate the key ID.
+  //
+  // Note: the certificate generation functions expect the digest to be in big
+  // endian form, but the HMAC driver returns the digest in little endian, so we
+  // re-format it.
   hmac_sha256(pubkey, kAttestationPublicKeyCoordBytes * 2, pubkey_id);
+  le_be_buf_format((unsigned char *)pubkey_id, kHmacDigestNumBytes);
 
   return kErrorOk;
 }
diff --git a/sw/device/silicon_creator/rom_ext/rom_ext.c b/sw/device/silicon_creator/rom_ext/rom_ext.c
index 841ca344074c2..017e35eed8f4c 100644
--- a/sw/device/silicon_creator/rom_ext/rom_ext.c
+++ b/sw/device/silicon_creator/rom_ext/rom_ext.c
@@ -55,6 +55,10 @@
 #include "hw/top_earlgrey/sw/autogen/top_earlgrey.h"  // Generated.
 #include "sram_ctrl_regs.h"
 
+static_assert(kCertX509Asn1SerialNumberSizeInBytes <= kHmacDigestNumBytes,
+              "The ASN.1 encoded X.509 serial number field should be <= the "
+              "size of a SHA256 digest.");
+
 // Declaration for the ROM_EXT manifest start address, populated by the linker
 extern char _rom_ext_start_address[];
 // Declaration for the chip_info structure stored in ROM.
@@ -297,11 +301,10 @@ static rom_error_t rom_ext_attestation_keygen(
   HARDENED_RETURN_IF_ERROR(otbn_boot_attestation_key_save(
       kUdsAttestationKeySeed, kOtbnBootAttestationKeyTypeDice,
       kUdsKeymgrDiversifier));
-  // TODO(#22921): fix cert updating check and re-enable checks below.
-  curr_cert_valid = kHardenedBoolTrue;
-  /*HARDENED_RETURN_IF_ERROR(cert_x509_asn1_check_serial_number(*/
-  /*&kFlashCtrlInfoPageUdsCertificate, uds_pubkey_id.digest,*/
-  /*&curr_cert_valid));*/
+  curr_cert_valid = kHardenedBoolFalse;
+  HARDENED_RETURN_IF_ERROR(cert_x509_asn1_check_serial_number(
+      &kFlashCtrlInfoPageUdsCertificate, (uint8_t *)uds_pubkey_id.digest,
+      &curr_cert_valid));
   if (launder32(curr_cert_valid) == kHardenedBoolFalse) {
     // The UDS key ID (and cert itself) should never change unless:
     // 1. there is a hardware issue, or
@@ -327,11 +330,10 @@ static rom_error_t rom_ext_attestation_keygen(
                                   rom_ext_manifest->max_key_version));
   HARDENED_RETURN_IF_ERROR(dice_attestation_keygen(
       kDiceKeyCdi0, &cdi_0_pubkey_id, &curr_attestation_pubkey));
-  // TODO(#22921): fix cert updating check and re-enable checks below.
-  curr_cert_valid = kHardenedBoolTrue;
-  /*HARDENED_RETURN_IF_ERROR(cert_x509_asn1_check_serial_number(*/
-  /*&kFlashCtrlInfoPageCdi0Certificate, cdi_0_pubkey_id.digest,*/
-  /*&curr_cert_valid));*/
+  curr_cert_valid = kHardenedBoolFalse;
+  HARDENED_RETURN_IF_ERROR(cert_x509_asn1_check_serial_number(
+      &kFlashCtrlInfoPageCdi0Certificate, (uint8_t *)cdi_0_pubkey_id.digest,
+      &curr_cert_valid));
   if (launder32(curr_cert_valid) == kHardenedBoolFalse) {
     HARDENED_CHECK_EQ(curr_cert_valid, kHardenedBoolFalse);
     dbg_printf("CDI_0 certificate not valid. Updating it ...\r\n");
@@ -356,11 +358,10 @@ static rom_error_t rom_ext_attestation_keygen(
                               owner_manifest->max_key_version));
   HARDENED_RETURN_IF_ERROR(dice_attestation_keygen(
       kDiceKeyCdi1, &cdi_1_pubkey_id, &curr_attestation_pubkey));
-  // TODO(#22921): fix cert updating check and re-enable checks below.
-  curr_cert_valid = kHardenedBoolTrue;
-  /*HARDENED_RETURN_IF_ERROR(cert_x509_asn1_check_serial_number(*/
-  /*&kFlashCtrlInfoPageCdi1Certificate, cdi_1_pubkey_id.digest,*/
-  /*&curr_cert_valid));*/
+  curr_cert_valid = kHardenedBoolFalse;
+  HARDENED_RETURN_IF_ERROR(cert_x509_asn1_check_serial_number(
+      &kFlashCtrlInfoPageCdi1Certificate, (uint8_t *)cdi_1_pubkey_id.digest,
+      &curr_cert_valid));
   if (launder32(curr_cert_valid) == kHardenedBoolFalse) {
     HARDENED_CHECK_EQ(curr_cert_valid, kHardenedBoolFalse);
     dbg_printf("CDI_1 certificate not valid. Updating it ...\r\n");

PATCH_EOF
