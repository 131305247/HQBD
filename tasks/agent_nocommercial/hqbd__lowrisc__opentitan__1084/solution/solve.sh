#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0001-lint-cleanup-Fix-lint-warning-in-debug_rom-fix-inden.patch b/hw/vendor/patches/pulp_riscv_dbg/0001-lint-cleanup-Fix-lint-warning-in-debug_rom-fix-inden.patch
index a0b680724ed07..a171fdc1423e2 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0001-lint-cleanup-Fix-lint-warning-in-debug_rom-fix-inden.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0001-lint-cleanup-Fix-lint-warning-in-debug_rom-fix-inden.patch
@@ -1,7 +1,7 @@
 From dc97d912f2ef11e88dec383be65ea07f36a6514c Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Thu, 17 Oct 2019 19:01:49 -0700
-Subject: [PATCH 1/9] [lint/cleanup] Fix lint warning in debug_rom, fix
+Subject: [PATCH 01/11] [lint/cleanup] Fix lint warning in debug_rom, fix
  indentation
 
 ---
@@ -164,5 +164,5 @@ index bb2abc3..e701c52 100755
      # remove the trailing comma
      rom_str = rom_str[:-2]
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0002-lint-cleanup-Change-indentation-from-4-to-2-spaces-p.patch b/hw/vendor/patches/pulp_riscv_dbg/0002-lint-cleanup-Change-indentation-from-4-to-2-spaces-p.patch
index ba482d68993d7..006617c4baa6c 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0002-lint-cleanup-Change-indentation-from-4-to-2-spaces-p.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0002-lint-cleanup-Change-indentation-from-4-to-2-spaces-p.patch
@@ -1,8 +1,8 @@
 From 2cbdb09aca95a2a8a30077826c5596e0f6843917 Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Thu, 17 Oct 2019 19:02:22 -0700
-Subject: [PATCH 2/9] [lint/cleanup] Change indentation from 4 to 2 spaces per
- tab
+Subject: [PATCH 02/11] [lint/cleanup] Change indentation from 4 to 2 spaces
+ per tab
 
 This helps in reducing the amount of overly long lines, which cause lint warnings.
 ---
@@ -4827,5 +4827,5 @@ index cab01ca..19d876f 100644
  
  endmodule
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0003-lint-cleanup-Name-blocks-align-blocking-structure.patch b/hw/vendor/patches/pulp_riscv_dbg/0003-lint-cleanup-Name-blocks-align-blocking-structure.patch
index 50ddac7e869e0..9c6c43b361cfd 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0003-lint-cleanup-Name-blocks-align-blocking-structure.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0003-lint-cleanup-Name-blocks-align-blocking-structure.patch
@@ -1,7 +1,7 @@
 From 393329b704d63a6fa150e9d4eb54c81dec7edae3 Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Thu, 17 Oct 2019 15:52:49 -0700
-Subject: [PATCH 3/9] [lint/cleanup] Name blocks, align blocking structure
+Subject: [PATCH 03/11] [lint/cleanup] Name blocks, align blocking structure
 
 ---
  src/dm_csrs.sv      |  9 +++++----
@@ -311,5 +311,5 @@ index 19d876f..bd447f6 100644
 -endmodule
 +endmodule : dmi_jtag_tap
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0004-lint-cleanup-Make-params-unsingend-correct-defaults-.patch b/hw/vendor/patches/pulp_riscv_dbg/0004-lint-cleanup-Make-params-unsingend-correct-defaults-.patch
index 8ca539bf66cfb..a3ca25b4e23fd 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0004-lint-cleanup-Make-params-unsingend-correct-defaults-.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0004-lint-cleanup-Make-params-unsingend-correct-defaults-.patch
@@ -1,7 +1,7 @@
 From 0b5428a2047c27f5abdae04d0da99893c695693b Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Fri, 18 Oct 2019 10:31:56 -0700
-Subject: [PATCH 4/9] [lint/cleanup] Make params unsingend, correct defaults
+Subject: [PATCH 04/11] [lint/cleanup] Make params unsingend, correct defaults
  and uniquify
 
 ---
