module huffman_encoder(
    input wire clk,
    input wire reset,
    input wire data_valid,
    input wire [3:0] data_in,
    input wire [1:0] data_priority,
    input wire update_enable,
    input wire [3:0] config_symbol,
    input wire [6:0] config_code,
    input wire [2:0] config_length,
    output reg [6:0] huffman_code_out,
    output reg code_valid,
    output reg error_flag
);

    localparam [2:0] IDLE         = 3'd0;
    localparam [2:0] PREPARE      = 3'd1;
    localparam [2:0] CHECK_UPDATE = 3'd2;
    localparam [2:0] ENCODE       = 3'd3;
    localparam [2:0] OUTPUT       = 3'd4;
    localparam [2:0] HANDLE_ERROR = 3'd5;
    localparam [2:0] UPDATE_TABLE = 3'd6;

    localparam [1:0] PRIO_HIGH = 2'b11;
    localparam [1:0] PRIO_MED  = 2'b10;
    localparam [1:0] PRIO_LOW  = 2'b01;

    localparam [4:0] QUEUE_DEPTH = 5'd16;

    reg [2:0] state;
    reg update_enable_prev;
    reg update_pending;

    // Huffman code/length RAM outputs
    wire [6:0] huffman_code;
    wire [2:0] code_length;

    // Priority queue RAM outputs
    wire [3:0] queue_high_out;
    wire [3:0] queue_medium_out;
    wire [3:0] queue_low_out;

    // Huffman code/length RAM controls
    wire code_ram_we;
    wire [3:0] code_ram_addr;
    wire [6:0] code_ram_din;

    wire length_ram_we;
    wire [3:0] length_ram_addr;
    wire [2:0] length_ram_din;

    // Priority queue RAM controls
    reg queue_high_we;
    reg queue_medium_we;
    reg queue_low_we;

    reg [3:0] queue_high_addr;
    reg [3:0] queue_medium_addr;
    reg [3:0] queue_low_addr;

    reg [3:0] queue_high_din;
    reg [3:0] queue_medium_din;
    reg [3:0] queue_low_din;

    // Queue bookkeeping
    reg [3:0] high_head, high_tail;
    reg [3:0] medium_head, medium_tail;
    reg [3:0] low_head, low_tail;

    reg [4:0] high_count;
    reg [4:0] medium_count;
    reg [4:0] low_count;

    reg [1:0] read_priority;

    wire is_high_prio = (data_priority == PRIO_HIGH);
    wire is_med_prio  = (data_priority == PRIO_MED);
    wire is_low_prio  = (data_priority == PRIO_LOW) || (data_priority == 2'b00);

    wire pop_high   = (state == PREPARE) && (read_priority == PRIO_HIGH) && (high_count != 0);
    wire pop_medium = (state == PREPARE) && (read_priority == PRIO_MED)  && (medium_count != 0);
    wire pop_low    = (state == PREPARE) && (read_priority == PRIO_LOW)  && (low_count != 0);

    wire high_write = data_valid && !reset && is_high_prio &&
                      ((high_count < QUEUE_DEPTH) || pop_high);

    wire med_write  = data_valid && !reset && is_med_prio &&
                      ((medium_count < QUEUE_DEPTH) || pop_medium);

    wire low_write  = data_valid && !reset && is_low_prio &&
                      ((low_count < QUEUE_DEPTH) || pop_low);

    wire queue_error = data_valid && !reset && (
        (is_high_prio && !((high_count < QUEUE_DEPTH) || pop_high)) ||
        (is_med_prio  && !((medium_count < QUEUE_DEPTH) || pop_medium)) ||
        (is_low_prio  && !((low_count < QUEUE_DEPTH) || pop_low))
    );

    wire [3:0] selected_symbol = (read_priority == PRIO_HIGH) ? queue_high_out :
                                 (read_priority == PRIO_MED)  ? queue_medium_out :
                                                                queue_low_out;

    wire update_pulse = update_enable && !update_enable_prev;

    assign code_ram_we = (state == UPDATE_TABLE) && !reset;
    assign code_ram_addr = (state == UPDATE_TABLE) ? config_symbol :
                           (state == PREPARE)      ? selected_symbol :
                                                     config_symbol;
    assign code_ram_din = config_code;

    assign length_ram_we = (state == UPDATE_TABLE) && !reset;
    assign length_ram_addr = (state == UPDATE_TABLE) ? config_symbol :
                             (state == PREPARE)      ? selected_symbol :
                                                       config_symbol;
    assign length_ram_din = config_length;

    single_port_ram #(
        .DATA_WIDTH(7),
        .ADDR_WIDTH(4)
    ) huffman_code_ram (
        .clk(clk),
        .we(code_ram_we),
        .addr(code_ram_addr),
        .din(code_ram_din),
        .dout(huffman_code)
    );

    single_port_ram #(
        .DATA_WIDTH(3),
        .ADDR_WIDTH(4)
    ) huffman_length_ram (
        .clk(clk),
        .we(length_ram_we),
        .addr(length_ram_addr),
        .din(length_ram_din),
        .dout(code_length)
    );

    single_port_ram #(
        .DATA_WIDTH(4),
        .ADDR_WIDTH(4)
    ) queue_high_ram (
        .clk(clk),
        .we(queue_high_we),
        .addr(queue_high_addr),
        .din(queue_high_din),
        .dout(queue_high_out)
    );

    single_port_ram #(
        .DATA_WIDTH(4),
        .ADDR_WIDTH(4)
    ) queue_medium_ram (
        .clk(clk),
        .we(queue_medium_we),
        .addr(queue_medium_addr),
        .din(queue_medium_din),
        .dout(queue_medium_out)
    );

    single_port_ram #(
        .DATA_WIDTH(4),
        .ADDR_WIDTH(4)
    ) queue_low_ram (
        .clk(clk),
        .we(queue_low_we),
        .addr(queue_low_addr),
        .din(queue_low_din),
        .dout(queue_low_out)
    );

    always @* begin
        queue_high_we   = 1'b0;
        queue_medium_we = 1'b0;
        queue_low_we    = 1'b0;

        queue_high_addr   = 4'd0;
        queue_medium_addr = 4'd0;
        queue_low_addr    = 4'd0;

        queue_high_din   = 4'd0;
        queue_medium_din = 4'd0;
        queue_low_din    = 4'd0;

        if (!reset) begin
            if (data_valid) begin
                if (high_write) begin
                    queue_high_we   = 1'b1;
                    queue_high_addr = high_tail;
                    queue_high_din  = data_in;
                end

                if (med_write) begin
                    queue_medium_we   = 1'b1;
                    queue_medium_addr = medium_tail;
                    queue_medium_din  = data_in;
                end

                if (low_write) begin
                    queue_low_we   = 1'b1;
                    queue_low_addr = low_tail;
                    queue_low_din  = data_in;
                end
            end else if (state == IDLE) begin
                if (high_count != 0) begin
                    queue_high_addr = high_head;
                end else if (medium_count != 0) begin
                    queue_medium_addr = medium_head;
                end else if (low_count != 0) begin
                    queue_low_addr = low_head;
                end
            end
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state              <= IDLE;
            update_enable_prev <= 1'b0;
            update_pending     <= 1'b0;

            high_head   <= 4'd0;
            high_tail   <= 4'd0;
            medium_head <= 4'd0;
            medium_tail <= 4'd0;
            low_head    <= 4'd0;
            low_tail    <= 4'd0;

            high_count   <= 5'd0;
            medium_count <= 5'd0;
            low_count    <= 5'd0;

            read_priority     <= PRIO_HIGH;
            huffman_code_out  <= 7'd0;
            code_valid        <= 1'b0;
            error_flag        <= 1'b0;
        end else begin
            update_enable_prev <= update_enable;

            if (update_pulse && (state != IDLE)) begin
                update_pending <= 1'b1;
            end

            // High-priority queue count update
            if (high_write && pop_high) begin
                high_count <= high_count;
            end else if (high_write) begin
                high_count <= high_count + 1'b1;
            end else if (pop_high) begin
                high_count <= high_count - 1'b1;
            end

            // Medium-priority queue count update
            if (med_write && pop_medium) begin
                medium_count <= medium_count;
            end else if (med_write) begin
                medium_count <= medium_count + 1'b1;
            end else if (pop_medium) begin
                medium_count <= medium_count - 1'b1;
            end

            // Low-priority queue count update
            if (low_write && pop_low) begin
                low_count <= low_count;
            end else if (low_write) begin
                low_count <= low_count + 1'b1;
            end else if (pop_low) begin
                low_count <= low_count - 1'b1;
            end

            if (high_write) begin
                high_tail <= high_tail + 1'b1;
            end
            if (pop_high) begin
                high_head <= high_head + 1'b1;
            end

            if (med_write) begin
                medium_tail <= medium_tail + 1'b1;
            end
            if (pop_medium) begin
                medium_head <= medium_head + 1'b1;
            end

            if (low_write) begin
                low_tail <= low_tail + 1'b1;
            end
            if (pop_low) begin
                low_head <= low_head + 1'b1;
            end

            if (queue_error) begin
                error_flag <= 1'b1;
            end

            case (state)
                IDLE: begin
                    code_valid <= 1'b0;

                    if (update_pending || update_pulse) begin
                        update_pending <= 1'b0;
                        state <= CHECK_UPDATE;
                    end else if (!data_valid &&
                                 ((high_count != 0) || (medium_count != 0) || (low_count != 0))) begin
                        if (high_count != 0) begin
                            read_priority <= PRIO_HIGH;
                        end else if (medium_count != 0) begin
                            read_priority <= PRIO_MED;
                        end else begin
                            read_priority <= PRIO_LOW;
                        end

                        state <= PREPARE;
                    end
                end

                PREPARE: begin
                    state <= ENCODE;
                end

                ENCODE: begin
                    if (code_length == 3'd0) begin
                        code_valid <= 1'b0;
                        state      <= HANDLE_ERROR;
                    end else begin
                        huffman_code_out <= huffman_code;
                        code_valid       <= 1'b1;
                        state            <= OUTPUT;
                    end
                end

                OUTPUT: begin
                    code_valid <= 1'b0;
                    state      <= IDLE;
                end

                CHECK_UPDATE: begin
                    if (config_length == 3'd0) begin
                        state <= HANDLE_ERROR;
                    end else begin
                        state <= UPDATE_TABLE;
                    end
                end

                UPDATE_TABLE: begin
                    state <= IDLE;
                end

                HANDLE_ERROR: begin
                    error_flag <= 1'b1;
                    code_valid <= 1'b0;
                    state      <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

endmodule
