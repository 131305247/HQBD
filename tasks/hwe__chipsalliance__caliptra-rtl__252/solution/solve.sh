#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/README.md b/README.md
index 7070e2e35..5b5ade8f8 100644
--- a/README.md
+++ b/README.md
@@ -14,7 +14,7 @@ See the License for the specific language governing permissions and<BR>
 limitations under the License.*_<BR>
 
 # **Caliptra Hands-On Guide** #
-_*Last Update: 2023/09/06*_
+_*Last Update: 2023/10/17*_
 
 
 ## **Tools Used** ##
@@ -37,6 +37,8 @@ Simulation:
    - `Version 2021.2.1` of AHB/APB models
  - UVM installation
    - `Version 1.1d`
+ - Mentor Graphics UVM-Frameworks
+   - `2022.3`
 
 Synthesis:
  - Synopsys DC
@@ -121,6 +123,9 @@ VF files provide absolute filepaths (prefixed by the `CALIPTRA_ROOT` environment
 The "Integration" sub-component contains the top-level fileset for Caliptra. `src/integration/config/compile.yml` defines the required filesets and sub-component dependencies for this build target. All of the files/dependencies are explicitly listed in `src/integration/config/caliptra_top_tb.vf`. Users may compile the entire design using only this VF filelist.<BR>
 
 
+## **Verilog File Lists** ##
+Verilog file lists are generated via VCS and included in the config directory for each unit. New files added to the design should be included in the vf list. They can be included manually or by using VCS to regenerate the vf file. File lists define the compilation sources (including all dependencies) required to build and simulate a given module or testbench, and should be used for simulation, lint, and synthesis.
+
 ## **Scripts Description** ##
 
 `demo.rdl`:Sample RDL file<BR>
@@ -142,10 +147,12 @@ The "Integration" sub-component contains the top-level fileset for Caliptra. `sr
 1. Setup tools, add to PATH (ensure riscv64-unknown-elf-gcc is also available)
 2. Define all environment variables above
     - For the initial test run after downloading repository, `iccm_lock` is recommended for TESTNAME
+    - See [Regression Tests](#Regression-Tests) for information about available tests.
 3. Create a run folder for build outputs (and cd to it)
 4. [OPTIONAL] By default, this run flow will use the riscv64 toolchain to compile test firmware (according to TESTNAME) into program.hex, iccm.hex, dccm.hex, and mailbox.hex. As a first pass, integrators may alternatively use the pre-built hexfiles for convenience (available for `iccm_lock` test). To do this, copy `iccm_lock.hex` to the run directory and rename to `program.hex`. `dccm.hex` should also be copied to the run directory, as-is. Use `touch iccm.hex mailbox.hex` to create empty hex files, as these are unnecessary for `iccm_lock` test.
 5. Invoke `${CALIPTRA_ROOT}/tools/scripts/Makefile` with target 'program.hex' to produce SRAM initialization files from the firmware found in `src/integration/test_suites/${TESTNAME}`
     - E.g.: `make -f ${CALIPTRA_ROOT}/tools/scripts/Makefile program.hex`
+    - NOTE: TESTNAME may also be overridden in the makefile command line invocation, e.g. `make -f ${CALIPTRA_ROOT}/tools/scripts/Makefile TESTNAME=iccm_lock program.hex`
 6. Compile complete project using `src/integration/config/caliptra_top_tb.vf` as a compilation target in VCS. When running the `vcs` command to generate simv, users should ensure that `caliptra_top_tb` is explicitly specified as the top-level component in their command to ensure this is the sole "top" that gets simulated.
 7. Simulate project with `caliptra_top_tb` as the top target
 
@@ -153,6 +160,7 @@ The "Integration" sub-component contains the top-level fileset for Caliptra. `sr
 1. Setup tools, add to PATH (ensure Verilator, GCC, and riscv64-unknown-elf-gcc are available)
 2. Define all environment variables above
     - For the initial test run after downloading repository, `iccm_lock` is recommended for TESTNAME
+    - See [Regression Tests](#Regression-Tests) for information about available tests.
 3. Create a run folder for build outputs
     - Recommended to place run folder under `${CALIPTRA_WORKSPACE}/scratch/$USER/verilator/<date>`
 4. [OPTIONAL] By default, this run flow will use the riscv64 toolchain to compile test firmware (according to TESTNAME) into program.hex, iccm.hex, dccm.hex, and mailbox.hex. As a first pass, integrators may alternatively use the pre-built hexfiles for convenience (available for `iccm_lock` test). To do this, copy `iccm_lock.hex` to the run directory and rename to `program.hex`. `dccm.hex` should also be copied to the run directory, as-is. Use `touch iccm.hex mailbox.hex` to create empty hex files, as these are unnecessary for `iccm_lock` test.
@@ -178,20 +186,38 @@ The UVM Framework generation tool was used to create the baseline UVM testbench
 **Prerequisites**:<BR>
 - QVIP 2021.2.1 for Mentor Graphics (provides the AHB/APB VIP)
 - UVM 1.1d installation
+- Mentor Graphics UVM-Framework installation
 
 Steps:<BR>
 1. Compile UVM 1.1d library
-2. Compile the AHB/APB QVIP source
-3. Compile the UVMF wrapper for APB/AHB in Caliptra/src/libs/uvmf
-4. Compile the `verification_ip` provided for `soc_ifc` found in `Caliptra/src/soc_ifc/uvmf_soc_ifc`
-5. Compile the `caliptra_top` testbench found in `Caliptra/src/integration/uvmf_caliptra_top`
-6. `Caliptra/src/integration/uvmf_caliptra_top/uvmf_template_output/project_benches/caliptra_top/tb/testbench/hdl_top.sv` is the top-level TB wrapper for the system
-7. Select a test to run from the set of tests in `Caliptra/src/integration/uvmf_caliptra_top/uvmf_template_output/project_benches/caliptra_top/tb/tests/src`
-8. Provide `+UVM_TESTNAME=<test>` argument to simulation
+1. Compile the AHB/APB QVIP source
+1. Compile the Mentor Graphics UVM-Frameworks base library
+1. Compile the UVMF wrapper for APB/AHB in Caliptra/src/libs/uvmf
+1. Compile the `verification_ip` provided for `soc_ifc` found in `Caliptra/src/soc_ifc/uvmf_soc_ifc`
+1. Compile the `caliptra_top` testbench found in `Caliptra/src/integration/uvmf_caliptra_top`
+1. `Caliptra/src/integration/uvmf_caliptra_top/uvmf_template_output/project_benches/caliptra_top/tb/testbench/hdl_top.sv` is the top-level TB wrapper for the system
+1. Compile the validation firmware (as described in [Regression Tests](#Regression-Tests)) that will run on Caliptra's embedded RISC-V core
+    - The expected output products are `program.hex`, `caliptra_fmc.hex`, `caliptra_rt.hex` and must be placed in the simulation run directory
+    - `make -f ${CALIPTRA_ROOT}/tools/scripts/Makefile TESTNAME=caliptra_top program.hex`
+    - `make -f ${CALIPTRA_ROOT}/tools/scripts/Makefile TESTNAME=caliptra_fmc caliptra_fmc.hex`
+    - `make -f ${CALIPTRA_ROOT}/tools/scripts/Makefile TESTNAME=caliptra_rt  caliptra_rt.hex`
+1. Select a test to run from the set of tests in `Caliptra/src/integration/uvmf_caliptra_top/uvmf_template_output/project_benches/caliptra_top/tb/tests/src`
+1. Provide `+UVM_TESTNAME=<test>` argument to simulation
 
 ## **Regression Tests** ##
 
-Only tests from the L0 Regression List should be run. 
+### Standalone SystemVerilog Testbench Regression ###
+Only tests from the L0 Regression List should be run.
+The list is defined in the file [L0_regression.yml](https://github.com/chipsalliance/caliptra-rtl/blob/main/src/integration/stimulus/L0_regression.yml)
+
+### UVM Regression ###
+The UVM simulation environment for `caliptra_top` uses a special set of validation firmware to generate stimulus as required for the test plan. This firmware suite is found in `src/integration/test_suites` and includes:
+ - `caliptra_top`: A C-based program that emulates a minimal set of bringup functions similar to the function of the ROM. This C file transitions very early to either a the FMC image or Runtime image based on bringup (reset reason) conditions.
+ - `caliptra_fmc`: A C-based program that emulates the functionality of the First Mutable Code. In this reduced-functionality validation implementation, the FMC code is a simple intermediary that runs from ICCM and serves to boot the Runtime Firmware.
+ - `caliptra_rt`: A C-based program that emulates the functionality of the production Runtime code. This program receives and services interrupts, defines a minimal Non-Maskable Interrupt handler, generates FW resets as needed, processes mailbox commands (generated through the UVM validation test plan), and runs some baseline Watchdog Timer testing.
+
+These three programs are designed to be run within the context of a UVM simulation, and will fail to generate meaningful stimulus in the standalone `caliptra_top_tb` test.
+
 ## **NOTES** ##
 
 * The internal registers are auto rendered at the [GitHub page](https://chipsalliance.github.io/caliptra-rtl/main/internal-regs)
diff --git a/docs/Caliptra_Integration_Specification.pdf b/docs/Caliptra_Integration_Specification.pdf
deleted file mode 100755
index 0cc3f9ebe..000000000
Binary files a/docs/Caliptra_Integration_Specification.pdf and /dev/null differ
diff --git a/src/caliptra_prim/rtl/caliptra_prim_assert.sv b/src/caliptra_prim/rtl/caliptra_prim_assert.sv
index 7a91601a9..7ab0e3bc7 100644
--- a/src/caliptra_prim/rtl/caliptra_prim_assert.sv
+++ b/src/caliptra_prim/rtl/caliptra_prim_assert.sv
@@ -49,8 +49,8 @@
 // Static assertions for checks inside SV packages. If the conditions is not true, this will
 // trigger an error during elaboration.
 `define CALIPTRA_ASSERT_STATIC_IN_PACKAGE(__name, __prop)              \
-  function automatic bit assert_static_in_package_``__name();          \
-    bit unused_bit [((__prop) ? 1 : -1)];                              \
+  function automatic logic assert_static_in_package_``__name();        \
+    logic unused_bit [((__prop) ? 1 : -1)];                            \
     unused_bit = '{default: 1'b0};                                     \
     return unused_bit[0];                                              \
   endfunction
diff --git a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_cold_rst_sequence.svh b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_cold_rst_sequence.svh
index 90d0a06a9..7e32d9da8 100644
--- a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_cold_rst_sequence.svh
+++ b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_cold_rst_sequence.svh
@@ -252,6 +252,16 @@ class kv_wr_rd_cold_rst_sequence #(
 
         join
         active_phase.reset;
+        configuration.kv_rst_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_sha512_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_doe_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_key_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_block_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_sha512_block_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_privkey_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_seed_read_agent_config.wait_for_num_clocks(1000);
     endtask
 
 endclass
\ No newline at end of file
diff --git a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_clear_rst_sequence.svh b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_clear_rst_sequence.svh
index 48cfbaf03..114d7a2c0 100644
--- a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_clear_rst_sequence.svh
+++ b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_clear_rst_sequence.svh
@@ -204,7 +204,7 @@ class kv_wr_rd_debug_lock_clear_rst_sequence #(
                     endcase
                 kv_warm_rst_seq.start(configuration.kv_rst_agent_config.sequencer);
             
-            fork
+            // fork
             // begin
                 // //Write to all entries
                 // for (write_entry = 0; write_entry < KV_NUM_KEYS; write_entry++) begin
@@ -215,7 +215,7 @@ class kv_wr_rd_debug_lock_clear_rst_sequence #(
                 //     end
                 // end
             // end             
-            begin
+            // begin
                 //Read all entries
                 for (read_entry = 0; read_entry < KV_NUM_KEYS; read_entry++) begin
                     for (read_offset = 0; read_offset < KV_NUM_DWORDS; read_offset++) begin
@@ -224,7 +224,7 @@ class kv_wr_rd_debug_lock_clear_rst_sequence #(
                         sha512_block_read_seq.start(configuration.kv_sha512_block_read_agent_config.sequencer);
                     end
                 end
-            end
-        join
+            // end
+        // join
     endtask
 endclass
\ No newline at end of file
diff --git a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_sequence.svh b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_sequence.svh
index 12ce1eab2..00e97ce95 100644
--- a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_sequence.svh
+++ b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_lock_sequence.svh
@@ -157,7 +157,7 @@ class kv_wr_rd_debug_lock_sequence #(
                     endcase
                 
             
-            fork
+        // fork
             // begin
                 // //Write to all entries
                 // for (write_entry = 0; write_entry < KV_NUM_KEYS; write_entry++) begin
@@ -168,7 +168,7 @@ class kv_wr_rd_debug_lock_sequence #(
                 //     end
                 // end
             // end             
-            begin
+            // begin
                 //Read all entries
                 for (read_entry = 0; read_entry < KV_NUM_KEYS; read_entry++) begin
                     for (read_offset = 0; read_offset < KV_NUM_DWORDS; read_offset++) begin
@@ -177,7 +177,7 @@ class kv_wr_rd_debug_lock_sequence #(
                         sha512_block_read_seq.start(configuration.kv_sha512_block_read_agent_config.sequencer);
                     end
                 end
-            end
-        join
+            // end
+        // join
     endtask
 endclass
\ No newline at end of file
diff --git a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_sequence.svh b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_sequence.svh
index dcadcfcf1..1e7bb375a 100644
--- a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_sequence.svh
+++ b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_debug_sequence.svh
@@ -167,5 +167,15 @@ class kv_wr_rd_debug_sequence #(
                 end
             end
         join
+        configuration.kv_rst_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_sha512_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_doe_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_key_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_block_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_sha512_block_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_privkey_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_seed_read_agent_config.wait_for_num_clocks(1000);
     endtask
 endclass
\ No newline at end of file
diff --git a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_rst_sequence.svh b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_rst_sequence.svh
index 9bf46403f..173f61e47 100644
--- a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_rst_sequence.svh
+++ b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/environment_packages/kv_env_pkg/src/kv_wr_rd_rst_sequence.svh
@@ -192,6 +192,17 @@ class kv_wr_rd_rst_sequence #(
 
         join
         active_phase.reset;
+        configuration.kv_rst_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_sha512_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_doe_write_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_key_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_hmac_block_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_sha512_block_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_privkey_read_agent_config.wait_for_num_clocks(1000);
+        configuration.kv_ecc_seed_read_agent_config.wait_for_num_clocks(1000);
+        
     endtask
 
 endclass
\ No newline at end of file
diff --git a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/interface_packages/kv_read_pkg/src/kv_read_transaction_coverage.svh b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/interface_packages/kv_read_pkg/src/kv_read_transaction_coverage.svh
index 83a9258f0..1e05201f3 100644
--- a/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/interface_packages/kv_read_pkg/src/kv_read_transaction_coverage.svh
+++ b/src/keyvault/uvmf_kv/uvmf_template_output/verification_ip/interface_packages/kv_read_pkg/src/kv_read_transaction_coverage.svh
@@ -30,7 +30,7 @@
 //
 //
 
-covergroup rd_data(input logic rd_data_bit);
+covergroup rd_data with function sample(input logic rd_data_bit);
   option.per_instance = 1;
   value: coverpoint rd_data_bit;
   transition:  coverpoint rd_data_bit {
@@ -55,7 +55,7 @@ class kv_read_transaction_coverage #(
   T coverage_trans;
 
   // pragma uvmf custom class_item_additional begin
-  rd_data rd_data_bus[KV_DATA_W];
+  rd_data rd_data_bus[KV_DATA_W-1:0];
   // pragma uvmf custom class_item_additional end
   
   // ****************************************************************************
@@ -83,6 +83,7 @@ class kv_read_transaction_coverage #(
   function new(string name="", uvm_component parent=null);
     super.new(name,parent);
     kv_read_transaction_cg=new;
+    foreach(coverage_trans.read_data[i]) rd_data_bus[i] = new;
     //`uvm_warning("COVERAGE_MODEL_REVIEW", "A covergroup has been constructed which may need review because of either generation or re-generation with merging.  Please note that transaction variables added as a result of re-generation and merging are not automatically added to the covergroup.  Remove this warning after the covergroup has been reviewed.")
   endfunction
 
@@ -92,6 +93,7 @@ class kv_read_transaction_coverage #(
   //
   function void build_phase(uvm_phase phase);
     kv_read_transaction_cg.set_inst_name($sformatf("kv_read_transaction_cg_%s",get_full_name()));
+    foreach(coverage_trans.read_data[i]) rd_data_bus[i].set_inst_name($sformatf("rd_data_bus[%0d]_%s",i,get_full_name()));
   endfunction
 
   // ****************************************************************************
@@ -104,11 +106,8 @@ class kv_read_transaction_coverage #(
     `uvm_info("COV","Received transaction",UVM_HIGH);
     coverage_trans = t;
 
-    foreach(rd_data_bus[i]) rd_data_bus[i] = new(coverage_trans.read_data[i]);
-    foreach(rd_data_bus[i]) rd_data_bus[i].set_inst_name($sformatf("rd_data_bus[%0d]_%s",i,get_full_name()));
-
     kv_read_transaction_cg.sample();
-    foreach(rd_data_bus[i]) rd_data_bus[i].sample();
+    foreach(rd_data_bus[i]) rd_data_bus[i].sample(coverage_trans.read_data[i]);
   endfunction
 
 endclass
diff --git a/src/lc_ctrl/rtl/lc_ctrl_reg_pkg.sv b/src/lc_ctrl/rtl/lc_ctrl_reg_pkg.sv
index d8850eaf4..42823c762 100644
--- a/src/lc_ctrl/rtl/lc_ctrl_reg_pkg.sv
+++ b/src/lc_ctrl/rtl/lc_ctrl_reg_pkg.sv
@@ -268,7 +268,7 @@ package lc_ctrl_reg_pkg;
   parameter logic [31:0] LC_CTRL_MANUF_STATE_7_RESVAL = 32'h 0;
 
   // Register index
-  typedef enum int {
+  typedef enum logic [31:0] {
     LC_CTRL_ALERT_TEST,
     LC_CTRL_STATUS,
     LC_CTRL_CLAIM_TRANSITION_IF,
diff --git a/src/soc_ifc/rtl/mbox.sv b/src/soc_ifc/rtl/mbox.sv
index 2413f6954..a70ea6890 100644
--- a/src/soc_ifc/rtl/mbox.sv
+++ b/src/soc_ifc/rtl/mbox.sv
@@ -269,14 +269,13 @@ always_comb begin : mbox_fsm_combo
             end
             if (arc_FORCE_MBOX_UNLOCK) begin
                 mbox_fsm_ns = MBOX_IDLE;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
                 mbox_protocol_error_nxt = '{default: 0};
             end
         end
         MBOX_RDY_FOR_DLEN: begin
             if (arc_MBOX_RDY_FOR_DLEN_MBOX_RDY_FOR_DATA) begin
                 mbox_fsm_ns = MBOX_RDY_FOR_DATA;
+                rst_mbox_wrptr = 1;
             end
             else if (arc_MBOX_RDY_FOR_DLEN_MBOX_ERROR) begin
                 mbox_fsm_ns = MBOX_ERROR;
@@ -284,8 +283,6 @@ always_comb begin : mbox_fsm_combo
             end
             if (arc_FORCE_MBOX_UNLOCK) begin
                 mbox_fsm_ns = MBOX_IDLE;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
                 mbox_protocol_error_nxt = '{default: 0};
             end
         end
@@ -312,8 +309,6 @@ always_comb begin : mbox_fsm_combo
                 mbox_fsm_ns = MBOX_IDLE;
                 inc_wrptr = 0;
                 inc_rdptr = 0;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
                 mbox_protocol_error_nxt = '{default: 0};
             end
         end
@@ -326,8 +321,6 @@ always_comb begin : mbox_fsm_combo
             inc_wrptr = hwif_out.mbox_datain.datain.swmod & ~req_data.soc_req;
             if (arc_MBOX_EXECUTE_UC_MBOX_IDLE) begin
                 mbox_fsm_ns = MBOX_IDLE;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
             end
             else if (arc_MBOX_EXECUTE_UC_MBOX_EXECUTE_SOC) begin
                 mbox_fsm_ns = MBOX_EXECUTE_SOC;
@@ -342,8 +335,6 @@ always_comb begin : mbox_fsm_combo
                 mbox_fsm_ns = MBOX_IDLE;
                 inc_wrptr = 0;
                 inc_rdptr = 0;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
                 mbox_protocol_error_nxt = '{default: 0};
             end
         end
@@ -356,8 +347,6 @@ always_comb begin : mbox_fsm_combo
             inc_rdptr = (dmi_inc_rdptr | (hwif_out.mbox_dataout.dataout.swacc & req_data.soc_req & valid_receiver));
             if (arc_MBOX_EXECUTE_SOC_MBOX_IDLE) begin
                 mbox_fsm_ns = MBOX_IDLE;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
             end
             else if (arc_MBOX_EXECUTE_SOC_MBOX_EXECUTE_UC) begin
                 mbox_fsm_ns = MBOX_EXECUTE_UC;
@@ -372,8 +361,6 @@ always_comb begin : mbox_fsm_combo
                 mbox_fsm_ns = MBOX_IDLE;
                 inc_wrptr = 0;
                 inc_rdptr = 0;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
                 mbox_protocol_error_nxt = '{default: 0};
             end
         end
@@ -381,8 +368,6 @@ always_comb begin : mbox_fsm_combo
             mbox_protocol_error_nxt = '{default: 0};
             if (arc_FORCE_MBOX_UNLOCK) begin
                 mbox_fsm_ns = MBOX_IDLE;
-                rst_mbox_wrptr = 1;
-                rst_mbox_rdptr = 1;
                 mbox_protocol_error_nxt = '{default: 0};
             end
         end
@@ -415,6 +400,7 @@ always_ff @(posedge clk or negedge rst_b) begin
         mbox_wr_full <= '0;
         mbox_rdptr <= '0;
         mbox_rd_full <= '0;
+        mbox_rd_valid_f <= '0;
         mbox_protocol_sram_rd_f <= '0;
         dlen_in_dws <= '0;
         mbox_protocol_error <= '0;
diff --git a/src/soc_ifc/rtl/soc_ifc_top.sv b/src/soc_ifc/rtl/soc_ifc_top.sv
index 618c2eea5..02ac2942d 100644
--- a/src/soc_ifc/rtl/soc_ifc_top.sv
+++ b/src/soc_ifc/rtl/soc_ifc_top.sv
@@ -376,13 +376,15 @@ soc_ifc_arb #(
     .sha_error(sha_error),
     //FUNC reg inf
     .soc_ifc_reg_req_dv(soc_ifc_reg_req_dv), 
-    .soc_ifc_reg_req_hold(1'b0),
+    .soc_ifc_reg_req_hold(soc_ifc_reg_req_hold),
     .soc_ifc_reg_req_data(soc_ifc_reg_req_data),
     .soc_ifc_reg_rdata(soc_ifc_reg_rdata),
     .soc_ifc_reg_error(soc_ifc_reg_error)
 
 );
 
+always_comb soc_ifc_reg_req_hold = 1'b0;
+
 
 //Functional Registers and Fuses
 //This module contains the functional registers maintained by the Caliptra Mailbox
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_cbs_mbox_csr_mbox_status_status.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_cbs_mbox_csr_mbox_status_status.svh
index 0e27ee264..e5e19fe41 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_cbs_mbox_csr_mbox_status_status.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_cbs_mbox_csr_mbox_status_status.svh
@@ -32,7 +32,15 @@ class soc_ifc_reg_delay_job_mbox_csr_mbox_status_status extends soc_ifc_reg_dela
                 return;
             end
         end
-        if (rm.mbox_lock.lock.get_mirrored_value()) begin
+        if (rm.mbox_fn_state_sigs.mbox_error) begin
+            // NOTE: This is due to a logic bug in mbox.sv. Regular state transitions
+            //       take priority over error state transitions, so if an arc_..._ERROR state
+            //       goes high at the same time as that state's normal arc_<next_state> signal,
+            //       RTL won't go to the ERROR state as predicted.
+            //       Flag this as an error here, that will cause regression failures until fixed.
+            `uvm_error("SOC_IFC_REG_DELAY_JOB", $sformatf("While running [%s] (scheduled due to access against mbox_status on map [%p]), functional state value detected as: %p. Skipping delay job state transitions. This is a known RTL bug in mbox.sv", this.get_type_name(), map.get_name(), rm.mbox_fn_state_sigs))
+        end
+        else if (rm.mbox_lock.lock.get_mirrored_value()) begin
             rm.mbox_status.mbox_fsm_ps.predict(state_nxt, .kind(UVM_PREDICT_READ), .path(UVM_PREDICT), .map(map));
             if (state_nxt == MBOX_EXECUTE_SOC) begin
                 rm.mbox_fn_state_sigs = '{soc_done_stage: 1'b1, default: 1'b0};
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_delay_job_intr_block_rf_ext.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_delay_job_intr_block_rf_ext.svh
index bc8f55aaf..c5b982007 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_delay_job_intr_block_rf_ext.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_delay_job_intr_block_rf_ext.svh
@@ -36,6 +36,10 @@ class soc_ifc_reg_delay_job_intr_block_rf_ext extends soc_ifc_reg_delay_job;
             // Wait for all predictor callbacks to run for every intr bit accessed
             // during the current clock cycle, so mirrors are up to date
             uvm_wait_for_nba_region();
+            // There might be delay_jobs running additional bit updates
+            // at this point, so wait again
+            // FIXME -- find a better way to capture field updates at each clock edge
+            uvm_wait_for_nba_region();
             // Snapshot of current value, since next cycle may see value changes again
             val_sts_reg = sts_reg.get_mirrored_value();
             val_en_reg  = en_reg .get_mirrored_value();
@@ -47,7 +51,7 @@ class soc_ifc_reg_delay_job_intr_block_rf_ext extends soc_ifc_reg_delay_job;
 
     virtual task do_job();
         `uvm_info("SOC_IFC_REG_DELAY_JOB", $sformatf("Running delayed job for %s", req_fld.get_full_name()), UVM_MEDIUM)
-        if (!/*val_sts_glb*/sts_glb.get_mirrored_value() && |(val_sts_reg/*sts_reg.get_mirrored_value()*/ & val_en_reg/*en_reg.get_mirrored_value()*/) /*&& val_en_glb / * en_glb.get_mirrored_value()*/) begin
+        if (!sts_glb.get_mirrored_value() && |(val_sts_reg & val_en_reg)) begin
             sts_glb.predict(1'b1);
             `uvm_info("SOC_IFC_REG_DELAY_JOB",
                       $sformatf("post_predict called through map [%p] on %s results in interrupt status bit being set to 0x%0x. Values: en_reg(latched) [0x%0x(0x%0x)] sts_reg [0x%0x(0x%0x)] en_glb [0x%0x(0x%0x)] sts_glb [0x%0x(0x%0x)]",
@@ -58,7 +62,7 @@ class soc_ifc_reg_delay_job_intr_block_rf_ext extends soc_ifc_reg_delay_job;
                                 sts_glb.get_mirrored_value(), val_sts_glb),
                       UVM_MEDIUM)
         end
-        else if (/*val_sts_glb*/sts_glb.get_mirrored_value() && !(|(val_sts_reg/*sts_reg.get_mirrored_value()*/ & val_en_reg/*en_reg.get_mirrored_value()*/) /*&& val_en_glb / * en_glb.get_mirrored_value()*/)) begin
+        else if (sts_glb.get_mirrored_value() && !(|(val_sts_reg & val_en_reg))) begin
             sts_glb.predict(1'b0);
             `uvm_info("SOC_IFC_REG_DELAY_JOB",
                       $sformatf("post_predict called through map [%p] on %s results in interrupt status bit being cleared to 0x%0x. Values: en_reg(latched) [0x%0x(0x%0x)] sts_reg [0x%0x(0x%0x)] en_glb [0x%0x(0x%0x)] sts_glb [0x%0x(0x%0x)]",
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_model_top_pkg.sv b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_model_top_pkg.sv
index ed868206a..34e7253b4 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_model_top_pkg.sv
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/registers/soc_ifc_reg_model_top_pkg.sv
@@ -386,6 +386,13 @@ package soc_ifc_reg_model_top_pkg;
         uvm_event mbox_lock_clr_miss;
         uvm_event mbox_datain_to_dataout_predict;
 
+        // This semaphore is a necessary workaround for a known bug in the UVM
+        // library uvm_reg class, as described here:
+        // https://forums.accellera.org/topic/7037-register-write-clobbers-simultaneous-access-in-multi-threaded-testbench/
+        // Essentially, the uvm_reg native atomic fails to correctly arbitrate
+        // between multiple contending accessors in separate threads.
+        semaphore mbox_datain_sem;
+
         // This tracks expected functionality of the mailbox in a way that is
         // agnostic to the internal state machine implementation and strictly
         // observes the mailbox specification. This is what a more rigorous
@@ -403,6 +410,7 @@ package soc_ifc_reg_model_top_pkg;
             mbox_fn_state_sigs = '{mbox_idle: 1'b1, default: 1'b0};
             mbox_lock_clr_miss = new("mbox_lock_clr_miss");
             mbox_datain_to_dataout_predict = new("mbox_datain_to_dataout_predict");
+            mbox_datain_sem = new(1);
         endfunction : new
 
         // FIXME Manually maintaining a list here of registers that are configured
@@ -459,6 +467,9 @@ package soc_ifc_reg_model_top_pkg;
             mbox_resp_q.delete();
             mbox_lock_clr_miss.reset();
             mbox_datain_to_dataout_predict.reset();
+            // In case any active sequences claimed the semaphore but didn't relinquish it.
+            void'(mbox_datain_sem.try_get());
+            mbox_datain_sem.put();
 
             // Mailbox State Changes
             // TODO what to do for FW update?
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_handler_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_handler_sequence.svh
index 608f241e2..87fad7657 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_handler_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_handler_sequence.svh
@@ -219,7 +219,7 @@ task soc_ifc_env_cptra_mbox_handler_sequence::handler_setup();
     report_reg_sts(reg_sts, "notif_internal_intr_r");
     // Clear errors
     if (err_rsp_count) begin
-        `uvm_warning("CPTRA_MBOX_HANDLER", "Did not expect to receive any new cptra_status err interrupt transactions at sequence entry!")
+        `uvm_info("CPTRA_MBOX_HANDLER", "Received new cptra_status err interrupt transactions at sequence entry! Is this run in a multi-agent context?", UVM_LOW)
         err_rsp_count = 0;
     end
     reg_model.soc_ifc_reg_rm.intr_block_rf_ext.error_internal_intr_r.read(reg_sts, data, UVM_FRONTDOOR, reg_model.soc_ifc_AHB_map, this);
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_interference_handler_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_interference_handler_sequence.svh
index 755c60628..76a06bec8 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_interference_handler_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/cptra/soc_ifc_env_cptra_mbox_interference_handler_sequence.svh
@@ -33,7 +33,7 @@ class soc_ifc_env_cptra_mbox_interference_handler_sequence extends soc_ifc_env_c
 
   extern virtual task mbox_wait_for_command(output op_sts_e op_sts);
   extern virtual task mbox_wait_and_force_unlock();
-  extern virtual task burst_random_reg_accesses(uvm_event stop);
+  extern virtual task burst_random_reg_accesses(uvm_event stop, ref process this_proc);
 
   rand uvm_reg_data_t data;
   rand uvm_reg_addr_t mem_offset;
@@ -120,29 +120,39 @@ endtask
 task soc_ifc_env_cptra_mbox_interference_handler_sequence::mbox_wait_and_force_unlock();
     uvm_reg_data_t data;
     mbox_fsm_state_e state;
-    uvm_event force_unlock_delay_complete = new("force_unlock_delay_complete");
+    process rand_reg_axs_proc;
+    uvm_event halt_rand_reg_accesses = new("halt_rand_reg_accesses");
 
     // Start the unlock proc prior to burst accesses so that the parent
     // sequence knows to wait for AHB traffic to complete before ending the
     // sequence
     unlock_proc_active = 1'b1;
+    `uvm_info("CPTRA_MBOX_HANDLER", $sformatf("Starting mbox_wait_and_force_unlock with inject_force_unlock [%d] force_unlock_delay_cycles [%0d]", inject_force_unlock, force_unlock_delay_cycles), UVM_MEDIUM)
 
     // Wait...
     // If force unlock is disabled, this task will only exit upon detecting
     // an ERROR that requires servicing, whereupon force_unlock will still
     // be set to recover. In either case, only an event resulting in force
     // unlock causes this routine to break
-    force_unlock_delay_complete.reset();
+    halt_rand_reg_accesses.reset();
     fork
         begin
+            wait(rand_reg_axs_proc != null);
             if (inject_force_unlock) begin
                 configuration.soc_ifc_ctrl_agent_config.wait_for_num_clocks(force_unlock_delay_cycles);
+                halt_rand_reg_accesses.trigger();
+                while(rand_reg_axs_proc.status() != process::WAITING)
+                    configuration.soc_ifc_ctrl_agent_config.wait_for_num_clocks(1);
             end
             else begin
                 `uvm_info("CPTRA_MBOX_HANDLER", "Not injecting force unlock - burst random reg accesses until any err interrupt is observed", UVM_HIGH)
                 forever begin
                     if (err_rsp_count > 0 && cptra_status_agent_rsp_seq.rsp.soc_ifc_err_intr_pending) begin
                         `uvm_info("CPTRA_MBOX_HANDLER", "Received soc_ifc_err_intr, clearing and (if needed) proceeding to mbox_unlock", UVM_MEDIUM)
+                        // Pause rand reg accesses while servicing interrupt
+                        halt_rand_reg_accesses.trigger();
+                        while(rand_reg_axs_proc.status() != process::WAITING)
+                            configuration.soc_ifc_ctrl_agent_config.wait_for_num_clocks(1);
                         // Read and clear any error interrupts
                         reg_model.soc_ifc_reg_rm.intr_block_rf_ext.error_internal_intr_r.read(reg_sts, data, UVM_FRONTDOOR, reg_model.soc_ifc_AHB_map, this);
                         report_reg_sts(reg_sts, "error_internal_intr_r");
@@ -152,6 +162,7 @@ task soc_ifc_env_cptra_mbox_interference_handler_sequence::mbox_wait_and_force_u
                         err_rsp_count = 0;
                         // Next, check if we need to proceed to mbox_unlock step
                         if (!data[reg_model.soc_ifc_reg_rm.intr_block_rf_ext.error_internal_intr_r.error_cmd_fail_sts.get_lsb_pos()]) begin
+                            halt_rand_reg_accesses.reset();
                             continue;
                         end
                         reg_model.mbox_csr_rm.mbox_status.read(reg_sts, data, UVM_FRONTDOOR, reg_model.soc_ifc_AHB_map, this);
@@ -168,9 +179,9 @@ task soc_ifc_env_cptra_mbox_interference_handler_sequence::mbox_wait_and_force_u
                     end
                 end
             end
-            force_unlock_delay_complete.trigger();
+            rand_reg_axs_proc.kill();
         end
-        burst_random_reg_accesses(force_unlock_delay_complete);
+        burst_random_reg_accesses(halt_rand_reg_accesses, rand_reg_axs_proc);
     join
 
     // After waiting the requisite number of cycles, check mbox_status.
@@ -211,7 +222,7 @@ endtask
 //              intermixed with random delays, until the input event
 //              is triggered.
 //==========================================
-task soc_ifc_env_cptra_mbox_interference_handler_sequence::burst_random_reg_accesses(uvm_event stop);
+task soc_ifc_env_cptra_mbox_interference_handler_sequence::burst_random_reg_accesses(uvm_event stop, ref process this_proc);
     int unsigned burst_length;
     int unsigned delay_cycles;
 
@@ -225,6 +236,7 @@ task soc_ifc_env_cptra_mbox_interference_handler_sequence::burst_random_reg_acce
     uvm_reg_data_t rand_data;
     uvm_status_e   rand_sts;
 
+    this_proc = process::self();
     reg_model.soc_ifc_AHB_map.get_registers(regs, UVM_HIER);
 
     // Registers we won't randomly access due to side-effects
@@ -249,6 +261,7 @@ task soc_ifc_env_cptra_mbox_interference_handler_sequence::burst_random_reg_acce
                                                               delay_cycles inside {[1:500]};})
             `uvm_error("CPTRA_MBOX_HANDLER", "Failed to randomize burst_length and delay_cycles")
         else begin
+            `uvm_info("CPTRA_MBOX_HANDLER", $sformatf("Beginning random AHB burst with delay_cycles [%d] burst_length [%d]", delay_cycles, burst_length), UVM_HIGH)
             for (ii=0; ii<burst_length; ii++) begin: XFER_LOOP
                 // Do random access to soc_ifc to trigger arb logic as cptra sequence processes
                 // incoming mailbox command
@@ -263,12 +276,12 @@ task soc_ifc_env_cptra_mbox_interference_handler_sequence::burst_random_reg_acce
                     else                      regs[reg_select].write(rand_sts, rand_data, UVM_FRONTDOOR, reg_model.soc_ifc_AHB_map, this);
                     report_reg_sts(rand_sts, regs[reg_select].get_name());
                 end
-                if (stop.is_on()) return;
+                if (stop.is_on()) stop.wait_off();
             end
         end
         for (ii=delay_cycles; ii > 0; ii--) begin
             configuration.soc_ifc_ctrl_agent_config.wait_for_num_clocks(1);
-            if (stop.is_on()) return;
+            if (stop.is_on()) stop.wait_off();
         end
     end
 endtask
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_overflow_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_overflow_sequence.svh
index 9f06602ab..f30a64077 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_overflow_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_overflow_sequence.svh
@@ -63,11 +63,15 @@ task soc_ifc_env_mbox_dlen_overflow_sequence::mbox_push_datain();
             if (!std::randomize(data)) `uvm_error("MBOX_SEQ", "Failed to randomize data")
         end
         `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii/4, data), UVM_DEBUG)
+        reg_model.mbox_csr_rm.mbox_datain_sem.get();
         reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+        reg_model.mbox_csr_rm.mbox_datain_sem.put();
         report_reg_sts(reg_sts, "mbox_datain");
         if (!pauser_used_is_valid() && retry_failed_reg_axs) begin
             `uvm_info("MBOX_SEQ", "Re-do datain write with valid PAUSER", UVM_HIGH)
+            reg_model.mbox_csr_rm.mbox_datain_sem.get();
             reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(FORCE_VALID_PAUSER)));
+            reg_model.mbox_csr_rm.mbox_datain_sem.put();
             report_reg_sts(reg_sts, "mbox_datain");
         end
     end
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_underflow_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_underflow_sequence.svh
index 1777a7d57..70c1aed9e 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_underflow_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_dlen_underflow_sequence.svh
@@ -61,11 +61,15 @@ task soc_ifc_env_mbox_dlen_underflow_sequence::mbox_push_datain();
             if (!std::randomize(data)) `uvm_error("MBOX_SEQ", "Failed to randomize data")
         end
         `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii/4, data), UVM_DEBUG)
+        reg_model.mbox_csr_rm.mbox_datain_sem.get();
         reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+        reg_model.mbox_csr_rm.mbox_datain_sem.put();
         report_reg_sts(reg_sts, "mbox_datain");
         if (!pauser_used_is_valid() && retry_failed_reg_axs) begin
             `uvm_info("MBOX_SEQ", "Re-do datain write with valid PAUSER", UVM_HIGH)
+            reg_model.mbox_csr_rm.mbox_datain_sem.get();
             reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(FORCE_VALID_PAUSER)));
+            reg_model.mbox_csr_rm.mbox_datain_sem.put();
             report_reg_sts(reg_sts, "mbox_datain");
         end
     end
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_max_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_max_sequence.svh
index a57976374..f53828d64 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_max_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_max_sequence.svh
@@ -52,12 +52,16 @@ task soc_ifc_env_mbox_max_sequence::mbox_push_datain();
     if (!std::randomize(data)) `uvm_error("MBOX_SEQ", "Failed to randomize data")
 
     `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii/4, data), UVM_DEBUG)