@@ -267,5 +267,5 @@ index bd447f6..c39fc43 100644
    parameter logic [31:0] IdcodeValue = 32'h00000001
    // xxxx             version
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0005-lint-cleanup-Simplify-some-statements.patch b/hw/vendor/patches/pulp_riscv_dbg/0005-lint-cleanup-Simplify-some-statements.patch
index fdb3df1970b1e..65ca6153b1e3e 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0005-lint-cleanup-Simplify-some-statements.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0005-lint-cleanup-Simplify-some-statements.patch
@@ -1,7 +1,7 @@
 From 2d91bb21434ee8b66eed93e5a9c52b29defdc525 Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Thu, 17 Oct 2019 18:07:55 -0700
-Subject: [PATCH 5/9] [lint/cleanup] Simplify some statements
+Subject: [PATCH 05/11] [lint/cleanup] Simplify some statements
 
 ---
  src/dm_csrs.sv | 17 ++++-------------
@@ -205,5 +205,5 @@ index dd06a23..e375101 100644
      .haltreq_i               ( haltreq               ),
      .resumereq_i             ( resumereq             ),
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0006-lint-cleanup-Fix-several-lint-errors-warnings.patch b/hw/vendor/patches/pulp_riscv_dbg/0006-lint-cleanup-Fix-several-lint-errors-warnings.patch
index 306738624d0d7..787efdb06b158 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0006-lint-cleanup-Fix-several-lint-errors-warnings.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0006-lint-cleanup-Fix-several-lint-errors-warnings.patch
@@ -1,7 +1,7 @@
 From c1d4cdedb11f185e967fda782b1b18093bf1f5ab Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Thu, 17 Oct 2019 18:12:59 -0700
-Subject: [PATCH 6/9] [lint/cleanup] Fix several lint errors / warnings
+Subject: [PATCH 06/11] [lint/cleanup] Fix several lint errors / warnings
 
 This fixes several lint errors and warnings, most of which are related to
 array indexing operations that are out of range.
@@ -732,5 +732,5 @@ index c39fc43..a6fd191 100644
    end
  
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0007-lint-cleanup-Break-long-lines-and-make-literal-lengt.patch b/hw/vendor/patches/pulp_riscv_dbg/0007-lint-cleanup-Break-long-lines-and-make-literal-lengt.patch
index 26662df0f1e6b..f07294e005392 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0007-lint-cleanup-Break-long-lines-and-make-literal-lengt.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0007-lint-cleanup-Break-long-lines-and-make-literal-lengt.patch
@@ -1,8 +1,8 @@
 From 4b293663f9e4353cf58077c6a6f7107e3210915d Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Thu, 17 Oct 2019 18:35:46 -0700
-Subject: [PATCH 7/9] [lint/cleanup] Break long lines and make literal lengths
- explicit
+Subject: [PATCH 07/11] [lint/cleanup] Break long lines and make literal
+ lengths explicit
 
 Overly long lines and unsized literals generate several lint warnings, and this
 commit fixes these.
@@ -203,5 +203,5 @@ index a6fd191..f8b282a 100644
        end
      end
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0008-ling-cleanup-Fix-several-verilator-lint-warnings-due.patch b/hw/vendor/patches/pulp_riscv_dbg/0008-ling-cleanup-Fix-several-verilator-lint-warnings-due.patch
index 845f23b1c0262..a9271f2a3340b 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0008-ling-cleanup-Fix-several-verilator-lint-warnings-due.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0008-ling-cleanup-Fix-several-verilator-lint-warnings-due.patch
@@ -1,8 +1,8 @@
 From dcad45beb85df7b1154d68a7e10dc9e7f88249fa Mon Sep 17 00:00:00 2001
 From: Michael Schaffner <msf@google.com>
 Date: Fri, 18 Oct 2019 11:03:19 -0700
-Subject: [PATCH 8/9] [ling/cleanup] Fix several verilator lint warnings due to
- sizing
+Subject: [PATCH 08/11] [ling/cleanup] Fix several verilator lint warnings due
+ to sizing
 
 ---
  debug_rom/debug_rom.sv |  4 ++--
