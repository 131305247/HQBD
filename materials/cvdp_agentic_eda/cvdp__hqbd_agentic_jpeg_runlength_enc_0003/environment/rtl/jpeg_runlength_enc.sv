module jpeg_runlength_enc (
    // Clock and Control Signals
    input         clk_in,      // System clock (positive edge)
    input         reset_in,    // Synchronous active-high reset
    input         enable_in,   // Clock enable (active high)
    input         dstrb_in,    // Data strobe (start of block)
    
    // Data Input
    input  [11:0] din_in,      // 12-bit signed DCT coefficient input
    
    // Encoded Outputs
    output [ 3:0] rlen_out,    // Run-length (0-15 zeros)
    output [ 3:0] size_out,    // Coefficient size/category
    output [11:0] amp_out,     // Coefficient amplitude
    output        douten_out,  // Data output valid
    output        bstart_out   // Block start indicator
);

    // =========================================================================
    // Internal Signal Declarations
    // =========================================================================
    
    // Inter-stage signals (renamed with stage suffixes)
    wire [ 3:0] stage1_rlen, stage2_rlen, stage3_rlen, stage4_rlen, stage5_rlen;
    wire [ 3:0] stage1_size, stage2_size, stage3_size, stage4_size, stage5_size;
    wire [11:0] stage1_amp,  stage2_amp,  stage3_amp,  stage4_amp,  stage5_amp;
    wire        stage1_den,  stage2_den,  stage3_den,  stage4_den,  stage5_den;
    wire        stage1_dc,   stage2_dc,   stage3_dc,   stage4_dc,   stage5_dc;

    // =========================================================================
    // Processing Pipeline Stages
    // =========================================================================
    
    // Stage 1: Initial Run-Length Encoding
    jpeg_runlength_stage1 stage1_inst (
        .clk_in     (clk_in),
        .reset_in   (reset_in),
        .enable_in  (enable_in),
        .go_in      (dstrb_in),
        .din_in     (din_in),
        .rlen_out   (stage1_rlen),
        .size_out   (stage1_size),
        .amp_out    (stage1_amp),
        .den_out    (stage1_den),
        .dcterm_out (stage1_dc)
    );

    // Stage 2: First Zero-Run Suppression
    jpeg_runlength_rzs stage2_inst (
        .clk_in     (clk_in),
        .reset_in   (reset_in),
        .enable_in  (enable_in),
        .rlen_in    (stage1_rlen),
        .size_in    (stage1_size),
        .amp_in     (stage1_amp),
        .den_in     (stage1_den),
        .dc_in      (stage1_dc),
        .rlen_out   (stage2_rlen),
        .size_out   (stage2_size),
        .amp_out    (stage2_amp),
        .den_out    (stage2_den),
        .dc_out     (stage2_dc)
    );

    // Stage 3: Second Zero-Run Suppression
    jpeg_runlength_rzs stage3_inst (
        .clk_in     (clk_in),
        .reset_in   (reset_in),
        .enable_in  (enable_in),
        .rlen_in    (stage2_rlen),
        .size_in    (stage2_size),
        .amp_in     (stage2_amp),
        .den_in     (stage2_den),
        .dc_in      (stage2_dc),
        .rlen_out   (stage3_rlen),
        .size_out   (stage3_size),
        .amp_out    (stage3_amp),
        .den_out    (stage3_den),
        .dc_out     (stage3_dc)
    );

    // Stage 4: Third Zero-Run Suppression
    jpeg_runlength_rzs stage4_inst (
        .clk_in     (clk_in),
        .reset_in   (reset_in),
        .enable_in  (enable_in),
        .rlen_in    (stage3_rlen),
        .size_in    (stage3_size),
        .amp_in     (stage3_amp),
        .den_in     (stage3_den),
        .dc_in      (stage3_dc),
        .rlen_out   (stage4_rlen),
        .size_out   (stage4_size),
        .amp_out    (stage4_amp),
        .den_out    (stage4_den),
        .dc_out     (stage4_dc)
    );

    // Stage 5: Fourth Zero-Run Suppression (Final Stage)
    jpeg_runlength_rzs stage5_inst (
        .clk_in     (clk_in),
        .reset_in   (reset_in),
        .enable_in  (enable_in),
        .rlen_in    (stage4_rlen),
        .size_in    (stage4_size),
        .amp_in     (stage4_amp),
        .den_in     (stage4_den),
        .dc_in      (stage4_dc),
        .rlen_out   (stage5_rlen),
        .size_out   (stage5_size),
        .amp_out    (stage5_amp),
        .den_out    (stage5_den),
        .dc_out     (stage5_dc)
    );

    // =========================================================================
    // Output Assignments
    // =========================================================================
    assign rlen_out    = stage5_rlen;
    assign size_out    = stage5_size;
    assign amp_out     = stage5_amp;
    assign douten_out  = stage5_den;
    assign bstart_out  = stage5_dc;

endmodule