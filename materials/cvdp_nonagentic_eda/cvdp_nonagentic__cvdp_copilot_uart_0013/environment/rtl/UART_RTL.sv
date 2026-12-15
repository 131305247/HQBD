module UART_RTL#(
    parameter int DATA_WIDTH = 8,
    parameter int BAUD_RATE = 4800,
    parameter int CLK_FREQ = 50000000 // Clock frequency in Hz
) (
    input  logic clk,         // Common clock (50 MHz) for both TX and RX
    input  logic reset,       // Asynchronous reset
    input  logic tx_start,    // Start transmission
    input  logic [DATA_WIDTH-1:0] tx_data, // Data to be transmitted
    output logic tx,          // Transmitted serial data
    output logic tx_ready,    // Transmitter ready to accept new data
    input  logic rx,          // Received serial data
    output logic [DATA_WIDTH-1:0] rx_data, // Data received
    output logic rx_ready,    // Reception complete flag
    output logic [3:0] rx_bit_count // To monitor bit counting
);

    // Calculate baud rate divisor for the transmitter and receiver
    localparam int BAUD_DIV = CLK_FREQ / BAUD_RATE;

    // Transmitter signals
    logic [DATA_WIDTH+3:0] tx_shift_reg;
    logic [15:0] tx_bit_count;
    logic [15:0] tx_div_counter;
    logic tx_busy;
    logic tx_parity;

    // Receiver signals
    logic [DATA_WIDTH+2:0] rx_shift_reg;
    logic [3:0] rx_bit_count_internal;
    logic [15:0] rx_div_counter;
    logic rx_busy;
    logic rx_parity;
    logic [2:0] rx_sample_count; // Counter to determine the middle of a bit

    assign rx_bit_count = rx_bit_count_internal;

    // TX FSM (using clk)
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            tx <= 1'b1;
            tx_ready <= 1'b1;
            tx_busy <= 1'b0;
            tx_div_counter <= 0;
            tx_bit_count <= 0;
            tx_parity <= 1'b0; // Initialize parity bit
        end else begin
            if (tx_start && tx_ready) begin
                // Calculate parity bit for even parity
                tx_parity <= ^tx_data; // XOR all bits in tx_data for even parity
                // Load data into the shift register with start, parity, and stop bits
                tx_shift_reg <= {2'b11, tx_parity, tx_data, 1'b0}; // Stop bits, parity, data, start
                tx_bit_count <= 0;
                tx_div_counter <= BAUD_DIV - 1;
                tx_busy <= 1;
                tx_ready <= 1'b0;
            end

            if (tx_busy) begin
                if (tx_div_counter == 0) begin
                    tx_div_counter <= BAUD_DIV - 1;
                    if (tx_bit_count < DATA_WIDTH + 3) begin
                        tx <= tx_shift_reg[0];
                        tx_shift_reg <= tx_shift_reg >> 1;
                        tx_bit_count <= tx_bit_count + 1;
                    end else begin
                        tx_busy <= 1'b0;
                        tx_ready <= 1'b1;
                    end
                end else begin
                    tx_div_counter <= tx_div_counter - 1;
                end
            end
        end
    end

      // RX FSM (using clk)
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            rx_shift_reg <= 0;
            rx_bit_count_internal <= 0;
            rx_div_counter <= 0;
            rx_busy <= 1'b0;
            rx_data <= 0;
            rx_ready <= 1'b0;
            rx_sample_count <= 0;
        end else begin
            if (!rx_busy && (rx == 1'b0)) begin // Detect start bit
                rx_busy <= 1'b1;
                rx_div_counter <= BAUD_DIV / 2; // Wait to sample in the middle of the start bit
                rx_bit_count_internal <= 0;
                rx_sample_count <= 0;
                rx_ready <= 1'b0; // Clear ready flag
            end

            if (rx_busy) begin
                if (rx_div_counter == 0) begin
                    rx_div_counter <= BAUD_DIV - 1; // Use the same baud divisor for both TX and RX

                    if (rx_bit_count_internal == 0) begin
                        rx_bit_count_internal <= 1; // Move to the next bit (skip the start bit)
                    end else if (rx_bit_count_internal <= DATA_WIDTH) begin
                        rx_shift_reg <= {rx, rx_shift_reg[DATA_WIDTH+1:1]}; // Shift in the received bit
                        rx_bit_count_internal <= rx_bit_count_internal + 1;
                    end else if (rx_bit_count_internal == DATA_WIDTH + 1) begin
                        // Parity bit check (not used in this example, but reserved for future)
                        rx_parity <= rx; 
                        rx_bit_count_internal <= rx_bit_count_internal + 1;
                    end else if (rx_bit_count_internal == DATA_WIDTH + 2) begin
                        // Stop bit check
                        if (rx == 1'b1) begin // Ensure stop bit is 1
                            rx_data <= rx_shift_reg[DATA_WIDTH+2:2]; // Load the received data
                            rx_ready <= 1'b1; // Indicate data reception is complete
                        end
                        rx_busy <= 1'b0; // Frame is done
                    end
                end else begin
                    rx_div_counter <= rx_div_counter - 1;
                end
            end else begin
                rx_ready <= 1'b0; // Clear ready flag once data is read
            end
        end
    end

endmodule