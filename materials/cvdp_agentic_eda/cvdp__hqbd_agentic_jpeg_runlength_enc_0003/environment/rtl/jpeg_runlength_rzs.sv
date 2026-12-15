module jpeg_runlength_rzs (
    // Clock and Control Signals
    input         clk_in,      // System clock (positive edge)
    input         enable_in,   // Clock enable (active high)
    input         reset_in,    // Synchronous active-high reset
    
    // Input Data Bus
    input         den_in,      // Data input valid
    input         dc_in,       // DC coefficient indicator
    input  [ 3:0] rlen_in,     // Run-length input (0-15)
    input  [ 3:0] size_in,     // Coefficient size/category
    input  [11:0] amp_in,      // Coefficient amplitude
    
    // Output Data Bus
    output reg    den_out,     // Data output valid
    output reg    dc_out,      // DC coefficient output indicator
    output reg [ 3:0] rlen_out, // Run-length output
    output reg [ 3:0] size_out, // Size/category output
    output reg [11:0] amp_out   // Amplitude output
);

    // =========================================================================
    // Internal Registers and Signals
    // =========================================================================
    
    // Pipeline registers for output data
    reg [ 3:0] size;
    reg [ 3:0] rlen;
    reg [11:0] amp;
    reg        den;
    reg        dc;
    
    // Control signals
    wire eob;      // End-of-Block detection
    wire zerobl;   // Zero-block detection
    reg  state;    // State machine state (0=normal, 1=zero-block)

    // =========================================================================
    // Data Pipeline Registers
    // =========================================================================
    
    // Input data pipeline stage
    always @(posedge clk_in or posedge reset_in)
        if (reset_in) begin
            size <= 4'b0;
            rlen <= 4'b0;
            amp  <= 12'b0;
        end else if (enable_in & den_in) begin
            size <= size_in;
            rlen <= rlen_in;
            amp  <= amp_in;
        end
    
    // Output data pipeline stage
    always @(posedge clk_in or posedge reset_in)
        if (reset_in) begin
            size_out <= 4'b0;
            rlen_out <= 4'b0;
            amp_out  <= 12'b0;
            dc       <= 1'b0;
            dc_out   <= 1'b0;
        end else if (enable_in) begin
            size_out <= size;
            rlen_out <= rlen;
            amp_out  <= amp;
            dc       <= dc_in;
            dc_out   <= dc;
        end

    // =========================================================================
    // Control Signal Generation
    // =========================================================================
    
    // Zero-block detection: run-length=15 and size=0 with valid data
    assign zerobl = &rlen_in & ~|size_in & den_in;
    
    // End-of-Block detection: run-length=0 and size=0 with valid AC data
    assign eob    = ~|{rlen_in, size_in} & den_in & ~dc_in;

    // =========================================================================
    // Zero-Suppression State Machine
    // =========================================================================
    always @(posedge clk_in or posedge reset_in)
        if (reset_in) begin
            state   <= 1'b0;  // Start in normal state
            den     <= 1'b0;
            den_out <= 1'b0;
        end else if (enable_in)
            case (state)
                // Normal Processing State
                1'b0: begin
                    if (zerobl) begin
                        // Detected zero-block, transition to suppression state
                        state   <= 1'b1;
                        den     <= 1'b0;  // Suppress output
                        den_out <= den;    // Output previous data
                    end else begin
                        // Continue normal processing
                        state   <= 1'b0;
                        den     <= den_in; // Pass through data enable
                        den_out <= den;    // Output previous data
                    end
                end
                
                // Zero-Block Suppression State
                1'b1: begin
                    den_out <= 1'b0;  // Default to suppressed output
                    
                    if (den_in) begin  // Only act when input valid
                        if (zerobl) begin
                            // Another zero-block detected
                            state   <= 1'b1;  // Stay in suppression state
                            den     <= 1'b0;  // Continue suppression
                            den_out <= 1'b1;  // Output previous zero-block
                        end else if (eob) begin
                            // EOB marker detected
                            state   <= 1'b0;  // Return to normal state
                            den     <= 1'b1;  // Enable EOB output
                            den_out <= 1'b0;  // Explicitly zero
                        end else begin
                            // Non-zero data detected
                            state   <= 1'b0;  // Return to normal state
                            den     <= 1'b1;  // Enable data output
                            den_out <= 1'b1;  // Output zero-block
                        end
                    end
                end
            endcase

endmodule