+    reg_model.mbox_csr_rm.mbox_datain_sem.get();
     reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+    reg_model.mbox_csr_rm.mbox_datain_sem.put();
     report_reg_sts(reg_sts, "mbox_datain");
     if (!pauser_used_is_valid() && retry_failed_reg_axs) begin
         `uvm_info("MBOX_SEQ", "Re-do datain write with valid PAUSER", UVM_HIGH)
+        reg_model.mbox_csr_rm.mbox_datain_sem.get();
         reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(FORCE_VALID_PAUSER)));
+        reg_model.mbox_csr_rm.mbox_datain_sem.put();
         report_reg_sts(reg_sts, "mbox_datain");
     end
   end
-endtask
\ No newline at end of file
+endtask
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_min_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_min_sequence.svh
index 1cb78434c..3f74c7fe3 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_min_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_min_sequence.svh
@@ -51,12 +51,16 @@ task soc_ifc_env_mbox_min_sequence::mbox_push_datain();
     if (!std::randomize(data)) `uvm_error("MBOX_SEQ", "Failed to randomize data")
 
     `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii/4, data), UVM_DEBUG)
+    reg_model.mbox_csr_rm.mbox_datain_sem.get();
     reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+    reg_model.mbox_csr_rm.mbox_datain_sem.put();
     report_reg_sts(reg_sts, "mbox_datain");
     if (!pauser_used_is_valid() && retry_failed_reg_axs) begin
         `uvm_info("MBOX_SEQ", "Re-do datain write with valid PAUSER", UVM_HIGH)
