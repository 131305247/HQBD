#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/clkmgr/data/clkmgr.hjson.tpl b/hw/ip/clkmgr/data/clkmgr.hjson.tpl
index d5af4126eb129..1cb6f906a7382 100644
--- a/hw/ip/clkmgr/data/clkmgr.hjson.tpl
+++ b/hw/ip/clkmgr/data/clkmgr.hjson.tpl
@@ -262,8 +262,9 @@
         }
 % endfor
       ]
-      // the CLK_ENABLE register cannot be written, otherwise there is the potential clocks could be
-      // disabled and the system will hang
+      // the CLK_ENABLE register cannot be written.
+      // During top level randomized tests, it is possible to disable the clocks and then access
+      // a register in the disabled block.  This would lead to a top level hang.
       tags: ["excl:CsrAllTests:CsrExclAll"]
     },
 
@@ -296,8 +297,9 @@
         }
 % endfor
       ]
-      // the CLK_HINT register cannot be written, otherwise there is the potential clocks could be
-      // disabled and the system will hang
+      // the CLK_HINT register cannot be written.
+      // During top level randomized tests, it is possible to disable the clocks to transactional blocks
+      // and then access a register in the disabled block.  This would lead to a top level hang.
       tags: ["excl:CsrAllTests:CsrExclAll"]
     },
 
@@ -368,7 +370,7 @@
           desc: "Enable measurement for ${src}",
           resval: "0",
           // Measurements can cause recoverable errors depending on the
-          // thresholds which the CSR tests will not predict correctly.
+          // thresholds which randomized CSR tests will not predict correctly.
           // To provide better CSR coverage we allow writing the threshold
           // fields, but not enabling the counters.
           tags: ["excl:CsrNonInitTests:CsrExclWrite"]
diff --git a/hw/ip/clkmgr/doc/_index.md b/hw/ip/clkmgr/doc/_index.md
index fdb098464eee8..cee709c8a9aff 100644
--- a/hw/ip/clkmgr/doc/_index.md
+++ b/hw/ip/clkmgr/doc/_index.md
@@ -187,6 +187,7 @@ There are two occasions where this is required:
 -  Life cycle transition from `Raw` / `Test_locked` to `Test_unlocked` [states]({{< relref "hw/ip/lc_ctrl/doc/_index.md#clk_byp_req" >}}).
 -  Software request for external clocks during normal functional mode.
 
+
 #### Life Cycle Requested External Clock
 
 The life cycle controller only requests the io clock input to be switched.
