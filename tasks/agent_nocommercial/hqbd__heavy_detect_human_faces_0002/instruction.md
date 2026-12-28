The top-level module located at `/code/hardware/peripheral/camera/dvi_encoder.v` instantiates the `encode` module, which is not implemented in the project.

The `encode` module implements TMDS 8b/10b encoding by converting 8-bit pixel data into 10-bit symbols with minimized transitions and controlled disparity. It supports control token insertion based on sync signals when the data enable is low. The module uses a two-stage encoding process with pipelined decision logic and maintains a running disparity counter for DC balance.

Develop the Verilog RTL implementation of the `encode` module according to the specifications in Docs/spec_encode.md and the way the module is instantiated in the design

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
