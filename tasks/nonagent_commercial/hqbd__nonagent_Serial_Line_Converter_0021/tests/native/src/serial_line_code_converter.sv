module serial_line_code_converter #(parameter CLK_DIV = 16)(
    input  logic clk,                  // System clock
    input  logic reset_n,              // Active-low reset
    input  logic serial_in,            // Serial input signal
    input  logic enable,               // Enable signal for the module
    input  logic [2:0] mode,           // Mode selector
    output logic serial_out,           // Serial output signal
    output logic error_flag,           // Error flag
    output logic [15:0] diagnostic_bus // New Diagnostic Output Bus
);

    // Internal signals
    logic [3:0] clk_counter;      // Clock divider counter
    logic clk_pulse;              // Clock pulse for sampling
    logic prev_serial_in;         // Previous serial input for edge detection
    logic prev_value;             // Holds the previous value of serial_in
    logic nrz_out;                // NRZ encoding output
    logic rz_out;                 // Return-to-Zero encoding output
    logic diff_out;               // Differential encoding output
    logic inv_nrz_out;            // Inverted NRZ output
    logic alt_invert_out;         // NRZ with alternating bit inversion output
    logic alt_invert_state;       // State for alternating inversion
    logic parity_out;             // Parity Bit Output
    logic scrambled_out;          // Scrambled NRZ output
    logic edge_triggered_out;     // Edge-Triggered NRZ output
    logic [7:0] error_counter;    // Error counter for diagnostics

    // Clock divider with bug injection (BUG_0)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            clk_counter <= 0;
            clk_pulse <= 0;
        end else if (clk_counter == CLK_DIV - 1) begin
    `ifndef BUG_0
            clk_counter <= 0;
            clk_pulse <= 1;
    `else
            clk_counter <= clk_counter; // Bug: counter not reset
            clk_pulse <= 0;             // Bug: pulse not asserted
    `endif
        end else begin
            clk_counter <= clk_counter + 1;
            clk_pulse <= 0;
        end
    end

    // Previous value capture with bug injection (BUG_1)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            prev_value <= 0;
            prev_serial_in <= 0;
        end else begin
    `ifndef BUG_1
            prev_value <= serial_in;
            prev_serial_in <= prev_value;
    `else
            prev_value <= serial_in;
            prev_serial_in <= serial_in; // Bug: no delay, causing edge detection issues
    `endif
        end
    end

    // Error detection with bug injection (BUG_2)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            error_flag <= 0;
            error_counter <= 0;
        end else if (enable) begin
    `ifndef BUG_2
            if (serial_in === 1'bx || serial_in === 1'bz) begin
                error_flag <= 1;
                error_counter <= error_counter + 1;
            end else begin
                error_flag <= 0;
            end
    `else
            // Bug: flag error when serial_in is 0 (even if legal)
            if (serial_in === 1'b0) begin
                error_flag <= 1;
                error_counter <= error_counter + 1;
            end else begin
                error_flag <= 0;
            end
    `endif
        end
    end

    // NRZ encoder with bug injection (BUG_3)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            nrz_out <= 0;
        end else begin
    `ifndef BUG_3
            nrz_out <= serial_in;
    `else
            nrz_out <= ~serial_in; // Bug: output inverted compared to intended behavior
    `endif
        end
    end

    // Return-to-Zero (RZ) encoder with bug injection (BUG_4)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            rz_out <= 0;
        end else begin
    `ifndef BUG_4
            rz_out <= serial_in & clk_pulse; 
    `else
            rz_out <= serial_in | clk_pulse; // Bug: using OR instead of AND
    `endif
        end
    end

    // Differential encoder with bug injection (BUG_5)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            diff_out <= 0;
        end else begin
    `ifndef BUG_5
            diff_out <= serial_in ^ prev_serial_in;
    `else
            diff_out <= serial_in & prev_serial_in; 
    `endif
        end
    end

    // Inverted NRZ encoder with bug injection (BUG_6)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            inv_nrz_out <= 0;
        end else begin
    `ifndef BUG_6
            inv_nrz_out <= ~serial_in;
    `else
            inv_nrz_out <= serial_in; // Bug: not inverting the input
    `endif
        end
    end

    // NRZ with alternating inversion with bug injection (BUG_7)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            alt_invert_out <= 0;
            alt_invert_state <= 0;
        end else begin
    `ifndef BUG_7
            alt_invert_state <= ~alt_invert_state; 
            alt_invert_out <= alt_invert_state ? ~serial_in : serial_in;
    `else
            // Bug: state is not toggled, so no alternating inversion occurs
            alt_invert_state <= alt_invert_state;
            alt_invert_out <= serial_in;
    `endif
        end
    end

    // Parity generation with bug injection (BUG_8)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            parity_out <= 0;
        end else begin
    `ifndef BUG_8
            parity_out <= serial_in ^ parity_out; 
    `else
            parity_out <= serial_in; // Bug: parity not accumulated
    `endif
        end
    end

    // Scrambler with bug injection (BUG_9)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            scrambled_out <= 0;
        end else begin
    `ifndef BUG_9
            scrambled_out <= serial_in ^ clk_counter[0]; 
    `else
            scrambled_out <= serial_in ^ clk_counter[1]; // Bug: using a different bit of counter
    `endif
        end
    end

    // Edge-triggered NRZ with bug injection (BUG_10)
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            edge_triggered_out <= 0;
        end else begin
    `ifndef BUG_10
            edge_triggered_out <= (serial_in & ~prev_serial_in);
    `else
            edge_triggered_out <= (serial_in & prev_serial_in); // Bug: logic reversed
    `endif
        end
    end

    // Multiplexer for serial_out with bug injection (BUG_11)
    always_comb begin
        if (!enable) begin
            serial_out = 0;
        end else begin
            case (mode)
                3'b000: serial_out = nrz_out;
    `ifndef BUG_11
                3'b001: serial_out = rz_out;
                3'b010: serial_out = diff_out;
                3'b011: serial_out = inv_nrz_out;
    `else
                // Bug: Swap RZ and Inverted NRZ for modes 1 and 3
                3'b001: serial_out = inv_nrz_out;
                3'b010: serial_out = diff_out;
                3'b011: serial_out = rz_out;
    `endif
                3'b100: serial_out = alt_invert_out;
                3'b101: serial_out = parity_out;
                3'b110: serial_out = scrambled_out;
                3'b111: serial_out = edge_triggered_out;
                default: serial_out = 0;
            endcase
        end
    end

    // Diagnostic bus assignment with bug injection (BUG_12)
    always_comb begin
    `ifndef BUG_12
        diagnostic_bus[15:13] = mode;
    `else
        diagnostic_bus[15:13] = 3'b000; // Bug: diagnostic always shows raw input
    `endif
        diagnostic_bus[12]    = error_flag;
        diagnostic_bus[11:4]  = error_counter;
        diagnostic_bus[3]     = clk_pulse;
        diagnostic_bus[2] = (mode == 3'b000) ? nrz_out : 
                            (mode == 3'b001) ? rz_out : 
                            (mode == 3'b010) ? diff_out : 
                            (mode == 3'b011) ? inv_nrz_out : 
                            (mode == 3'b100) ? alt_invert_out : 
                            (mode == 3'b101) ? parity_out : 
                            (mode == 3'b110) ? scrambled_out : 
                            (mode == 3'b111) ? edge_triggered_out : 0;
        diagnostic_bus[1] = alt_invert_out;
        diagnostic_bus[0] = parity_out;
    end

endmodule
