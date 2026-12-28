#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/sw/device/silicon_creator/lib/drivers/BUILD b/sw/device/silicon_creator/lib/drivers/BUILD
index 48be359ea3487..9466c50d966e0 100644
--- a/sw/device/silicon_creator/lib/drivers/BUILD
+++ b/sw/device/silicon_creator/lib/drivers/BUILD
@@ -600,6 +600,7 @@ dual_cc_library(
             "@googletest//:gtest",
         ],
         shared = [
+            ":lifecycle",
             "//sw/device/lib/base:abs_mmio",
             "//sw/device/lib/base:memory",
             "//sw/device/silicon_creator/lib:error",
diff --git a/sw/device/silicon_creator/lib/drivers/lifecycle.c b/sw/device/silicon_creator/lib/drivers/lifecycle.c
index e64c7db264886..e0d824d707e2c 100644
--- a/sw/device/silicon_creator/lib/drivers/lifecycle.c
+++ b/sw/device/silicon_creator/lib/drivers/lifecycle.c
@@ -87,4 +87,12 @@ void lifecycle_device_id_get(lifecycle_device_id_t *device_id) {
   }
 }
 
-#endif
\ No newline at end of file
+void lifecycle_hw_rev_get(lifecycle_hw_rev_t *hw_rev) {
+  uint32_t reg = sec_mmio_read32(kBase + LC_CTRL_HW_REV_REG_OFFSET);
+  *hw_rev = (lifecycle_hw_rev_t){
+      .chip_gen = bitfield_field32_read(reg, LC_CTRL_HW_REV_CHIP_GEN_FIELD),
+      .chip_rev = bitfield_field32_read(reg, LC_CTRL_HW_REV_CHIP_REV_FIELD),
+  };
+}
+
+#endif
diff --git a/sw/device/silicon_creator/lib/drivers/lifecycle.h b/sw/device/silicon_creator/lib/drivers/lifecycle.h
index d1d8a58b74126..d0ef9c6180910 100644
--- a/sw/device/silicon_creator/lib/drivers/lifecycle.h
+++ b/sw/device/silicon_creator/lib/drivers/lifecycle.h
@@ -67,6 +67,16 @@ typedef struct lifecycle_device_id {
   uint32_t device_id[kLifecycleDeviceIdNumWords];
 } lifecycle_device_id_t;
 
+/**
+ * Hardware revision.
+ *
+ * Consists of a 16-bit chip generation and a 16-bit chip revision.
+ */
+typedef struct lifecycle_hw_rev {
+  uint16_t chip_gen;
+  uint16_t chip_rev;
+} lifecycle_hw_rev_t;
+
 /**
  * Get the life cycle state.
  *
@@ -94,6 +104,13 @@ uint32_t lifecycle_raw_state_get(void);
  */
 void lifecycle_device_id_get(lifecycle_device_id_t *device_id);
 
+/**
+ * Get the hardware revision.
+ *
+ * @param[out] hw_rev Hardware revision.
+ */
+void lifecycle_hw_rev_get(lifecycle_hw_rev_t *hw_rev);
+
 #ifdef __cplusplus
 }
 #endif
diff --git a/sw/device/silicon_creator/lib/drivers/meson.build b/sw/device/silicon_creator/lib/drivers/meson.build
index 72266a2140452..bd3bc39423962 100644
--- a/sw/device/silicon_creator/lib/drivers/meson.build
+++ b/sw/device/silicon_creator/lib/drivers/meson.build
@@ -595,6 +595,7 @@ sw_silicon_creator_lib_driver_spi_device = declare_dependency(
     dependencies: [
       sw_lib_abs_mmio,
       sw_lib_mem,
+      sw_silicon_creator_lib_driver_lifecycle,
     ],
   ),
 )
diff --git a/sw/device/silicon_creator/lib/drivers/mock_lifecycle.cc b/sw/device/silicon_creator/lib/drivers/mock_lifecycle.cc
index 7bf304cef9151..c59ff2b1c63e3 100644
--- a/sw/device/silicon_creator/lib/drivers/mock_lifecycle.cc
+++ b/sw/device/silicon_creator/lib/drivers/mock_lifecycle.cc
@@ -17,5 +17,9 @@ uint32_t lifecycle_raw_state_get(void) {
 void lifecycle_device_id_get(lifecycle_device_id_t *device_id) {
   MockLifecycle::Instance().DeviceId(device_id);
 }
+
+void lifecycle_hw_rev_get(lifecycle_hw_rev_t *hw_rev) {
+  MockLifecycle::Instance().HwRev(hw_rev);
+}
 }  // extern "C"
 }  // namespace mask_rom_test