@@ -329,5 +329,5 @@ index fa08d3f..43a6dad 100644
        end
  
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0009-Use-lowrisc-instead-of-PULP-primitives.patch b/hw/vendor/patches/pulp_riscv_dbg/0009-Use-lowrisc-instead-of-PULP-primitives.patch
index af8fd66cdb4df..883cf8f7778e9 100644
--- a/hw/vendor/patches/pulp_riscv_dbg/0009-Use-lowrisc-instead-of-PULP-primitives.patch
+++ b/hw/vendor/patches/pulp_riscv_dbg/0009-Use-lowrisc-instead-of-PULP-primitives.patch
@@ -1,7 +1,7 @@
 From 6a037bd7e07ba9e1aa0445ab53b845ee74ceecc2 Mon Sep 17 00:00:00 2001
 From: Philipp Wagner <phw@lowrisc.org>
 Date: Fri, 22 Feb 2019 14:48:46 +0000
-Subject: [PATCH 9/9] Use lowrisc instead of PULP primitives
+Subject: [PATCH 09/11] Use lowrisc instead of PULP primitives
 
 ---
  src/dm_csrs.sv      | 42 +++++++++++++++-------------------
@@ -190,5 +190,5 @@ index f8b282a..9771cd9 100644
  
    // TDO changes state at negative edge of TCK
 -- 
