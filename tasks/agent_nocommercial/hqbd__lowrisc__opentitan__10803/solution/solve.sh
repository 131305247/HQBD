#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/entropy_src/data/entropy_src.hjson b/hw/ip/entropy_src/data/entropy_src.hjson
index d9e0cbcaab275..7d58b2151f3ac 100644
--- a/hw/ip/entropy_src/data/entropy_src.hjson
+++ b/hw/ip/entropy_src/data/entropy_src.hjson
@@ -244,8 +244,13 @@
           name: "THRESHOLD_SCOPE",
           mubi: true,
           desc: '''
-                Setting this field to kMuBi4True will enable threshold scope mode.
-                TODO(#9759): add more description.
+                This field controls the scope (either by-line or by-sum) of the health checks.
+                If set to kMuBi4True, the Adaptive Proportion and Markov Tests will accumulate all
+                RNG input lines into a single score, and thresholds will be applied to the sum all
+                the entropy input lines.  If set to kMuBi4False, the RNG input lines are all scored
+                individually.  A statistical deviation in any one input line, be it due to
+                coincidence or failure, will force rejection of the sample, and count toward the
+                total alert count.
                 '''
           resval: false
         },
diff --git a/hw/ip/entropy_src/doc/_index.md b/hw/ip/entropy_src/doc/_index.md
index 48f411eeef00f..0a1ebbd227680 100644
--- a/hw/ip/entropy_src/doc/_index.md
+++ b/hw/ip/entropy_src/doc/_index.md
@@ -298,9 +298,16 @@ This NIST test is intended to signal a catastrophic failure with the PTRNG noise
 {{< /wavejson >}}
 
 ### Adaptive Proportion Test
+This NIST-defined test is intended to detect statistical bias in the raw entropy data.
+The test counts the number of 1's in a given sample, and applies thresholds to reject samples which deviate too far from the ideal mean of 50%.
+
+Depending on the value of the {{< regref "CONF.THRESHOLD_SCOPE" >}} field, the thresholds can either be applied collectively to the all RNG inputs, or the thresholds can be applied on a line-by-line basis.
+Setting {{< regref "CONF.THRESHOLD_SCOPE" >}} to `kMuBi4True` will apply the thresholds to the aggregated RNG stream.
+This can be useful for lowering the likelihood of coincidental test failures (higher &alpha;).
+Meanwhile, setting {{< regref "CONF.THRESHOLD_SCOPE" >}} to `kMuBi4False` will apply thresholds on a line-by-line basis which allows the ENTROPY_SRC to detect single line failures.
+
 The following waveform shows how a sampling of a data pattern will be tested by the Adaptive Proportion test.
