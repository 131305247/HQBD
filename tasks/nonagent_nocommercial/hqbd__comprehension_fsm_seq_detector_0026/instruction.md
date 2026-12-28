Identify the sections of the testbench specification document (`tb_specification.md`) that explain how the testbench maintains a sliding window of the input stream and validates the detection of the sequence `01001110` by DUT as implemented in the `tb_fsm_seq_detector`.

```verilog
  always @(posedge clk_in or posedge rst_in) begin
    if (rst_in)
        seq_shift_reg <= 'd0;
    else
        seq_shift_reg <= {seq_shift_reg[Length-2:0], seq_in};
  end

  always_comb begin
      ref_seq_detected = (seq_shift_reg == informed_seq);
  end
```