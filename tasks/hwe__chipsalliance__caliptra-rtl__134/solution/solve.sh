#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/integration/rtl/caliptra_reg.h b/src/integration/rtl/caliptra_reg.h
index 2d80431f7..aa6fd1e2d 100644
--- a/src/integration/rtl/caliptra_reg.h
+++ b/src/integration/rtl/caliptra_reg.h
@@ -15,6 +15,7 @@
 #ifndef CALIPTRA_REG_HEADER
 #define CALIPTRA_REG_HEADER
 
+
 #define CLP_BASE_ADDR                                                                               (0x0)
 #define CLP_DOE_REG_BASE_ADDR                                                                       (0x10000000)
 #define CLP_DOE_REG_DOE_IV_0                                                                        (0x10000000)
@@ -4335,6 +4336,292 @@
 #define SHA256_REG_INTR_BLOCK_RF_NOTIF_CMD_DONE_INTR_COUNT_INCR_R                                   (0xa10)
 #define SHA256_REG_INTR_BLOCK_RF_NOTIF_CMD_DONE_INTR_COUNT_INCR_R_PULSE_LOW                         (0)
 #define SHA256_REG_INTR_BLOCK_RF_NOTIF_CMD_DONE_INTR_COUNT_INCR_R_PULSE_MASK                        (0x1)
