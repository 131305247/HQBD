module tb_decoder_64b66b;

    localparam CLK_PERIOD = 10;

    logic         clk_in;
    logic         rst_in;
    logic         decoder_data_valid_in;
    logic [65:0]  decoder_data_in;
    logic [63:0]  decoder_data_out;
    logic [7:0]   decoder_control_out;
    logic         sync_error;
    logic         decoder_error_out;
    logic         done;
    logic         invalid_data_in;

    decoder_64b66b uut (
        .clk_in(clk_in),
        .rst_in(rst_in),
        .decoder_data_valid_in(decoder_data_valid_in),
        .decoder_data_in(decoder_data_in),
        .decoder_data_out(decoder_data_out),
        .decoder_control_out(decoder_control_out),
        .sync_error(sync_error),
        .decoder_error_out(decoder_error_out)
    );

    stimulus_generator stim_gen (
        .clk_in(clk_in),
        .rst_in(rst_in),
        .decoder_data_valid_in(decoder_data_valid_in),
        .decoder_data_in(decoder_data_in),
        .invalid_data_in(invalid_data_in),
        .done(done)
    );

    initial begin
        clk_in = 1;
        forever #(CLK_PERIOD / 2) clk_in = ~clk_in;
    end

    initial begin
        $dumpfile("decoder_64b66b.vcd");
        $dumpvars(0);
    end

    initial begin
        logic [1:0] sync_header;
        logic [63:0] data;

        @(negedge rst_in);
        @(posedge clk_in);
        while (!done && !rst_in) begin
            sync_header = decoder_data_in[65:64];
            data = decoder_data_in[63:0];
            @(posedge clk_in);
            $display("Input: decoder_data_in = %h", {sync_header, data});
            $display("Output: decoder_data_out = %h, decoder_control_out = %h, sync_error = %b, decoder_error_out = %b",
                     decoder_data_out, decoder_control_out, sync_error, decoder_error_out);
        end
    end

endmodule

module stimulus_generator(
    input  logic        clk_in,
    output logic        rst_in,
    output logic        decoder_data_valid_in,
    output logic [65:0] decoder_data_in,
    output logic        invalid_data_in,
    output logic        done
);

    logic [1:0] sync_headers[0:3];

    initial begin
        sync_headers[0] = 2'b01;
        sync_headers[1] = 2'b10;
        sync_headers[2] = 2'b00;
        sync_headers[3] = 2'b11;
    end

    task automatic generate_stimulus();
        decoder_data_in       <= 66'b0;
        invalid_data_in       <= 1'b0;
        done                  <= 0;
        decoder_data_valid_in <= 0;
        rst_in                = 1'b1;
        repeat (4) @(posedge clk_in);
        rst_in                = 1'b0;

        decoder_data_in       <= {2'b01, 64'hA5A5A5A5A5A5A5A5};
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 64'hFFFFFFFFFFFFFFFF};
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b11, 64'h123456789ABCDEF0};
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b00, 64'hFEDCBA9876543210};
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        for (int i = 0; i < 5; i++) begin
            logic [63:0] random_data = $urandom;
            decoder_data_in          <= {2'b01, random_data};
            decoder_data_valid_in    <= 1;
            @(posedge clk_in);
        end

        // test cases for control-only and mixed modes
        generate_control_only_testcases();
        generate_mixed_mode_testcases();
        generate_mixed_mode_invalid_testcases();
        generate_mixed_mode_invalid_type();
        reset_check_state();

        done                  <= 1;
        decoder_data_valid_in <= 0;

        @(posedge clk_in);
        @(posedge clk_in);
        @(posedge clk_in);
        $display("All test cases completed. Ending simulation.");
        $finish;
    endtask

    task automatic generate_control_only_testcases();
        // Control-only mode test cases
        decoder_data_in       <= {2'b10, 8'h1E, {8{7'h00}}}; // All control characters
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h1E, {8{7'h1E}}};
        decoder_data_valid_in <= 1;
        @(posedge clk_in);
    endtask

    task automatic reset_check_state();
        // Control-only mode test cases
        decoder_data_in       <= 66'b0;
        done                  <= 0;
        decoder_data_valid_in <= 0;
        rst_in                = 1'b1;
        repeat (4) @(posedge clk_in);
        rst_in                = 1'b0;
        @(posedge clk_in);
    endtask

    task automatic generate_mixed_mode_testcases();
        // Mixed mode test cases
        decoder_data_in       <= {2'b10, 8'h33, 56'hddccbb00000000}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h78, 56'h3456789abcdef0}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h87, 56'h00000000000000}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h99, 56'h000000000000AE}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hAA, 56'h0000000000A5A5}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hB4, 56'h00000000FEED55}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hCC, 56'h00000099887766}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hD2, 56'h00001234567890}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hE1, 56'h00FFEEDDCCBBAA}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hFF, 56'h773388229911AA}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h55, 56'h070707FF070707}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h66, 56'h7777770FDEEDDE}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h4B, 56'h0000000ABCDEFF}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h2D, 56'hAAAAAAF0000000}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h1E, 56'h3c78f1e3c78f1e}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h1E, 56'h00000000000000}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);
    endtask

    task automatic generate_mixed_mode_invalid_testcases();
        // Mixed mode test cases
        invalid_data_in       <= 1'b1;
        decoder_data_in       <= {2'b10, 8'h33, 56'hddccbb00000012}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h87, 56'h000000000000FF}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h99, 56'h0000000FF000AE}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hAA, 56'hFF00000000A5A5}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hB4, 56'hFF000000FEED55}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hCC, 56'hAA000099887766}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hD2, 56'hFE001234567890}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'hE1, 56'h11FFEEDDCCBBAA}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h55, 56'h07070700070707}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h66, 56'h77777711DEEDDE}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h4B, 56'h2200000ABCDE00}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h2D, 56'hAAAAAAF0000BC0}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h1E, 56'h1E1E1E00000000}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);

        decoder_data_in       <= {2'b10, 8'h77, 56'h3c78f1e3c78f1e}; // Mixed mode example
        decoder_data_valid_in <= 1;
        @(posedge clk_in);
    endtask

    task automatic generate_mixed_mode_invalid_type();
        decoder_data_in       <= {2'b10, 8'h77, 56'h3c78f1e3c78f1e}; // Mixed mode example
        @(posedge clk_in);
        decoder_data_valid_in <= 0;
    endtask

    initial begin
        generate_stimulus();
    end

endmodule