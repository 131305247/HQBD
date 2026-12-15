module cdc_pulse_synchronizer (
    input  logic src_clock,   // Source Clock Domain
    input  logic des_clock,   // Destination Clock Domain
    input  logic rst_in,      // Reset
    input  logic src_pulse,   // Source Pulse
    output logic des_pulse    // Destination Pulse
);

    logic pls_toggle;      
    logic pls_toggle_synca;
    logic pls_toggle_syncb;
    logic pls_toggle_syncc;

    always_ff @(posedge src_clock or posedge rst_in) begin
        if (rst_in) begin
            pls_toggle <= 1'b0;
        end else if (src_pulse) begin
        `ifndef BUG_0
            pls_toggle <= ~pls_toggle;
        `else
            pls_toggle <= 1'b0;
        `endif
        end else begin
            pls_toggle <= pls_toggle;
        end
    end

    always_ff @(posedge des_clock or posedge rst_in) begin
        if (rst_in) begin
            pls_toggle_synca <= 1'b0;
            pls_toggle_syncb <= 1'b0;
        end else begin
        `ifndef BUG_1
            pls_toggle_synca <= pls_toggle;
        `else
            pls_toggle_synca <= ~pls_toggle; 
        `endif
            pls_toggle_syncb <= pls_toggle_synca;
        end
    end

    always_ff @(posedge des_clock or posedge rst_in) begin
        if (rst_in) begin
            pls_toggle_syncc <= 1'b0;
        end else begin
            pls_toggle_syncc <= pls_toggle_syncb;
        end
    end


    `ifndef BUG_2
        assign des_pulse = pls_toggle_syncc ^ pls_toggle_syncb;
    `else
        assign des_pulse = 1'b0;
    `endif

endmodule