diff --git a/sw/device/silicon_creator/lib/drivers/mock_lifecycle.h b/sw/device/silicon_creator/lib/drivers/mock_lifecycle.h
index af92a15693ac4..dfdd6cfefccfc 100644
--- a/sw/device/silicon_creator/lib/drivers/mock_lifecycle.h
+++ b/sw/device/silicon_creator/lib/drivers/mock_lifecycle.h
@@ -20,6 +20,7 @@ class MockLifecycle : public global_mock::GlobalMock<MockLifecycle> {
   MOCK_METHOD(lifecycle_state_t, State, ());
   MOCK_METHOD(uint32_t, RawState, ());
   MOCK_METHOD(void, DeviceId, (lifecycle_device_id_t * device_id));
+  MOCK_METHOD(void, HwRev, (lifecycle_hw_rev_t * hw_rev));
 };
 
 }  // namespace internal
@@ -41,6 +42,10 @@ void lifecycle_device_id_get(lifecycle_device_id_t *device_id) {
   MockLifecycle::Instance().DeviceId(device_id);
 }
 
+void lifecycle_hw_rev_get(lifecycle_hw_rev_t *hw_rev) {
+  MockLifecycle::Instance().HwRev(hw_rev);
+}
+
 }  // extern "C"
 #endif
 }  // namespace mask_rom_test
diff --git a/sw/device/silicon_creator/lib/drivers/spi_device.c b/sw/device/silicon_creator/lib/drivers/spi_device.c
index f9231640373a7..3c6301de7c9d0 100644
--- a/sw/device/silicon_creator/lib/drivers/spi_device.c
+++ b/sw/device/silicon_creator/lib/drivers/spi_device.c
@@ -7,6 +7,7 @@
 #include "sw/device/lib/base/abs_mmio.h"
 #include "sw/device/lib/base/bitfield.h"
 #include "sw/device/lib/base/memory.h"
+#include "sw/device/silicon_creator/lib/drivers/lifecycle.h"
 #include "sw/device/silicon_creator/lib/error.h"
 
 #include "flash_ctrl_regs.h"
@@ -501,10 +502,16 @@ void spi_device_init(void) {
   reg = bitfield_field32_write(reg, SPI_DEVICE_JEDEC_CC_NUM_CC_FIELD,
                                kSpiDeviceJedecContCodeCount);
   abs_mmio_write32(kBase + SPI_DEVICE_JEDEC_CC_REG_OFFSET, reg);
-  // TODO(#11605): Use the HW revision register when available.
-  reg = bitfield_field32_write(0, SPI_DEVICE_DEV_ID_CHIP_REV_FIELD, 0);
+  // Note: The code below assumes that chip revision and generation numbers
+  // from the life cycle controller (16-bits each) will fit in the revision and
+  // generation fields of the device ID (3 and 4 bits, respectively).
+  lifecycle_hw_rev_t hw_rev;
+  lifecycle_hw_rev_get(&hw_rev);
+  reg = bitfield_field32_write(0, SPI_DEVICE_DEV_ID_CHIP_REV_FIELD,
+                               hw_rev.chip_rev);
   reg = bitfield_bit32_write(reg, SPI_DEVICE_DEV_ID_ROM_BOOTSTRAP_BIT, true);
-  reg = bitfield_field32_write(reg, SPI_DEVICE_DEV_ID_CHIP_GEN_FIELD, 0);
+  reg = bitfield_field32_write(reg, SPI_DEVICE_DEV_ID_CHIP_GEN_FIELD,
+                               hw_rev.chip_gen);
   reg = bitfield_field32_write(reg, SPI_DEVICE_DEV_ID_DENSITY_FIELD,
                                kSpiDeviceJedecDensity);
   reg = bitfield_field32_write(reg, SPI_DEVICE_JEDEC_ID_MF_FIELD,

PATCH_EOF