@@ -194,6 +195,7 @@ When the life cycle controller requests external clock, a request signal `lc_clk
 `clkmgr` then forwards the request to `ast` through `io_clk_byp_req_o`, which performs the actual clock switch and is acknowledged through `io_clk_byp_ack_i`.
 When the clock switch is complete, the clock dividers are stepped down by a factor of 2 and the life cycle controller is acknowledged through `lc_clk_byp_ack_o`.
 
+
 #### Software Requested External Clocks
 
 Unlike the life cycle controller, a software request for external clocks switches all clock sources to an external source.
@@ -213,6 +215,10 @@ When the divider is stepped down, a divide-by-4 clock becomes divide-by-2 clock
 
 If software requests a high speed external clock, the dividers are kept as is.
 
+Note, software external clock switch support is meant to be a debug / evaluation feature, and should not be used in conjunction with the clock frequency and timeout measurement features.
+This is because if the clock frequency suddenly changes, the thresholds used for timeout / measurement checks will no longer apply.
+There is currently no support in hardware to dynamcially synchronize a threshold change to the expected frequency.
+
 #### Clock Frequency Summary
 
 The table below summarises the valid modes and the settings required.
@@ -225,8 +231,6 @@ The table below summarises the valid modes and the settings required.
 | Software external low speed  | `lc_ctrl_pkg::Off`     | `kMultiBit4True`  | `kMultiBit4True`            | TEST_UNLOCKED, RMA      |
 
 
-
-
 ### Clock Frequency / Time-out Measurements
 
 Clock manager can continuously measure root clock frequencies to see if any of the root clocks have deviated from the expected frequency.
@@ -238,8 +242,17 @@ Software sets both an expected maximum and minimum for each measured clock.
 Clock manager then counts the number of relevant root clock cycles in each always-on clock period.
 If the resulting count differs from the programmed thresholds, a recoverable error is registered.
 
-Additionally, clock manager uses a similar time-out mechanism to see if any of the root clocks have stopped toggling altogether.
-This is done by creating an artificial handshake between the two domains that must complete within a certain amount of time based on known clock ratios.
+Since the counts are measured against a single cycle of always on clock, the minimal error that can be detected is dependent on the clock ratio between the measured clock and 1 cycle of of the always on clock.
+Assume a 24MHz clock and an always-on clock of 200KHz.
+The minimal error detection is then 200KHz / 24MHz, or approximately 0.83%.
+
+This means if the clock's actual value is between 23.8MHz and 24.2MHz, this deviation will not be detected.
+Conversely, if the clock's natural operation has an error range wider than this resoltion, the min / max counts must be adjusted to account for this error.
+
+Additionally, clock manager uses a similar time-out mechanism to see if any of the root clocks have stopped toggling for an extended period of time.
+This is done by creating an artificial handshake between the two root clock domain and the always on clock domain that must complete within a certain amount of time based on known clock ratios.
+Based on the nature of the handshake and the margin window, the minimal timeout detection window is approximately 2-4 always on clock cycles.
+If the root clock domain stops and resumes in significantly less time than this window, the time-out may not be detected.
 
 There are three types of errors:
 * Clock too fast error
diff --git a/hw/ip/prim/rtl/prim_clock_meas.sv b/hw/ip/prim/rtl/prim_clock_meas.sv
index 5885f6df7b185..613f17388c1d8 100644
--- a/hw/ip/prim/rtl/prim_clock_meas.sv
+++ b/hw/ip/prim/rtl/prim_clock_meas.sv
@@ -149,10 +149,10 @@ module prim_clock_meas #(
 
   // maximum cdc latency from the perspective of the reference clock
   // 1 ref cycle to output request
-  // 2 cycles to sync + 1 cycle to ack is less than 1 cycle of ref based on assertion requirement
+  // 2 cycles to sync + 1 cycle to ack are less than 1 cycle of ref based on assertion requirement
   // 2 ref cycles to sync ack
-  // Double for margin
-  localparam int MaxRefCdcLatency = (1 + 1 + 2)*2;
+  // 2 extra ref cycles for margin
+  localparam int MaxRefCdcLatency = 1 + 1 + 2 + 2;
 
   if (RefTimeOutChkEn) begin : gen_ref_timeout_chk
     // check whether reference clock has timed out
diff --git a/hw/top_earlgrey/ip/clkmgr/data/autogen/clkmgr.hjson b/hw/top_earlgrey/ip/clkmgr/data/autogen/clkmgr.hjson
index 7288c4c35cdf3..c9ec4fc8423cc 100644
--- a/hw/top_earlgrey/ip/clkmgr/data/autogen/clkmgr.hjson
+++ b/hw/top_earlgrey/ip/clkmgr/data/autogen/clkmgr.hjson
@@ -285,8 +285,9 @@
           '''
         }
       ]
-      // the CLK_ENABLE register cannot be written, otherwise there is the potential clocks could be
-      // disabled and the system will hang
+      // the CLK_ENABLE register cannot be written.
+      // During top level randomized tests, it is possible to disable the clocks and then access
+      // a register in the disabled block.  This would lead to a top level hang.
       tags: ["excl:CsrAllTests:CsrExclAll"]
     },
 
@@ -353,8 +354,9 @@
           '''
         }
       ]
-      // the CLK_HINT register cannot be written, otherwise there is the potential clocks could be
-      // disabled and the system will hang
+      // the CLK_HINT register cannot be written.
+      // During top level randomized tests, it is possible to disable the clocks to transactional blocks
+      // and then access a register in the disabled block.  This would lead to a top level hang.
       tags: ["excl:CsrAllTests:CsrExclAll"]
     },
 
@@ -449,7 +451,7 @@
           desc: "Enable measurement for io",
           resval: "0",
           // Measurements can cause recoverable errors depending on the
-          // thresholds which the CSR tests will not predict correctly.
+          // thresholds which randomized CSR tests will not predict correctly.
           // To provide better CSR coverage we allow writing the threshold
           // fields, but not enabling the counters.
           tags: ["excl:CsrNonInitTests:CsrExclWrite"]
@@ -488,7 +490,7 @@
           desc: "Enable measurement for io_div2",
           resval: "0",
           // Measurements can cause recoverable errors depending on the
-          // thresholds which the CSR tests will not predict correctly.
+          // thresholds which randomized CSR tests will not predict correctly.
           // To provide better CSR coverage we allow writing the threshold
           // fields, but not enabling the counters.
           tags: ["excl:CsrNonInitTests:CsrExclWrite"]
@@ -527,7 +529,7 @@
           desc: "Enable measurement for io_div4",
           resval: "0",
           // Measurements can cause recoverable errors depending on the
-          // thresholds which the CSR tests will not predict correctly.
+          // thresholds which randomized CSR tests will not predict correctly.
           // To provide better CSR coverage we allow writing the threshold
           // fields, but not enabling the counters.
           tags: ["excl:CsrNonInitTests:CsrExclWrite"]
@@ -566,7 +568,7 @@
           desc: "Enable measurement for main",
           resval: "0",
           // Measurements can cause recoverable errors depending on the
-          // thresholds which the CSR tests will not predict correctly.
+          // thresholds which randomized CSR tests will not predict correctly.
           // To provide better CSR coverage we allow writing the threshold
           // fields, but not enabling the counters.
           tags: ["excl:CsrNonInitTests:CsrExclWrite"]
@@ -605,7 +607,7 @@
           desc: "Enable measurement for usb",
           resval: "0",
           // Measurements can cause recoverable errors depending on the
-          // thresholds which the CSR tests will not predict correctly.
+          // thresholds which randomized CSR tests will not predict correctly.
           // To provide better CSR coverage we allow writing the threshold
           // fields, but not enabling the counters.
           tags: ["excl:CsrNonInitTests:CsrExclWrite"]

PATCH_EOF