-Operating on all four bit streams, this test will count how many ones are present in the full sample period.
-This NIST test is intended to find bias when either too many or too few ones are present.
+In this example, the sum is taken over all RNG lines (i.e., {{< regref "CONF.THRESHOLD_SCOPE" >}} is True).
 
 {{< wavejson >}}
 {signal: [
@@ -311,7 +318,7 @@ This NIST test is intended to find bias when either too many or too few ones are
    {name: 'rng_bus[1]'     , wave: '101.0.10..1...01'},
    {name: 'rng_bus[0]'     , wave: '10.10..1...0101.'},
    ],
-   {name: 'column_cnt (hex)'   , wave: '3333333333333333',data: ['3','2','2','2','1','1','1','1','2','3', '4', '3', '3', '2', '2','3']},
+   {name: 'Column-wise sum'   , wave: '3333333333333333',data: ['3','2','2','2','1','1','1','1','2','3', '4', '3', '3', '2', '2','3']},
    {name: 'test_cnt_q (hex)'   , wave: '4444444444444444',data: ['0','3','5','7','9','a','b','c','d','f','12','16','19','1c','1e','20']},
    {name: 'window_cnt_q (hex)' , wave: '5555555555555555',data: ['0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f']},
 ], head:{
@@ -351,8 +358,20 @@ This test is intended to find bias with a symbol or symbols.
 
 ### Markov Test
 The following waveform shows how a sampling of a data pattern will be tested by the Markov test.
-Operating on all four bit streams, this test will identify pairs of transitions in time per bit stream.
-Specifically, only pairs of `0b01` and `0b10` will be counted.
+
+The test aims to detect either:
+
+1. Oversampling of AST/RNG outputs leading to "clustered" input values that eventually change, but often are just repeats of the previous sample.
+For example the string: "00111111000011000111000111000001111" has roughly equal numbers of 1's and 0's, but no good entropy source should generate such strings, because each bit is likely just a repeat of the previous one.
+
+2. Wild oscillations of the RNG, in a distinctly non-random way.
+For instance the string: "010101010101010101" has almost zero entropy, even though the number of 1's and 0's appears unbiased.
+
+The test counts the number of changes in the a fixed number of RNG samples, and comparing the number of "01"/"10" pairs to the number of "00"/"11" pairs.
+On average, the number of switching (e.g., "01") vs. non-switching (e.g., "00") pairs should be 50% of the total, with a variance proportional to the sample size.
+
+Like the Adaptive Proportion test, the Markov Test can be computed either cumulatively (summing the results over all RNG lines) or on a per-line basis.
+In this example, the RNG lines are scored individually (i.e., {{< regref "CONF.THRESHOLD_SCOPE" >}} is False).
 
 {{< wavejson >}}
 {signal: [
diff --git a/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv b/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv
index 03b5e0b7613a2..f9260f765147a 100644
--- a/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv
+++ b/hw/ip/entropy_src/dv/env/entropy_src_env_cfg.sv
@@ -41,15 +41,34 @@ class entropy_src_env_cfg extends cip_base_env_cfg #(.RAL_T(entropy_src_reg_bloc
   // Knobs & Weights //
   /////////////////////
 
+  // Constraint knob for module_enable field
+  uint          module_enable_pct;
 
-  // Knobs & Weights
-  uint          module_enable_pct, fips_enable_pct, route_software_pct,
-                sw_regupd_pct, me_regwen_pct, fw_read_pct, fw_over_pct,
-                otp_en_es_fw_read_pct, otp_en_es_fw_over_pct,
-                type_bypass_pct, entropy_data_reg_enable_pct,
-                rng_bit_enable_pct, do_check_ht_diag_pct;
+  // Constraint knob for SW-accessible REGWEN-related fields
+  uint          me_regwen_pct, sw_regupd_pct;
 
-  // Health test knobs:
+  // Constraint knobs for Boolean fields in CONF register
+  // (RNG_BIT_SEL is always uniform)
+  uint          fips_enable_pct, entropy_data_reg_enable_pct, ht_threshold_scope_pct,
+                rng_bit_enable_pct;
+
+  // Constraint knobs for Boolean fields in ENTROPY_CONTROL register
+  uint          route_software_pct, type_bypass_pct;
+
+  // Constraint knobs for Boolean fields in FW_OV_CONTROL register
+  uint          fw_read_pct, fw_over_pct;
+
+  // Constraint knobs for OTP-driven inputs
+  uint          otp_en_es_fw_read_pct, otp_en_es_fw_over_pct;
+
+  // Behavioral constrint knob: dictates how often each sequence
+  // performs a seurvey of the health test diagnostics.
+  // (100% corresponds to a full diagnostic chack after every HT alert,
+  // If less than 100%, this full-diagnostic is skipped after some alerts)
+  uint          do_check_ht_diag_pct;
+
+  // Health test-related knobs
+  // Real constraints on sigma ranges (floating point value)
   real adaptp_sigma_max, adaptp_sigma_min;
   real markov_sigma_max, markov_sigma_min;
   real bucket_sigma_max, bucket_sigma_min;
@@ -58,12 +77,11 @@ class entropy_src_env_cfg extends cip_base_env_cfg #(.RAL_T(entropy_src_reg_bloc
   // Randomized fields //
   ///////////////////////
 
-  rand bit         sw_regupd, me_regwen;
-  rand bit [1:0]   rng_bit_sel;
+  rand bit                      sw_regupd, me_regwen;
+  rand bit [1:0]                rng_bit_sel;
 
   rand prim_mubi_pkg::mubi4_t   module_enable, fips_enable, route_software, type_bypass,
-                                entropy_data_reg_enable, rng_bit_enable;
-
+                                entropy_data_reg_enable, rng_bit_enable, ht_threshold_scope;
 
   rand int                      observe_fifo_thresh;
 
@@ -144,6 +162,10 @@ class entropy_src_env_cfg extends cip_base_env_cfg #(.RAL_T(entropy_src_reg_bloc
       prim_mubi_pkg::MuBi4True  :/ rng_bit_enable_pct,
       prim_mubi_pkg::MuBi4False :/ (100 - rng_bit_enable_pct)};}
 
+  constraint ht_threshold_scope_c {ht_threshold_scope dist {
+      prim_mubi_pkg::MuBi4True  :/ ht_threshold_scope_pct,
+      prim_mubi_pkg::MuBi4False :/ (100 - ht_threshold_scope_pct)};}
+
   // TODO: Is zero a valid value for this register?
   // What does the DUT do with a value of zero?
   constraint observe_fifo_thresh_c {observe_fifo_thresh dist {
diff --git a/hw/ip/entropy_src/dv/env/entropy_src_scoreboard.sv b/hw/ip/entropy_src/dv/env/entropy_src_scoreboard.sv
index 4d85cb0175ae2..7ffaf98f35b60 100644
--- a/hw/ip/entropy_src/dv/env/entropy_src_scoreboard.sv
+++ b/hw/ip/entropy_src/dv/env/entropy_src_scoreboard.sv
@@ -147,15 +147,20 @@ class entropy_src_scoreboard extends cip_base_scoreboard#(
     max_repcnt_symbol = (repcnt_symbol > max_repcnt_symbol) ? repcnt_symbol : max_repcnt_symbol;
   endfunction
 
-  // TODO: Revisit after resolution of #9759
-  function int calc_adaptp_test(queue_of_rng_val_t window);
+  function int calc_adaptp_test(queue_of_rng_val_t window, output int maxval, output int minval);
+    int test_cnt[RNG_BUS_WIDTH];
+    int minq[$], maxq[$];
     int result = '0;
     for (int i = 0; i < window.size(); i++) begin
       for (int j = 0; j < RNG_BUS_WIDTH; j++) begin
-         result += window[i][j];
+         test_cnt[j] += window[i][j];
       end
     end
-    return result;
+    maxq = test_cnt.max();
+    maxval = maxq[0];
+    minq = test_cnt.min();
+    minval = minq[0];
+    return test_cnt.sum();
   endfunction
 
   function int calc_bucket_test(queue_of_rng_val_t window);
@@ -382,18 +387,19 @@ class entropy_src_scoreboard extends cip_base_scoreboard#(
 
   endfunction
 
-  // TODO: Revisit after resolution of #9759
   function bit evaluate_adaptp_test(queue_of_rng_val_t window, bit fips_mode);
-    int value;
+    int value, minval, maxval;
     bit fail_hi, fail_lo;
+    bit total_scope;
+    total_scope = (ral.conf.threshold_scope.get_mirrored_value() == prim_mubi_pkg::MuBi4True);
 
-    value = calc_adaptp_test(window);
+    value = calc_adaptp_test(window, maxval, minval);
 
-    update_watermark("adaptp_lo", fips_mode, value);
-    update_watermark("adaptp_hi", fips_mode, value);
+    update_watermark("adaptp_lo", fips_mode, total_scope ? value : minval);
+    update_watermark("adaptp_hi", fips_mode, total_scope ? value : maxval);
 
-    fail_lo = check_threshold("adaptp_lo", fips_mode, value);
-    fail_hi = check_threshold("adaptp_hi", fips_mode, value);
+    fail_lo = check_threshold("adaptp_lo", fips_mode, total_scope ? value : minval);
+    fail_hi = check_threshold("adaptp_hi", fips_mode, total_scope ? value : maxval);
 
     return (fail_hi || fail_lo);
   endfunction
@@ -411,18 +417,19 @@ class entropy_src_scoreboard extends cip_base_scoreboard#(
     return fail;
   endfunction
 
-  // TODO: Revisit after resolution of #9759
   function bit evaluate_markov_test(queue_of_rng_val_t window, bit fips_mode);
     int value, minval, maxval;
     bit fail_hi, fail_lo;
+    bit total_scope;
+    total_scope = (ral.conf.threshold_scope.get_mirrored_value() == prim_mubi_pkg::MuBi4True);
 
     value = calc_markov_test(window, maxval, minval);
 
-    update_watermark("markov_lo", fips_mode, minval);
-    update_watermark("markov_hi", fips_mode, maxval);
+    update_watermark("markov_lo", fips_mode, total_scope ? value : minval);
+    update_watermark("markov_hi", fips_mode, total_scope ? value : maxval);
 
-    fail_lo = check_threshold("markov_lo", fips_mode, minval);
-    fail_hi = check_threshold("markov_hi", fips_mode, maxval);
+    fail_lo = check_threshold("markov_lo", fips_mode, total_scope ? value : minval);
+    fail_hi = check_threshold("markov_hi", fips_mode, total_scope ? value : maxval);
 
     return (fail_hi || fail_lo);
   endfunction
diff --git a/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_base_vseq.sv b/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_base_vseq.sv
index c8bc13fadc497..8e5539d4d864f 100644
--- a/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_base_vseq.sv
+++ b/hw/ip/entropy_src/dv/env/seq_lib/entropy_src_base_vseq.sv
@@ -121,6 +121,7 @@ class entropy_src_base_vseq extends cip_base_vseq #(
     ral.conf.entropy_data_reg_enable.set(cfg.entropy_data_reg_enable);
     ral.conf.rng_bit_enable.set(cfg.rng_bit_enable);
     ral.conf.rng_bit_sel.set(cfg.rng_bit_sel);
+    ral.conf.threshold_scope.set(cfg.ht_threshold_scope);
     csr_update(.csr(ral.conf));
 
     // Register write enable lock is on be default
diff --git a/hw/ip/entropy_src/entropy_src.core b/hw/ip/entropy_src/entropy_src.core
index 2783ab993e3f0..676a5da765be4 100644
--- a/hw/ip/entropy_src/entropy_src.core
+++ b/hw/ip/entropy_src/entropy_src.core
@@ -14,6 +14,7 @@ filesets:
       - lowrisc:prim:lfsr
       - lowrisc:prim:sparse_fsm
       - lowrisc:prim:max_tree
+      - lowrisc:prim:sum_tree
       - lowrisc:ip:tlul
       - lowrisc:ip:sha3
       - lowrisc:ip:otp_ctrl_pkg
diff --git a/hw/ip/entropy_src/rtl/entropy_src.sv b/hw/ip/entropy_src/rtl/entropy_src.sv
index 1272aa73fdf0e..04e3afe4edca5 100644
--- a/hw/ip/entropy_src/rtl/entropy_src.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src.sv
@@ -286,9 +286,11 @@ module entropy_src
     u_entropy_src_core.u_prim_count_window_cntr,
     alert_tx_o[1])
 
-  `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(CntAlertCheck1_A,
-    u_entropy_src_core.u_entropy_src_adaptp_ht.u_prim_count_test_cnt,
-    alert_tx_o[1])
+  for (genvar sh = 0; sh < RngBusWidth; sh = sh+1) begin : gen_bit_cntrs
+    `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(CntAlertCheck1_A,
+      u_entropy_src_core.u_entropy_src_adaptp_ht.gen_cntrs[sh].u_prim_count_test_cnt,
+      alert_tx_o[1])
+  end : gen_bit_cntrs
 
   for (genvar i = 0; i < NumBins; i = i + 1) begin : gen_symbol_match
    `ASSERT_PRIM_COUNT_ERROR_TRIGGER_ALERT(CntAlertCheck_A,
diff --git a/hw/ip/entropy_src/rtl/entropy_src_adaptp_ht.sv b/hw/ip/entropy_src/rtl/entropy_src_adaptp_ht.sv
index 218bff16bc38e..ce83d406969c0 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_adaptp_ht.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_adaptp_ht.sv
@@ -20,17 +20,20 @@ module entropy_src_adaptp_ht #(
   input logic [RegWidth-1:0]    thresh_hi_i,
   input logic [RegWidth-1:0]    thresh_lo_i,
   input logic                   window_wrap_pulse_i,
-  output logic [RegWidth-1:0]   test_cnt_o,
+  input logic                   threshold_scope_i,
+  output logic [RegWidth-1:0]   test_cnt_hi_o,
+  output logic [RegWidth-1:0]   test_cnt_lo_o,
   output logic                  test_fail_hi_pulse_o,
   output logic                  test_fail_lo_pulse_o,
   output logic                  count_err_o
 );
 
   // signals
-  logic [RegWidth-1:0] column_cnt;
-  logic [RegWidth-1:0] test_cnt;
-  logic                test_cnt_err;
-
+  logic [RegWidth-1:0]                  test_cnt_max;
+  logic [RegWidth-1:0]                  test_cnt_min, test_cnt_min_tmp;
+  logic [RegWidth-1:0]                  test_cnt_sum;
+  logic [RngBusWidth-1:0][RegWidth-1:0] test_cnt;
+  logic [RngBusWidth-1:0]               test_cnt_err;
 
   // Adaptive Proportion Test
   //
@@ -40,16 +43,11 @@ module entropy_src_adaptp_ht #(
   //  only the 1's on all four bit streams and accumulate for the during of the
   //  window size (W) of the test.
 
+  for (genvar sh = 0; sh < RngBusWidth; sh = sh+1) begin : gen_cntrs
 
-  // number of ones per column
-  assign column_cnt =  RegWidth'(entropy_bit_i[3]) +
-                       RegWidth'(entropy_bit_i[2]) +
-                       RegWidth'(entropy_bit_i[1]) +
-                       RegWidth'(entropy_bit_i[0]);
-
-  // cumulative ones counter
-  // SEC_CM: CTR.REDUN
-  prim_count #(
+    // cumulative ones counter
+    // SEC_CM: CTR.REDUN
+    prim_count #(
       .Width(RegWidth),
       .OutSelDnCnt(1'b0), // count up
       .CntStyle(prim_count_pkg::DupCnt)
@@ -60,17 +58,62 @@ module entropy_src_adaptp_ht #(
       .set_i(!active_i || clear_i),
       .set_cnt_i(RegWidth'(0)),
       .en_i(entropy_bit_vld_i),
-      .step_i(column_cnt),
-      .cnt_o(test_cnt),
-      .err_o(test_cnt_err)
+      .step_i(RegWidth'(entropy_bit_i[sh])),
+      .cnt_o(test_cnt[sh]),
+      .err_o(test_cnt_err[sh])
     );
+  end : gen_cntrs
 
+  // determine the highest counter counter value
+  prim_max_tree #(
+    .NumSrc(RngBusWidth),
+    .Width(RegWidth)
+  ) u_max (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (test_cnt),
+    .valid_i     ({RngBusWidth{1'b1}}),
+    .max_value_o (test_cnt_max),
+    .max_idx_o   (),
+    .max_valid_o ()
+  );
 
-  // the pulses will be only one clock in length
-  assign test_fail_hi_pulse_o = active_i && window_wrap_pulse_i && (test_cnt > thresh_hi_i);
-  assign test_fail_lo_pulse_o = active_i && window_wrap_pulse_i && (test_cnt < thresh_lo_i);
-  assign test_cnt_o = test_cnt;
-  assign count_err_o = test_cnt_err;
+  // determine the lowest counter value
+  // Negate the inputs and outputs of prim_max_tree to find the minimum
+  // For this unsigned application, one's complement negation (i.e. logical inversion) is fine.
+  prim_max_tree #(
+    .NumSrc(RngBusWidth),
+    .Width(RegWidth)
+  ) u_min (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (~test_cnt),
+    .valid_i     ({RngBusWidth{1'b1}}),
+    .max_value_o (test_cnt_min_tmp),
+    .max_idx_o   (),
+    .max_valid_o ()
+  );
+
+  assign test_cnt_min = ~test_cnt_min_tmp;
 
+  prim_sum_tree #(
+    .NumSrc(RngBusWidth),
+    .Width(RegWidth)
+  ) u_sum (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (test_cnt),
+    .valid_i     ({RngBusWidth{1'b1}}),
+    .sum_value_o (test_cnt_sum),
+    .sum_valid_o ()
+  );
+
+  assign test_cnt_hi_o = threshold_scope_i ? test_cnt_sum : test_cnt_max;
+  assign test_cnt_lo_o = threshold_scope_i ? test_cnt_sum : test_cnt_min;
+
+  // the pulses will be only one clock in length
+  assign test_fail_hi_pulse_o = active_i && window_wrap_pulse_i && (test_cnt_hi_o > thresh_hi_i);
+  assign test_fail_lo_pulse_o = active_i && window_wrap_pulse_i && (test_cnt_lo_o < thresh_lo_i);
+  assign count_err_o = |test_cnt_err;
 
 endmodule
diff --git a/hw/ip/entropy_src/rtl/entropy_src_core.sv b/hw/ip/entropy_src/rtl/entropy_src_core.sv
index b2c942076a071..23b0230fd311e 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_core.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_core.sv
@@ -167,7 +167,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic                     es_bypass_mode;
   logic                     rst_alert_cntr;
   logic                     threshold_scope;
-  logic                     unused_threshold_scope;
   logic                     threshold_scope_pfe;
   logic                     threshold_scope_pfa;
   logic                     fips_compliance;
@@ -222,7 +221,8 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic [HalfRegWidth-1:0] adaptp_lo_bypass_threshold_oneway;
   logic                    adaptp_lo_bypass_threshold_wr;
   logic [HalfRegWidth-1:0] adaptp_lo_threshold;
-  logic [HalfRegWidth-1:0] adaptp_event_cnt;
+  logic [HalfRegWidth-1:0] adaptp_hi_event_cnt;
+  logic [HalfRegWidth-1:0] adaptp_lo_event_cnt;
   logic [HalfRegWidth-1:0] adaptp_hi_event_hwm_fips;
   logic [HalfRegWidth-1:0] adaptp_hi_event_hwm_bypass;
   logic [HalfRegWidth-1:0] adaptp_lo_event_hwm_fips;
@@ -1299,7 +1299,6 @@ module entropy_src_core import entropy_src_pkg::*; #(
   assign threshold_scope_pfa = mubi4_test_invalid(mubi_thresh_scope);
   assign hw2reg.recov_alert_sts.threshold_scope_field_alert.de = threshold_scope_pfa;
   assign hw2reg.recov_alert_sts.threshold_scope_field_alert.d  = threshold_scope_pfa;
-  assign unused_threshold_scope = threshold_scope;
 
   assign es_route_to_sw = es_route_pfe;
   assign es_bypass_to_sw = es_type_pfe;
@@ -1504,7 +1503,9 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .thresh_hi_i         (adaptp_hi_threshold),
     .thresh_lo_i         (adaptp_lo_threshold),
     .window_wrap_pulse_i (health_test_done_pulse),
-    .test_cnt_o          (adaptp_event_cnt),
+    .threshold_scope_i   (threshold_scope),
+    .test_cnt_hi_o       (adaptp_hi_event_cnt),
+    .test_cnt_lo_o       (adaptp_lo_event_cnt),
     .test_fail_hi_pulse_o(adaptp_hi_fail_pulse),
     .test_fail_lo_pulse_o(adaptp_lo_fail_pulse),
     .count_err_o         (adaptp_cntr_err)
@@ -1519,7 +1520,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .rst_ni              (rst_ni),
     .clear_i             (health_test_clr),
     .event_i             (health_test_done_pulse && !es_bypass_mode),
-    .value_i             (adaptp_event_cnt),
+    .value_i             (adaptp_hi_event_cnt),
     .value_o             (adaptp_hi_event_hwm_fips)
   );
 
@@ -1531,7 +1532,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .rst_ni              (rst_ni),
     .clear_i             (health_test_clr),
     .event_i             (health_test_done_pulse && es_bypass_mode),
-    .value_i             (adaptp_event_cnt),
+    .value_i             (adaptp_hi_event_cnt),
     .value_o             (adaptp_hi_event_hwm_bypass)
   );
 
@@ -1561,7 +1562,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .rst_ni              (rst_ni),
     .clear_i             (health_test_clr),
     .event_i             (health_test_done_pulse && !es_bypass_mode),
-    .value_i             (adaptp_event_cnt),
+    .value_i             (adaptp_lo_event_cnt),
     .value_o             (adaptp_lo_event_hwm_fips)
   );
 
@@ -1573,7 +1574,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .rst_ni              (rst_ni),
     .clear_i             (health_test_clr),
     .event_i             (health_test_done_pulse && es_bypass_mode),
-    .value_i             (adaptp_event_cnt),
+    .value_i             (adaptp_lo_event_cnt),
     .value_o             (adaptp_lo_event_hwm_bypass)
   );
 
@@ -1675,6 +1676,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .thresh_hi_i         (markov_hi_threshold),
     .thresh_lo_i         (markov_lo_threshold),
     .window_wrap_pulse_i (health_test_done_pulse),
+    .threshold_scope_i   (threshold_scope),
     .test_cnt_hi_o       (markov_hi_event_cnt),
     .test_cnt_lo_o       (markov_lo_event_cnt),
     .test_fail_hi_pulse_o (markov_hi_fail_pulse),
diff --git a/hw/ip/entropy_src/rtl/entropy_src_markov_ht.sv b/hw/ip/entropy_src/rtl/entropy_src_markov_ht.sv
index 35258a18c1652..211bcca6babfa 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_markov_ht.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_markov_ht.sv
@@ -20,6 +20,7 @@ module entropy_src_markov_ht #(
   input logic [RegWidth-1:0]    thresh_hi_i,
   input logic [RegWidth-1:0]    thresh_lo_i,
   input logic                   window_wrap_pulse_i,
+  input logic                   threshold_scope_i,
   output logic [RegWidth-1:0]   test_cnt_hi_o,
   output logic [RegWidth-1:0]   test_cnt_lo_o,
   output logic                  test_fail_hi_pulse_o,
@@ -29,14 +30,11 @@ module entropy_src_markov_ht #(
 
   // signals
   logic [RngBusWidth-1:0] samples_no_match_pulse;
-  logic [RegWidth-1:0] pair_cntr_gt1;
-  logic [RegWidth-1:0] pair_cntr_gt2;
-  logic [RegWidth-1:0] pair_cntr_gt3;
-  logic [RegWidth-1:0] pair_cntr_lt1;
-  logic [RegWidth-1:0] pair_cntr_lt2;
-  logic [RegWidth-1:0] pair_cntr_lt3;
-  logic [RegWidth-1:0] pair_cntr[RngBusWidth];
-  logic [RngBusWidth-1:0] pair_cntr_err;
+  logic [RegWidth-1:0]                  pair_cntr_max;
+  logic [RegWidth-1:0]                  pair_cntr_min, pair_cntr_min_tmp;
+  logic [RegWidth-1:0]                  pair_cntr_sum;
+  logic [RngBusWidth-1:0][RegWidth-1:0] pair_cntr;
+  logic [RngBusWidth-1:0]               pair_cntr_err;
 
   // flops
   logic                toggle_q, toggle_d;
@@ -73,48 +71,79 @@ module entropy_src_markov_ht #(
 
     // pair counter
     prim_count #(
-        .Width(RegWidth),
-        .OutSelDnCnt(1'b0), // count up
-        .CntStyle(prim_count_pkg::DupCnt)
-      ) u_prim_count_pair_cntr (
-        .clk_i,
-        .rst_ni,
-        .clr_i(window_wrap_pulse_i),
-        .set_i(!active_i || clear_i),
-        .set_cnt_i(RegWidth'(0)),
-        .en_i(samples_no_match_pulse[sh]),
-        .step_i(RegWidth'(1)),
-        .cnt_o(pair_cntr[sh]),
-        .err_o(pair_cntr_err[sh])
-      );
-
+      .Width(RegWidth),
+      .OutSelDnCnt(1'b0), // count up
+      .CntStyle(prim_count_pkg::DupCnt)
+    ) u_prim_count_pair_cntr (
+      .clk_i,
+      .rst_ni,
+      .clr_i(window_wrap_pulse_i),
+      .set_i(!active_i || clear_i),
+      .set_cnt_i(RegWidth'(0)),
+      .en_i(samples_no_match_pulse[sh]),
+      .step_i(RegWidth'(1)),
+      .cnt_o(pair_cntr[sh]),
+      .err_o(pair_cntr_err[sh])
+    );
   end : gen_cntrs
 
-    // create a toggle signal to sample pairs with
-    assign toggle_d =
-                      (!active_i || clear_i) ? '0 :
-                      window_wrap_pulse_i ? '0  :
-                      entropy_bit_vld_i ? (!toggle_q) :
-                      toggle_q;
+  // create a toggle signal to sample pairs with
+  assign toggle_d = (!active_i || clear_i) ? '0 :
+                    window_wrap_pulse_i ? '0  :
+                    entropy_bit_vld_i ? (!toggle_q) :
+                    toggle_q;
 
   // determine the highest counter pair counter value
-  assign pair_cntr_gt1 = (pair_cntr[0] < pair_cntr[1]) ? pair_cntr[1] : pair_cntr[0];
-  assign pair_cntr_gt2 = (pair_cntr_gt1 < pair_cntr[2]) ? pair_cntr[2] : pair_cntr_gt1;
-  assign pair_cntr_gt3 = (pair_cntr_gt2 < pair_cntr[3]) ? pair_cntr[3] : pair_cntr_gt2;
-
+  prim_max_tree #(
+    .NumSrc(RngBusWidth),
+    .Width(RegWidth)
+  ) u_max (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (pair_cntr),
+    .valid_i     ({RngBusWidth{1'b1}}),
+    .max_value_o (pair_cntr_max),
+    .max_idx_o   (),
+    .max_valid_o ()
+  );
 
   // determine the lowest counter pair counter value
-  assign pair_cntr_lt1 = (pair_cntr[0] > pair_cntr[1]) ? pair_cntr[1] : pair_cntr[0];
-  assign pair_cntr_lt2 = (pair_cntr_lt1 > pair_cntr[2]) ? pair_cntr[2] : pair_cntr_lt1;
-  assign pair_cntr_lt3 = (pair_cntr_lt2 > pair_cntr[3]) ? pair_cntr[3] : pair_cntr_lt2;
-
+  // Negate the inputs and outputs of prim_max_tree to find the minimum
+  // For this unsigned application, one's complement negation (i.e. logical inversion) is fine.
+  prim_max_tree #(
+    .NumSrc(RngBusWidth),
+    .Width(RegWidth)
+  ) u_min (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (~pair_cntr),
+    .valid_i     ({RngBusWidth{1'b1}}),
+    .max_value_o (pair_cntr_min_tmp),
+    .max_idx_o   (),
+    .max_valid_o ()
+  );
+
+  // Invert the output back.
+  assign pair_cntr_min = ~pair_cntr_min_tmp;
+
+  prim_sum_tree #(
+    .NumSrc(RngBusWidth),
+    .Width(RegWidth)
+  ) u_sum (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (pair_cntr),
+    .valid_i     ({RngBusWidth{1'b1}}),
+    .sum_value_o (pair_cntr_sum),
+    .sum_valid_o ()
+  );
+
+  assign test_cnt_hi_o = threshold_scope_i ? pair_cntr_sum : pair_cntr_max;
+  assign test_cnt_lo_o = threshold_scope_i ? pair_cntr_sum : pair_cntr_min;
 
   // the pulses will be only one clock in length
-  assign test_fail_hi_pulse_o = active_i && window_wrap_pulse_i && (pair_cntr_gt3 > thresh_hi_i);
-  assign test_fail_lo_pulse_o = active_i && window_wrap_pulse_i && (pair_cntr_lt3 < thresh_lo_i);
-  assign test_cnt_hi_o = pair_cntr_gt3;
-  assign test_cnt_lo_o = pair_cntr_lt3;
+  assign test_fail_hi_pulse_o = active_i && window_wrap_pulse_i && (test_cnt_hi_o > thresh_hi_i);
+  assign test_fail_lo_pulse_o = active_i && window_wrap_pulse_i && (test_cnt_lo_o < thresh_lo_i);
   assign count_err_o = (|pair_cntr_err);
 
-
 endmodule
diff --git a/hw/ip/prim/lint/prim_sum_tree.vlt b/hw/ip/prim/lint/prim_sum_tree.vlt
new file mode 100644
index 0000000000000..bb990bd78243a
--- /dev/null
+++ b/hw/ip/prim/lint/prim_sum_tree.vlt
@@ -0,0 +1,17 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+
+`verilator_config
+
+// Tell the Verilator scheduler to split up these variables into
+// separate pieces when it's figuring out process scheduling. This
+// avoids spurious UNOPTFLAT warnings caused by the fact that the
+// arrays feed into themselves (with different bits for different
+// positions in the tree).
+split_var -module "prim_sum_tree" -var "sum_tree"
+split_var -module "prim_sum_tree" -var "vld_tree"
+
+// The clock and reset are only used for assertions in this module.
+lint_off -rule UNUSED -file "*/rtl/prim_sum_tree.sv" -match "Signal is not used: 'clk_i'"
+lint_off -rule UNUSED -file "*/rtl/prim_sum_tree.sv" -match "Signal is not used: 'rst_ni'"
diff --git a/hw/ip/prim/lint/prim_sum_tree.waiver b/hw/ip/prim/lint/prim_sum_tree.waiver
new file mode 100644
index 0000000000000..7f2fa7c936f1e
--- /dev/null
+++ b/hw/ip/prim/lint/prim_sum_tree.waiver
@@ -0,0 +1,8 @@
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+#
+# waiver file for prim_arbiter
+
+waive -rules {HIER_BRANCH_NOT_READ INPUT_NOT_READ} -location {prim_sum_tree.sv} -regexp {.*'(clk_i|rst_ni)' is not read from in module 'prim_sum_tree'.*} \
+      -comment "clk_ and rst_ni are only used for assertions in this module."
diff --git a/hw/ip/prim/prim_sum_tree.core b/hw/ip/prim/prim_sum_tree.core
new file mode 100644
index 0000000000000..d984bd1db8d58
--- /dev/null
+++ b/hw/ip/prim/prim_sum_tree.core
@@ -0,0 +1,48 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim:sum_tree"
+description: "Summation primitive for arbitrary numbers of inputs"
+filesets:
+  files_rtl:
+    depend:
+      - lowrisc:prim:assert
+    files:
+      - rtl/prim_sum_tree.sv
+    file_type: systemVerilogSource
+
+  files_verilator_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+      - lint/prim_sum_tree.vlt
+    file_type: vlt
+
+  files_ascentlint_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+      - lint/prim_sum_tree.waiver
+    file_type: waiver
+
+  files_veriblelint_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+
+targets:
+  default:
+    filesets:
+      - tool_verilator   ? (files_verilator_waiver)
+      - tool_ascentlint  ? (files_ascentlint_waiver)
+      - tool_veriblelint ? (files_veriblelint_waiver)
+      - files_rtl
+
+  formal:
+    filesets:
+      - files_rtl
+    toplevel: prim_sum_tree
diff --git a/hw/ip/prim/rtl/prim_sum_tree.sv b/hw/ip/prim/rtl/prim_sum_tree.sv
new file mode 100644
index 0000000000000..1d4559ffdbe8d
--- /dev/null
+++ b/hw/ip/prim/rtl/prim_sum_tree.sv
@@ -0,0 +1,119 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+//
+// Based on prim_max_tree, this module implements an explicit binary tree to find the
+// sum of this inputs. The solution has O(N) area and O(log(N)) delay complexity, and
+// thus scales well with many input sources.
+//
+// Note that only input values marked as "valid" are respected in the maximum computation.
+// Invalid values are treated as 0.
+//
+
+`include "prim_assert.sv"
+
+module prim_sum_tree #(
+  parameter int NumSrc = 32,
+  parameter int Width = 8
+) (
+  // The module is combinational - the clock and reset are only used for assertions.
+  input                         clk_i,
+  input                         rst_ni,
+  input [NumSrc-1:0][Width-1:0] values_i,    // Input values
+  input [NumSrc-1:0]            valid_i,     // Input valid bits
+  output logic [Width-1:0]      sum_value_o, // Summation result
+  output logic                  sum_valid_o  // Whether any of the inputs is valid
+);
+
+  ///////////////////////
+  // Binary tree logic //
+  ///////////////////////
+
+  // This only works with 2 or more sources.
+  `ASSERT_INIT(NumSources_A, NumSrc >= 2)
+
+  // Align to powers of 2 for simplicity.
+  // A full binary tree with N levels has 2**N + 2**N-1 nodes.
+  localparam int NumLevels = $clog2(NumSrc);
+  logic [2**(NumLevels+1)-2:0]               vld_tree;
+  logic [2**(NumLevels+1)-2:0][Width-1:0]    sum_tree;
+
+  for (genvar level = 0; level < NumLevels+1; level++) begin : gen_tree
+    //
+    // level+1   C0   C1   <- "Base1" points to the first node on "level+1",
+    //            \  /         these nodes are the children of the nodes one level below
+    // level       Pa      <- "Base0", points to the first node on "level",
+    //                         these nodes are the parents of the nodes one level above
+    //
+    // hence we have the following indices for the paPa, C0, C1 nodes:
+    // Pa = 2**level     - 1 + offset       = Base0 + offset
+    // C0 = 2**(level+1) - 1 + 2*offset     = Base1 + 2*offset
+    // C1 = 2**(level+1) - 1 + 2*offset + 1 = Base1 + 2*offset + 1
+    //
+    localparam int Base0 = (2**level)-1;
+    localparam int Base1 = (2**(level+1))-1;
+
+    for (genvar offset = 0; offset < 2**level; offset++) begin : gen_level
+      localparam int Pa = Base0 + offset;
+      localparam int C0 = Base1 + 2*offset;
+      localparam int C1 = Base1 + 2*offset + 1;
+
+      // This assigns the input values, their corresponding IDs and valid signals to the tree leafs.
+      if (level == NumLevels) begin : gen_leafs
+        if (offset < NumSrc) begin : gen_assign
+          assign vld_tree[Pa] = valid_i[offset];
+          assign sum_tree[Pa] = values_i[offset];
+        end else begin : gen_tie_off
+          assign vld_tree[Pa] = '0;
+          assign sum_tree[Pa] = '0;
+        end
+      // This creates the node assignments.
+      end else begin : gen_nodes
+        logic [Width-1:0] node_sum; // Local helper variable
+        // In case only one of the parents is valid, forward that one
+        // In case both parents are valid, forward the one with higher value
+        assign node_sum = (vld_tree[C0] & vld_tree[C1]) ? sum_tree[C1] + sum_tree[C0] :
+                          (vld_tree[C0])                ? sum_tree[C0] :
+                          (vld_tree[C1])                ? sum_tree[C1] :
+                          {Width'(0)};
+
+        // Forwarding muxes
+        // Note: these ternaries have triggered a synthesis bug in Vivado versions older
+        // than 2020.2. If the problem resurfaces again, have a look at issue #1408.
+        assign vld_tree[Pa] = vld_tree[C1] | vld_tree[C0];
+        assign sum_tree[Pa] = node_sum;
+      end
+    end : gen_level
+  end : gen_tree
+
+
+  // The results can be found at the tree root
+  assign sum_valid_o = vld_tree[0];
+  assign sum_value_o = sum_tree[0];
+
+  ////////////////
+  // Assertions //
+  ////////////////
+
+`ifdef INC_ASSERT
+  // Helper functions for assertions below.
+  function automatic logic [Width-1:0] sum_value (input logic [NumSrc-1:0][Width-1:0] values_i,
+                                                  input logic [NumSrc-1:0]            valid_i);
+    logic [Width-1:0] sum = '0;
+    for (int k = 0; k < NumSrc; k++) begin
+      if (valid_i[k]) begin
+        sum += values_i[k];
+      end
+    end
+    return sum;
+  endfunction : sum_value
+
+  logic [Width-1:0] sum_value_exp;
+  assign sum_value_exp = sum_value(values_i, valid_i);
+
+  `ASSERT(ValidInImpliesValidOut_A, |valid_i === sum_valid_o)
+  `ASSERT(SumComputation_A, sum_valid_o |-> sum_value_o == sum_value_exp)
+  `ASSERT(SumComputationInvalid_A, !sum_valid_o |-> sum_value_o == '0)
+`endif
+
+endmodule : prim_sum_tree

PATCH_EOF