+#define CLP_SPI_HOST_REG_BASE_ADDR                                                                  (0x20000000)
+#define CLP_SPI_HOST_REG_INTERRUPT_STATE                                                            (0x20000000)
+#define SPI_HOST_REG_INTERRUPT_STATE                                                                (0x0)
+#define SPI_HOST_REG_INTERRUPT_STATE_ERROR_LOW                                                      (0)
+#define SPI_HOST_REG_INTERRUPT_STATE_ERROR_MASK                                                     (0x1)
+#define SPI_HOST_REG_INTERRUPT_STATE_SPI_EVENT_LOW                                                  (1)
+#define SPI_HOST_REG_INTERRUPT_STATE_SPI_EVENT_MASK                                                 (0x2)
+#define CLP_SPI_HOST_REG_INTERRUPT_ENABLE                                                           (0x20000004)
+#define SPI_HOST_REG_INTERRUPT_ENABLE                                                               (0x4)
+#define SPI_HOST_REG_INTERRUPT_ENABLE_ERROR_LOW                                                     (0)
+#define SPI_HOST_REG_INTERRUPT_ENABLE_ERROR_MASK                                                    (0x1)
+#define SPI_HOST_REG_INTERRUPT_ENABLE_SPI_EVENT_LOW                                                 (1)
+#define SPI_HOST_REG_INTERRUPT_ENABLE_SPI_EVENT_MASK                                                (0x2)
+#define CLP_SPI_HOST_REG_INTERRUPT_TEST                                                             (0x20000008)
+#define SPI_HOST_REG_INTERRUPT_TEST                                                                 (0x8)
+#define SPI_HOST_REG_INTERRUPT_TEST_ERROR_LOW                                                       (0)
+#define SPI_HOST_REG_INTERRUPT_TEST_ERROR_MASK                                                      (0x1)
+#define SPI_HOST_REG_INTERRUPT_TEST_SPI_EVENT_LOW                                                   (1)
+#define SPI_HOST_REG_INTERRUPT_TEST_SPI_EVENT_MASK                                                  (0x2)
+#define CLP_SPI_HOST_REG_ALERT_TEST                                                                 (0x2000000c)
+#define SPI_HOST_REG_ALERT_TEST                                                                     (0xc)
+#define SPI_HOST_REG_ALERT_TEST_FATAL_FAULT_LOW                                                     (0)
+#define SPI_HOST_REG_ALERT_TEST_FATAL_FAULT_MASK                                                    (0x1)
+#define CLP_SPI_HOST_REG_CONTROL                                                                    (0x20000010)
+#define SPI_HOST_REG_CONTROL                                                                        (0x10)
+#define SPI_HOST_REG_CONTROL_RX_WATERMARK_LOW                                                       (0)
+#define SPI_HOST_REG_CONTROL_RX_WATERMARK_MASK                                                      (0xff)
+#define SPI_HOST_REG_CONTROL_TX_WATERMARK_LOW                                                       (8)
+#define SPI_HOST_REG_CONTROL_TX_WATERMARK_MASK                                                      (0xff00)
+#define SPI_HOST_REG_CONTROL_OUTPUT_EN_LOW                                                          (29)
+#define SPI_HOST_REG_CONTROL_OUTPUT_EN_MASK                                                         (0x20000000)
+#define SPI_HOST_REG_CONTROL_SW_RST_LOW                                                             (30)
+#define SPI_HOST_REG_CONTROL_SW_RST_MASK                                                            (0x40000000)
+#define SPI_HOST_REG_CONTROL_SPIEN_LOW                                                              (31)
+#define SPI_HOST_REG_CONTROL_SPIEN_MASK                                                             (0x80000000)
+#define CLP_SPI_HOST_REG_STATUS                                                                     (0x20000014)
+#define SPI_HOST_REG_STATUS                                                                         (0x14)
+#define SPI_HOST_REG_STATUS_TXQD_LOW                                                                (0)
+#define SPI_HOST_REG_STATUS_TXQD_MASK                                                               (0xff)
+#define SPI_HOST_REG_STATUS_RXQD_LOW                                                                (8)
+#define SPI_HOST_REG_STATUS_RXQD_MASK                                                               (0xff00)
+#define SPI_HOST_REG_STATUS_CMDQD_LOW                                                               (16)
+#define SPI_HOST_REG_STATUS_CMDQD_MASK                                                              (0xf0000)
+#define SPI_HOST_REG_STATUS_RXWM_LOW                                                                (20)
+#define SPI_HOST_REG_STATUS_RXWM_MASK                                                               (0x100000)
+#define SPI_HOST_REG_STATUS_BYTEORDER_LOW                                                           (22)
+#define SPI_HOST_REG_STATUS_BYTEORDER_MASK                                                          (0x400000)
+#define SPI_HOST_REG_STATUS_RXSTALL_LOW                                                             (23)
+#define SPI_HOST_REG_STATUS_RXSTALL_MASK                                                            (0x800000)
+#define SPI_HOST_REG_STATUS_RXEMPTY_LOW                                                             (24)
+#define SPI_HOST_REG_STATUS_RXEMPTY_MASK                                                            (0x1000000)
+#define SPI_HOST_REG_STATUS_RXFULL_LOW                                                              (25)
+#define SPI_HOST_REG_STATUS_RXFULL_MASK                                                             (0x2000000)
+#define SPI_HOST_REG_STATUS_TXWM_LOW                                                                (26)
+#define SPI_HOST_REG_STATUS_TXWM_MASK                                                               (0x4000000)
+#define SPI_HOST_REG_STATUS_TXSTALL_LOW                                                             (27)
+#define SPI_HOST_REG_STATUS_TXSTALL_MASK                                                            (0x8000000)
+#define SPI_HOST_REG_STATUS_TXEMPTY_LOW                                                             (28)
+#define SPI_HOST_REG_STATUS_TXEMPTY_MASK                                                            (0x10000000)
+#define SPI_HOST_REG_STATUS_TXFULL_LOW                                                              (29)
+#define SPI_HOST_REG_STATUS_TXFULL_MASK                                                             (0x20000000)
+#define SPI_HOST_REG_STATUS_ACTIVE_LOW                                                              (30)
+#define SPI_HOST_REG_STATUS_ACTIVE_MASK                                                             (0x40000000)
+#define SPI_HOST_REG_STATUS_READY_LOW                                                               (31)
+#define SPI_HOST_REG_STATUS_READY_MASK                                                              (0x80000000)
+#define CLP_SPI_HOST_REG_CONFIGOPTS_0                                                               (0x20000018)
+#define SPI_HOST_REG_CONFIGOPTS_0                                                                   (0x18)
+#define SPI_HOST_REG_CONFIGOPTS_0_CLKDIV_LOW                                                        (0)
+#define SPI_HOST_REG_CONFIGOPTS_0_CLKDIV_MASK                                                       (0xffff)
+#define SPI_HOST_REG_CONFIGOPTS_0_CSNIDLE_LOW                                                       (16)
+#define SPI_HOST_REG_CONFIGOPTS_0_CSNIDLE_MASK                                                      (0xf0000)
+#define SPI_HOST_REG_CONFIGOPTS_0_CSNTRAIL_LOW                                                      (20)
+#define SPI_HOST_REG_CONFIGOPTS_0_CSNTRAIL_MASK                                                     (0xf00000)
+#define SPI_HOST_REG_CONFIGOPTS_0_CSNLEAD_LOW                                                       (24)
+#define SPI_HOST_REG_CONFIGOPTS_0_CSNLEAD_MASK                                                      (0xf000000)
+#define SPI_HOST_REG_CONFIGOPTS_0_FULLCYC_LOW                                                       (29)
+#define SPI_HOST_REG_CONFIGOPTS_0_FULLCYC_MASK                                                      (0x20000000)
+#define SPI_HOST_REG_CONFIGOPTS_0_CPHA_LOW                                                          (30)
+#define SPI_HOST_REG_CONFIGOPTS_0_CPHA_MASK                                                         (0x40000000)
+#define SPI_HOST_REG_CONFIGOPTS_0_CPOL_LOW                                                          (31)
+#define SPI_HOST_REG_CONFIGOPTS_0_CPOL_MASK                                                         (0x80000000)
+#define CLP_SPI_HOST_REG_CONFIGOPTS_1                                                               (0x2000001c)
+#define SPI_HOST_REG_CONFIGOPTS_1                                                                   (0x1c)
+#define SPI_HOST_REG_CONFIGOPTS_1_CLKDIV_LOW                                                        (0)
+#define SPI_HOST_REG_CONFIGOPTS_1_CLKDIV_MASK                                                       (0xffff)
+#define SPI_HOST_REG_CONFIGOPTS_1_CSNIDLE_LOW                                                       (16)
+#define SPI_HOST_REG_CONFIGOPTS_1_CSNIDLE_MASK                                                      (0xf0000)
+#define SPI_HOST_REG_CONFIGOPTS_1_CSNTRAIL_LOW                                                      (20)
+#define SPI_HOST_REG_CONFIGOPTS_1_CSNTRAIL_MASK                                                     (0xf00000)
+#define SPI_HOST_REG_CONFIGOPTS_1_CSNLEAD_LOW                                                       (24)
+#define SPI_HOST_REG_CONFIGOPTS_1_CSNLEAD_MASK                                                      (0xf000000)
+#define SPI_HOST_REG_CONFIGOPTS_1_FULLCYC_LOW                                                       (29)
+#define SPI_HOST_REG_CONFIGOPTS_1_FULLCYC_MASK                                                      (0x20000000)
+#define SPI_HOST_REG_CONFIGOPTS_1_CPHA_LOW                                                          (30)
+#define SPI_HOST_REG_CONFIGOPTS_1_CPHA_MASK                                                         (0x40000000)
+#define SPI_HOST_REG_CONFIGOPTS_1_CPOL_LOW                                                          (31)
+#define SPI_HOST_REG_CONFIGOPTS_1_CPOL_MASK                                                         (0x80000000)
+#define CLP_SPI_HOST_REG_CSID                                                                       (0x20000020)
+#define SPI_HOST_REG_CSID                                                                           (0x20)
+#define CLP_SPI_HOST_REG_COMMAND                                                                    (0x20000024)
+#define SPI_HOST_REG_COMMAND                                                                        (0x24)
+#define SPI_HOST_REG_COMMAND_LEN_LOW                                                                (0)
+#define SPI_HOST_REG_COMMAND_LEN_MASK                                                               (0x1ff)
+#define SPI_HOST_REG_COMMAND_CSAAT_LOW                                                              (9)
+#define SPI_HOST_REG_COMMAND_CSAAT_MASK                                                             (0x200)
+#define SPI_HOST_REG_COMMAND_SPEED_LOW                                                              (10)
+#define SPI_HOST_REG_COMMAND_SPEED_MASK                                                             (0xc00)
+#define SPI_HOST_REG_COMMAND_DIRECTION_LOW                                                          (12)
+#define SPI_HOST_REG_COMMAND_DIRECTION_MASK                                                         (0x3000)
+#define CLP_SPI_HOST_REG_RXDATA                                                                     (0x20000028)
+#define SPI_HOST_REG_RXDATA                                                                         (0x28)
+#define CLP_SPI_HOST_REG_TXDATA                                                                     (0x2000002c)
+#define SPI_HOST_REG_TXDATA                                                                         (0x2c)
+#define CLP_SPI_HOST_REG_ERROR_ENABLE                                                               (0x20000030)
+#define SPI_HOST_REG_ERROR_ENABLE                                                                   (0x30)
+#define SPI_HOST_REG_ERROR_ENABLE_CMDBUSY_LOW                                                       (0)
+#define SPI_HOST_REG_ERROR_ENABLE_CMDBUSY_MASK                                                      (0x1)
+#define SPI_HOST_REG_ERROR_ENABLE_OVERFLOW_LOW                                                      (1)
+#define SPI_HOST_REG_ERROR_ENABLE_OVERFLOW_MASK                                                     (0x2)
+#define SPI_HOST_REG_ERROR_ENABLE_UNDERFLOW_LOW                                                     (2)
+#define SPI_HOST_REG_ERROR_ENABLE_UNDERFLOW_MASK                                                    (0x4)
+#define SPI_HOST_REG_ERROR_ENABLE_CMDINVAL_LOW                                                      (3)
+#define SPI_HOST_REG_ERROR_ENABLE_CMDINVAL_MASK                                                     (0x8)
+#define SPI_HOST_REG_ERROR_ENABLE_CSIDINVAL_LOW                                                     (4)
+#define SPI_HOST_REG_ERROR_ENABLE_CSIDINVAL_MASK                                                    (0x10)
+#define CLP_SPI_HOST_REG_ERROR_STATUS                                                               (0x20000034)
+#define SPI_HOST_REG_ERROR_STATUS                                                                   (0x34)
+#define SPI_HOST_REG_ERROR_STATUS_CMDBUSY_LOW                                                       (0)
+#define SPI_HOST_REG_ERROR_STATUS_CMDBUSY_MASK                                                      (0x1)
+#define SPI_HOST_REG_ERROR_STATUS_OVERFLOW_LOW                                                      (1)
+#define SPI_HOST_REG_ERROR_STATUS_OVERFLOW_MASK                                                     (0x2)
+#define SPI_HOST_REG_ERROR_STATUS_UNDERFLOW_LOW                                                     (2)
+#define SPI_HOST_REG_ERROR_STATUS_UNDERFLOW_MASK                                                    (0x4)
+#define SPI_HOST_REG_ERROR_STATUS_CMDINVAL_LOW                                                      (3)
+#define SPI_HOST_REG_ERROR_STATUS_CMDINVAL_MASK                                                     (0x8)
+#define SPI_HOST_REG_ERROR_STATUS_CSIDINVAL_LOW                                                     (4)
+#define SPI_HOST_REG_ERROR_STATUS_CSIDINVAL_MASK                                                    (0x10)
+#define SPI_HOST_REG_ERROR_STATUS_ACCESSINVAL_LOW                                                   (5)
+#define SPI_HOST_REG_ERROR_STATUS_ACCESSINVAL_MASK                                                  (0x20)
+#define CLP_SPI_HOST_REG_EVENT_ENABLE                                                               (0x20000038)
+#define SPI_HOST_REG_EVENT_ENABLE                                                                   (0x38)
+#define SPI_HOST_REG_EVENT_ENABLE_RXFULL_LOW                                                        (0)
+#define SPI_HOST_REG_EVENT_ENABLE_RXFULL_MASK                                                       (0x1)
+#define SPI_HOST_REG_EVENT_ENABLE_TXEMPTY_LOW                                                       (1)
+#define SPI_HOST_REG_EVENT_ENABLE_TXEMPTY_MASK                                                      (0x2)
+#define SPI_HOST_REG_EVENT_ENABLE_RXWM_LOW                                                          (2)
+#define SPI_HOST_REG_EVENT_ENABLE_RXWM_MASK                                                         (0x4)
+#define SPI_HOST_REG_EVENT_ENABLE_TXWM_LOW                                                          (3)
+#define SPI_HOST_REG_EVENT_ENABLE_TXWM_MASK                                                         (0x8)
+#define SPI_HOST_REG_EVENT_ENABLE_READY_LOW                                                         (4)
+#define SPI_HOST_REG_EVENT_ENABLE_READY_MASK                                                        (0x10)
+#define SPI_HOST_REG_EVENT_ENABLE_IDLE_LOW                                                          (5)
+#define SPI_HOST_REG_EVENT_ENABLE_IDLE_MASK                                                         (0x20)
+#define CLP_UART_BASE_ADDR                                                                          (0x20001000)
+#define CLP_UART_INTERRUPT_STATE                                                                    (0x20001000)
+#define UART_INTERRUPT_STATE                                                                        (0x0)
+#define UART_INTERRUPT_STATE_TX_WATERMARK_LOW                                                       (0)
+#define UART_INTERRUPT_STATE_TX_WATERMARK_MASK                                                      (0x1)
+#define UART_INTERRUPT_STATE_RX_WATERMARK_LOW                                                       (1)
+#define UART_INTERRUPT_STATE_RX_WATERMARK_MASK                                                      (0x2)
+#define UART_INTERRUPT_STATE_TX_EMPTY_LOW                                                           (2)
+#define UART_INTERRUPT_STATE_TX_EMPTY_MASK                                                          (0x4)
+#define UART_INTERRUPT_STATE_RX_OVERFLOW_LOW                                                        (3)
+#define UART_INTERRUPT_STATE_RX_OVERFLOW_MASK                                                       (0x8)
+#define UART_INTERRUPT_STATE_RX_FRAME_ERR_LOW                                                       (4)
+#define UART_INTERRUPT_STATE_RX_FRAME_ERR_MASK                                                      (0x10)
+#define UART_INTERRUPT_STATE_RX_BREAK_ERR_LOW                                                       (5)
+#define UART_INTERRUPT_STATE_RX_BREAK_ERR_MASK                                                      (0x20)
+#define UART_INTERRUPT_STATE_RX_TIMEOUT_LOW                                                         (6)
+#define UART_INTERRUPT_STATE_RX_TIMEOUT_MASK                                                        (0x40)
+#define UART_INTERRUPT_STATE_RX_PARITY_ERR_LOW                                                      (7)
+#define UART_INTERRUPT_STATE_RX_PARITY_ERR_MASK                                                     (0x80)
+#define CLP_UART_INTERRUPT_ENABLE                                                                   (0x20001004)
+#define UART_INTERRUPT_ENABLE                                                                       (0x4)
+#define UART_INTERRUPT_ENABLE_TX_WATERMARK_LOW                                                      (0)
+#define UART_INTERRUPT_ENABLE_TX_WATERMARK_MASK                                                     (0x1)
+#define UART_INTERRUPT_ENABLE_RX_WATERMARK_LOW                                                      (1)
+#define UART_INTERRUPT_ENABLE_RX_WATERMARK_MASK                                                     (0x2)
+#define UART_INTERRUPT_ENABLE_TX_EMPTY_LOW                                                          (2)
+#define UART_INTERRUPT_ENABLE_TX_EMPTY_MASK                                                         (0x4)
+#define UART_INTERRUPT_ENABLE_RX_OVERFLOW_LOW                                                       (3)
+#define UART_INTERRUPT_ENABLE_RX_OVERFLOW_MASK                                                      (0x8)
+#define UART_INTERRUPT_ENABLE_RX_FRAME_ERR_LOW                                                      (4)
+#define UART_INTERRUPT_ENABLE_RX_FRAME_ERR_MASK                                                     (0x10)
+#define UART_INTERRUPT_ENABLE_RX_BREAK_ERR_LOW                                                      (5)
+#define UART_INTERRUPT_ENABLE_RX_BREAK_ERR_MASK                                                     (0x20)
+#define UART_INTERRUPT_ENABLE_RX_TIMEOUT_LOW                                                        (6)
+#define UART_INTERRUPT_ENABLE_RX_TIMEOUT_MASK                                                       (0x40)
+#define UART_INTERRUPT_ENABLE_RX_PARITY_ERR_LOW                                                     (7)
+#define UART_INTERRUPT_ENABLE_RX_PARITY_ERR_MASK                                                    (0x80)
+#define CLP_UART_INTERRUPT_TEST                                                                     (0x20001008)
+#define UART_INTERRUPT_TEST                                                                         (0x8)
+#define UART_INTERRUPT_TEST_TX_WATERMARK_LOW                                                        (0)
+#define UART_INTERRUPT_TEST_TX_WATERMARK_MASK                                                       (0x1)
+#define UART_INTERRUPT_TEST_RX_WATERMARK_LOW                                                        (1)
+#define UART_INTERRUPT_TEST_RX_WATERMARK_MASK                                                       (0x2)
+#define UART_INTERRUPT_TEST_TX_EMPTY_LOW                                                            (2)
+#define UART_INTERRUPT_TEST_TX_EMPTY_MASK                                                           (0x4)
+#define UART_INTERRUPT_TEST_RX_OVERFLOW_LOW                                                         (3)
+#define UART_INTERRUPT_TEST_RX_OVERFLOW_MASK                                                        (0x8)
+#define UART_INTERRUPT_TEST_RX_FRAME_ERR_LOW                                                        (4)
+#define UART_INTERRUPT_TEST_RX_FRAME_ERR_MASK                                                       (0x10)
+#define UART_INTERRUPT_TEST_RX_BREAK_ERR_LOW                                                        (5)
+#define UART_INTERRUPT_TEST_RX_BREAK_ERR_MASK                                                       (0x20)
+#define UART_INTERRUPT_TEST_RX_TIMEOUT_LOW                                                          (6)
+#define UART_INTERRUPT_TEST_RX_TIMEOUT_MASK                                                         (0x40)
+#define UART_INTERRUPT_TEST_RX_PARITY_ERR_LOW                                                       (7)
+#define UART_INTERRUPT_TEST_RX_PARITY_ERR_MASK                                                      (0x80)
+#define CLP_UART_ALERT_TEST                                                                         (0x2000100c)
+#define UART_ALERT_TEST                                                                             (0xc)
+#define UART_ALERT_TEST_FATAL_FAULT_LOW                                                             (0)
+#define UART_ALERT_TEST_FATAL_FAULT_MASK                                                            (0x1)
+#define CLP_UART_CTRL                                                                               (0x20001010)
+#define UART_CTRL                                                                                   (0x10)
+#define UART_CTRL_TX_LOW                                                                            (0)
+#define UART_CTRL_TX_MASK                                                                           (0x1)
+#define UART_CTRL_RX_LOW                                                                            (1)
+#define UART_CTRL_RX_MASK                                                                           (0x2)
+#define UART_CTRL_NF_LOW                                                                            (2)
+#define UART_CTRL_NF_MASK                                                                           (0x4)
+#define UART_CTRL_SLPBK_LOW                                                                         (4)
+#define UART_CTRL_SLPBK_MASK                                                                        (0x10)
+#define UART_CTRL_LLPBK_LOW                                                                         (5)
+#define UART_CTRL_LLPBK_MASK                                                                        (0x20)
+#define UART_CTRL_PARITY_EN_LOW                                                                     (6)
+#define UART_CTRL_PARITY_EN_MASK                                                                    (0x40)
+#define UART_CTRL_PARITY_ODD_LOW                                                                    (7)
+#define UART_CTRL_PARITY_ODD_MASK                                                                   (0x80)
+#define UART_CTRL_RXBLVL_LOW                                                                        (8)
+#define UART_CTRL_RXBLVL_MASK                                                                       (0x300)
+#define UART_CTRL_NCO_LOW                                                                           (16)
+#define UART_CTRL_NCO_MASK                                                                          (0xffff0000)
+#define CLP_UART_STATUS                                                                             (0x20001014)
+#define UART_STATUS                                                                                 (0x14)
+#define UART_STATUS_TXFULL_LOW                                                                      (0)
+#define UART_STATUS_TXFULL_MASK                                                                     (0x1)
+#define UART_STATUS_RXFULL_LOW                                                                      (1)
+#define UART_STATUS_RXFULL_MASK                                                                     (0x2)
+#define UART_STATUS_TXEMPTY_LOW                                                                     (2)
+#define UART_STATUS_TXEMPTY_MASK                                                                    (0x4)
+#define UART_STATUS_TXIDLE_LOW                                                                      (3)
+#define UART_STATUS_TXIDLE_MASK                                                                     (0x8)
+#define UART_STATUS_RXIDLE_LOW                                                                      (4)
+#define UART_STATUS_RXIDLE_MASK                                                                     (0x10)
+#define UART_STATUS_RXEMPTY_LOW                                                                     (5)
+#define UART_STATUS_RXEMPTY_MASK                                                                    (0x20)
+#define CLP_UART_RDATA                                                                              (0x20001018)
+#define UART_RDATA                                                                                  (0x18)
+#define UART_RDATA_RDATA_LOW                                                                        (0)
+#define UART_RDATA_RDATA_MASK                                                                       (0xff)
+#define CLP_UART_WDATA                                                                              (0x2000101c)
+#define UART_WDATA                                                                                  (0x1c)
+#define UART_WDATA_WDATA_LOW                                                                        (0)
+#define UART_WDATA_WDATA_MASK                                                                       (0xff)
+#define CLP_UART_FIFO_CTRL                                                                          (0x20001020)
+#define UART_FIFO_CTRL                                                                              (0x20)
+#define UART_FIFO_CTRL_RXRST_LOW                                                                    (0)
+#define UART_FIFO_CTRL_RXRST_MASK                                                                   (0x1)
+#define UART_FIFO_CTRL_TXRST_LOW                                                                    (1)
+#define UART_FIFO_CTRL_TXRST_MASK                                                                   (0x2)
+#define UART_FIFO_CTRL_RXILVL_LOW                                                                   (2)
+#define UART_FIFO_CTRL_RXILVL_MASK                                                                  (0x1c)
+#define UART_FIFO_CTRL_TXILVL_LOW                                                                   (5)
+#define UART_FIFO_CTRL_TXILVL_MASK                                                                  (0x60)
+#define CLP_UART_FIFO_STATUS                                                                        (0x20001024)
+#define UART_FIFO_STATUS                                                                            (0x24)
+#define UART_FIFO_STATUS_TXLVL_LOW                                                                  (0)
+#define UART_FIFO_STATUS_TXLVL_MASK                                                                 (0x3f)
+#define UART_FIFO_STATUS_RXLVL_LOW                                                                  (16)
+#define UART_FIFO_STATUS_RXLVL_MASK                                                                 (0x3f0000)
+#define CLP_UART_OVRD                                                                               (0x20001028)
+#define UART_OVRD                                                                                   (0x28)
+#define UART_OVRD_TXEN_LOW                                                                          (0)
+#define UART_OVRD_TXEN_MASK                                                                         (0x1)
+#define UART_OVRD_TXVAL_LOW                                                                         (1)
+#define UART_OVRD_TXVAL_MASK                                                                        (0x2)
+#define CLP_UART_VAL                                                                                (0x2000102c)
+#define UART_VAL                                                                                    (0x2c)
+#define UART_VAL_RX_LOW                                                                             (0)
+#define UART_VAL_RX_MASK                                                                            (0xffff)
+#define CLP_UART_TIMEOUT_CTRL                                                                       (0x20001030)
+#define UART_TIMEOUT_CTRL                                                                           (0x30)
+#define UART_TIMEOUT_CTRL_VAL_LOW                                                                   (0)
+#define UART_TIMEOUT_CTRL_VAL_MASK                                                                  (0xffffff)
+#define UART_TIMEOUT_CTRL_EN_LOW                                                                    (31)
+#define UART_TIMEOUT_CTRL_EN_MASK                                                                   (0x80000000)
 #define CLP_CSRNG_REG_BASE_ADDR                                                                     (0x20002000)
 #define CLP_CSRNG_REG_INTERRUPT_STATE                                                               (0x20002000)
 #define CSRNG_REG_INTERRUPT_STATE                                                                   (0x0)
