module top_64b66b_codec (
    input  logic         clk_in,              // System clock (rising-edge)
    input  logic         rst_in,              // Active-high reset
    input  logic [63:0]  enc_data_in,         // Data input for encoding
    input  logic [7:0]   enc_control_in,      // Control input for encoding
    output logic [65:0]  enc_data_out,        // Encoded output
    input  logic         dec_data_valid_in,   // Decoder input valid signal
    input  logic [65:0]  dec_data_in,         // Encoded input for decoding
    output logic [63:0]  dec_data_out,        // Decoded data output
    output logic [7:0]   dec_control_out,     // Decoded control output
    output logic         dec_sync_error,      // Sync header error flag
    output logic         dec_error_out        // Comprehensive error indicator
);

    logic [65:0] data_encoded_word;
    logic [65:0] control_encoded_word;
    logic        select_control_word;

    encoder_data_64b66b u_encoder_data (
        .clk_in             (clk_in),
        .rst_in             (rst_in),
        .encoder_data_in    (enc_data_in),
        .encoder_control_in (enc_control_in),
        .encoder_data_out   (data_encoded_word)
    );

    encoder_control_64b66b u_encoder_control (
        .clk_in             (clk_in),
        .rst_in             (rst_in),
        .encoder_data_in    (enc_data_in),
        .encoder_control_in (enc_control_in),
        .encoder_data_out   (control_encoded_word)
    );

    // Register the path selection alongside the 1-cycle encoder pipeline so
    // the mux select always corresponds to the word currently being emitted.
    always_ff @(posedge clk_in or posedge rst_in) begin
        if (rst_in) begin
            select_control_word <= 1'b0;
        end else begin
            select_control_word <= (enc_control_in != 8'b00000000);
        end
    end

    assign enc_data_out = select_control_word
                        ? control_encoded_word
                        : data_encoded_word;

    decoder_data_control_64b66b u_decoder (
        .clk_in                 (clk_in),
        .rst_in                 (rst_in),
        .decoder_data_valid_in  (dec_data_valid_in),
        .decoder_data_in        (dec_data_in),
        .decoder_data_out       (dec_data_out),
        .decoder_control_out    (dec_control_out),
        .sync_error             (dec_sync_error),
        .decoder_error_out      (dec_error_out)
    );

endmodule
