module hamming_code_tx_for_4bit( 
  input[3:0] data_in,
  output[7:0] data_out
);

`ifndef BUG_0
    assign data_out[0] = 1'b0;
`else
    assign data_out[0] = 1'b1;
`endif

`ifndef BUG_1
    assign data_out[1] = data_in[0] ^ data_in[1] ^ data_in[3]; // 2^0
`else
    assign data_out[1] = data_in[0] ^ data_in[2] ^ data_in[3]; // 2^0
`endif

`ifndef BUG_2
    assign data_out[2] = data_in[0] ^ data_in[2] ^ data_in[3]; // 2^1
`else
    assign data_out[2] = data_in[0] ^ data_in[1] ^ data_in[3]; // 2^1
`endif

`ifndef BUG_3
    assign data_out[4] = data_in[1] ^ data_in[2] ^ data_in[3]; // 2^2
`else
    assign data_out[4] = data_in[1] ^ data_in[0] ^ data_in[3]; // 2^2
`endif

`ifndef BUG_4
  assign data_out[3] = data_in[0];
  assign data_out[5] = data_in[1];
  assign data_out[6] = data_in[2];
  assign data_out[7] = data_in[3];
`else
  assign data_out[3] = data_in[3];
  assign data_out[5] = data_in[2];
  assign data_out[6] = data_in[1];
  assign data_out[7] = data_in[0];
`endif

endmodule 