@@ -4386,6 +4673,14 @@
 #define CSRNG_REG_CTRL_READ_INT_STATE_MASK                                                          (0xf00)
 #define CLP_CSRNG_REG_CMD_REQ                                                                       (0x20002018)
 #define CSRNG_REG_CMD_REQ                                                                           (0x18)
+#define CSRNG_REG_CMD_REQ_ACMD_LOW                                                                  (0)
+#define CSRNG_REG_CMD_REQ_ACMD_MASK                                                                 (0xf)
+#define CSRNG_REG_CMD_REQ_CLEN_LOW                                                                  (4)
+#define CSRNG_REG_CMD_REQ_CLEN_MASK                                                                 (0xf0)
+#define CSRNG_REG_CMD_REQ_FLAG0_LOW                                                                 (8)
+#define CSRNG_REG_CMD_REQ_FLAG0_MASK                                                                (0xf00)
+#define CSRNG_REG_CMD_REQ_GLEN_LOW                                                                  (12)
+#define CSRNG_REG_CMD_REQ_GLEN_MASK                                                                 (0x1fff000)
 #define CLP_CSRNG_REG_SW_CMD_STS                                                                    (0x2000201c)
 #define CSRNG_REG_SW_CMD_STS                                                                        (0x1c)
 #define CSRNG_REG_SW_CMD_STS_CMD_RDY_LOW                                                            (0)