+        reg_model.mbox_csr_rm.mbox_datain_sem.get();
         reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(FORCE_VALID_PAUSER)));
+        reg_model.mbox_csr_rm.mbox_datain_sem.put();
         report_reg_sts(reg_sts, "mbox_datain");
     end
   end
-endtask
\ No newline at end of file
+endtask
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_real_fw_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_real_fw_sequence.svh
index 3b8134b3f..45d4bd280 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_real_fw_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_real_fw_sequence.svh
@@ -77,7 +77,9 @@ task soc_ifc_env_mbox_real_fw_sequence::mbox_push_datain();
     for (ii=0; ii < firmware_end_dw; ii++) begin
         data = uvm_reg_data_t'({fw_img[ii][3],fw_img[ii][2],fw_img[ii][1],fw_img[ii][0]});
         `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii, data), UVM_DEBUG)
+        reg_model.mbox_csr_rm.mbox_datain_sem.get();
         reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+        reg_model.mbox_csr_rm.mbox_datain_sem.put();
         report_reg_sts(reg_sts, "mbox_datain");
     end
 endtask
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_rom_fw_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_rom_fw_sequence.svh
index 5e265b325..d269ac052 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_rom_fw_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_rom_fw_sequence.svh
@@ -67,7 +67,9 @@ task soc_ifc_env_mbox_rom_fw_sequence::mbox_push_datain();
             `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii, data), UVM_LOW)
         else
             `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii, data), UVM_DEBUG)
+        reg_model.mbox_csr_rm.mbox_datain_sem.get();
         reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+        reg_model.mbox_csr_rm.mbox_datain_sem.put();
         report_reg_sts(reg_sts, "mbox_datain");
     end
 endtask
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sequence_base.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sequence_base.svh
index 166e40bc7..2e7d04680 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sequence_base.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sequence_base.svh
@@ -439,12 +439,16 @@ task soc_ifc_env_mbox_sequence_base::mbox_push_datain();
             if (!std::randomize(data)) `uvm_error("MBOX_SEQ", "Failed to randomize data")
         end
         `uvm_info("MBOX_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii/4, data), UVM_DEBUG)
+        reg_model.mbox_csr_rm.mbox_datain_sem.get();
         reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+        reg_model.mbox_csr_rm.mbox_datain_sem.put();
         report_reg_sts(reg_sts, "mbox_datain");
         if (!pauser_used_is_valid() && retry_failed_reg_axs) begin
             if (rand_delay_en) do_rand_delay(1, data_delay);
             `uvm_info("MBOX_SEQ", "Re-do datain write with valid PAUSER", UVM_HIGH)
