//=============================================================================
// 64b/66b Top-Level Codec
//
// Integrates:
//   - encoder_data_64b66b        (data path encoder, sync header "01")
//   - encoder_control_64b66b     (control path encoder, sync header "10")
//   - decoder_data_control_64b66b(combined data/control decoder)
//
// Encode path: the control input (enc_control_in) selects which encoder
// drives the 66-bit encoded output.  A control mask of 8'h00 means the word
// is pure data ("01" sync header, raw 64-bit pass-through); any non-zero
// mask means at least one byte is a control character, so the control
// encoder output ("10" sync header + 8-bit type field) is selected.
//
// Decode path: the encoded word, its valid flag and the resulting decoded
// data / control / error flags are routed straight through to the
// top-level ports.
//
// Latency: 1 clock cycle for encode and 1 clock cycle for decode
// (all submodules are single-stage registers).
//=============================================================================

module top_64b66b_codec (
    input  logic         clk_in,              // System clock
    input  logic         rst_in,              // Active-high synchronous reset
    input  logic [63:0]  enc_data_in,         // Data input for encoding
    input  logic [7:0]   enc_control_in,      // Control input for encoding
    output logic [65:0]  enc_data_out,        // 66-bit encoded output
    input  logic         dec_data_valid_in,   // Decoder input valid
    input  logic [65:0]  dec_data_in,         // 66-bit encoded input for decoding
    output logic [63:0]  dec_data_out,        // Decoded 64-bit data
    output logic [7:0]   dec_control_out,     // Decoded 8-bit control
    output logic         dec_sync_error,      // Sync header error flag
    output logic         dec_error_out        // Composite decoding error flag
);

    //-------------------------------------------------------------------------
    // Internal nets
    //-------------------------------------------------------------------------
    logic [65:0] enc_data_word;      // Data path encoder output ("01" + data)
    logic [65:0] enc_control_word;   // Control path encoder output ("10" + type + data)

    //-------------------------------------------------------------------------
    // Data path encoder
    //-------------------------------------------------------------------------
    encoder_data_64b66b u_encoder_data (
        .clk_in             (clk_in),
        .rst_in             (rst_in),
        .encoder_data_in    (enc_data_in),
        .encoder_control_in (enc_control_in),
        .encoder_data_out   (enc_data_word)
    );

    //-------------------------------------------------------------------------
    // Control path encoder
    //-------------------------------------------------------------------------
    encoder_control_64b66b u_encoder_control (
        .clk_in             (clk_in),
        .rst_in             (rst_in),
        .encoder_data_in    (enc_data_in),
        .encoder_control_in (enc_control_in),
        .encoder_data_out   (enc_control_word)
    );

    //-------------------------------------------------------------------------
    // Encode path output selection
    //   enc_control_in == 8'h00 -> pure data word  ("01" sync header)
    //   enc_control_in != 8'h00 -> control word    ("10" sync header)
    //-------------------------------------------------------------------------
    assign enc_data_out = (enc_control_in == 8'h00) ? enc_data_word
                                                    : enc_control_word;

    //-------------------------------------------------------------------------
    // Combined data / control decoder
    //-------------------------------------------------------------------------
    decoder_data_control_64b66b u_decoder (
        .clk_in                (clk_in),
        .rst_in                (rst_in),
        .decoder_data_valid_in (dec_data_valid_in),
        .decoder_data_in       (dec_data_in),
        .decoder_data_out      (dec_data_out),
        .decoder_control_out   (dec_control_out),
        .sync_error            (dec_sync_error),
        .decoder_error_out     (dec_error_out)
    );

endmodule
