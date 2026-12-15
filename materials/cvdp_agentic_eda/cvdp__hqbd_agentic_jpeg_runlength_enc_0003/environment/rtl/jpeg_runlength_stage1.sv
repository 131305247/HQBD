module jpeg_runlength_stage1 (
    // Clock and reset
    input         clk_in,       // System clock (positive edge triggered)
    input         reset_in,     // Synchronous active-high reset
    
    // Control signals
    input         enable_in,    // Clock enable (active high)
    input         go_in,        // Start new block (pulse high for 1 cycle)
    
    // Data input
    input  [11:0] din_in,       // 12-bit DCT coefficient input
    
    // Encoded outputs
    output reg [ 3:0] rlen_out,     // Run-length (0-15 zeros before this coefficient)
    output reg [ 3:0] size_out,     // Category (bit size needed for coefficient)
    output reg [11:0] amp_out,      // Amplitude (modified coefficient value)
    output reg        den_out,      // Data valid output (active high)
    output reg        dcterm_out    // Indicates DC term output (active high)
);

    // =========================================================================
    // Internal Signals and State
    // =========================================================================
    
    // Sample counter (0-63 for 8x8 block)
    reg [5:0] sample_cnt;
    
    // Zero run-length counter (counts consecutive zeros)
    reg [3:0] zero_cnt;
    
    // Zero detection signal (high when input is zero)
    wire is_zero = ~|din_in;
    
    // State machine states
    reg state;
    parameter dc = 1'b0;  // Processing DC coefficient (first in block)
    parameter ac = 1'b1;  // Processing AC coefficients

    // =========================================================================
    // Helper Functions
    // =========================================================================
    
    /**
     * Absolute Value Function
     * Returns absolute value of 12-bit signed input
     */
    function [10:0] abs;
        input [11:0] a;
    begin
        abs = a[11] ? (~a[10:0] + 11'h1) : a[10:0];  // 2's complement conversion
    end
    endfunction

    /**
     * Category (Bit Size) Calculation
     * Determines the number of bits needed to represent the coefficient
     * Returns value 0-11 (0 means zero coefficient, special case for DC)
     */
    function [3:0] cat;
        input [11:0] a;
        reg [10:0] tmp;
    begin
        tmp = abs(a);  // Get absolute value first
        
        // Priority encoder style category detection
        casex(tmp) // synopsys full_case parallel_case
            11'b1??_????_???? : cat = 4'hb; // 1024..2047 (11 bits)
            11'b01?_????_???? : cat = 4'ha; //  512..1023 (10 bits)
            11'b001_????_???? : cat = 4'h9; //  256.. 511 (9 bits)
            11'b000_1???_???? : cat = 4'h8; //  128.. 255 (8 bits)
            11'b000_01??_???? : cat = 4'h7; //   64.. 127 (7 bits)
            11'b000_001?_???? : cat = 4'h6; //   32..  63 (6 bits)
            11'b000_0001_???? : cat = 4'h5; //   16..  31 (5 bits)
            11'b000_0000_1??? : cat = 4'h4; //    8..  15 (4 bits)
            11'b000_0000_01?? : cat = 4'h3; //    4..   7 (3 bits)
            11'b000_0000_001? : cat = 4'h2; //    2..   3 (2 bits)
            11'b000_0000_0001 : cat = 4'h1; //    1      (1 bit)
            11'b000_0000_0000 : cat = 4'h0; //    0      (special case)
        endcase
    end
    endfunction

    /**
     * Amplitude Modification Function
     * Adjusts coefficient value for more efficient encoding
     */
    function [10:0] rem;
        input [11:0] a;
        reg [10:0] tmp_rem;
    begin
        // For negative numbers: rem = -a - 1
        // For positive numbers: rem = a
        tmp_rem = a[11] ? (a[10:0] - 10'h1) : a[10:0];
        rem = tmp_rem;
    end
    endfunction

    // =========================================================================
    // Main Processing Logic
    // =========================================================================

    // Amplitude output register
    always @(posedge clk_in or posedge reset_in)
        if (reset_in)
            amp_out <= 12'b0;
        else if (enable_in)
            amp_out <= {din_in[11], rem(din_in)}; // Preserve sign bit

    // Sample counter (0-63 for 8x8 block)
    always @(posedge clk_in or posedge reset_in)
        if (reset_in)
            sample_cnt <= 6'b0;
        else if (enable_in)
            if (go_in)          // Start new block
                sample_cnt <= 1; // Skip DC position (handled separately)
            else if (|sample_cnt) // Only increment if not zero
                sample_cnt <= sample_cnt + 1;

    // Zero run-length counter
    always @(posedge clk_in or posedge reset_in)
        if (reset_in)
            zero_cnt <= 4'b0;
        else if (enable_in)
            if (is_zero)
                zero_cnt <= zero_cnt + 1; // Increment for zero coefficients
            else
                zero_cnt <= 0;           // Reset for non-zero coefficients

    // =========================================================================
    // State Machine - Controls Output Encoding
    // =========================================================================
    always @(posedge clk_in or posedge reset_in)
        if (reset_in) begin
            state      <= dc;
            rlen_out   <= 0;
            size_out   <= 0;
            den_out    <= 1'b0;
            dcterm_out <= 1'b0;
        end else if (enable_in)
            case (state)
                // DC Coefficient Processing State
                dc: begin
                    rlen_out <= 0; // DC has no run-length
                    size_out <= cat(din_in); // Get DC coefficient size
                    
                    if (go_in) begin
                        // Start processing AC coefficients
                        state      <= ac;
                        den_out   <= 1'b1;    // Output valid
                        dcterm_out <= 1'b1;   // Mark as DC term
                    end else begin
                        // Stay in DC state
                        state      <= dc;
                        den_out   <= 1'b0;    // No output
                        dcterm_out <= 1'b0;
                    end
                end
                
                // AC Coefficient Processing State
                ac: begin
                    if (&sample_cnt) begin
                        // End of block processing
                        state <= dc; // Return to DC state
                        
                        if (is_zero) begin
                            // End-of-block marker
                            rlen_out   <= 0;
                            size_out   <= 0;
                            den_out    <= 1'b1;
                            dcterm_out <= 1'b0;
                        end else begin
                            // Last coefficient in block
                            rlen_out   <= zero_cnt;
                            size_out   <= cat(din_in);
                            den_out    <= 1'b1;
                            dcterm_out <= 1'b0;
                        end
                    end else begin
                        // Normal AC coefficient processing
                        state      <= ac;
                        rlen_out   <= zero_cnt;
                        dcterm_out <= 1'b0;
                        
                        // Handle zero vs non-zero coefficients
                        size_out <= is_zero ? 0 : cat(din_in);
                        den_out  <= is_zero ? &zero_cnt : 1'b1; // Only output after 15 zeros
                    end
                end
            endcase
endmodule