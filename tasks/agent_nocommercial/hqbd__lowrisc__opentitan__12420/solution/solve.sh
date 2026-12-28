#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/sw/device/silicon_creator/lib/drivers/spi_device.c b/sw/device/silicon_creator/lib/drivers/spi_device.c
index f9231640373a7..4f21348084c08 100644
--- a/sw/device/silicon_creator/lib/drivers/spi_device.c
+++ b/sw/device/silicon_creator/lib/drivers/spi_device.c
@@ -567,6 +567,14 @@ void spi_device_init(void) {
       .dummy_cycles = 0,
       .handled_in_sw = true,
   });
+  // Configure the WRITE_ENABLE and WRITE_DISABLE commands.
+  reg = bitfield_field32_write(0, SPI_DEVICE_CMD_INFO_WREN_OPCODE_FIELD,
+                               kSpiDeviceOpcodeWriteEnable);
+  reg = bitfield_bit32_write(reg, SPI_DEVICE_CMD_INFO_WREN_VALID_BIT, true);
+  abs_mmio_write32(kBase + SPI_DEVICE_CMD_INFO_WREN_REG_OFFSET, reg);
+  reg = bitfield_field32_write(reg, SPI_DEVICE_CMD_INFO_WRDI_OPCODE_FIELD,
+                               kSpiDeviceOpcodeWriteDisable);
+  abs_mmio_write32(kBase + SPI_DEVICE_CMD_INFO_WRDI_REG_OFFSET, reg);
 
   // Write SFDP table to the reserved region in spi_device buffer.
   uint32_t dest = kSfdpAreaStartAddr;
diff --git a/sw/device/silicon_creator/lib/drivers/spi_device.h b/sw/device/silicon_creator/lib/drivers/spi_device.h
index 888f1b48d78b3..72b947304e588 100644
--- a/sw/device/silicon_creator/lib/drivers/spi_device.h
+++ b/sw/device/silicon_creator/lib/drivers/spi_device.h
@@ -152,6 +152,20 @@ typedef enum spi_device_opcode {
    * the chip should be reset.
    */
   kSpiDeviceOpcodeReset = 0xf0,
+  /**
+   * WRITE_ENABLE command.
+   *
+   * This command is handled by the spi_device. Upon receiving this command,
+   * spi_device sets the WEL (write enable latch) bit of the status register.
+   */
+  kSpiDeviceOpcodeWriteEnable = 0x06,
+  /**
+   * WRITE_DISABLE command.
+   *
+   * This command is handled by the spi_device. Upon receiving this command,
+   * spi_device clears the WEL (write enable latch) bit of the status register.
+   */
+  kSpiDeviceOpcodeWriteDisable = 0x04,
 
 } spi_device_opcode_t;
 

PATCH_EOF
