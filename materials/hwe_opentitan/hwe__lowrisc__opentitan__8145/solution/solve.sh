#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/sw/device/silicon_creator/lib/base/sec_mmio.c b/sw/device/silicon_creator/lib/base/sec_mmio.c
index 486d42d5fa381..c9192b6a8b3a4 100644
--- a/sw/device/silicon_creator/lib/base/sec_mmio.c
+++ b/sw/device/silicon_creator/lib/base/sec_mmio.c
@@ -4,6 +4,8 @@
 
 #include "sw/device/silicon_creator/lib/base/sec_mmio.h"
 
+#include <assert.h>
+
 #include "sw/device/lib/base/memory.h"
 #include "sw/device/silicon_creator/lib/base/abs_mmio.h"
 
@@ -14,12 +16,17 @@ __attribute__((weak)) volatile sec_mmio_ctx_t sec_mmio_ctx;
 // FIXME: Replace for shutdown module handler.
 static sec_mmio_shutdown_handler sec_mmio_shutdown_cb;
 
-// Value with good hamming weight used to mask the stored expected value.
-static const uint32_t kSecMmioMaskVal = 0x21692436u;
+enum {
+  // Value with good hamming weight used to mask the stored expected value.
+  kSecMmioMaskVal = 0x21692436u,
+
+  // This must be set to a prime number greater than the number of items in
+  // `sec_mmio_ctx.addrs`. Used to generate random read order permutations.
+  kSecMmioRndStep = 211u,
+};
 
-// This must be set to a prime number greater than the number of items in
-// `sec_mmio_ctx.addrs`. Used to generate random read order permutations.
-static const uint32_t kSecMmioRndStep = 103u;
+static_assert((uint32_t)kSecMmioRndStep > (uint32_t)kSecMmioRegFileSize,
+              "kSecMmioRndStep not large enough");
 
 /**
  * Updates or inserts the register entry pointed to by MMIO `addr` with the
diff --git a/sw/device/silicon_creator/lib/base/sec_mmio.h b/sw/device/silicon_creator/lib/base/sec_mmio.h
index 18d648d543cc8..e63f03954276d 100644
--- a/sw/device/silicon_creator/lib/base/sec_mmio.h
+++ b/sw/device/silicon_creator/lib/base/sec_mmio.h
@@ -61,7 +61,7 @@ enum {
    * This value must be less than the `kSecMmioRndStep` in sec_mmio.c.
    */
   // TODO(#6609): Update size of expectations table.
-  kSecMmioRegFileSize = 100,
+  kSecMmioRegFileSize = 200,
 };
 
 /**
@@ -109,12 +109,12 @@ typedef struct sec_mmio_ctx {
  * to both boot stages.
  */
 OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, values, 0);
-OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, addrs, 400);
-OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, last_index, 800);
-OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, write_count, 804);
-OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, expected_write_count, 808);
-OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, check_count, 812);
-OT_ASSERT_SIZE(sec_mmio_ctx_t, 816);  // Checked by linker script.
+OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, addrs, 800);
+OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, last_index, 1600);
+OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, write_count, 1604);
+OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, expected_write_count, 1608);
+OT_ASSERT_MEMBER_OFFSET(sec_mmio_ctx_t, check_count, 1612);
+OT_ASSERT_SIZE(sec_mmio_ctx_t, 1616);  // Checked by linker script.
 
 /**
  * Shutdown module callback handler.
diff --git a/sw/device/silicon_creator/lib/base/static_critical.ld b/sw/device/silicon_creator/lib/base/static_critical.ld
index 03e7dc37d9215..80b169d74222d 100644
--- a/sw/device/silicon_creator/lib/base/static_critical.ld
+++ b/sw/device/silicon_creator/lib/base/static_critical.ld
@@ -11,4 +11,4 @@
 ASSERT(. == ORIGIN(ram_main), "Error: .static_critical section not at the base address of main RAM.");
 ASSERT(. - ADDR(.static_critical) == 0, "Error: .static_critical.sec_mmio_ctx section offset has changed.");
 KEEP(*(.static_critical.sec_mmio_ctx))
-ASSERT(. - ADDR(.static_critical) == 816, "Error: .static_critical.sec_mmio_ctx section size has changed");
+ASSERT(. - ADDR(.static_critical) == 1616, "Error: .static_critical.sec_mmio_ctx section size has changed");
diff --git a/sw/device/silicon_creator/lib/meson.build b/sw/device/silicon_creator/lib/meson.build
index cec69ec81a652..4a4449fc8629c 100644
--- a/sw/device/silicon_creator/lib/meson.build
+++ b/sw/device/silicon_creator/lib/meson.build
@@ -69,6 +69,7 @@ sw_silicon_creator_lib_shutdown = declare_dependency(
     sources: [
       hw_ip_alert_handler_reg_h,
       hw_ip_otp_ctrl_reg_h,
+      hw_ip_lc_ctrl_reg_h,
       hw_ip_keymgr_reg_h,
       hw_ip_sram_ctrl_reg_h,
       hw_ip_flash_ctrl_reg_h,
@@ -120,6 +121,7 @@ test('sw_silicon_creator_lib_shutdown_unittest', executable(
     'sw_silicon_creator_lib_shutdown_unittest',
     sources: [
       hw_ip_alert_handler_reg_h,
+      hw_ip_lc_ctrl_reg_h,
       hw_ip_otp_ctrl_reg_h,
       hw_ip_keymgr_reg_h,
       hw_ip_sram_ctrl_reg_h,
diff --git a/sw/device/silicon_creator/lib/shutdown.c b/sw/device/silicon_creator/lib/shutdown.c
index 170aec2c1e062..d4546bbf053a1 100644
--- a/sw/device/silicon_creator/lib/shutdown.c
+++ b/sw/device/silicon_creator/lib/shutdown.c
@@ -14,11 +14,13 @@
 #include "sw/device/silicon_creator/lib/base/abs_mmio.h"
 #include "sw/device/silicon_creator/lib/drivers/alert.h"
 #include "sw/device/silicon_creator/lib/drivers/lifecycle.h"
+#include "sw/device/silicon_creator/lib/drivers/otp.h"
 
 #include "alert_handler_regs.h"
 #include "flash_ctrl_regs.h"
 #include "hw/top_earlgrey/sw/autogen/top_earlgrey.h"
 #include "keymgr_regs.h"
+#include "lc_ctrl_regs.h"
 #include "otp_ctrl_regs.h"
 #include "sram_ctrl_regs.h"
 
@@ -46,16 +48,6 @@ static_assert(ALERT_HANDLER_LOC_ALERT_CLASS_SHADOWED_MULTIREG_COUNT <=
   static ALWAYS_INLINE modifiers_ void name_
 #endif
 
-// TODO: use the real OTP driver after it's converted to abs_mmio.
-#ifdef OT_OFF_TARGET_TEST
-extern uint32_t otp_read32(uint32_t address);
-#else
-inline uint32_t otp_read32(uint32_t address) {
-  return abs_mmio_read32(TOP_EARLGREY_OTP_CTRL_CORE_BASE_ADDR +
-                         OTP_CTRL_SW_CFG_WINDOW_REG_OFFSET + address);
-}
-#endif
-
 // Convert the alert class to an index.
 // This is required because I expect to change the constant definitions in
 // alert_class_t to have reasonable hamming distances.
@@ -174,7 +166,13 @@ rom_error_t shutdown_init(lifecycle_state_t lc_state) {
   return error;
 }
 
-uint32_t shutdown_redact(rom_error_t reason, shutdown_error_redact_t severity) {
+/**
+ * Implementation of `shutdown_redact` that is guaranteed to be inlined.
+ *
+ * This function must be inlined because it is called from `shutdown_finalize`.
+ */
+static ALWAYS_INLINE uint32_t
+shutdown_redact_inline(rom_error_t reason, shutdown_error_redact_t severity) {
   uint32_t redacted = (uint32_t)reason;
   if (reason == kErrorOk) {
     return 0;
@@ -196,6 +194,70 @@ uint32_t shutdown_redact(rom_error_t reason, shutdown_error_redact_t severity) {
   return redacted;
 }
 
+uint32_t shutdown_redact(rom_error_t reason, shutdown_error_redact_t severity) {
+  return shutdown_redact_inline(reason, severity);
+}
+
+/**
+ * Implementation of `shutdown_redact_policy` that is guaranteed to be inlined.
+ *
+ * This function must be inlined because it is called from `shutdown_finalize`.
+ */
+static ALWAYS_INLINE shutdown_error_redact_t
+shutdown_redact_policy_inline(void) {
+  // Determine the error code redaction policy to apply according to the
+  // lifecycle state and OTP configuration.
+  //
+  // Note that we cannot use the lifecycle or OTP libraries since an error
+  // may trigger a call to `shutdown_finalize`.
+  lifecycle_state_t lc_state = (lifecycle_state_t)bitfield_field32_read(
+      abs_mmio_read32(TOP_EARLGREY_LC_CTRL_BASE_ADDR +
+                      LC_CTRL_LC_STATE_REG_OFFSET),
+      LC_CTRL_LC_STATE_STATE_FIELD);
+  switch (lc_state) {
+    case kLcStateRaw:
+    case kLcStateTestUnlocked0:
+    case kLcStateTestUnlocked1:
+    case kLcStateTestUnlocked2:
+    case kLcStateTestUnlocked3:
+    case kLcStateTestUnlocked4:
+    case kLcStateTestUnlocked5:
+    case kLcStateTestUnlocked6:
+    case kLcStateTestUnlocked7:
+    case kLcStateRma:
+      // No error redaction in RAW, TEST_UNLOCKED and RMA states.
+      return kShutdownErrorRedactNone;
+    case kLcStateProd:
+    case kLcStateProdEnd:
+    case kLcStateDev:
+      // In production states use the redaction level specified in OTP.
+      return (shutdown_error_redact_t)abs_mmio_read32(
+          TOP_EARLGREY_OTP_CTRL_CORE_BASE_ADDR +
+          OTP_CTRL_SW_CFG_WINDOW_REG_OFFSET +
+          OTP_CTRL_PARAM_ROM_ERROR_REPORTING_OFFSET);
+    default:
+      // Redact everything if in an unexpected lifecycle state.
+      return kShutdownErrorRedactAll;
+  }
+}
+
+shutdown_error_redact_t shutdown_redact_policy(void) {
+  return shutdown_redact_policy_inline();
+}
+
+SHUTDOWN_FUNC(NO_MODIFIERS, shutdown_report_error(rom_error_t reason)) {
+  // Call the inline variant of `shutdown_redact_policy` because we want to
+  // guarantee that we won't jump to a different function.
+  shutdown_error_redact_t policy = shutdown_redact_policy_inline();
+
+  // Call the inline variant of `shutdown_redact` because we want to guarantee
+  // that we won't jump to a different function.
+  uint32_t redacted_error = shutdown_redact_inline(reason, policy);
+
+  // TODO(lowRISC/opentitan#8236): base_printf is in the .text section.
+  base_printf("boot_fault: 0x%08x\n", redacted_error);
+}
+
 SHUTDOWN_FUNC(NO_MODIFIERS, shutdown_software_escalate(void)) {
   // TODO(lowRISC/opentitan#7148): Use a software alert when available.
   // For now, signal a fatal_intg_error from SRAM.
@@ -265,12 +327,7 @@ SHUTDOWN_FUNC(noreturn, shutdown_hang(void)) {
 __attribute__((section(".shutdown")))
 #endif
 void shutdown_finalize(rom_error_t reason) {
-  uint32_t redacted_error = shutdown_redact(
-      reason, otp_read32(OTP_CTRL_PARAM_ROM_ERROR_REPORTING_OFFSET));
-
-  // TODO(lowRISC/opentitan#8236): base_printf is in the .text section.
-  base_printf("boot_fault: 0x%08x\n", redacted_error);
-
+  shutdown_report_error(reason);
   shutdown_software_escalate();
   shutdown_keymgr_kill();
   shutdown_flash_kill();
diff --git a/sw/device/silicon_creator/lib/shutdown.h b/sw/device/silicon_creator/lib/shutdown.h
index d79c309725e82..044ff640637b9 100644
--- a/sw/device/silicon_creator/lib/shutdown.h
+++ b/sw/device/silicon_creator/lib/shutdown.h
@@ -7,6 +7,7 @@
 #include <stdint.h>
 #include <stdnoreturn.h>
 
+#include "sw/device/lib/base/macros.h"
 #include "sw/device/silicon_creator/lib/drivers/lifecycle.h"
 #include "sw/device/silicon_creator/lib/error.h"
 #ifdef __cplusplus
@@ -19,6 +20,8 @@ extern "C" {
  * Reads the shutdown policy from OTP, and initializes the alert handler.
  *
  * @param lc_state: Lifecycle state of the chip.
+ * @param[out] redaction Redaction level initialized according to the lifecycle
+ * state and OTP configuration.
  * @return: Any error encountered during initialization.
  */
 rom_error_t shutdown_init(lifecycle_state_t lc_state);
@@ -41,6 +44,15 @@ typedef enum shutdown_error_redact {
   kShutdownErrorRedactAll,
 } shutdown_error_redact_t;
 
+/**
+ * Calculate the error redaction level required given the current lifecycle
+ * state and OTP configuration.
+ *
+ * @return Redaction level to apply to error codes.
+ */
+OT_WARN_UNUSED_RESULT
+shutdown_error_redact_t shutdown_redact_policy(void);
+
 /**
  * Redact an error code.
  *
@@ -53,7 +65,7 @@ uint32_t shutdown_redact(rom_error_t reason, shutdown_error_redact_t severity);
 /**
  * Perform a shutdown in the Mask ROM in response to an exceptional condition.
  *
- * @param reason: A reason for entering the shutdown state.
+ * @param reason A reason for entering the shutdown state.
  */
 #ifndef OT_OFF_TARGET_TEST
 // If this is a test, we'll omit `noreturn` so we can call this function

PATCH_EOF
