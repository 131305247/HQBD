module sync_pos_neg_edge_detector (
    input i_clk,                                // Clock
    input i_rstb,                               // Async reset, active low
    input i_detection_signal,                   // Sync input signal whose edge will be detected (glitch-free, debounced)
    output reg o_positive_edge_detected,        // Single clock period output if positive edge detected on i_detection_signal
    output reg o_negative_edge_detected         // Single clock period output if negative edge detected on i_detection_signal
);

    // State register to hold the delayed version of the input signal
    reg r_delayed_input_signal; 

    // Logic for detecting positive and negative edges
    always @(posedge i_clk or negedge i_rstb) begin
        if (!i_rstb) begin
            `ifdef BUG_0
                r_delayed_input_signal <= 1'b1;        // Reset the delayed signal
                o_positive_edge_detected <= 1'b1;      // Reset positive edge detection output
                o_negative_edge_detected <= 1'b1;      // Reset negative edge detection output
            `else
                r_delayed_input_signal <= 1'b0;        // Reset the delayed signal
                o_positive_edge_detected <= 1'b0;      // Reset positive edge detection output
                o_negative_edge_detected <= 1'b0;      // Reset negative edge detection output
            `endif
            // Reset logic
            
        end else begin
            
            `ifdef BUG_1
                // Positive edge detection
                o_positive_edge_detected <= !i_detection_signal && (r_delayed_input_signal); 
            `elsif BUG_2
                // Negative edge detection
                o_negative_edge_detected <= (i_detection_signal) && r_delayed_input_signal; 
            `elsif BUG_3
                // Update delayed input signal
                r_delayed_input_signal <= !i_detection_signal; 
            `else
                o_positive_edge_detected <= i_detection_signal && (!r_delayed_input_signal); 
                o_negative_edge_detected <= (!i_detection_signal) && r_delayed_input_signal; 
                r_delayed_input_signal <= i_detection_signal; 
            `endif
        end
    end

endmodule