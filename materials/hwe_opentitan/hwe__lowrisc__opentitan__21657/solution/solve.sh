#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/kmac/data/kmac.hjson b/hw/ip/kmac/data/kmac.hjson
index 926fc4b5db8d1..326ece5797791 100644
--- a/hw/ip/kmac/data/kmac.hjson
+++ b/hw/ip/kmac/data/kmac.hjson
@@ -45,7 +45,16 @@
       desc: "KMAC/SHA3 absorbing has been completed"
     }
     { name: "fifo_empty"
-      desc: "Message FIFO empty condition"
+      type: "status"
+      desc: '''
+            The message FIFO is empty.
+            This interrupt is raised only if the message FIFO is actually writable by software, i.e., if all of the following conditions are met:
+            i) The KMAC block is not exercised by a hardware application interface.
+            ii) The SHA3 block is in the Absorb state.
+            iii) Software has not yet written the Process command to finish the absorption process.
+            For the interrupt to be raised, the message FIFO must also have been full previously.
+            Otherwise, the hardware empties the FIFO faster than software can fill it and there is no point in interrupting the software to inform it about the message FIFO being empty.
+            '''
     }
     { name: "kmac_err"
       desc: "KMAC/SHA3 error occurred. ERR_CODE register shows the details"
diff --git a/hw/ip/kmac/doc/interfaces.md b/hw/ip/kmac/doc/interfaces.md
index d51d520a04a58..f62158558e3c0 100644
--- a/hw/ip/kmac/doc/interfaces.md
+++ b/hw/ip/kmac/doc/interfaces.md
@@ -22,11 +22,11 @@ Referring to the [Comportable guideline for peripheral device functionality](htt
 
 ## Interrupts
 
-| Interrupt Name   | Type   | Description                                                   |
-|:-----------------|:-------|:--------------------------------------------------------------|
-| kmac_done        | Event  | KMAC/SHA3 absorbing has been completed                        |
-| fifo_empty       | Event  | Message FIFO empty condition                                  |
-| kmac_err         | Event  | KMAC/SHA3 error occurred. ERR_CODE register shows the details |
+| Interrupt Name   | Type   | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
+|:-----------------|:-------|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
+| kmac_done        | Event  | KMAC/SHA3 absorbing has been completed                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
+| fifo_empty       | Status | The message FIFO is empty. This interrupt is raised only if the message FIFO is actually writable by software, i.e., if all of the following conditions are met: i) The KMAC block is not exercised by a hardware application interface. ii) The SHA3 block is in the Absorb state. iii) Software has not yet written the Process command to finish the absorption process. For the interrupt to be raised, the message FIFO must also have been full previously. Otherwise, the hardware empties the FIFO faster than software can fill it and there is no point in interrupting the software to inform it about the message FIFO being empty. |
+| kmac_err         | Event  | KMAC/SHA3 error occurred. ERR_CODE register shows the details                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
 
 ## Security Alerts
 
