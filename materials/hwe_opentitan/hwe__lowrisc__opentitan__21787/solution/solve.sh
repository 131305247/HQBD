#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/entropy_src/data/entropy_src.hjson b/hw/ip/entropy_src/data/entropy_src.hjson
index b0dab045dad9d..b9b5ccee44183 100644
--- a/hw/ip/entropy_src/data/entropy_src.hjson
+++ b/hw/ip/entropy_src/data/entropy_src.hjson
@@ -55,10 +55,6 @@
                The idea is that Entropy Source requests CSRNG's AES to halt and waits for CSRNG to acknowledge before it starts its SHA3.
                While SHA3 runs, Entropy Source keeps the request high.
                CSRNG may not drop the acknowledge before Entropy Source drops the request.
-
-               Current limitations:
-               1. During startup and in Firmware Override - Extract & Insert mode, Entropy Source makes no AES Halt requests but still activates its SHA3 engine.
-               2. Outside Firmware Override - Extract & Insert mode, Entropy Source may activate its SHA3 engine without requesting AES Halt, but no more than for 24 Keccak rounds (24 clock cycles) every 512 clock cycles.
                '''
     }
     { struct:  "entropy_src_rng",
diff --git a/hw/ip/entropy_src/doc/interfaces.md b/hw/ip/entropy_src/doc/interfaces.md
index b4e9c6a55c172..1c017569b0b72 100644
--- a/hw/ip/entropy_src/doc/interfaces.md
+++ b/hw/ip/entropy_src/doc/interfaces.md
@@ -10,16 +10,16 @@ Referring to the [Comportable guideline for peripheral device functionality](htt
 
 ## [Inter-Module Signals](https://opentitan.org/book/doc/contributing/hw/comportability/index.html#inter-signal-handling)
 
-| Port Name                  | Package::Struct                    | Type    | Act   |   Width | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
-|:---------------------------|:-----------------------------------|:--------|:------|--------:|:-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
-| entropy_src_hw_if          | entropy_src_pkg::entropy_src_hw_if | req_rsp | rsp   |       1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
-| cs_aes_halt                | entropy_src_pkg::cs_aes_halt       | req_rsp | req   |       1 | Coordinate activity between CSRNG's AES and Entropy Source's SHA3. The idea is that Entropy Source requests CSRNG's AES to halt and waits for CSRNG to acknowledge before it starts its SHA3. While SHA3 runs, Entropy Source keeps the request high. CSRNG may not drop the acknowledge before Entropy Source drops the request. Current limitations: 1. During startup and in Firmware Override - Extract & Insert mode, Entropy Source makes no AES Halt requests but still activates its SHA3 engine. 2. Outside Firmware Override - Extract & Insert mode, Entropy Source may activate its SHA3 engine without requesting AES Halt, but no more than for 24 Keccak rounds (24 clock cycles) every 512 clock cycles. |
-| entropy_src_rng            | entropy_src_pkg::entropy_src_rng   | req_rsp | req   |       1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
-| entropy_src_xht            | entropy_src_pkg::entropy_src_xht   | req_rsp | req   |       1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
-| otp_en_entropy_src_fw_read | prim_mubi_pkg::mubi8               | uni     | rcv   |       1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
-| otp_en_entropy_src_fw_over | prim_mubi_pkg::mubi8               | uni     | rcv   |       1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
-| rng_fips                   | logic                              | uni     | req   |       1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
-| tl                         | tlul_pkg::tl                       | req_rsp | rsp   |       1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
+| Port Name                  | Package::Struct                    | Type    | Act   |   Width | Description                                                                                                                                                                                                                                                                                                                       |
+|:---------------------------|:-----------------------------------|:--------|:------|--------:|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
+| entropy_src_hw_if          | entropy_src_pkg::entropy_src_hw_if | req_rsp | rsp   |       1 |                                                                                                                                                                                                                                                                                                                                   |
+| cs_aes_halt                | entropy_src_pkg::cs_aes_halt       | req_rsp | req   |       1 | Coordinate activity between CSRNG's AES and Entropy Source's SHA3. The idea is that Entropy Source requests CSRNG's AES to halt and waits for CSRNG to acknowledge before it starts its SHA3. While SHA3 runs, Entropy Source keeps the request high. CSRNG may not drop the acknowledge before Entropy Source drops the request. |
+| entropy_src_rng            | entropy_src_pkg::entropy_src_rng   | req_rsp | req   |       1 |                                                                                                                                                                                                                                                                                                                                   |
+| entropy_src_xht            | entropy_src_pkg::entropy_src_xht   | req_rsp | req   |       1 |                                                                                                                                                                                                                                                                                                                                   |
+| otp_en_entropy_src_fw_read | prim_mubi_pkg::mubi8               | uni     | rcv   |       1 |                                                                                                                                                                                                                                                                                                                                   |
+| otp_en_entropy_src_fw_over | prim_mubi_pkg::mubi8               | uni     | rcv   |       1 |                                                                                                                                                                                                                                                                                                                                   |
+| rng_fips                   | logic                              | uni     | req   |       1 |                                                                                                                                                                                                                                                                                                                                   |
+| tl                         | tlul_pkg::tl                       | req_rsp | rsp   |       1 |                                                                                                                                                                                                                                                                                                                                   |
 
 ## Interrupts
 
diff --git a/hw/ip/entropy_src/doc/programmers_guide.md b/hw/ip/entropy_src/doc/programmers_guide.md
index ccc4397f56bb1..3c7e4740e9bba 100644
--- a/hw/ip/entropy_src/doc/programmers_guide.md
+++ b/hw/ip/entropy_src/doc/programmers_guide.md
@@ -61,10 +61,6 @@ Any entropy bits arriving after the observe FIFO is full are being discarded.
 Firmware has to read out the entire observe FIFO to restart entropy collection.
 Only entropy bits inserted by firmware by writing the [`FW_OV_WR_DATA`](registers.md#fw_ov_wr_data) register may eventually reach the block hardware interface.
 
-The `cs_aes_halt` interface that should halt CSRNG's AES while Entropy Source's SHA3 is active (to prevent power peaks) does not work when firmware inserts entropy.
-In this case, SHA3 activity is controlled by software.
-Thus, if power peaks are a concern, software must ensure that SHA3 is not active too frequently or not together with CSRNG's AES.
-
 If firmware does not want to use hardware conditioning for the inserted entropy bits, it has to do one of the two following points:
 1. Set the `FIPS_ENABLE` field in the [`CONF`](registers.md#conf) register to `kMultiBitBool4False`.
 In this case, the entropy is routed to the hardware endpoints.
diff --git a/hw/ip/entropy_src/dv/env/entropy_src_env.sv b/hw/ip/entropy_src/dv/env/entropy_src_env.sv
index dd88c7798a534..3166ff21f4747 100644
--- a/hw/ip/entropy_src/dv/env/entropy_src_env.sv
+++ b/hw/ip/entropy_src/dv/env/entropy_src_env.sv
@@ -40,7 +40,7 @@ class entropy_src_env extends cip_base_env #(
     // on a test by test basis.
     cfg.m_rng_agent_cfg.zero_delays = 0;
     cfg.m_rng_agent_cfg.host_delay_min = 1;
-    cfg.m_rng_agent_cfg.host_delay_max = 12;
+    cfg.m_rng_agent_cfg.host_delay_max = cfg.rng_max_delay;
     cfg.m_rng_agent_cfg.ignore_push_host_backpressure = cfg.rng_ignores_backpressure;
 
     m_csrng_agent = push_pull_agent#(.HostDataWidth(entropy_src_pkg::FIPS_CSRNG_BUS_WIDTH))::
@@ -58,9 +58,10 @@ class entropy_src_env extends cip_base_env #(
     cfg.m_aes_halt_agent_cfg.agent_type          = push_pull_agent_pkg::PullAgent;
     cfg.m_aes_halt_agent_cfg.if_mode             = dv_utils_pkg::Device;
     cfg.m_aes_halt_agent_cfg.pull_handshake_type = push_pull_agent_pkg::FourPhase;
-    // When CSRNG has just started operating its AES, it may take up to 35 cycles to acknowledge the
+    // When CSRNG has just started operating its AES, it may take up to 48 cycles to acknowledge the
     // request.
-    cfg.m_aes_halt_agent_cfg.device_delay_max = 35;
+    cfg.m_aes_halt_agent_cfg.zero_delays = 0;
+    cfg.m_aes_halt_agent_cfg.device_delay_max = 48;
     // CSRNG drops its ack in the cycle after entropy_src has dropped its req.
     cfg.m_aes_halt_agent_cfg.ack_lo_delay_max = 1;
 
diff --git a/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv b/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv
index 8ea14f837638e..c1aa36156d265 100644
--- a/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv
+++ b/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv
@@ -115,6 +115,9 @@ class entropy_src_env_cfg extends cip_base_env_cfg #(.RAL_T(entropy_src_reg_bloc
   // alert within alert_max_delay clock cycles.
   int      alert_max_delay;
 
+  // host_delay_max value for the RNG agent. This can be overwritten using a plusarg.
+  int rng_max_delay = 12;
+
   // Whether to keep the default response on the XHT interface at all time.
   bit xht_only_default_rsp = 1;
 
diff --git a/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_rng_vseq.sv b/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_rng_vseq.sv
index d5049447ca72e..a16590edda636 100644
--- a/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_rng_vseq.sv
+++ b/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_rng_vseq.sv
@@ -44,7 +44,7 @@ class entropy_src_rng_vseq extends entropy_src_base_vseq;
   bit interrupt_handler_active = 0;
 
   // List of states to specfically hit for main_sm transition coverage
-  localparam int NumRareMainFsmStates = 12;
+  localparam int NumRareMainFsmStates = 11;
 
   entropy_src_main_sm_pkg::state_e [NumRareMainFsmStates - 1:0] rare_fsm_states = {
      entropy_src_main_sm_pkg::StartupPass1,
@@ -55,7 +55,6 @@ class entropy_src_rng_vseq extends entropy_src_base_vseq;
      entropy_src_main_sm_pkg::ContHTStart,
      entropy_src_main_sm_pkg::FWInsertStart,
      entropy_src_main_sm_pkg::Sha3MsgDone,
-     entropy_src_main_sm_pkg::Sha3Prep,
      entropy_src_main_sm_pkg::Sha3Process,
      entropy_src_main_sm_pkg::Sha3Valid,
      entropy_src_main_sm_pkg::AlertState
diff --git a/hw/ip/entropy_src/rtl/entropy_src_core.sv b/hw/ip/entropy_src/rtl/entropy_src_core.sv
index acc348ae02703..74d5c4749381e 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_core.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_core.sv
@@ -408,8 +408,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic                         sha3_start_raw;
   logic                         sha3_start;
   logic                         sha3_process;
-  logic                         sha3_msg_end;
-  logic                         sha3_msg_rdy_mask;
   logic                         sha3_block_processed;
   prim_mubi_pkg::mubi4_t        sha3_done;
   prim_mubi_pkg::mubi4_t        sha3_absorbed;
@@ -417,7 +415,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic [2:0]                   sha3_fsm;
   logic [32:0]                  sha3_err;
   logic                         cs_aes_halt_req;
-  logic                         sha3_msg_rdy;
   logic [WINDOW_CNTR_WIDTH-1:0] window_cntr;
 
   logic [sha3_pkg::StateW-1:0] sha3_state[Sha3Share];
@@ -483,7 +480,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic        cs_aes_halt_q, cs_aes_halt_d;
   logic [63:0] es_rdata_capt_q, es_rdata_capt_d;
   logic        es_rdata_capt_vld_q, es_rdata_capt_vld_d;
-  logic        sha3_msg_rdy_mask_q, sha3_msg_rdy_mask_d;
   mubi4_t      mubi_mod_en_dly_d, mubi_mod_en_dly_q;
 
 
@@ -500,7 +496,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
       es_rdata_capt_q        <= '0;
       es_rdata_capt_vld_q    <= '0;
       fw_ov_sha3_start_pfe_q <= '0;
-      sha3_msg_rdy_mask_q    <= '0;
       mubi_mod_en_dly_q      <= prim_mubi_pkg::MuBi4False;
       sha3_flush_q           <= '0;
       sha3_start_mask_q      <= '0;
@@ -514,7 +509,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
       es_rdata_capt_q        <= es_rdata_capt_d;
       es_rdata_capt_vld_q    <= es_rdata_capt_vld_d;
       fw_ov_sha3_start_pfe_q <= fw_ov_sha3_start_pfe;
-      sha3_msg_rdy_mask_q    <= sha3_msg_rdy_mask_d;
       sha3_flush_q           <= sha3_flush_d;
       sha3_start_mask_q      <= sha3_start_mask_d;
       mubi_mod_en_dly_q      <= mubi_mod_en_dly_d;
@@ -1137,7 +1131,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
   assign health_test_window = es_bypass_mode ? health_test_bypass_window : health_test_fips_window;
   // Multiply the health test window by four if we are using the single lane mode.
   // In single lane mode 4 times as many symbols are tested for the same amount of entropy.
-  assign health_test_window_scaled = rng_bit_en ? health_test_window << 2 :
+  assign health_test_window_scaled = rng_bit_en ? {health_test_window, 2'b0} :
                                                   {2'b0, health_test_window};
 
   // Window sizes other than 384 bits (the seed length) are currently not tested nor supported in
@@ -2552,31 +2546,19 @@ module entropy_src_core import entropy_src_pkg::*; #(
   // internally by the padding logic whenever 832 bits (= the rate or block size of SHA3-384) have
   // been received.
   //
-  // Note on backpressure from the SHA block:
-  // If we use the full sha3_msgfifo_ready signal, we create a combinational logic
-  // loop.  However, the SHA3 seems to have a hiccup by which it some times
-  // asserts ready even though it is processing data, so we mask our push
-  // signal with our (flop-based) sha3_msg_rdy_mask
-  assign pfifo_cond_push  = pfifo_precon_not_empty && !es_bypass_mode && sha3_msg_rdy_mask;
+  // Note on backpressure handling from the SHA3 engine:
+  // To avoid inferring a combo loop, the msg_valid_i input (pfifo_cond_push signal) must not
+  // depend on the msg_ready_o output (sha3_msgfifo_ready). However, we can always push into the
+  // SHA3 engine as long as the precon FIFO contains valid data. The ready output is just used to
+  // determine when to pop from the precon FIFO.
 
+  assign pfifo_cond_push  = pfifo_precon_not_empty && !es_bypass_mode;
   assign pfifo_cond_wdata = pfifo_precon_rdata;
 
   assign msg_data[0] = pfifo_cond_wdata;
 
-  // The SHA3 block cannot take messages except between the
-  // start and cs_aes_req pulses
-  assign sha3_msg_end        = cs_aes_halt_req;
-
-  assign sha3_msg_rdy_mask_d = sha3_start ? 1'b1 :
-                               sha3_msg_end ? 1'b0 :
-                               sha3_msg_rdy_mask_q;
-
-  assign sha3_msg_rdy_mask = sha3_msg_rdy_mask_q & ~sha3_msg_end &
-                             ~cs_aes_halt_req;
-
   assign pfifo_cond_rdata = sha3_state[0][SeedLen-1:0];
   assign pfifo_cond_not_empty = sha3_state_vld;
-  assign sha3_msgfifo_ready = sha3_msg_rdy & sha3_msg_rdy_mask;
 
   // SHA3 hashing engine
   sha3 #(
@@ -2589,7 +2571,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .msg_valid_i (pfifo_cond_push),
     .msg_data_i  (msg_data),
     .msg_strb_i  ({8{pfifo_cond_push}}),
-    .msg_ready_o (sha3_msg_rdy),
+    .msg_ready_o (sha3_msgfifo_ready),
 
     // Entropy interface - not using
     .rand_valid_i    (1'b0),
@@ -2625,6 +2607,10 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .state_valid_o (sha3_state_vld),
     .state_o       (sha3_state),
 
+    // REQ/ACK interface to avoid power spikes
+    .run_req_o(cs_aes_halt_req),
+    .run_ack_i(cs_aes_halt_i.cs_aes_halt_ack),
+
     .error_o (sha3_err),
     .sparse_fsm_error_o (sha3_state_error),
     .count_error_o  (sha3_count_error),
@@ -2705,7 +2691,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .sha3_start_o         (sha3_start_raw),
     .sha3_process_o       (sha3_process),
     .sha3_done_o          (sha3_done),
-    .cs_aes_halt_req_o    (cs_aes_halt_req),
     .cs_aes_halt_ack_i    (cs_aes_halt_i.cs_aes_halt_ack),
     .local_escalate_i     (es_cntr_err_sum),
     .main_sm_alert_o      (es_main_sm_alert),
@@ -2924,72 +2909,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
   assign unused_fw_ov_rd_data = (|reg2hw.fw_ov_rd_data.q);
   assign unused_sfifo_esrng_not_full = (|sfifo_esrng_not_full);
 
-  //--------------------------------------------
-  // Assertions
-  //--------------------------------------------
-
-`ifdef INC_ASSERT
-  // entropy_src is known to activate Keccak without AES Halt handshakes with CSRNG (#17941).
-  // This code ensures that this does not happen too often (i.e., at most `KAWAH_THRESHOLD` out of
-  // `KAWAH_WINDOW_SIZE` consecutive clock cycles) outside *Firmware Override - Extract & Insert*
-  // mode.  When firmware inserts entropy, it is essentially in control of the SHA3 core
-  // and the current HW implementation cannot make guarantees around AES Halt and Keccak activity.
-  //
-  // When issue #17941 gets resolved and there are assertions (or equivalent checks) in place to
-  // ensure that Keccak is not activated without AES Halt handshakes, this code should be removed.
-
-  // Track activity of Keccak.
-  logic keccak_active;
-  assign keccak_active = u_sha3.u_keccak.keccak_st != sha3_pkg::KeccakStIdle;
-  `ASSERT_KNOWN(KeccakActiveKnown_A, keccak_active)
-
-  // Track state of AES Halt req/ack with CSRNG.
-  logic cs_aes_halt_active;
-  assign cs_aes_halt_active = cs_aes_halt_o.cs_aes_halt_req && cs_aes_halt_i.cs_aes_halt_ack;
-  `ASSERT_KNOWN(CsAesHaltActiveKnown_A, cs_aes_halt_active)
-
-  // Track when Keccak is active without AES Halt ('KAWAH') outside FW entropy insertion mode.
-  localparam int unsigned KAWAH_WINDOW_SIZE = 512;
-  logic [KAWAH_WINDOW_SIZE-1:0] kawah_window_d, kawah_window_q;
-  assign kawah_window_d[0] = keccak_active & ~cs_aes_halt_active & ~fw_ov_mode_entropy_insert;
-  assign kawah_window_d[KAWAH_WINDOW_SIZE-1:1] = kawah_window_q[KAWAH_WINDOW_SIZE-2:0];
-
-  // Count how many cycles Keccak was active without AES Halt in the current window.
-  localparam int unsigned KAWAH_COUNTER_SIZE = $clog2(KAWAH_WINDOW_SIZE);
-  logic [KAWAH_COUNTER_SIZE-1:0] kawah_counter_d, kawah_counter_q;
-  always_comb begin
-    kawah_counter_d = kawah_counter_q;
-    // Increment counter if Keccak is active without AES Halt in the current cycle.
-    if (kawah_window_d[0]) kawah_counter_d += 1;
-    // Decrement counter if Keccak was active without AES Halt in the cycle that falls out of the
-    // sliding window in this cycle.
-    if (kawah_window_q[KAWAH_WINDOW_SIZE-1]) begin
-      // If the counter would underflow, a testbench error has happened (only relevant if reset is
-      // deasserted).
-      `ASSERT_I(KawahCounterNoUnderflow_A, rst_ni !== 1'b1 || kawah_counter_d > 0)
-      kawah_counter_d -= 1;
-    end
-  end
-  // Ensure counter does not overflow.
-  `ASSERT(KawahCounterNoOverflow_A, kawah_counter_d < KAWAH_WINDOW_SIZE - 1)
-
-  // Assert that in the last KAWAH_WINDOW_SIZE clock cycles, Keccak was active without AES Halt for
-  // at most KAWAH_THRESHOLD clock cycles.
-  localparam int unsigned KAWAH_THRESHOLD = 24;
-  `ASSERT(KeccakNotTooActiveWithoutAesHalt_A, kawah_counter_q <= KAWAH_THRESHOLD)
-  `ASSERT_INIT(KawahParametersLegal_A, KAWAH_THRESHOLD < KAWAH_WINDOW_SIZE)
-
-  always_ff @(posedge clk_i, negedge rst_ni) begin
-    if (!rst_ni) begin
-      kawah_counter_q <= '0;
-      kawah_window_q  <= '0;
-    end else begin
-      kawah_counter_q <= kawah_counter_d;
-      kawah_window_q  <= kawah_window_d;
-    end
-  end
-`endif
-
   //--------------------------------------------
   // Assertions
   //--------------------------------------------
diff --git a/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv b/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv
index 7544d8d01441f..52d0d9f5bc93d 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv
@@ -29,7 +29,6 @@ module entropy_src_main_sm
   output logic                  sha3_start_o,
   output logic                  sha3_process_o,
   output prim_mubi_pkg::mubi4_t sha3_done_o,
-  output logic                  cs_aes_halt_req_o,
   input logic                   cs_aes_halt_ack_i,
   input logic                   local_escalate_i,
   output logic                  main_sm_alert_o,
@@ -54,7 +53,6 @@ module entropy_src_main_sm
     sha3_start_o = 1'b0;
     sha3_process_o = 1'b0;
     sha3_done_o = prim_mubi_pkg::MuBi4False;
-    cs_aes_halt_req_o = 1'b0;
     main_sm_alert_o = 1'b0;
     main_sm_idle_o = 1'b0;
     main_sm_err_o = 1'b0;
@@ -162,7 +160,7 @@ module entropy_src_main_sm
             end else begin
               // We've now passed two consecutive test windows of the configured window length.
               // Next, we're going to compress the collected entropy to produce a single seed.
-              state_d = Sha3Prep;
+              state_d = Sha3Process;
               rst_alert_cntr_o = 1'b1;
             end
           end
@@ -212,7 +210,7 @@ module entropy_src_main_sm
               state_d = AlertState;
             end else if (!ht_fail_pulse_i) begin
               // Move forward and get the conditioner ready to finish the absorption process.
-              state_d = Sha3Prep;
+              state_d = Sha3Process;
               rst_alert_cntr_o = 1'b1;
             end
           end
@@ -229,24 +227,15 @@ module entropy_src_main_sm
         if (!enable_i) begin
           state_d = Idle;
         end else if (!fw_ov_sha3_start_i) begin
-          state_d = Sha3Prep;
-        end
-      end
-      Sha3Prep: begin
-        // for normal or halt cases, always prevent a power spike
-        cs_aes_halt_req_o = 1'b1;
-        if (cs_aes_halt_ack_i) begin
           state_d = Sha3Process;
         end
       end
       Sha3Process: begin
         // Trigger the final absorption operation of the SHA3 engine.
-        cs_aes_halt_req_o = 1'b1;
         sha3_process_o = 1'b1;
         state_d = Sha3Valid;
       end
       Sha3Valid: begin
-        cs_aes_halt_req_o = 1'b1;
         if (sha3_state_vld_i) begin
           state_d = Sha3Done;
         end
diff --git a/hw/ip/entropy_src/rtl/entropy_src_main_sm_pkg.sv b/hw/ip/entropy_src/rtl/entropy_src_main_sm_pkg.sv
index 6b881619c6860..03dbded89edd4 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_main_sm_pkg.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_main_sm_pkg.sv
@@ -6,53 +6,50 @@
 
 package entropy_src_main_sm_pkg;
 
-// Encoding generated with:
-// $ ./util/design/sparse-fsm-encode.py -d 3 -m 21 -n 9 \
-//      -s 2359261201 --language=sv
-//
-// Hamming distance histogram:
-//
-//  0: --
-//  1: --
-//  2: --
-//  3: |||||||||||| (19.05%)
-//  4: |||||||||||||||||||| (30.48%)
-//  5: ||||||||||||||||| (26.19%)
-//  6: |||||||||| (15.71%)
-//  7: ||| (5.71%)
-//  8: | (2.38%)
-//  9:  (0.48%)
-//
-// Minimum Hamming distance: 3
-// Maximum Hamming distance: 9
-// Minimum Hamming weight: 1
-// Maximum Hamming weight: 8
-//
-
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 3 -m 20 -n 9 \
+  //     -s 2359261201 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: |||||||||||| (18.42%)
+  //  4: |||||||||||||||||||| (29.47%)
+  //  5: |||||||||||||||||| (26.84%)
+  //  6: ||||||||||| (16.32%)
+  //  7: |||| (6.84%)
+  //  8: | (2.11%)
+  //  9: --
+  //
+  // Minimum Hamming distance: 3
+  // Maximum Hamming distance: 8
+  // Minimum Hamming weight: 1
+  // Maximum Hamming weight: 8
+  //
   localparam int StateWidth = 9;
-
   typedef enum logic [StateWidth-1:0] {
-    Idle              = 9'b011110101, // idle
-    BootHTRunning     = 9'b111010010, // boot mode, wait for health test done pulse
-    BootPostHTChk     = 9'b101101110, // boot mode, wait for post health test packer not empty state
-    BootPhaseDone     = 9'b010001110, // boot mode, stay here until master enable is off
-    StartupHTStart    = 9'b000101100, // startup mode, pulse the sha3 start input
-    StartupPhase1     = 9'b100000001, // startup mode, look for first test pass/fail
-    StartupPass1      = 9'b110100101, // startup mode, look for first test pass/fail, done if pass
-    StartupFail1      = 9'b000010111, // startup mode, look for second fail, alert if fail
-    ContHTStart       = 9'b001000000, // continuous test mode, pulse the sha3 start input
-    ContHTRunning     = 9'b110100010, // continuous test mode, wait for health test done pulse
-    FWInsertStart     = 9'b011000011, // fw ov mode, start the sha3 block
-    FWInsertMsg       = 9'b001011001, // fw ov mode, insert fw message into sha3 block
-    Sha3MsgDone       = 9'b100001111, // sha3 mode, all input messages added, ready to process
-    Sha3Prep          = 9'b011111000, // sha3 mode, request csrng arb to reduce power
-    Sha3Process       = 9'b010111111, // sha3 mode, pulse the sha3 process input
-    Sha3Valid         = 9'b101110001, // sha3 mode, wait for sha3 valid indication
-    Sha3Done          = 9'b110011000, // sha3 mode, capture sha3 result, pulse done input
-    Sha3Quiesce       = 9'b111001101, // sha3 mode, goto alert state or continuous check mode
-    AlertState        = 9'b111111011, // if some alert condition occurs, pulse an alert indication
-    AlertHang         = 9'b101011100, // after pulsing alert signal, hang here until sw handles
-    Error             = 9'b100111101  // illegal state reached and hang
+    Idle           = 9'b011110101, // idle
+    BootHTRunning  = 9'b111010010, // boot mode, wait for health test done pulse
+    BootPostHTChk  = 9'b101101110, // boot mode, wait for post health test packer not empty state
+    BootPhaseDone  = 9'b010001110, // boot mode, stay here until master enable is off
+    StartupHTStart = 9'b000101100, // startup mode, pulse the sha3 start input
+    StartupPhase1  = 9'b100000001, // startup mode, look for first test pass/fail
+    StartupPass1   = 9'b110100101, // startup mode, look for first test pass/fail, done if pass
+    StartupFail1   = 9'b000010111, // startup mode, look for second fail, alert if fail
+    ContHTStart    = 9'b001000000, // continuous test mode, pulse the sha3 start input
+    ContHTRunning  = 9'b110100010, // continuous test mode, wait for health test done pulse
+    FWInsertStart  = 9'b011000011, // fw ov mode, start the sha3 block
+    FWInsertMsg    = 9'b001011001, // fw ov mode, insert fw message into sha3 block
+    Sha3MsgDone    = 9'b100001111, // sha3 mode, all input messages added, ready to process
+    Sha3Process    = 9'b011111000, // sha3 mode, pulse the sha3 process input
+    Sha3Valid      = 9'b010111111, // sha3 mode, wait for sha3 valid indication
+    Sha3Done       = 9'b110011000, // sha3 mode, capture sha3 result, pulse done input
+    Sha3Quiesce    = 9'b100111001, // sha3 mode, goto alert state or continuous check mode
+    AlertState     = 9'b111001101, // if some alert condition occurs, pulse an alert indication
+    AlertHang      = 9'b111111011, // after pulsing alert signal, hang here until sw handles
+    Error          = 9'b001110011  // illegal state reached and hang
   } state_e;
 
 endpackage
diff --git a/hw/ip/kmac/rtl/kmac.sv b/hw/ip/kmac/rtl/kmac.sv
index 4bd0d06556baf..17918c4b28319 100644
--- a/hw/ip/kmac/rtl/kmac.sv
+++ b/hw/ip/kmac/rtl/kmac.sv
@@ -966,6 +966,10 @@ module kmac
     .state_valid_o (state_valid),
     .state_o       (state), // [Share]
 
+    // REQ/ACK interface to avoid power spikes
+    .run_req_o (     ), // Not used
+    .run_ack_i (1'b 1), // The SHA3 core is always allowed to process.
+
     .error_o                    (sha3_err),
     .sparse_fsm_error_o         (sha3_state_error),
     .count_error_o              (sha3_count_error),
diff --git a/hw/ip/kmac/rtl/kmac_reduced.sv b/hw/ip/kmac/rtl/kmac_reduced.sv
index 874051a3c7ca1..52f899fb697b8 100644
--- a/hw/ip/kmac/rtl/kmac_reduced.sv
+++ b/hw/ip/kmac/rtl/kmac_reduced.sv
@@ -237,6 +237,10 @@ module kmac_reduced
     .state_valid_o(state_valid_o),
     .state_o      (state_o),
 
+    // REQ/ACK interface to avoid power spikes
+    .run_req_o(),     // Not used
+    .run_ack_i(1'b1), // The SHA3 core is always allowed to process.
+
     // LC escalation
     .lc_escalate_en_i(lc_escalate_en[0]),
 
diff --git a/hw/ip/kmac/rtl/sha3.sv b/hw/ip/kmac/rtl/sha3.sv
index d744a2a7a36d4..070a61a0c9d64 100644
--- a/hw/ip/kmac/rtl/sha3.sv
+++ b/hw/ip/kmac/rtl/sha3.sv
@@ -66,6 +66,12 @@ module sha3
   output logic              state_valid_o,
   output logic [StateW-1:0] state_o [Share],
 
+  // REQ/ACK interface for the Keccak core. This can be used to delay the
+  // processing e.g. to avoid power spikes at the chip level due to too many
+  // blocks being active simultaneously.
+  output logic run_req_o,
+  input        run_ack_i,
+
   // Life cycle
   input  lc_ctrl_pkg::lc_tx_t lc_escalate_en_i,
 
@@ -155,9 +161,34 @@ module sha3
   // operation after absorbing is completed when output length is longer than
   // the block size.
   logic keccak_run, sha3pad_keccak_run, sw_keccak_run;
+  logic keccak_run_req_d, keccak_run_req_q;
+  logic keccak_triggered_d, keccak_triggered_q;
   logic keccak_complete;
 
-  assign keccak_run = sha3pad_keccak_run | sw_keccak_run;
+  // Announce that we want to run the Keccak core and tell other blocks to go
+  // quiet. Keep holding the REQ until the Keccak core is done with the
+  // processing. The keccak_complete signal is received once the Keccak core
+  // is back in the Idle state and again susceptible to keccak_run.
+  assign run_req_o = keccak_run_req_d;
+  assign keccak_run_req_d =
+      sha3pad_keccak_run || sw_keccak_run ? 1'b 1 :
+      keccak_complete                     ? 1'b 0 : keccak_run_req_q;
+
+  // Trigger the Keccak engine with a single pulse upon receiving the ACK.
+  assign keccak_run = run_req_o & run_ack_i & ~keccak_triggered_q;
+  assign keccak_triggered_d =
+      keccak_run      ? 1'b 1 :
+      keccak_complete ? 1'b 0 : keccak_triggered_q;
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      keccak_run_req_q <= 1'b 0;
+      keccak_triggered_q <= 1'b 0;
+    end else begin
+      keccak_run_req_q <= keccak_run_req_d;
+      keccak_triggered_q <= keccak_triggered_d;
+    end
+  end
 
   // Absorb pulse output : used to generate interrupts
   // Latch absorbed signal as kmac_keymgr asserts `CmdDone` when it sees
@@ -464,6 +495,15 @@ module sha3
   // Assertions //
   ////////////////
 
+  // The Keccak core can only be active when the run REQ is ACKed.
+  `ASSERT(KeccakIdleWhenNoRunHs_A,
+      u_keccak.keccak_st inside {KeccakStActive,
+                                 KeccakStPhase1,
+                                 KeccakStPhase2Cycle1,
+                                 KeccakStPhase2Cycle2,
+                                 KeccakStPhase2Cycle3} |->
+      run_req_o && run_ack_i)
+
   // Unknown check for case statement
   `ASSERT(MuxSelKnown_A, mux_sel inside {MuxGuard, MuxRelease})
   `ASSERT(FsmKnown_A, st inside {StIdle_sparse, StAbsorb_sparse, StSqueeze_sparse,
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 3243c6cb46d1e..ab7bf5f6a50b3 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -6788,10 +6788,6 @@
             The idea is that Entropy Source requests CSRNG's AES to halt and waits for CSRNG to acknowledge before it starts its SHA3.
             While SHA3 runs, Entropy Source keeps the request high.
             CSRNG may not drop the acknowledge before Entropy Source drops the request.
-
-            Current limitations:
-            1. During startup and in Firmware Override - Extract & Insert mode, Entropy Source makes no AES Halt requests but still activates its SHA3 engine.
-            2. Outside Firmware Override - Extract & Insert mode, Entropy Source may activate its SHA3 engine without requesting AES Halt, but no more than for 24 Keccak rounds (24 clock cycles) every 512 clock cycles.
             '''
           struct: cs_aes_halt
           package: entropy_src_pkg