@@ -5209,6 +5504,8 @@
 #define SOC_IFC_REG_CPTRA_HW_CONFIG_QSPI_EN_MASK                                                    (0x2)
 #define SOC_IFC_REG_CPTRA_HW_CONFIG_I3C_EN_LOW                                                      (2)
 #define SOC_IFC_REG_CPTRA_HW_CONFIG_I3C_EN_MASK                                                     (0x4)
+#define SOC_IFC_REG_CPTRA_HW_CONFIG_UART_EN_LOW                                                     (3)
+#define SOC_IFC_REG_CPTRA_HW_CONFIG_UART_EN_MASK                                                    (0x8)
 #define CLP_SOC_IFC_REG_CPTRA_WDT_TIMER1_EN                                                         (0x300300e0)
 #define SOC_IFC_REG_CPTRA_WDT_TIMER1_EN                                                             (0xe0)
 #define SOC_IFC_REG_CPTRA_WDT_TIMER1_EN_TIMER1_EN_LOW                                               (0)
@@ -5658,4 +5955,4 @@
 #define SOC_IFC_REG_INTR_BLOCK_RF_NOTIF_GEN_IN_TOGGLE_INTR_COUNT_INCR_R_PULSE_MASK                  (0x1)
 
 
-#endif
+#endif
\ No newline at end of file
diff --git a/src/integration/rtl/caliptra_top.sv b/src/integration/rtl/caliptra_top.sv
index 878b29f57..d1544c4f5 100755
--- a/src/integration/rtl/caliptra_top.sv
+++ b/src/integration/rtl/caliptra_top.sv
@@ -56,7 +56,9 @@ module caliptra_top
     //QSPI Interface
     output logic                                qspi_clk_o,
     output logic [`CALIPTRA_QSPI_CS_WIDTH-1:0]  qspi_cs_no,
-    inout  wire  [`CALIPTRA_QSPI_IO_WIDTH-1:0]  qspi_d_io,
+    input  wire  [`CALIPTRA_QSPI_IO_WIDTH-1:0]  qspi_d_i,
+    output logic [`CALIPTRA_QSPI_IO_WIDTH-1:0]  qspi_d_o,
+    output logic [`CALIPTRA_QSPI_IO_WIDTH-1:0]  qspi_d_en_o,
 
     //UART Interface
     // TODO: Determine if this should be set behind a ifdef
@@ -1038,18 +1040,11 @@ entropy_src #(
   logic                               cio_sck_en_o;
   logic [`CALIPTRA_QSPI_CS_WIDTH-1:0] cio_csb_o;
   logic [`CALIPTRA_QSPI_CS_WIDTH-1:0] cio_csb_en_o;
-  logic [`CALIPTRA_QSPI_IO_WIDTH-1:0] cio_sd_o;
-  logic [`CALIPTRA_QSPI_IO_WIDTH-1:0] cio_sd_en_o;
-  logic [`CALIPTRA_QSPI_IO_WIDTH-1:0] cio_sd_i;
 
   assign qspi_clk_o = cio_sck_en_o ? cio_sck_o : 1'b0;
   for (genvar ii = 0; ii < `CALIPTRA_QSPI_CS_WIDTH; ii += 1) begin : gen_qspi_cs
     assign qspi_cs_no[ii] = cio_csb_en_o[ii] ? cio_csb_o[ii] : 1'b1;
   end
-  for (genvar ii = 0; ii < `CALIPTRA_QSPI_IO_WIDTH; ii += 1) begin : gen_qspi_io
-    assign qspi_d_io[ii] = cio_sd_en_o[ii] ? cio_sd_o[ii] : 1'bz;
-    assign cio_sd_i[ii]  = cio_sd_en_o[ii] ? 1'bz : qspi_d_io[ii];
-  end
 
 spi_host #(
     .AHBDataWidth(`CALIPTRA_AHB_HDATA_SIZE),
@@ -1077,9 +1072,9 @@ spi_host #(
     .cio_sck_en_o (cio_sck_en_o),
     .cio_csb_o    (cio_csb_o),
     .cio_csb_en_o (cio_csb_en_o),
-    .cio_sd_o     (cio_sd_o),
-    .cio_sd_en_o  (cio_sd_en_o),
-    .cio_sd_i     (cio_sd_i),
+    .cio_sd_o     (qspi_d_o),
+    .cio_sd_en_o  (qspi_d_en_o),
+    .cio_sd_i     (qspi_d_i),
     .intr_error_o(),
     .intr_spi_event_o()
   );
@@ -1087,7 +1082,8 @@ spi_host #(
 //QSPI Tie Off
 assign qspi_clk_o = '0;
 assign qspi_cs_no = '0;
-assign qspi_d_io = '0;
+assign qspi_d_o = '0;
+assign qspi_d_en_o = '0;
 `endif
 
 `ifdef CALIPTRA_INTERNAL_UART
diff --git a/src/integration/stimulus/L0_regression.yml b/src/integration/stimulus/L0_regression.yml
index 17792f873..572ef9d24 100644
--- a/src/integration/stimulus/L0_regression.yml
+++ b/src/integration/stimulus/L0_regression.yml
@@ -22,11 +22,14 @@ contents:
         - ../test_suites/smoke_test_kv/smoke_test_kv.yml
         - ../test_suites/smoke_test_sram_ecc/smoke_test_sram_ecc.yml
         - ../test_suites/smoke_test_ras/smoke_test_ras.yml
-        # smoke_test_trng requires Caliptra to be built using the
-        # +define+CALIPTRA_INTERNAL_TRNG argument, which is not the
-        # default build config
-        # It will simply die without running in this L0 regression
+        # The following tests need defines, which are not in the default build config
+        # smoke_test_trng : +define+CALIPTRA_INTERNAL_TRNG
+        # smoke_test_qspi : +define+CALIPTRA_INTERNAL_QSPI
+        # smoke_test_uart : +define+CALIPTRA_INTERNAL_UART
+        # They will simply die without running in this L0 regression
         - ../test_suites/smoke_test_trng/smoke_test_trng.yml
+        - ../test_suites/smoke_test_qspi/smoke_test_qspi.yml
+        - ../test_suites/smoke_test_uart/smoke_test_uart.yml
         - ../test_suites/smoke_test_kv_uds_reset/smoke_test_kv_uds_reset.yml
         - ../test_suites/smoke_test_kv_securitystate/smoke_test_kv_securitystate.yml
         - ../test_suites/smoke_test_kv_ecc_flow/smoke_test_kv_ecc_flow.yml
diff --git a/tools/scripts/reg_doc_gen.sh b/tools/scripts/reg_doc_gen.sh
index 3a222c621..367c77598 100755
--- a/tools/scripts/reg_doc_gen.sh
+++ b/tools/scripts/reg_doc_gen.sh
@@ -14,7 +14,7 @@
 # limitations under the License.
 #
 
-python tools/scripts/reg_doc_gen.py \
+python3 tools/scripts/reg_doc_gen.py \
 src/integration/rtl/caliptra_reg.rdl \
 src/keyvault/rtl/kv_reg.rdl \
 src/pcrvault/rtl/pv_reg.rdl \
@@ -33,7 +33,7 @@ src/csrng/data/csrng.rdl \
 src/spi_host/data/spi_host.rdl \
 src/uart/data/uart.rdl
 
-python tools/scripts/reg_doc_gen.py \
+python3 tools/scripts/reg_doc_gen.py \
 src/soc_ifc/rtl/caliptra_top_reg.rdl \
 src/soc_ifc/rtl/soc_ifc_doc.rdl \
 src/soc_ifc/rtl/mbox_csr.rdl \

PATCH_EOF