diff --git a/hw/ip/kmac/doc/registers.md b/hw/ip/kmac/doc/registers.md
index 1a579badfe52b..a74be647c3e4a 100644
--- a/hw/ip/kmac/doc/registers.md
+++ b/hw/ip/kmac/doc/registers.md
@@ -74,15 +74,30 @@ Interrupt State Register
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "kmac_done", "bits": 1, "attr": ["rw1c"], "rotate": -90}, {"name": "fifo_empty", "bits": 1, "attr": ["rw1c"], "rotate": -90}, {"name": "kmac_err", "bits": 1, "attr": ["rw1c"], "rotate": -90}, {"bits": 29}], "config": {"lanes": 1, "fontsize": 10, "vspace": 120}}
+{"reg": [{"name": "kmac_done", "bits": 1, "attr": ["rw1c"], "rotate": -90}, {"name": "fifo_empty", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "kmac_err", "bits": 1, "attr": ["rw1c"], "rotate": -90}, {"bits": 29}], "config": {"lanes": 1, "fontsize": 10, "vspace": 120}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name       | Description                                                   |
-|:------:|:------:|:-------:|:-----------|:--------------------------------------------------------------|
-|  31:3  |        |         |            | Reserved                                                      |
-|   2    |  rw1c  |   0x0   | kmac_err   | KMAC/SHA3 error occurred. ERR_CODE register shows the details |
-|   1    |  rw1c  |   0x0   | fifo_empty | Message FIFO empty condition                                  |
-|   0    |  rw1c  |   0x0   | kmac_done  | KMAC/SHA3 absorbing has been completed                        |
+|  Bits  |  Type  |  Reset  | Name                                  |
+|:------:|:------:|:-------:|:--------------------------------------|
+|  31:3  |        |         | Reserved                              |
+|   2    |  rw1c  |   0x0   | [kmac_err](#intr_state--kmac_err)     |
+|   1    |   ro   |   0x0   | [fifo_empty](#intr_state--fifo_empty) |
+|   0    |  rw1c  |   0x0   | [kmac_done](#intr_state--kmac_done)   |
+
+### INTR_STATE . kmac_err
+KMAC/SHA3 error occurred. ERR_CODE register shows the details
+
+### INTR_STATE . fifo_empty
+The message FIFO is empty.
+This interrupt is raised only if the message FIFO is actually writable by software, i.e., if all of the following conditions are met:
+i) The KMAC block is not exercised by a hardware application interface.
+ii) The SHA3 block is in the Absorb state.
+iii) Software has not yet written the Process command to finish the absorption process.
+For the interrupt to be raised, the message FIFO must also have been full previously.
+Otherwise, the hardware empties the FIFO faster than software can fill it and there is no point in interrupting the software to inform it about the message FIFO being empty.
+
+### INTR_STATE . kmac_done
+KMAC/SHA3 absorbing has been completed
 
 ## INTR_ENABLE
 Interrupt Enable Register
diff --git a/hw/ip/kmac/doc/theory_of_operation.md b/hw/ip/kmac/doc/theory_of_operation.md
index a21c4ca29e36f..6e14741768d07 100644
--- a/hw/ip/kmac/doc/theory_of_operation.md
+++ b/hw/ip/kmac/doc/theory_of_operation.md
@@ -146,15 +146,20 @@ Default design parameters assume the system characteristics as below:
 #### FIFO Depth and Empty status
 
 If the SW is slow and the SHA3 engine pops the data fast enough, the Message FIFO's depth may remain **0**.
-The Message FIFO's `fifo_empty` signal, however, is lowered for a cycle.
-This enables the HW to fire the interrupt even the FIFO remains empty.
+The Message FIFO's `fifo_empty` status bit, however, is lowered for a cycle.
 
-However, the recommended approach to write messages is:
+However, if the SHA3 engine is currently busy or if the KMAC block is waiting for fresh entropy from EDN, the Message FIFO may actually run full (indicated by the `fifo_full` status bit).
+Resolving these conditions may take hundreds of cycles or more.
+After the SHA3 engine starts popping the data again, the Message FIFO will eventually run empty again and the `fifo_empty` status interrupt will fire.
+Note that the `fifo_empty` status interrupt will not fire if i) one of the hardware application interfaces is using the KMAC block, ii) the SHA3 core is not in the `Absorb` state, or iii) after software has written the `Process` command.
+
+The recommended approach for software to write messages is:
 
 1. Check the FIFO depth [`STATUS.fifo_depth`](registers.md#status). This represents the number of entry slots currently occupied in the FIFO.
 2. Calculate the remaining size as `<max number of fifo entries> - <STATUS.fifo_depth>) * <entry size>`.
 3. Write data to fill the remaining size.
 4. Repeat until all data is written.
+   In case the FIFO runs full (check [`STATUS.fifo_full`](registers.md#status)), software can optionally wait for the `fifo_empty` status interrupt before continuing.
 
 In code, this looks something like:
 ```c
diff --git a/hw/ip/kmac/dv/env/kmac_scoreboard.sv b/hw/ip/kmac/dv/env/kmac_scoreboard.sv
index 2039f0a1a3dda..8dd4ab7e5cb07 100644
--- a/hw/ip/kmac/dv/env/kmac_scoreboard.sv
+++ b/hw/ip/kmac/dv/env/kmac_scoreboard.sv
@@ -663,7 +663,6 @@ class kmac_scoreboard extends cip_base_scoreboard #(
         if (data_phase_write) begin
           // clear internal state on a write
           if (item.a_data[KmacDone])      intr_kmac_done = 0;
-          if (item.a_data[KmacFifoEmpty]) intr_fifo_empty = 0;
           if (item.a_data[KmacErr])       intr_kmac_err = 0;
         end else if (data_phase_read) begin
           // ICEBOX: check below
diff --git a/hw/ip/kmac/rtl/kmac.sv b/hw/ip/kmac/rtl/kmac.sv
index c5d463385194e..4bd0d06556baf 100644
--- a/hw/ip/kmac/rtl/kmac.sv
+++ b/hw/ip/kmac/rtl/kmac.sv
@@ -580,8 +580,6 @@ module kmac
   // Interrupt //
   ///////////////
 
-  logic event_msgfifo_empty, msgfifo_empty_q;
-
   // Hash process absorbed interrupt
   // Convert mubi4_t to logic to generate interrupts
   assign event_absorbed = prim_mubi_pkg::mubi4_test_true_strict(app_absorbed);
@@ -603,17 +601,67 @@ module kmac
     $rose(prim_mubi_pkg::mubi4_test_true_strict(sha3_absorbed)) |=>
       prim_mubi_pkg::mubi4_test_false_strict(sha3_absorbed))
 
+  // Message FIFO empty interrupt
+  //
+  // The message FIFO empty interrupt is **not useful** for software if:
+  // - One of the hardware application interfaces is actively using the KMAC block. In this case
+  //   the message FIFO is managed entirely by the application interface.
+  // - The SHA3 core is not in the Absorb state. Only in this state, the FIFO is writeable by
+  //   software anyway.
+  // - Software has already written the Process command. The KMAC block will now empty the
+  //   message FIFO and load its content into the SHA3 core, add the padding and then perfom
+  //   the final absorption. Software cannot append the message further.
+  //
+  // The message FIFO empty interrupt can be **useful** for software in particular if:
+  // - The message FIFO was completely full previously. However, unless the KMAC block is currently
+  //   processing a block or waiting for fresh entropy from EDN, it always empties the message FIFO
+  //   faster than software can fill it up, meaning the message FIFO is empty most of the time.
+  //   Note, the empty status is signaled only once after the FIFO was completely full. The FIFO
+  //   needs to be full again for the empty status to be signaled again next time it's empty.
+  //
+  // For further details see also:
+  // https://opentitan.org/book/hw/ip/kmac/doc/theory_of_operation.html#fifo-depth-and-empty-status
+  logic status_msgfifo_empty, msgfifo_empty_gate;
+  logic msgfifo_empty_negedge, msgfifo_empty_q;
+  logic msgfifo_full_seen_d, msgfifo_full_seen_q;
+  assign msgfifo_empty_negedge = msgfifo_empty_q & ~msgfifo_empty;
+
+  // Track whether the message FIFO was full after being empty. We clear the tracking:
+  // - When receiving the Process command. This is to start over for the next message.
+  // - When seeing a negative edge on the empty signal. This signals that software has reacted to
+  //   the interrupt and is filling up the FIFO again.
+  assign msgfifo_full_seen_d =
+      msgfifo_full          ? 1'b 1 :
+      msgfifo_empty_negedge ? 1'b 0 :
+      msgfifo2kmac_process  ? 1'b 0 : msgfifo_full_seen_q;
+
+  // The interrupt is gated unless software is performing an absorption operation (but not the
+  // final block) and the FIFO was full before. The msgfifo2kmac_process pulse is arriving from the
+  // FIFO together with the empty signal.
+  assign msgfifo_empty_gate =
+      app_active                     ? 1'b 1 :
+      sha3_fsm != sha3_pkg::StAbsorb ? 1'b 1 :
+      msgfifo2kmac_process           ? 1'b 1 : ~msgfifo_full_seen_q;
+
+  assign status_msgfifo_empty = msgfifo_empty_gate ? 1'b 0 : msgfifo_empty;
+
   always_ff @(posedge clk_i or negedge rst_ni) begin
-    if (!rst_ni) msgfifo_empty_q <= 1'b1;
-    else         msgfifo_empty_q <= msgfifo_empty;
+    if (!rst_ni) begin
+      msgfifo_empty_q     <= 1'b 0;
+      msgfifo_full_seen_q <= 1'b 0;
+    end else begin
+      msgfifo_empty_q     <= msgfifo_empty;
+      msgfifo_full_seen_q <= msgfifo_full_seen_d;
+    end
   end
 
-  assign event_msgfifo_empty = ~msgfifo_empty_q & msgfifo_empty;
-
-  prim_intr_hw #(.Width(1)) intr_fifo_empty (
+  prim_intr_hw #(
+    .Width(1),
+    .IntrT("Status")
+  ) intr_fifo_empty (
     .clk_i,
     .rst_ni,
-    .event_intr_i           (event_msgfifo_empty),
+    .event_intr_i           (status_msgfifo_empty),
     .reg2hw_intr_enable_q_i (reg2hw.intr_enable.fifo_empty.q),
     .reg2hw_intr_test_q_i   (reg2hw.intr_test.fifo_empty.q),
     .reg2hw_intr_test_qe_i  (reg2hw.intr_test.fifo_empty.qe),
diff --git a/hw/ip/kmac/rtl/kmac_reg_top.sv b/hw/ip/kmac/rtl/kmac_reg_top.sv
index ff5c9b1546f06..925745ae4bc11 100644
--- a/hw/ip/kmac/rtl/kmac_reg_top.sv
+++ b/hw/ip/kmac/rtl/kmac_reg_top.sv
@@ -181,7 +181,6 @@ module kmac_reg_top (
   logic intr_state_kmac_done_qs;
   logic intr_state_kmac_done_wd;
   logic intr_state_fifo_empty_qs;
-  logic intr_state_fifo_empty_wd;
   logic intr_state_kmac_err_qs;
   logic intr_state_kmac_err_wd;
   logic intr_enable_we;
@@ -410,7 +409,7 @@ module kmac_reg_top (
   //   F[fifo_empty]: 1:1
   prim_subreg #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessW1C),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
     .RESVAL  (1'h0),
     .Mubi    (1'b0)
   ) u_intr_state_fifo_empty (
@@ -418,8 +417,8 @@ module kmac_reg_top (
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (intr_state_we),
-    .wd     (intr_state_fifo_empty_wd),
+    .we     (1'b0),
+    .wd     ('0),
 
     // from internal hardware
     .de     (hw2reg.intr_state.fifo_empty.de),
@@ -2745,8 +2744,6 @@ module kmac_reg_top (
 
   assign intr_state_kmac_done_wd = reg_wdata[0];
 
-  assign intr_state_fifo_empty_wd = reg_wdata[1];
-
   assign intr_state_kmac_err_wd = reg_wdata[2];
   assign intr_enable_we = addr_hit[1] & reg_we & !reg_error;
 
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 6104300be9954..3243c6cb46d1e 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -14407,7 +14407,7 @@
       width: 1
       type: interrupt
       module_name: kmac
-      intr_type: IntrType.Event
+      intr_type: IntrType.Status
       default_val: false
     }
     {
diff --git a/sw/device/lib/dif/autogen/dif_kmac_autogen.c b/sw/device/lib/dif/autogen/dif_kmac_autogen.c
index a6c2d9e13b4ff..3044c2ec19f94 100644
--- a/sw/device/lib/dif/autogen/dif_kmac_autogen.c
+++ b/sw/device/lib/dif/autogen/dif_kmac_autogen.c
@@ -73,7 +73,7 @@ static bool kmac_get_irq_bit_index(dif_kmac_irq_t irq,
 
 static dif_irq_type_t irq_types[] = {
     kDifIrqTypeEvent,
-    kDifIrqTypeEvent,
+    kDifIrqTypeStatus,
     kDifIrqTypeEvent,
 };
 
diff --git a/sw/device/lib/dif/autogen/dif_kmac_autogen.h b/sw/device/lib/dif/autogen/dif_kmac_autogen.h
index ab0938f33a058..68ff636607102 100644
--- a/sw/device/lib/dif/autogen/dif_kmac_autogen.h
+++ b/sw/device/lib/dif/autogen/dif_kmac_autogen.h
@@ -89,7 +89,15 @@ typedef enum dif_kmac_irq {
    */
   kDifKmacIrqKmacDone = 0,
   /**
-   * Message FIFO empty condition
+   * The message FIFO is empty. This interrupt is raised only if the message
+   * FIFO is actually writable by software, i.e., if all of the following
+   * conditions are met: i) The KMAC block is not exercised by a hardware
+   * application interface. ii) The SHA3 block is in the Absorb state. iii)
+   * Software has not yet written the Process command to finish the absorption
+   * process. For the interrupt to be raised, the message FIFO must also have
+   * been full previously. Otherwise, the hardware empties the FIFO faster than
+   * software can fill it and there is no point in interrupting the software to
+   * inform it about the message FIFO being empty.
    */
   kDifKmacIrqFifoEmpty = 1,
   /**

PATCH_EOF
