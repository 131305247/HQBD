
module tb_encoder_8b10b;

    logic clk_in;
    logic reset_in;
    logic control_in;
    logic control_in_reg;
    logic [7:0] encoder_in;
    logic [7:0] encoder_in_reg;
    logic disparity_out_reg;
    logic disparity_reg;
    logic [9:0] encoder_out;
    logic stim_enable_in;
    logic enable_in;

    encoder_8b10b uut (
        .clk_in(clk_in),
        .reset_in(reset_in),
        .control_in(control_in),
        .encoder_in(encoder_in),
        .disparity_data_in(disparity_reg),
        .disparity_out(disparity_reg),
        .encoder_out(encoder_out)
    );

    initial begin
        clk_in = 0;
        forever #5 clk_in = ~clk_in;
    end

    //stimulus generation logic
    logic [7:0] control_symbols [0:11];
    int i;

    initial begin
        control_symbols[0]  = 8'h1C;
        control_symbols[1]  = 8'h3C;
        control_symbols[2]  = 8'h5C;
        control_symbols[3]  = 8'h7C;
        control_symbols[4]  = 8'h9C;
        control_symbols[5]  = 8'hBC;
        control_symbols[6]  = 8'hDC;
        control_symbols[7]  = 8'hFC;
        control_symbols[8]  = 8'hF7;
        control_symbols[9]  = 8'hFB;
        control_symbols[10] = 8'hFD;
        control_symbols[11] = 8'hFE;

	reset_in = 1;
        encoder_in <= 8'b0;
        enable_in <= 0;
        control_in <= 0;
        #20 reset_in = 0;

        @(posedge stim_enable_in);
        test_reset_in_behavior();
        test_control_symbols();
        test_initial_default_output();
        test_random_control_symbols();
        test_same_control_symbol();
        test_invalid_control_input();
        test_rtl_bug_behavior();
        test_rtl_continuous_control_symbol_encoding();
        test_rtl_continuous_data_symbol_encoding();
        test_random_data_symbol_input();
        test_same_random_data_symbol_input();
    end

    task test_reset_in_behavior();
        $display("TC1");
        @(posedge clk_in);
        reset_in <= 1;
        #20;
        reset_in <= 0;
        control_in <= 1;
        enable_in <= 1;
        encoder_in <= 8'b0;
        @(posedge clk_in);
    endtask

    task test_control_symbols();
        $display("TC2");
        for (i = 0; i < 12; i++) begin
            @(posedge clk_in);
            control_in <= 1;
            enable_in <= 1;
            encoder_in <= control_symbols[i];
        end
        @(posedge clk_in);
        enable_in <= 0;
    endtask

    task test_initial_default_output();
        $display("TC3");
        @(posedge clk_in);
        control_in <= 0;
        enable_in <= 0;
        encoder_in <= 8'b0;
        @(posedge clk_in);
    endtask

    task test_random_control_symbols();
        $display("TC4");
        for (int j = 0; j < 20; j++) begin
            @(posedge clk_in);
            control_in <= 1;
            enable_in <= 1;
            encoder_in <= control_symbols[$urandom % 12];
        end
    endtask

    task test_same_control_symbol();
        $display("TC5");
        for (int j = 0; j < 20; j++) begin
            @(posedge clk_in);
            control_in <= 1;
            enable_in <= 1;
            encoder_in <= 8'hDC;
        end
    endtask

    task test_invalid_control_input();
        $display("TC6");
        @(posedge clk_in);
        enable_in <= 0;
        control_in <= 0;
        reset_in <= 1;
        @(posedge clk_in);
        @(posedge clk_in);
        reset_in <= 0;
        for (int k = 0; k < 20; k++) begin
            @(posedge clk_in);
            control_in <= 1;
            enable_in <= 1;
            encoder_in <= 8'hFF;
        end
    endtask

    task test_rtl_bug_behavior();
        $display("TC7");
        @(posedge clk_in);
        control_in <= 0;
        enable_in <= 0;
        encoder_in <= 8'h1C;
        @(posedge clk_in);
        encoder_in <= 8'h00;
    endtask

    task test_rtl_continuous_control_symbol_encoding();
        $display("TC8");
        @(posedge clk_in);
        enable_in <= 0;
        control_in <= 0;
        reset_in <= 1;
        @(posedge clk_in);
        @(posedge clk_in);
        reset_in <= 0;
        for (int l = 0; l < 20; l++) begin
            @(posedge clk_in);
            control_in <= 1;
            enable_in <= 1;
            encoder_in <= (l > 9) ? 8'hDC : 8'hFC;
        end
    endtask

    task test_rtl_continuous_data_symbol_encoding();
        $display("TC9");
        @(posedge clk_in);
        enable_in <= 0;
        control_in <= 0;
        encoder_in <= 0;
        reset_in <= 1;
        @(posedge clk_in);
        @(posedge clk_in);
        control_in <= 0;
        reset_in <= 0;
        for (int l = 0; l < 256; l++) begin
            control_in <= 0;
            enable_in <= 1;
            encoder_in <= l;
            @(posedge clk_in);
        end
        encoder_in <= 0;
    endtask

    task test_random_data_symbol_input();
        $display("TC10");
        @(posedge clk_in);
        enable_in <= 0;
        control_in <= 0;
        reset_in <= 1;
        @(posedge clk_in);
        @(posedge clk_in);
        reset_in <= 0;
        for (int k = 0; k < 100; k++) begin
            control_in <= 0;
            enable_in <= 1;
            encoder_in <= $urandom % 256;
            @(posedge clk_in);
        end
    endtask

    task test_same_random_data_symbol_input();
        $display("TC11");
        @(posedge clk_in);
        enable_in <= 0;
        control_in <= 0;
        reset_in <= 1;
        @(posedge clk_in);
        @(posedge clk_in);
        reset_in <= 0;
        encoder_in <= $urandom % 256;
        for (int k = 0; k < 10; k++) begin
            control_in <= 0;
            enable_in <= 1;
            @(posedge clk_in);
        end
    endtask
    
    initial begin
        stim_enable_in = 0;
        #200 stim_enable_in = 1;
        #5000 $finish;
    end
    
    initial begin
        $dumpfile("test.vcd");
        $dumpvars(0, tb_encoder_8b10b);
    end

    initial begin
        @(posedge stim_enable_in);
        forever @(posedge clk_in) begin
            $display("Stimulus Sent: encoder_in = %b, encoder_out = %b,control=%b",encoder_in, encoder_out, control_in);
        end
    end

endmodule

