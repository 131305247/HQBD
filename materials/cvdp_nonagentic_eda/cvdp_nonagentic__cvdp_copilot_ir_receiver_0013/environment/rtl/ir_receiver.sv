module ir_receiver (
    input  logic        reset_in,               // Active HIGH reset
    input  logic        clk_in,                 // System clock (10 KHz, 100us)
    input  logic        ir_signal_in,           // Input signal (IR)
    output logic [6:0]  ir_function_code_out,   // Decoded output for different functions
    output logic [4:0]  ir_device_address_out,  // "00001": TV, "00010":HDMI1, "00100":USB, "01000":HDMI2, "10000": VCR
    output logic        ir_output_valid         // Indicates validity of the decoded frame
);

    typedef enum logic [2:0] {idle, start, decoding, finish, frame_space} ir_state;
    ir_state present_state, next_state;

    logic started;
    logic decoded;
    logic failed;
    logic success;
    logic frame_full;
    logic ir_frame_valid;

    int cycle_counter;
    int frame_space_counter;
    int bit_counter;

    logic [11:0] ir_frame_reg;
    logic [11:0] ir_frame_out;
    logic stored;

    always_ff @(posedge clk_in or posedge reset_in) begin
        if (reset_in)
            present_state <= idle;
        else
            present_state <= next_state;
    end

    always_comb begin
        case (present_state)
            idle: begin
                if (ir_signal_in == 1 && started == 0)
                    next_state = start;
                else
                    next_state = idle;
            end
            start: begin
                if (ir_signal_in == 0 && started == 1)
                    next_state = decoding;
                else if (failed == 1)
                    next_state = idle;
                else
                    next_state = start;
            end
            decoding: begin
                if (decoded == 1)
                    next_state = finish;
                else if (failed == 1)
                    next_state = idle;
                else
                    next_state = decoding;
            end
            finish: begin
                if (success == 1)
                    next_state = frame_space;
                else
                    next_state = finish;
            end
            frame_space: begin
                if (frame_full)
                    next_state = idle;
                else
                    next_state = frame_space;
            end
            default: next_state = idle;
        endcase
    end

    always_ff @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            cycle_counter        <= 0;
            frame_space_counter  <= 0;
            bit_counter          <= -1;
            failed               <= 0;
            started              <= 0;
            decoded              <= 0;
            success              <= 0;
            stored               <= 0;
            ir_frame_reg         <= 12'b000000000000;
            ir_frame_out         <= 12'b000000000000;
            ir_frame_valid       <= 1'b0;
            frame_full           <= 1'b0;
        end
        else begin
            case (next_state)
                idle: begin
                    cycle_counter        <= 0;
                    bit_counter          <= -1;
                    frame_space_counter  <= 0;
                    failed               <= 0;
                    started              <= 0;
                    decoded              <= 0;
                    success              <= 0;
                    stored               <= 0;
                    ir_frame_reg         <= 12'b000000000000;
                    ir_frame_valid       <= 1'b0;
                    frame_full           <= 1'b0;
                end
                start: begin
                    if (cycle_counter < 24) begin
                        cycle_counter <= cycle_counter + 1;
                        if (cycle_counter < 20 && ir_signal_in == 0)
                            failed <= 1;
                    end
                    else begin
                        started       <= 1;
                        cycle_counter <= 0;
                    end
                end
                decoding: begin
                    if (bit_counter < 12) begin
                        if (ir_signal_in == 1) begin
                            stored        <= 0;
                            cycle_counter <= cycle_counter + 1;
                        end
                        else begin
                            if (stored == 0) begin
                                if (bit_counter > -1) begin
                                    if (cycle_counter > 10)
                                        ir_frame_reg[bit_counter] <= 1;
                                    else
                                        ir_frame_reg[bit_counter] <= 0;
                                end
                                bit_counter   <= bit_counter + 1;
                                cycle_counter <= 0;
                                stored        <= 1;
                            end
                        end
                    end
                    else begin
                        decoded <= 1;
                    end
                    frame_space_counter <= frame_space_counter + 1;
                end
                finish: begin
                    ir_frame_out         <= ir_frame_reg;
                    ir_frame_valid       <= 1'b1;
                    success              <= 1;
                    frame_space_counter  <= frame_space_counter + 1;
                end
                frame_space: begin
                    success              <= 0;
                    ir_frame_valid       <= 1'b0;
                    ir_frame_out         <= 12'b0;
                    frame_space_counter  <= frame_space_counter + 1;
                    if (frame_space_counter < 424)
                        frame_full <= 0;
                    else
                        frame_full <= 1;
                end
                default: begin
                    cycle_counter        <= 0;
                    frame_space_counter  <= 0;
                    bit_counter          <= -1;
                    failed               <= 0;
                    started              <= 0;
                    decoded              <= 0;
                    success              <= 0;
                    stored               <= 0;
                    ir_frame_reg         <= 12'b000000000000;
                    ir_frame_out         <= 12'b000000000000;
                    ir_frame_valid       <= 1'b0;
                    frame_full           <= 1'b0;
                end
            endcase
        end
    end

    logic [3:0] device_function_code;
    logic [4:0] device_address_out;

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            device_function_code <= 4'b0000;
        end
        else begin
            if (ir_frame_reg[6:4] == 3'b000) begin
                case (ir_frame_reg[3:0])
                    4'b0000: device_function_code = 4'b0001;
                    4'b0001: device_function_code = 4'b0010;
                    4'b0010: device_function_code = 4'b0011;
                    4'b0011: device_function_code = 4'b0100;
                    4'b0100: device_function_code = 4'b0101;
                    4'b0101: device_function_code = 4'b0110;
                    4'b0110: device_function_code = 4'b0111;
                    4'b0111: device_function_code = 4'b1000;
                    4'b1000: device_function_code = 4'b1001;
                    4'b1001: device_function_code = 4'b0000;
                    default: device_function_code = 4'b0000;
                endcase
            end
            else begin
                case (ir_frame_reg[6:0])
                    7'b0010000: device_function_code = 4'b0001;
                    7'b0010001: device_function_code = 4'b0010;
                    7'b0010010: device_function_code = 4'b0011;
                    7'b0010011: device_function_code = 4'b0100;
                    7'b0010100: device_function_code = 4'b0101;
                    7'b0010101: device_function_code = 4'b0110;
                    7'b0010110: device_function_code = 4'b0111;
                    default: device_function_code = 4'b0000;
                endcase
            end
        end
    end

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            device_address_out <= 5'b00000;
        end
        else begin
            case (ir_frame_reg[11:7])
                5'b00000: device_address_out = 5'b00001;
                5'b00001: device_address_out = 5'b00010;
                5'b00010: device_address_out = 5'b00100;
                5'b00011: device_address_out = 5'b01000;
                5'b00100: device_address_out = 5'b10000;
                default: device_address_out = 5'b00000;
            endcase
        end
    end

    assign ir_function_code_out = (ir_frame_valid) ? ((ir_frame_reg[6:4] == 3'b000) ? {3'b000, device_function_code} : {device_function_code[2:0], 4'b1111}) : 'd0;
    assign ir_device_address_out = (ir_frame_valid) ? device_address_out : 'd0;
    assign ir_output_valid = ir_frame_valid;

endmodule