@@ -19385,10 +19381,6 @@
           The idea is that Entropy Source requests CSRNG's AES to halt and waits for CSRNG to acknowledge before it starts its SHA3.
           While SHA3 runs, Entropy Source keeps the request high.
           CSRNG may not drop the acknowledge before Entropy Source drops the request.
-
-          Current limitations:
-          1. During startup and in Firmware Override - Extract & Insert mode, Entropy Source makes no AES Halt requests but still activates its SHA3 engine.
-          2. Outside Firmware Override - Extract & Insert mode, Entropy Source may activate its SHA3 engine without requesting AES Halt, but no more than for 24 Keccak rounds (24 clock cycles) every 512 clock cycles.
           '''
         struct: cs_aes_halt
         package: entropy_src_pkg
diff --git a/sw/device/lib/dif/dif_entropy_src.h b/sw/device/lib/dif/dif_entropy_src.h
index fe80f821ac784..801db40847598 100644
--- a/sw/device/lib/dif/dif_entropy_src.h
+++ b/sw/device/lib/dif/dif_entropy_src.h
@@ -66,14 +66,13 @@ typedef enum dif_entropy_src_main_fsm {
   kDifEntropySrcMainFsmStateFWInsertStart = 0x0c3,
   kDifEntropySrcMainFsmStateFWInsertMsg = 0x059,
   kDifEntropySrcMainFsmStateSha3MsgDone = 0x10f,
-  kDifEntropySrcMainFsmStateSha3Prep = 0x0f8,
-  kDifEntropySrcMainFsmStateSha3Process = 0x0bf,
-  kDifEntropySrcMainFsmStateSha3Valid = 0x171,
+  kDifEntropySrcMainFsmStateSha3Process = 0x0f8,
+  kDifEntropySrcMainFsmStateSha3Valid = 0x0bf,
   kDifEntropySrcMainFsmStateSha3Done = 0x198,
-  kDifEntropySrcMainFsmStateSha3Quiesce = 0x1cd,
-  kDifEntropySrcMainFsmStateAlertState = 0x1fb,
-  kDifEntropySrcMainFsmStateAlertHang = 0x15c,
-  kDifEntropySrcMainFsmStateError = 0x13d
+  kDifEntropySrcMainFsmStateSha3Quiesce = 0x139,
+  kDifEntropySrcMainFsmStateAlertState = 0x1cd,
+  kDifEntropySrcMainFsmStateAlertHang = 0x1fb,
+  kDifEntropySrcMainFsmStateError = 0x73
 } dif_entropy_src_main_fsm_t;
 
 /**

PATCH_EOF
