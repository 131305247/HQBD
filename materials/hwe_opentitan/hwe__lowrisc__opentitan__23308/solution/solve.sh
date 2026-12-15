#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/top_earlgrey/BUILD b/hw/top_earlgrey/BUILD
index 34e405aa60378..d4628a9e091fd 100644
--- a/hw/top_earlgrey/BUILD
+++ b/hw/top_earlgrey/BUILD
@@ -95,7 +95,7 @@ fpga_cw310(
     testonly = True,
     base = ":fpga_cw310_test_rom",
     exec_env = "fpga_cw310_rom_with_fake_keys",
-    manifest = "//sw/device/silicon_creator/rom_ext:manifest_standard",
+    manifest = "//sw/device/silicon_creator/rom_ext:manifest",
     rom = select({
         "//signing:test_keys": "//sw/device/silicon_creator/rom:rom_with_fake_keys",
         "//conditions:default": "//sw/device/silicon_creator/rom:rom_with_real_keys",
@@ -116,7 +116,7 @@ fpga_cw310(
         "//sw/device/lib/arch:fpga_cw310",
     ],
     linker_script = "//sw/device/lib/testing/test_framework:ottf_ld_silicon_owner_slot_a",
-    manifest = "//sw/device/silicon_owner:manifest_standard",
+    manifest = "//sw/device/silicon_owner:manifest",
     otp = "//sw/device/silicon_creator/rom_ext/e2e:otp_img_secret2_locked_rma",
     param = {
         "interface": "cw310",
@@ -140,7 +140,7 @@ fpga_cw310(
     base = ":fpga_cw310",
     base_bitstream = "//hw/bitstream/hyperdebug:bitstream",
     exec_env = "fpga_hyper310_rom_with_fake_keys",
-    manifest = "//sw/device/silicon_creator/rom_ext:manifest_standard",
+    manifest = "//sw/device/silicon_creator/rom_ext:manifest",
     otp = "//hw/ip/otp_ctrl/data:img_rma",
     otp_mmi = "//hw/bitstream/hyperdebug:otp_mmi",
     param = {
@@ -170,7 +170,7 @@ fpga_cw310(
         "//sw/device/lib/arch:fpga_cw310",
     ],
     linker_script = "//sw/device/lib/testing/test_framework:ottf_ld_silicon_owner_slot_a",
-    manifest = "//sw/device/silicon_owner:manifest_standard",
+    manifest = "//sw/device/silicon_owner:manifest",
     otp = "//sw/device/silicon_creator/rom_ext/e2e:otp_img_secret2_locked_rma",
     param = {
         "interface": "hyper310",
@@ -304,7 +304,7 @@ fpga_cw340(
     base = ":fpga_cw340",
     base_bitstream = "//hw/bitstream/cw340:bitstream",
     exec_env = "fpga_cw340_rom_with_fake_keys",
-    manifest = "//sw/device/silicon_creator/rom_ext:manifest_standard",
+    manifest = "//sw/device/silicon_creator/rom_ext:manifest",
     otp = "//hw/ip/otp_ctrl/data:img_rma",
     otp_mmi = "//hw/bitstream/cw340:otp_mmi",
     rom = "//sw/device/silicon_creator/rom:rom_with_fake_keys",
@@ -337,7 +337,7 @@ silicon(
         "//sw/device/lib/arch:silicon",
     ],
     linker_script = "//sw/device/lib/testing/test_framework:ottf_ld_silicon_creator_slot_a",
-    manifest = "//sw/device/silicon_creator/rom_ext:manifest_standard",
+    manifest = "//sw/device/silicon_creator/rom_ext:manifest",
     param = {
         "interface": "teacup",
         "exit_success": DEFAULT_TEST_SUCCESS_MSG,
@@ -370,7 +370,7 @@ silicon(
         "//sw/device/lib/arch:silicon",
     ],
     linker_script = "//sw/device/lib/testing/test_framework:ottf_ld_silicon_owner_slot_a",
-    manifest = "//sw/device/silicon_owner:manifest_standard",
+    manifest = "//sw/device/silicon_owner:manifest",
     param = {
         "interface": "teacup",
         "exit_success": DEFAULT_TEST_SUCCESS_MSG,
diff --git a/rules/opentitan.bzl b/rules/opentitan.bzl
index 597385928d5c9..292abb791196e 100644
--- a/rules/opentitan.bzl
+++ b/rules/opentitan.bzl
@@ -999,7 +999,7 @@ def opentitan_flash_binary(
         signed = True,
         sim_otp = None,
         testonly = False,
-        manifest = "//sw/device/silicon_creator/rom_ext:manifest_standard",
+        manifest = "//sw/device/silicon_creator/rom_ext:manifest",
         **kwargs):
     """A helper macro for generating OpenTitan binary artifacts for flash.
 
diff --git a/signing/examples/BUILD b/signing/examples/BUILD
index 29e25aab4be99..b8e84cb567483 100644
--- a/signing/examples/BUILD
+++ b/signing/examples/BUILD
@@ -13,7 +13,7 @@ offline_presigning_artifacts(
     srcs = [
         "//sw/device/examples/hello_world",
     ],
-    manifest = "//sw/device/silicon_creator/rom_ext:manifest_standard",
+    manifest = "//sw/device/silicon_creator/rom_ext:manifest",
     # To sign with real keys, replace the rsa_key with the label of a real
     # key (e.g. //sw/device/silicon_creator/rom/keys/real/rsa:earlgrey_a0_test_0).
     # This is left as a fake key so that the presigning artifacts will be
diff --git a/sw/device/silicon_creator/lib/manifest_def.c b/sw/device/silicon_creator/lib/manifest_def.c
index 9e16b2d23fb28..0f341c5a86264 100644
--- a/sw/device/silicon_creator/lib/manifest_def.c
+++ b/sw/device/silicon_creator/lib/manifest_def.c
@@ -12,6 +12,7 @@
 extern char _manifest_code_start[];
 extern char _manifest_code_end[];
 extern char _manifest_entry_point[];
+extern char _manifest_address_translation[];
 
 /**
  * Manifest definition.
@@ -32,6 +33,7 @@ OT_USED OT_SECTION(".manifest") static manifest_t kManifest_ = {
     .code_start = (uint32_t)_manifest_code_start,
     .code_end = (uint32_t)_manifest_code_end,
     .entry_point = (uint32_t)_manifest_entry_point,
+    .address_translation = (uint32_t)_manifest_address_translation,
 };
 
 const manifest_t *manifest_def_get(void) { return &kManifest_; }
diff --git a/sw/device/silicon_creator/rom_ext/BUILD b/sw/device/silicon_creator/rom_ext/BUILD
index e774b532b34e7..dfd491f9ec095 100644
--- a/sw/device/silicon_creator/rom_ext/BUILD
+++ b/sw/device/silicon_creator/rom_ext/BUILD
@@ -284,8 +284,7 @@ cc_library(
 )
 
 manifest(d = {
-    "name": "manifest_standard",
-    "address_translation": hex(CONST.HARDENED_FALSE),
+    "name": "manifest",
     "identifier": hex(CONST.ROM_EXT),
     "visibility": ["//visibility:public"],
     "version_major": ROM_EXT_VERSION.MAJOR,
@@ -293,12 +292,6 @@ manifest(d = {
     "security_version": ROM_EXT_VERSION.SECURITY,
 })
 
-manifest(d = {
-    "name": "manifest_virtual",
-    "address_translation": hex(CONST.HARDENED_TRUE),
-    "identifier": hex(CONST.ROM_EXT),
-})
-
 opentitan_binary(
     name = "rom_ext_slot_a",
     exec_env = [
@@ -308,7 +301,7 @@ opentitan_binary(
         "//hw/top_earlgrey:silicon_creator",
     ],
     linker_script = ":ld_slot_a",
-    manifest = ":manifest_standard",
+    manifest = ":manifest",
     rsa_key = select({
         "//signing:test_keys": {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
         "//conditions:default": {"//sw/device/silicon_creator/rom/keys/real/rsa:keyset": "earlgrey_a0_test_0"},
@@ -332,7 +325,7 @@ opentitan_binary(
         "//hw/top_earlgrey:silicon_creator",
     ],
     linker_script = ":ld_slot_b",
-    manifest = ":manifest_standard",
+    manifest = ":manifest",
     rsa_key = select({
         "//signing:test_keys": {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
         "//conditions:default": {"//sw/device/silicon_creator/rom/keys/real/rsa:keyset": "earlgrey_a0_test_0"},
@@ -355,7 +348,7 @@ opentitan_binary(
         "//hw/top_earlgrey:silicon_creator",
     ],
     linker_script = ":ld_slot_virtual",
-    manifest = ":manifest_virtual",
+    manifest = ":manifest",
     rsa_key = select({
         "//signing:test_keys": {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
         "//conditions:default": {"//sw/device/silicon_creator/rom/keys/real/rsa:keyset": "earlgrey_a0_test_0"},
diff --git a/sw/device/silicon_creator/rom_ext/defs.bzl b/sw/device/silicon_creator/rom_ext/defs.bzl
index 839e8f0f67154..f8c6ea953b8a8 100644
--- a/sw/device/silicon_creator/rom_ext/defs.bzl
+++ b/sw/device/silicon_creator/rom_ext/defs.bzl
@@ -17,3 +17,9 @@ ROM_EXT_VERSION = struct(
     MINOR = "2",
     SECURITY = "1",
 )
+
+SLOTS = [
+    "a",
+    "b",
+    "virtual",
+]
diff --git a/sw/device/silicon_creator/rom_ext/proda/BUILD b/sw/device/silicon_creator/rom_ext/proda/BUILD
index a74856e9d0da8..847ef0c2d541d 100644
--- a/sw/device/silicon_creator/rom_ext/proda/BUILD
+++ b/sw/device/silicon_creator/rom_ext/proda/BUILD
@@ -10,6 +10,7 @@ load("@rules_pkg//pkg:tar.bzl", "pkg_tar")
 load(
     "//sw/device/silicon_creator/rom_ext:defs.bzl",
     "ROM_EXT_VERSION",
+    "SLOTS",
     "secver_write_selection",
 )
 
@@ -24,7 +25,6 @@ LINK_ORDER = [
 
 manifest(d = {
     "name": "manifest_proda",
-    "address_translation": hex(CONST.HARDENED_FALSE),
     "identifier": hex(CONST.ROM_EXT),
     "manuf_state_creator": hex(CONST.MANUF_STATE.PRODA),
     "version_major": ROM_EXT_VERSION.MAJOR,
@@ -38,77 +38,47 @@ manifest(d = {
 # in the manifest definition).  You can manually create such a bitstream with:
 #
 # bazel build //hw/bitstream/universal:splice --//hw/bitstream/universal:env=//hw/top_earlgrey:fpga_cw310_sival
-opentitan_binary(
-    name = "rom_ext_fake_prod_signed_slot_a",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-        "//hw/top_earlgrey:sim_dv_base",
-        "//hw/top_earlgrey:sim_verilator_base",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_a",
-    linkopts = LINK_ORDER,
-    manifest = ":manifest_proda",
-    rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/proda/keys",
-    ],
-)
-
-opentitan_binary(
-    name = "rom_ext_fake_prod_signed_slot_b",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-        "//hw/top_earlgrey:sim_dv_base",
-        "//hw/top_earlgrey:sim_verilator_base",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_b",
-    linkopts = LINK_ORDER,
-    manifest = ":manifest_proda",
-    rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/proda/keys",
-    ],
-)
-
-opentitan_binary(
-    name = "rom_ext_real_prod_signed_slot_a",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_a",
-    linkopts = LINK_ORDER,
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/proda/keys",
-    ],
-)
+[
+    opentitan_binary(
+        name = "rom_ext_fake_prod_signed_slot_{}".format(slot),
+        exec_env = [
+            "//hw/top_earlgrey:silicon_creator",
+            "//hw/top_earlgrey:fpga_cw310",
+            "//hw/top_earlgrey:sim_dv_base",
+            "//hw/top_earlgrey:sim_verilator_base",
+        ],
+        linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_{}".format(slot),
+        linkopts = LINK_ORDER,
+        manifest = ":manifest_proda",
+        rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
+        deps = [
+            "//sw/device/lib/crt",
+            "//sw/device/silicon_creator/lib:manifest_def",
+            "//sw/device/silicon_creator/rom_ext",
+            "//sw/device/silicon_creator/rom_ext/proda/keys",
+        ],
+    )
+    for slot in SLOTS
+]
 
-opentitan_binary(
-    name = "rom_ext_real_prod_signed_slot_b",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_b",
-    linkopts = LINK_ORDER,
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/proda/keys",
-    ],
-)
+[
+    opentitan_binary(
+        name = "rom_ext_real_prod_signed_slot_{}".format(slot),
+        exec_env = [
+            "//hw/top_earlgrey:silicon_creator",
+            "//hw/top_earlgrey:fpga_cw310",
+        ],
+        linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_{}".format(slot),
+        linkopts = LINK_ORDER,
+        deps = [
+            "//sw/device/lib/crt",
+            "//sw/device/silicon_creator/lib:manifest_def",
+            "//sw/device/silicon_creator/rom_ext",
+            "//sw/device/silicon_creator/rom_ext/proda/keys",
+        ],
+    )
+    for slot in SLOTS
+]
 
 offline_presigning_artifacts(
     name = "presigning",
@@ -116,6 +86,7 @@ offline_presigning_artifacts(
     srcs = [
         ":rom_ext_real_prod_signed_slot_a",
         ":rom_ext_real_prod_signed_slot_b",
+        ":rom_ext_real_prod_signed_slot_virtual",
     ],
     manifest = ":manifest_proda",
     rsa_key = {
diff --git a/sw/device/silicon_creator/rom_ext/prodc/BUILD b/sw/device/silicon_creator/rom_ext/prodc/BUILD
index fac3bd494e807..9606467111b8a 100644
--- a/sw/device/silicon_creator/rom_ext/prodc/BUILD
+++ b/sw/device/silicon_creator/rom_ext/prodc/BUILD
@@ -10,6 +10,7 @@ load("@rules_pkg//pkg:tar.bzl", "pkg_tar")
 load(
     "//sw/device/silicon_creator/rom_ext:defs.bzl",
     "ROM_EXT_VERSION",
+    "SLOTS",
     "secver_write_selection",
 )
 
@@ -24,7 +25,6 @@ LINK_ORDER = [
 
 manifest(d = {
     "name": "manifest_prodc",
-    "address_translation": hex(CONST.HARDENED_FALSE),
     "identifier": hex(CONST.ROM_EXT),
     "manuf_state_creator": hex(CONST.MANUF_STATE.PRODC),
     "version_major": ROM_EXT_VERSION.MAJOR,
@@ -38,77 +38,47 @@ manifest(d = {
 # in the manifest definition).  You can manually create such a bitstream with:
 #
 # bazel build //hw/bitstream/universal:splice --//hw/bitstream/universal:env=//hw/top_earlgrey:fpga_cw310_sival
-opentitan_binary(
-    name = "rom_ext_fake_prod_signed_slot_a",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-        "//hw/top_earlgrey:sim_dv_base",
-        "//hw/top_earlgrey:sim_verilator_base",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_a",
-    linkopts = LINK_ORDER,
-    manifest = ":manifest_prodc",
-    rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_2": "prod_key_2"},
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/prodc/keys",
-    ],
-)
-
-opentitan_binary(
-    name = "rom_ext_fake_prod_signed_slot_b",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-        "//hw/top_earlgrey:sim_dv_base",
-        "//hw/top_earlgrey:sim_verilator_base",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_b",
-    linkopts = LINK_ORDER,
-    manifest = ":manifest_prodc",
-    rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_2": "prod_key_2"},
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/prodc/keys",
-    ],
-)
-
-opentitan_binary(
-    name = "rom_ext_real_prod_signed_slot_a",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_a",
-    linkopts = LINK_ORDER,
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/prodc/keys",
-    ],
-)
+[
+    opentitan_binary(
+        name = "rom_ext_fake_prod_signed_slot_{}".format(slot),
+        exec_env = [
+            "//hw/top_earlgrey:silicon_creator",
+            "//hw/top_earlgrey:fpga_cw310",
+            "//hw/top_earlgrey:sim_dv_base",
+            "//hw/top_earlgrey:sim_verilator_base",
+        ],
+        linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_{}".format(slot),
+        linkopts = LINK_ORDER,
+        manifest = ":manifest_prodc",
+        rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_2": "prod_key_2"},
+        deps = [
+            "//sw/device/lib/crt",
+            "//sw/device/silicon_creator/lib:manifest_def",
+            "//sw/device/silicon_creator/rom_ext",
+            "//sw/device/silicon_creator/rom_ext/prodc/keys",
+        ],
+    )
+    for slot in SLOTS
+]
 
-opentitan_binary(
-    name = "rom_ext_real_prod_signed_slot_b",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_b",
-    linkopts = LINK_ORDER,
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/prodc/keys",
-    ],
-)
+[
+    opentitan_binary(
+        name = "rom_ext_real_prod_signed_slot_{}".format(slot),
+        exec_env = [
+            "//hw/top_earlgrey:silicon_creator",
+            "//hw/top_earlgrey:fpga_cw310",
+        ],
+        linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_{}".format(slot),
+        linkopts = LINK_ORDER,
+        deps = [
+            "//sw/device/lib/crt",
+            "//sw/device/silicon_creator/lib:manifest_def",
+            "//sw/device/silicon_creator/rom_ext",
+            "//sw/device/silicon_creator/rom_ext/prodc/keys",
+        ],
+    )
+    for slot in SLOTS
+]
 
 offline_presigning_artifacts(
     name = "presigning",
@@ -116,6 +86,7 @@ offline_presigning_artifacts(
     srcs = [
         ":rom_ext_real_prod_signed_slot_a",
         ":rom_ext_real_prod_signed_slot_b",
+        ":rom_ext_real_prod_signed_slot_virtual",
     ],
     manifest = ":manifest_prodc",
     rsa_key = {
diff --git a/sw/device/silicon_creator/rom_ext/rom_ext_common.ld b/sw/device/silicon_creator/rom_ext/rom_ext_common.ld
index f3989e894a02e..b46d41e4bd18c 100644
--- a/sw/device/silicon_creator/rom_ext/rom_ext_common.ld
+++ b/sw/device/silicon_creator/rom_ext/rom_ext_common.ld
@@ -47,6 +47,14 @@ _manifest_code_end = _text_end - _rom_ext_start_address;
  * slot for use in the manifest.
  */
 _manifest_entry_point = _rom_ext_start_boot - _rom_ext_start_address;
+/*
+ * The value kHardenedBoolFalse (0x1d4) is selected if the code is linked in
+ * the flash region.  Otherwise, the value kHardenedBoolTrue (0x739) is
+ * selected.
+ */
+_manifest_address_translation = (_text_start >= ORIGIN(eflash) &&
+                                 _text_start < (ORIGIN(eflash)
+                                              + LENGTH(eflash))) ? 0x1d4 : 0x739;
 
 
 /**
diff --git a/sw/device/silicon_creator/rom_ext/sival/BUILD b/sw/device/silicon_creator/rom_ext/sival/BUILD
index db3f3a3869f63..65eda3cecc358 100644
--- a/sw/device/silicon_creator/rom_ext/sival/BUILD
+++ b/sw/device/silicon_creator/rom_ext/sival/BUILD
@@ -9,6 +9,7 @@ load("//rules:signing.bzl", "offline_presigning_artifacts", "offline_signature_a
 load(
     "//sw/device/silicon_creator/rom_ext:defs.bzl",
     "ROM_EXT_VERSION",
+    "SLOTS",
     "secver_write_selection",
 )
 load("@rules_pkg//pkg:tar.bzl", "pkg_tar")
@@ -24,7 +25,6 @@ LINK_ORDER = [
 
 manifest(d = {
     "name": "manifest_sival",
-    "address_translation": hex(CONST.HARDENED_FALSE),
     "identifier": hex(CONST.ROM_EXT),
     "manuf_state_creator": hex(CONST.MANUF_STATE.SIVAL),
     "version_major": ROM_EXT_VERSION.MAJOR,
@@ -38,77 +38,47 @@ manifest(d = {
 # in the manifest definition).  You can manually create such a bitstream with:
 #
 # bazel build //hw/bitstream/universal:splice --//hw/bitstream/universal:env=//hw/top_earlgrey:fpga_cw310_sival
-opentitan_binary(
-    name = "rom_ext_fake_prod_signed_slot_a",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-        "//hw/top_earlgrey:sim_dv_base",
-        "//hw/top_earlgrey:sim_verilator_base",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_a",
-    linkopts = LINK_ORDER,
-    manifest = ":manifest_sival",
-    rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/sival/keys",
-    ],
-)
-
-opentitan_binary(
-    name = "rom_ext_fake_prod_signed_slot_b",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-        "//hw/top_earlgrey:sim_dv_base",
-        "//hw/top_earlgrey:sim_verilator_base",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_b",
-    linkopts = LINK_ORDER,
-    manifest = ":manifest_sival",
-    rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/sival/keys",
-    ],
-)
-
-opentitan_binary(
-    name = "rom_ext_real_prod_signed_slot_a",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_a",
-    linkopts = LINK_ORDER,
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/sival/keys",
-    ],
-)
+[
+    opentitan_binary(
+        name = "rom_ext_fake_prod_signed_slot_{}".format(slot),
+        exec_env = [
+            "//hw/top_earlgrey:silicon_creator",
+            "//hw/top_earlgrey:fpga_cw310",
+            "//hw/top_earlgrey:sim_dv_base",
+            "//hw/top_earlgrey:sim_verilator_base",
+        ],
+        linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_{}".format(slot),
+        linkopts = LINK_ORDER,
+        manifest = ":manifest_sival",
+        rsa_key = {"//sw/device/silicon_creator/rom/keys/fake/rsa:prod_private_key_0": "prod_key_0"},
+        deps = [
+            "//sw/device/lib/crt",
+            "//sw/device/silicon_creator/lib:manifest_def",
+            "//sw/device/silicon_creator/rom_ext",
+            "//sw/device/silicon_creator/rom_ext/sival/keys",
+        ],
+    )
+    for slot in SLOTS
+]
 
-opentitan_binary(
-    name = "rom_ext_real_prod_signed_slot_b",
-    exec_env = [
-        "//hw/top_earlgrey:silicon_creator",
-        "//hw/top_earlgrey:fpga_cw310",
-    ],
-    linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_b",
-    linkopts = LINK_ORDER,
-    deps = [
-        "//sw/device/lib/crt",
-        "//sw/device/silicon_creator/lib:manifest_def",
-        "//sw/device/silicon_creator/rom_ext",
-        "//sw/device/silicon_creator/rom_ext/sival/keys",
-    ],
-)
+[
+    opentitan_binary(
+        name = "rom_ext_real_prod_signed_slot_{}".format(slot),
+        exec_env = [
+            "//hw/top_earlgrey:silicon_creator",
+            "//hw/top_earlgrey:fpga_cw310",
+        ],
+        linker_script = "//sw/device/silicon_creator/rom_ext:ld_slot_{}".format(slot),
+        linkopts = LINK_ORDER,
+        deps = [
+            "//sw/device/lib/crt",
+            "//sw/device/silicon_creator/lib:manifest_def",
+            "//sw/device/silicon_creator/rom_ext",
+            "//sw/device/silicon_creator/rom_ext/sival/keys",
+        ],
+    )
+    for slot in SLOTS
+]
 
 offline_presigning_artifacts(
     name = "presigning",
@@ -116,6 +86,7 @@ offline_presigning_artifacts(
     srcs = [
         ":rom_ext_real_prod_signed_slot_a",
         ":rom_ext_real_prod_signed_slot_b",
+        ":rom_ext_real_prod_signed_slot_virtual",
     ],
     manifest = ":manifest_sival",
     rsa_key = {
diff --git a/sw/device/silicon_owner/BUILD b/sw/device/silicon_owner/BUILD
index 81c9d09719e75..b17278b30bf76 100644
--- a/sw/device/silicon_owner/BUILD
+++ b/sw/device/silicon_owner/BUILD
@@ -8,15 +8,7 @@ load("//rules:manifest.bzl", "manifest")
 package(default_visibility = ["//visibility:public"])
 
 manifest({
-    "name": "manifest_standard",
-    "address_translation": hex(CONST.HARDENED_FALSE),
-    "identifier": hex(CONST.OWNER),
-    "visibility": ["//visibility:public"],
-})
-
-manifest({
-    "name": "manifest_virtual",
-    "address_translation": hex(CONST.HARDENED_TRUE),
+    "name": "manifest",
     "identifier": hex(CONST.OWNER),
     "visibility": ["//visibility:public"],
 })
diff --git a/sw/device/silicon_owner/bare_metal/BUILD b/sw/device/silicon_owner/bare_metal/BUILD
index f4862de9f4252..58d4c3bad6530 100644
--- a/sw/device/silicon_owner/bare_metal/BUILD
+++ b/sw/device/silicon_owner/bare_metal/BUILD
@@ -58,14 +58,7 @@ cc_library(
 )
 
 manifest({
-    "name": "manifest_standard",
-    "address_translation": hex(CONST.HARDENED_FALSE),
-    "identifier": hex(CONST.OWNER),
-})
-
-manifest({
-    "name": "manifest_virtual",
-    "address_translation": hex(CONST.HARDENED_TRUE),
+    "name": "manifest",
     "identifier": hex(CONST.OWNER),
 })
 
@@ -77,7 +70,7 @@ opentitan_binary(
         "//hw/top_earlgrey:fpga_cw310_rom_ext",
     ],
     linker_script = ":ld_slot_a",
-    manifest = ":manifest_standard",
+    manifest = ":manifest",
     deps = [
         ":bare_metal",
         "//sw/device/lib/crt",
@@ -93,7 +86,7 @@ opentitan_binary(
         "//hw/top_earlgrey:fpga_cw310_rom_ext",
     ],
     linker_script = ":ld_slot_b",
-    manifest = ":manifest_standard",
+    manifest = ":manifest",
     deps = [
         ":bare_metal",
         "//sw/device/lib/crt",
@@ -109,7 +102,7 @@ opentitan_binary(
         "//hw/top_earlgrey:fpga_cw310_rom_ext",
     ],
     linker_script = ":ld_slot_virtual",
-    manifest = ":manifest_virtual",
+    manifest = ":manifest",
     deps = [
         ":bare_metal",
         "//sw/device/lib/crt",
@@ -150,7 +143,7 @@ opentitan_test(
         "//hw/top_earlgrey:fpga_cw310_rom_ext": None,
     },
     linker_script = "//sw/device/lib/testing/test_framework:ottf_ld_silicon_owner_slot_virtual",
-    manifest = ":manifest_virtual",
+    manifest = ":manifest",
     deps = [
         "//sw/device/lib/testing/test_framework:ottf_main",
     ],
diff --git a/sw/device/silicon_owner/bare_metal/bare_metal_common.ld b/sw/device/silicon_owner/bare_metal/bare_metal_common.ld
index 7be8c034d6a03..0ceebbd71e6d9 100644
--- a/sw/device/silicon_owner/bare_metal/bare_metal_common.ld
+++ b/sw/device/silicon_owner/bare_metal/bare_metal_common.ld
@@ -41,6 +41,14 @@ _manifest_code_end = _text_end - _slot_start_address;
  * slot for use in the manifest.
  */
 _manifest_entry_point = _start_boot - _slot_start_address;
+/*
+ * The value kHardenedBoolFalse (0x1d4) is selected if the code is linked in
+ * the flash region.  Otherwise, the value kHardenedBoolTrue (0x739) is
+ * selected.
+ */
+_manifest_address_translation = (_text_start >= ORIGIN(eflash) &&
+                                 _text_start < (ORIGIN(eflash)
+                                              + LENGTH(eflash))) ? 0x1d4 : 0x739;
 
 /**
  * NOTE: We have to align each section to word boundaries as our current

PATCH_EOF
