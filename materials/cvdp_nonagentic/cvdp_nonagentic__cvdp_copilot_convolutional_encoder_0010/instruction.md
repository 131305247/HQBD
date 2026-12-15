I need to implement a fixed constraint k=3 and a generator polynomial convolutional encoder in Verilog for a digital communication system. The encoder should have a constraint length k=3 and use two generator polynomials: ( g_1(x) = x^2 + x + 1 ) and ( g_2(x) = x^2 + 1 ). The encoder needs to take a serial input data stream and produce a 2-bit encoded output for each input bit. Please complete this code.
```
module convolutional_encoder (
     input wire clk,
     input wire rst,
     input wire data_in,
     output reg encoded_bit1,
     output reg encoded_bit2
 );
     // Fixed constraint length
     // Constraint length K=3
     // It will be necessary to add a shift register logic
     // Generate encoded bits logic here
     // Generator polynomials: g1=111 (x^2 + x + 1), g2=101 (x^2 + 1)
 endmodule
```
Name the result file as cvdp_convolutional_encoder_RTL_comp.sv.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
