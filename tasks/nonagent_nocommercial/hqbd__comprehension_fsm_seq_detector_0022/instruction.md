In the given `fsm_seq_detector` module, assume `seq_in` contains random noise bits and only one occurrence of `10110001`. Consider the following input sequence from MSB to LSB: 
`1110011010110101101110000110010110001010`. 
Each bit in this input sequence is sent on `seq_in` per clock cycle.

Calculate how many clock cycles the FSM will spend in each state before successfully detecting the sequence. Determine the total time (in nanoseconds) required for the FSM to detect the sequence, assuming `clk_in` = 100 MHz. Provide the response in four sentences.