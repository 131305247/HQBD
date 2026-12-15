module ahb_clock_counter #(
    parameter ADDR_WIDTH = 32, // Width of the address bus
    parameter DATA_WIDTH = 32  // Width of the data bus
)(
    input wire HCLK,                       // AHB Clock
    input wire HRESETn,                    // AHB Reset (Active Low)
    input wire HSEL,                       // AHB Select
    input wire [ADDR_WIDTH-1:0] HADDR,     // AHB Address
    input wire HWRITE,                     // AHB Write Enable
    input wire [DATA_WIDTH-1:0] HWDATA,    // AHB Write Data
    input wire HREADY,                     // AHB Ready Signal
    output reg [DATA_WIDTH-1:0] HRDATA,    // AHB Read Data
    output reg HRESP,                      // AHB Response
    output reg [DATA_WIDTH-1:0] COUNTER    // Counter Output
);

    // Internal Registers
    reg [DATA_WIDTH-1:0] max_count;          // Maximum value before overflow
    reg overflow;                            // Overflow flag
    reg enable;                              // Enable signal for counter

    // Address Map
    localparam [ADDR_WIDTH-1:0] ADDR_START    = {ADDR_WIDTH{1'b0}};          // 0x00000000
    localparam [ADDR_WIDTH-1:0] ADDR_STOP     = {ADDR_WIDTH{1'b0}} + 4;      // 0x00000004
    localparam [ADDR_WIDTH-1:0] ADDR_COUNTER  = {ADDR_WIDTH{1'b0}} + 8;      // 0x00000008
    localparam [ADDR_WIDTH-1:0] ADDR_OVERFLOW = {ADDR_WIDTH{1'b0}} + 12;     // 0x0000000C
    localparam [ADDR_WIDTH-1:0] ADDR_MAXCNT   = {ADDR_WIDTH{1'b0}} + 16;     // 0x00000010

    // AHB Write Operation
    always @(posedge HCLK or negedge HRESETn) begin
        if (!HRESETn) begin
            enable <= 1'b0;
            max_count <= {DATA_WIDTH{1'b1}}; // Default max count to max possible value
        end else if (HSEL && HWRITE && HREADY) begin
            case (HADDR)
                ADDR_START:    enable <= HWDATA[0]; // Set start signal
                ADDR_STOP:     enable <= !HWDATA[0];  // Set stop signal
                ADDR_MAXCNT:   max_count <= HWDATA; // Update max_count
                default:       ; // Do nothing for undefined addresses
            endcase
        end
    end

    // Counter and Overflow Logic
    always @(posedge HCLK or negedge HRESETn) begin
        if (!HRESETn) begin
            COUNTER <= {DATA_WIDTH{1'b0}};
            overflow <= 1'b0;
        end else begin
            if (enable) begin
                if (COUNTER < max_count) begin
                    COUNTER <= COUNTER + 1; // Increment counter
                end else begin
                    COUNTER <= {DATA_WIDTH{1'b0}}; // Reset counter on overflow
                    overflow <= 1'b1; // Set overflow flag
                end
            end
        end
    end

    // AHB Read Operation
    always @(*) begin
        if (HSEL && !HWRITE && HREADY) begin
            case (HADDR)
                ADDR_START:    HRDATA = {{DATA_WIDTH-1{1'b0}}, enable};
                ADDR_STOP:     HRDATA = {{DATA_WIDTH-1{1'b0}}, !enable};
                ADDR_COUNTER:  HRDATA = COUNTER;
                ADDR_OVERFLOW: HRDATA = {{DATA_WIDTH-1{1'b0}}, overflow};
                ADDR_MAXCNT:   HRDATA = max_count;
                default:       HRDATA = {DATA_WIDTH{1'b0}}; // Default read value
            endcase
        end else begin
            HRDATA = {DATA_WIDTH{1'b0}};
        end
        HRESP = 1'b0; // Always OKAY response
    end

endmodule : ahb_clock_counter