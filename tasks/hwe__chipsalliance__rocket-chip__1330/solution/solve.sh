#!/bin/bash
set -euo pipefail
cd /home/rocket-chip
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/src/main/resources/vsrc/AsyncResetReg.v b/src/main/resources/vsrc/AsyncResetReg.v
index f34f4fa9c33..0ad0e550fb8 100644
--- a/src/main/resources/vsrc/AsyncResetReg.v
+++ b/src/main/resources/vsrc/AsyncResetReg.v
@@ -39,43 +39,45 @@
 
 module AsyncResetReg (
                       input      d,
-                      output reg q,
+                      output     q,
                       input      en,
 
                       input      clk,
                       input      rst);
+
+   reg                           q_reg;
    
    initial begin
 `ifdef RANDOMIZE
-      integer                       initvar;
-      reg [31:0]                    _RAND;
+      integer                    initvar;
+      reg [31:0]                 _RAND;
       _RAND = {1{$random}};
-`endif
+`endif // RANDOMIZE
       if (rst) begin
-`ifdef verilator
-      q = 1'b0;
-`endif
+        q_reg = 1'b0;
       end 
 `ifdef RANDOMIZE
- `ifndef verilator
- `endif
  `ifdef RANDOMIZE_REG_INIT
       else begin
+  `ifndef verilator
          #0.002 begin end
-         q = _RAND[0];
+  `endif // verilator
+         q_reg = _RAND[0];
       end
- `endif
-`endif //  `ifdef RANDOMIZE   
+ `endif // RANDOMIZE_REG_INIT
+`endif // RANDOMIZE
    end
    
    always @(posedge clk or posedge rst) begin
 
       if (rst) begin
-         q <= 1'b0;
+         q_reg <= 1'b0;
       end else if (en) begin
-         q <= d;
+         q_reg <= d;
       end
    end
 
+   assign q = rst ? 1'b0 :  q_reg;
+ 
 endmodule // AsyncResetReg
 

PATCH_EOF