+            reg_model.mbox_csr_rm.mbox_datain_sem.get();
             reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(FORCE_VALID_PAUSER)));
+            reg_model.mbox_csr_rm.mbox_datain_sem.put();
             report_reg_sts(reg_sts, "mbox_datain");
         end
         if (rand_delay_en) do_rand_delay(1, data_delay);
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sha_accel_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sha_accel_sequence.svh
index aa6f609cf..724ab6d49 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sha_accel_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_sha_accel_sequence.svh
@@ -167,7 +167,9 @@ task soc_ifc_env_mbox_sha_accel_sequence::mbox_push_datain();
     //sha_block_start_dw = this.start_addr >> 2;
 
     //write the start address into the first dword
+    reg_model.mbox_csr_rm.mbox_datain_sem.get();
     reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(this.start_addr), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+    reg_model.mbox_csr_rm.mbox_datain_sem.put();
     report_reg_sts(reg_sts, "mbox_datain");
 
     //pad the data until start address
@@ -183,7 +185,9 @@ task soc_ifc_env_mbox_sha_accel_sequence::mbox_push_datain();
         for (ii=most_sig_dword; ii >= 0 ; ii--) begin
             data = sha_block_data[ii];
             `uvm_info("SHA_ACCEL_SEQ", $sformatf("[Iteration: %0d] Sending datain: 0x%x", ii, data), UVM_DEBUG)
+            reg_model.mbox_csr_rm.mbox_datain_sem.get();
             reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+            reg_model.mbox_csr_rm.mbox_datain_sem.put();
             report_reg_sts(reg_sts, "mbox_datain");
         end
     end
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh
index 6b46cd035..49b827b0c 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/sequences/mbox/soc_ifc/soc_ifc_env_mbox_uc_reg_access_sequence.svh
@@ -109,7 +109,9 @@ task soc_ifc_env_mbox_uc_reg_access_sequence::mbox_push_datain();
     uvm_reg_data_t data;
     for (int i = 0; i < num_reg; i++) begin
       data = uvm_reg_data_t'(reg_addr[i]);
+      reg_model.mbox_csr_rm.mbox_datain_sem.get();
       reg_model.mbox_csr_rm.mbox_datain.write(reg_sts, uvm_reg_data_t'(data), UVM_FRONTDOOR, reg_model.soc_ifc_APB_map, this, .extension(get_rand_user(PAUSER_PROB_DATAIN)));
+      reg_model.mbox_csr_rm.mbox_datain_sem.put();
       report_reg_sts(reg_sts, "mbox_datain");
     end
 
diff --git a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh
index 7a9a43cd0..543a5e7e6 100644
--- a/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh
+++ b/src/soc_ifc/uvmf_soc_ifc/uvmf_template_output/verification_ip/environment_packages/soc_ifc_env_pkg/src/soc_ifc_predictor.svh
@@ -1954,6 +1954,10 @@ class soc_ifc_predictor #(
                         next_step = '{dlen_wr: 1'b1, default: 1'b0};
                     else if (p_soc_ifc_rm.mbox_csr_rm.mbox_fn_state_sigs.soc_receive_stage)
                         next_step = '{resp_dlen_wr: 1'b1, default: 1'b0};
+                    else begin
+                        next_step = '{null_action: 1'b1, default: 1'b0};
+                        `uvm_info("PRED_APB", $sformatf("Logging unexpected step %p; access to %s while in state %p", next_step, axs_reg.get_name(), p_soc_ifc_rm.mbox_csr_rm.mbox_fn_state_sigs), UVM_LOW)
+                    end
                     `uvm_info("PRED_APB", $sformatf("Logged mailbox step [%p]", next_step), UVM_HIGH)
                 end
                 else if (apb_txn.read_or_write == APB3_TRANS_READ) begin
@@ -2609,7 +2613,7 @@ task soc_ifc_predictor::poll_and_run_delay_jobs();
                     int idx[$];
                     time end_time;
                     running_dly_jobs.push_back(process::self()); // This tracks all the delay_jobs that are pending so they can be clobbered on rst
-                    `uvm_info("PRED_DLY", $sformatf("Doing delay of %0d cycles before running delay job with signature: %s", job.get_delay_cycles(), job.get_name()), UVM_HIGH/*UVM_FULL*/)
+                    `uvm_info("PRED_DLY", $sformatf("Doing delay of %0d cycles before running delay job with signature: %s", job.get_delay_cycles(), job.get_type_name()), UVM_HIGH/*UVM_FULL*/)
                     end_time = $time + 10*job.get_delay_cycles();
                     job_end_count[end_time] += 1;
                     // delay cycles reported as 0's based value, since 1-cycle delay
diff --git a/tools/scripts/Makefile b/tools/scripts/Makefile
index 6a7efb724..3a629eb77 100755
--- a/tools/scripts/Makefile
+++ b/tools/scripts/Makefile
@@ -56,7 +56,8 @@ COMP_LIB_NAMES := aes \
 		  sha256 \
 		  sha512 \
 		  soc_ifc \
-		  clk_gate
+		  clk_gate \
+		  wdt
 COMP_LIBS := $(foreach name, $(COMP_LIB_NAMES), $(CALIPTRA_ROOT)/src/integration/test_suites/libs/$(name))
 HEADER_FILES := $(INCLUDES_DIR)/caliptra_defines.h \
 		$(INCLUDES_DIR)/defines.h \

PATCH_EOF
