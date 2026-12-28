#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/sw/device/silicon_creator/lib/drivers/mock_otp.h b/sw/device/silicon_creator/lib/drivers/mock_otp.h
new file mode 100644
index 0000000000000..25348d6303072
--- /dev/null
+++ b/sw/device/silicon_creator/lib/drivers/mock_otp.h
@@ -0,0 +1,46 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+
+#ifndef OPENTITAN_SW_DEVICE_SILICON_CREATOR_LIB_DRIVERS_MOCK_OTP_H_
+#define OPENTITAN_SW_DEVICE_SILICON_CREATOR_LIB_DRIVERS_MOCK_OTP_H_
+
+#include "sw/device/lib/testing/mask_rom_test.h"
+#include "sw/device/silicon_creator/lib/drivers/otp.h"
+
+namespace mask_rom_test {
+namespace internal {
+
+/**
+ * Mock class for otp.c.
+ */
+class MockOtp {
+ public:
+  MOCK_METHOD(uint32_t, read32, (uint32_t address));
+  MOCK_METHOD(uint32_t, read64, (uint32_t address));
+  MOCK_METHOD(void, read, (uint32_t address, uint32_t *data, size_t num_words));
+  virtual ~MockOtp() {}
+};
+
+}  // namespace internal
+
+using MockOtp = GlobalMock<testing::StrictMock<internal::MockOtp>>;
+
+extern "C" {
+
+uint32_t otp_read32(uint32_t address) {
+  return MockOtp::Instance().read32(address);
+}
+
+uint64_t otp_read64(uint32_t address) {
+  return MockOtp::Instance().read64(address);
+}
+
+void otp_read(uint32_t address, uint32_t *data, size_t num_words) {
+  return MockOtp::Instance().read(address, data, num_words);
+}
+
+}  // extern "C"
+}  // namespace mask_rom_test
+
+#endif  // OPENTITAN_SW_DEVICE_SILICON_CREATOR_LIB_DRIVERS_MOCK_OTP_H_
diff --git a/sw/device/silicon_creator/lib/error.h b/sw/device/silicon_creator/lib/error.h
index 5ca08bcaeca19..5c9314f1f92c9 100644
--- a/sw/device/silicon_creator/lib/error.h
+++ b/sw/device/silicon_creator/lib/error.h
@@ -67,6 +67,7 @@ enum module_ {
   X(kErrorHmacInvalidArgument,        ERROR_(1, kModuleHmac, kInvalidArgument)), \
   X(kErrorSigverifyBadEncodedMessage, ERROR_(1, kModuleSigverify, kInvalidArgument)), \
   X(kErrorSigverifyBadExponent,       ERROR_(2, kModuleSigverify, kInvalidArgument)), \
+  X(kErrorSigverifyBadKey,            ERROR_(3, kModuleSigverify, kInvalidArgument)), \
   X(kErrorKeymgrInternal,             ERROR_(1, kModuleKeymgr, kInternal)), \
   X(kErrorManifestBadLength,          ERROR_(1, kModuleManifest, kInternal)), \
   X(kErrorManifestBadEntryPoint,      ERROR_(2, kModuleManifest, kInternal)), \
diff --git a/sw/device/silicon_creator/mask_rom/mask_rom.c b/sw/device/silicon_creator/mask_rom/mask_rom.c
index d94bfeda8bb56..8c740718f69fc 100644
--- a/sw/device/silicon_creator/mask_rom/mask_rom.c
+++ b/sw/device/silicon_creator/mask_rom/mask_rom.c
@@ -15,6 +15,7 @@
 #include "sw/device/lib/pinmux.h"
 #include "sw/device/lib/runtime/hart.h"
 #include "sw/device/lib/runtime/print.h"
+#include "sw/device/silicon_creator/lib/base/sec_mmio.h"
 #include "sw/device/silicon_creator/lib/drivers/keymgr.h"
 #include "sw/device/silicon_creator/lib/drivers/lifecycle.h"
 #include "sw/device/silicon_creator/lib/drivers/uart.h"
@@ -27,6 +28,11 @@
 
 #include "hw/top_earlgrey/sw/autogen/top_earlgrey.h"
 
+// TODO(#7325): Defined here for now to be able to use the OTP driver since
+// sec_mmio requires this symbol. For the actual target, we need to define a
+// memory region to share the data with ROM_EXT.
+sec_mmio_ctx_t sec_mmio_ctx;
+
 static inline rom_error_t mask_rom_irq_error(void) {
   uint32_t mcause;
   CSR_READ(CSR_REG_MCAUSE, &mcause);
diff --git a/sw/device/silicon_creator/mask_rom/meson.build b/sw/device/silicon_creator/mask_rom/meson.build
index b5cf75c5cc10c..87c39c5ce3bee 100644
--- a/sw/device/silicon_creator/mask_rom/meson.build
+++ b/sw/device/silicon_creator/mask_rom/meson.build
@@ -20,9 +20,12 @@ sw_silicon_creator_mask_rom_sigverify = declare_dependency(
     'sw_silicon_creator_mask_rom_sigverify',
     sources: [
       'sigverify_keys.c',
+      hw_ip_otp_ctrl_reg_h,
     ],
     dependencies: [
       sw_silicon_creator_lib_sigverify,
+      sw_silicon_creator_lib_driver_otp,
+      sw_lib_bitfield,
     ],
   ),
 )
@@ -274,9 +277,11 @@ test('sw_silicon_creator_mask_rom_sigverify_keys_unittest', executable(
     sources: [
       'sigverify_keys.c',
       'sigverify_keys_unittest.cc',
+      hw_ip_otp_ctrl_reg_h,
     ] + sw_silicon_creator_lib_sigverify_sources_for_boot_stage_tests,
     dependencies: [
       sw_vendor_gtest,
+      sw_lib_testing_bitfield,
     ],
     native: true,
   ),
diff --git a/sw/device/silicon_creator/mask_rom/sigverify_keys.c b/sw/device/silicon_creator/mask_rom/sigverify_keys.c
index 9143c535c01fe..82ae25e92ed7f 100644
--- a/sw/device/silicon_creator/mask_rom/sigverify_keys.c
+++ b/sw/device/silicon_creator/mask_rom/sigverify_keys.c
@@ -4,10 +4,16 @@
 
 #include "sw/device/silicon_creator/mask_rom/sigverify_keys.h"
 
+#include <assert.h>
 #include <stddef.h>
 
+#include "sw/device/lib/base/bitfield.h"
+#include "sw/device/lib/base/hardened.h"
+#include "sw/device/silicon_creator/lib/drivers/otp.h"
 #include "sw/device/silicon_creator/lib/sigverify.h"
 
+#include "otp_ctrl_regs.h"
+
 /**
  * Public keys for signature verification.
  *
@@ -99,15 +105,43 @@ const sigverify_rsa_key_t kSigVerifyRsaKeys[kSigVerifyNumRsaKeys] = {
         },
 };
 
+static_assert(OTP_CTRL_PARAM_CREATOR_SW_CFG_KEY_IS_VALID_SIZE >=
+                  kSigVerifyNumRsaKeys,
+              "CREATOR_SW_CFG_KEY_IS_VALID OTP item must be at least "
+              "`kSigVerifyNumRsaKeys` bytes.");
+
+/**
+ * Checks the validity of a key in OTP.
+ *
+ * Validity of each public key is encoded using a byte-sized
+ * `hardened_byte_bool_t` in the `CREATOR_SW_CFG_KEY_IS_VALID` OTP item.
+ *
+ * @param key_index Index of the key to check.
+ * @return Whether the key is valid or not.
+ */
+static rom_error_t key_is_valid_in_otp(size_t key_index) {
+  const uint32_t addr =
+      OTP_CTRL_PARAM_CREATOR_SW_CFG_KEY_IS_VALID_OFFSET +
+      (key_index / kSigverifyNumEntriesPerOtpWord) * sizeof(uint32_t);
+  const bitfield_field32_t field = {
+      .mask = UINT8_MAX,
+      .index = (key_index % kSigverifyNumEntriesPerOtpWord) * 8,
+  };
+  if (bitfield_field32_read(otp_read32(addr), field) == kHardenedByteBoolTrue) {
+    return kErrorOk;
+  }
+  return kErrorSigverifyBadKey;
+}
+
 rom_error_t sigverify_rsa_key_get(uint32_t key_id,
                                   const sigverify_rsa_key_t **key) {
-  // FIXME: Key validity check using OTP.
   for (size_t i = 0; i < kSigVerifyNumRsaKeys; ++i) {
     const sigverify_rsa_key_t *cand_key = &kSigVerifyRsaKeys[i];
     if (sigverify_rsa_key_id_get(&cand_key->n) == key_id) {
+      RETURN_IF_ERROR(key_is_valid_in_otp(i));
       *key = cand_key;
       return kErrorOk;
     }
   }
-  return kErrorSigverifyBadEncodedMessage;
+  return kErrorSigverifyBadKey;
 }
diff --git a/sw/device/silicon_creator/mask_rom/sigverify_keys.h b/sw/device/silicon_creator/mask_rom/sigverify_keys.h
index 6acf14c95ad24..adad477feb643 100644
--- a/sw/device/silicon_creator/mask_rom/sigverify_keys.h
+++ b/sw/device/silicon_creator/mask_rom/sigverify_keys.h
@@ -19,6 +19,15 @@ enum {
    * Number of RSA public keys.
    */
   kSigVerifyNumRsaKeys = 2,
+  /**
+   * Number of key validity entries per OTP word.
+   *
+   * Validity of each public key is encoded using a byte-sized
+   * `hardened_byte_bool_t` in the `CREATOR_SW_CFG_KEY_IS_VALID` OTP item. Size
+   * of a `hardened_byte_bool_t` is 1 byte, thus each 32-bit OTP word has 4
+   * entries.
+   */
+  kSigverifyNumEntriesPerOtpWord = sizeof(uint32_t),
 };
 
 /**
@@ -31,6 +40,10 @@ extern const sigverify_rsa_key_t kSigVerifyRsaKeys[kSigVerifyNumRsaKeys];
 /**
  * Returns the key with the given ID.
  *
+ * This function also checks whether the key with the given ID is valid by
+ * reading the corresponding entry from the `CREATOR_SW_CFG_KEY_IS_VALID` OTP
+ * item.
+ *
  * @param key_id A key ID.
  * @param key Key with the given ID, valid only if it exists.
  * @return Result of the operation.

PATCH_EOF