-2.24.0.rc0.303.g954a862665-goog
+2.17.1
 
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0010-ROM-Restore-s0-and-a0-on-debug-exception-entry.patch b/hw/vendor/patches/pulp_riscv_dbg/0010-ROM-Restore-s0-and-a0-on-debug-exception-entry.patch
new file mode 100644
index 0000000000000..2a95750581d5e
--- /dev/null
+++ b/hw/vendor/patches/pulp_riscv_dbg/0010-ROM-Restore-s0-and-a0-on-debug-exception-entry.patch
@@ -0,0 +1,102 @@
+From 79c63578476555dcbd5a700c2166664407676406 Mon Sep 17 00:00:00 2001
+From: Tom Roberts <tomroberts@lowrisc.org>
+Date: Wed, 27 Nov 2019 13:13:34 +0000
+Subject: [PATCH 10/11] [ROM] Restore s0 and a0 on debug exception entry
+
+As noted in lowRISC/opentitan#1035 an exception occuring during program
+buffer execution can corrupt the values of core registers (since they might
+be used by the program, but not restored due to the exception). This change
+forces the boot rom to restore its two scratch registers on exception entry.
+
+This allows the DM to recover from exceptions corrupting s0 or a0, but not
+other registers. OpenOCD currently only uses s0 in its program buffer routines.
+
+Signed-off-by: Tom Roberts <tomroberts@lowrisc.org>
+---
+ debug_rom/debug_rom.S  | 11 +++++++++--
+ debug_rom/debug_rom.h  |  2 +-
+ debug_rom/debug_rom.sv |  6 +++---
+ debug_rom/gen_rom.py   |  2 +-
+ 4 files changed, 14 insertions(+), 7 deletions(-)
+
+diff --git a/debug_rom/debug_rom.S b/debug_rom/debug_rom.S
+index 3a99e6b..089e043 100644
+--- a/debug_rom/debug_rom.S
++++ b/debug_rom/debug_rom.S
+@@ -60,11 +60,18 @@ entry_loop:
+         jal  zero, entry_loop
+ 
+ _exception:
+-        csrw CSR_DSCRATCH1, a0       // Save a0 to allow loading arbitrary DM offsets
++        // We can only get here due to an exception while in debug mode. Hence,
++        // we do not need to save a0 to a scratch register as it has already
++        // been saved on debug entry.
+         auipc a0, 0                  // Get POC
+         srli a0, a0, 12              // And throw away lower 12 bits to get the DM base
+         slli a0, a0, 12
+         sw   zero, EXCEPTION(a0)     // Let debug module know you got an exception.
++        // It is safe to always restore the scratch registers here as they must
++        // have been saved on debug entry. Restoring them here avoids issues
++        // with registers being overwritten by exceptions occuring during
++        // program buffer execution.
++        csrr s0, CSR_DSCRATCH0       // Restore s0 here
+         csrr a0, CSR_DSCRATCH1       // Restore a0 here
+         ebreak
+ 
+@@ -90,4 +97,4 @@ whereto:
+         //                Debug Module state machine tracks what is 'desired'.
+         //                We don't need/want to use jalr here because all of the
+         //                Variable ROM contents are set by
+-        //                Debug Module before setting the OK_GO byte.
+\ No newline at end of file
++        //                Debug Module before setting the OK_GO byte.
+diff --git a/debug_rom/debug_rom.h b/debug_rom/debug_rom.h
+index 2627a5d..ae5b42b 100644
+--- a/debug_rom/debug_rom.h
++++ b/debug_rom/debug_rom.h
+@@ -24,11 +24,11 @@ uint32_t reset_vec[reset_vec_size] = {
+     0x00247413,
+     0xfa041ce3,
+     0xfd5ff06f,
+-    0x7b351073,
+     0x00000517,
+     0x00c55513,
+     0x00c51513,
+     0x10052623,
++    0x7b202473,
+     0x7b302573,
+     0x00100073,
+     0x10052223,
+diff --git a/debug_rom/debug_rom.sv b/debug_rom/debug_rom.sv
+index 2723816..fdf2fe8 100644
+--- a/debug_rom/debug_rom.sv
++++ b/debug_rom/debug_rom.sv
+@@ -30,9 +30,9 @@ module debug_rom (
+     64'ha85ff06f_7b302573,
+     64'h7b202473_10052223,
+     64'h00100073_7b302573,
+-    64'h10052623_00c51513,
+-    64'h00c55513_00000517,
+-    64'h7b351073_fd5ff06f,
++    64'h7b202473_10052623,
++    64'h00c51513_00c55513,
++    64'h00000517_fd5ff06f,
+     64'hfa041ce3_00247413,
+     64'h40044403_00a40433,
+     64'hf1402473_02041c63,
+diff --git a/debug_rom/gen_rom.py b/debug_rom/gen_rom.py
+index 338abbb..b3ce019 100755
+--- a/debug_rom/gen_rom.py
++++ b/debug_rom/gen_rom.py
+@@ -66,7 +66,7 @@ $content
+   // the speculative fetch stage of the core
+   always_comb begin : p_outmux
+     rdata_o = '0;
+-    if (addr_q < $clog2(RomSize)'(RomSize)) begin
++    if (addr_q < $$clog2(RomSize)'(RomSize)) begin
+         rdata_o = mem[addr_q];
+     end
+   end
+-- 
+2.17.1
+
diff --git a/hw/vendor/patches/pulp_riscv_dbg/0011-abstract-cs-Do-not-execute-invalid-abstract-cmd.patch b/hw/vendor/patches/pulp_riscv_dbg/0011-abstract-cs-Do-not-execute-invalid-abstract-cmd.patch
new file mode 100644
index 0000000000000..0bb564b77ceac
--- /dev/null
+++ b/hw/vendor/patches/pulp_riscv_dbg/0011-abstract-cs-Do-not-execute-invalid-abstract-cmd.patch
@@ -0,0 +1,27 @@
+From 75f16162f8739c32d73ec2c38728532d6c494f80 Mon Sep 17 00:00:00 2001
+From: Tom Roberts <tomroberts@lowrisc.org>
+Date: Wed, 27 Nov 2019 14:07:28 +0000
+Subject: [PATCH 11/11] [abstract cs] Do not execute invalid abstract cmd
+
+If the command written is invalid, just set cmderr and do not attempt to
+execute it. This works around some timing issues in OpenOCD.
+---
+ src/dm_mem.sv | 2 +-
+ 1 file changed, 1 insertion(+), 1 deletion(-)
+
+diff --git a/src/dm_mem.sv b/src/dm_mem.sv
+index 5c361fc..49daa38 100644
+--- a/src/dm_mem.sv
++++ b/src/dm_mem.sv
+@@ -140,7 +140,7 @@ module dm_mem #(
+     case (state_q)
+       Idle: begin
+         cmdbusy_o = 1'b0;
+-        if (cmd_valid_i && halted_q_aligned[hartsel]) begin
++        if (cmd_valid_i && halted_q_aligned[hartsel] && !unsupported_command) begin
+           // give the go signal
+           state_d = Go;
+         end else if (cmd_valid_i) begin
+-- 
+2.17.1
+
diff --git a/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.S b/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.S
index 3a99e6b5a1be2..089e0438a3a02 100644
--- a/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.S
+++ b/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.S
@@ -60,11 +60,18 @@ entry_loop:
         jal  zero, entry_loop
 
 _exception:
-        csrw CSR_DSCRATCH1, a0       // Save a0 to allow loading arbitrary DM offsets
+        // We can only get here due to an exception while in debug mode. Hence,
+        // we do not need to save a0 to a scratch register as it has already
+        // been saved on debug entry.
         auipc a0, 0                  // Get POC
         srli a0, a0, 12              // And throw away lower 12 bits to get the DM base
         slli a0, a0, 12
         sw   zero, EXCEPTION(a0)     // Let debug module know you got an exception.
+        // It is safe to always restore the scratch registers here as they must
+        // have been saved on debug entry. Restoring them here avoids issues
+        // with registers being overwritten by exceptions occuring during
+        // program buffer execution.
+        csrr s0, CSR_DSCRATCH0       // Restore s0 here
         csrr a0, CSR_DSCRATCH1       // Restore a0 here
         ebreak
 
@@ -90,4 +97,4 @@ whereto:
         //                Debug Module state machine tracks what is 'desired'.
         //                We don't need/want to use jalr here because all of the
         //                Variable ROM contents are set by
-        //                Debug Module before setting the OK_GO byte.
\ No newline at end of file
+        //                Debug Module before setting the OK_GO byte.
diff --git a/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.h b/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.h
index 2627a5d0f93e9..ae5b42bbe04e9 100644
--- a/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.h
+++ b/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.h
@@ -24,11 +24,11 @@ uint32_t reset_vec[reset_vec_size] = {
     0x00247413,
     0xfa041ce3,
     0xfd5ff06f,
-    0x7b351073,
     0x00000517,
     0x00c55513,
     0x00c51513,
     0x10052623,
+    0x7b202473,
     0x7b302573,
     0x00100073,
     0x10052223,
diff --git a/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.sv b/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.sv
index 2723816f123c7..fdf2fe8a22a28 100644
--- a/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.sv
+++ b/hw/vendor/pulp_riscv_dbg/debug_rom/debug_rom.sv
@@ -30,9 +30,9 @@ module debug_rom (
     64'ha85ff06f_7b302573,
     64'h7b202473_10052223,
     64'h00100073_7b302573,
-    64'h10052623_00c51513,
-    64'h00c55513_00000517,
-    64'h7b351073_fd5ff06f,
+    64'h7b202473_10052623,
+    64'h00c51513_00c55513,
+    64'h00000517_fd5ff06f,
     64'hfa041ce3_00247413,
     64'h40044403_00a40433,
     64'hf1402473_02041c63,
diff --git a/hw/vendor/pulp_riscv_dbg/debug_rom/gen_rom.py b/hw/vendor/pulp_riscv_dbg/debug_rom/gen_rom.py
index 7577db09088e0..b3ce019436a10 100755
--- a/hw/vendor/pulp_riscv_dbg/debug_rom/gen_rom.py
+++ b/hw/vendor/pulp_riscv_dbg/debug_rom/gen_rom.py
@@ -7,7 +7,7 @@
 import binascii
 
 
-parser = argparse.ArgumentParser(description='Convert binary file to Verilog rom')
+parser = argparse.ArgumentParser(description='Convert binary file to verilog rom')
 parser.add_argument('filename', metavar='filename', nargs=1,
                    help='filename of input binary')
 
@@ -66,7 +66,7 @@
   // the speculative fetch stage of the core
   always_comb begin : p_outmux
     rdata_o = '0;
-    if (addr_q < $clog2(RomSize)'(RomSize)) begin
+    if (addr_q < $$clog2(RomSize)'(RomSize)) begin
         rdata_o = mem[addr_q];
     end
   end
diff --git a/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv b/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv
index 5c361fc024429..49daa38258eac 100644
--- a/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv
+++ b/hw/vendor/pulp_riscv_dbg/src/dm_mem.sv
@@ -140,7 +140,7 @@ module dm_mem #(
     case (state_q)
       Idle: begin
         cmdbusy_o = 1'b0;
-        if (cmd_valid_i && halted_q_aligned[hartsel]) begin
+        if (cmd_valid_i && halted_q_aligned[hartsel] && !unsupported_command) begin
           // give the go signal
           state_d = Go;
         end else if (cmd_valid_i) begin

PATCH_EOF
