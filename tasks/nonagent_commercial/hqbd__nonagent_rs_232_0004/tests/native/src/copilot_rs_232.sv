module copilot_rs_232 (
    clock,
    reset_neg,
    tx_datain_ready,
    Present_Processing_Completed,
    tx_datain,
    tx_transmitter,
    tx_transmitter_valid
);
    // Parameters
    parameter HIGH = 1'b1;
    parameter LOW = 1'b0;
    parameter CLOCK_FREQ = 100000000; // 100MHz
    parameter BAUD_RATE = 115200;     // Default baud rate
    parameter REG_INPUT = 1;
    parameter BAUD_ACC_WIDTH = 16;

    // Inputs
    input reset_neg;
    input clock;
    input tx_datain_ready;
    input Present_Processing_Completed;
    input [7:0] tx_datain;

    // Outputs
    output tx_transmitter;
    output tx_transmitter_valid;

    // Internal signals
    reg tx_transmitter;
    wire baud_pulse;

    // Instantiate the Baud Rate Generator
    baud_rate_generator #(
        .BAUD_ACC_WIDTH(BAUD_ACC_WIDTH),
        .CLOCK_FREQ(CLOCK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen (
        .clock(clock),
        .reset_neg(reset_neg),
        .enable(tx_transmitter_valid),
        .baud_pulse(baud_pulse)
    );

    // Transmitter State Machine
    reg [3:0] State;
    wire tx_Xfer_Ready = (State == 0);
    assign tx_transmitter_valid = ~tx_Xfer_Ready;

    reg [7:0] tx_data_reg;
    always @ (posedge clock or negedge reset_neg) begin
        if (reset_neg == LOW) begin
            tx_data_reg <= 8'hFF;
        end else if (Present_Processing_Completed == HIGH) begin
            tx_data_reg <= 8'hFF;
        end else if (tx_Xfer_Ready & tx_datain_ready) begin
            tx_data_reg <= tx_datain;
        end
    end

    wire [7:0] Tx_Data_Byte;
    assign Tx_Data_Byte = REG_INPUT ? tx_data_reg : tx_datain;

    always @ (posedge clock or negedge reset_neg) begin
        if (reset_neg == LOW) begin
            State <= 4'b0000;
        end else if (Present_Processing_Completed == HIGH) begin
            State <= 4'b0000;
        end else begin
            $display("else tx_datain_ready = %b,State = %b, tx_data_reg = %h", tx_datain_ready,State, tx_data_reg);
            case(State)
                4'b0000: if (tx_datain_ready) State <= 4'b0100; // Idle
                4'b0100: if (baud_pulse) State <= 4'b1000;      // Start
                4'b1000: if (baud_pulse) State <= 4'b1001;      // Bit 0
                4'b1001: if (baud_pulse) State <= 4'b1010;      // Bit 1
                `ifndef BUG_0
                4'b1010: if (baud_pulse) State <= 4'b1011;      // Bit 2
                `else 
                4'b1010: if (baud_pulse) State <= 4'b1100;      // Bit 2
                `endif
                4'b1011: if (baud_pulse) State <= 4'b1100;      // Bit 3
                4'b1100: if (baud_pulse) State <= 4'b1101;      // Bit 4
                4'b1101: if (baud_pulse) State <= 4'b1110;      // Bit 5
                4'b1110: if (baud_pulse) State <= 4'b1111;      // Bit 6
                4'b1111: if (baud_pulse) State <= 4'b0010;      // Bit 7
                4'b0010: if (baud_pulse) State <= 4'b0000;      // Stop
                default: if (baud_pulse) State <= 4'b0000;
            endcase
        end
    end

    // Output Multiplexer
    reg MuxBit;
    always @ (State or Tx_Data_Byte) begin
        case (State[2:0])
            3'd0: MuxBit <= Tx_Data_Byte[0];
            3'd1: MuxBit <= Tx_Data_Byte[1];
            3'd2: MuxBit <= Tx_Data_Byte[2];
        `ifndef BUG_1
            3'd3: MuxBit <= Tx_Data_Byte[3];
        `else 
            3'd3: MuxBit <= Tx_Data_Byte[2];
        `endif
            3'd4: MuxBit <= Tx_Data_Byte[4];
            3'd5: MuxBit <= Tx_Data_Byte[5];
            3'd6: MuxBit <= Tx_Data_Byte[6];
            3'd7: MuxBit <= Tx_Data_Byte[7];
        endcase
    end

    // Assemble Start, Data, and Stop Bits
    always @ (posedge clock or negedge reset_neg) begin
        if (reset_neg == LOW) begin
            tx_transmitter <= HIGH;
        end else if (Present_Processing_Completed == HIGH) begin
            tx_transmitter <= HIGH;
        end else begin
        `ifndef BUG_2
            tx_transmitter <= (State < 4) | (State[3] & MuxBit); // Glitch-free output
        `else 
            tx_transmitter <= (State < 4) & (State[3] & MuxBit); // Glitch-free output
        `endif
        end
    end

endmodule

// Baud Rate Generator Module
module baud_rate_generator #(
    parameter CLOCK_FREQ = 100000000, // 100MHz
    parameter BAUD_RATE = 115200, // Default baud rate
    parameter BAUD_ACC_WIDTH = 16
)
 (
    input clock,
    input reset_neg,
    input enable,
    output reg baud_pulse
);


    // Internal signals
    wire [BAUD_ACC_WIDTH:0] baud_inc;
    reg [BAUD_ACC_WIDTH:0] baud_acc;

    // Calculate the baud increment value
    assign baud_inc = ((BAUD_RATE << (BAUD_ACC_WIDTH - 4)) + (CLOCK_FREQ >> 5)) / (CLOCK_FREQ >> 4);

    // Baud generator logic
    always @ (posedge clock or negedge reset_neg) begin
        if (!reset_neg) begin
            baud_acc <= 0;
        end else if (enable) begin
            baud_acc <= baud_acc[BAUD_ACC_WIDTH - 1:0] + baud_inc;
        end
    end

    // Generate the baud pulse
    assign baud_pulse = baud_acc[BAUD_ACC_WIDTH];

endmodule

