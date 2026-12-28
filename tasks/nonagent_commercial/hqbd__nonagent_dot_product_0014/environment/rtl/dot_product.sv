module dot_product (
    input               clk_in,                     // Clock signal
    input               reset_in,                   // Asynchronous Reset signal, Active HIGH
    input               start_in,                   // Start computation signal
    input       [7:0]   dot_length_in,              // Length of the dot product vectors
    input       [31:0]  vector_a_in,                // Input vector A (32-bit)
    input               vector_a_valid_in,          // Valid signal for vector A
    input       [31:0]  vector_b_in,                // Input vector B (32-bit)
    input               vector_b_valid_in,          // Valid signal for vector B
    input               a_complex_in,               // Is vector A complex? (1 = complex, 0 = real)
    input               b_complex_in,               // Is vector B complex? (1 = complex, 0 = real)
    output logic [31:0] dot_product_out,            // Output dot product result (32-bit)
    output logic        dot_product_error_out,      // Error signal for invalid input conditions
    output logic        dot_product_valid_out       // Valid signal for dot product output
);

    typedef enum logic [1:0] {
        IDLE    = 2'b00,
        COMPUTE = 2'b01,
        OUTPUT  = 2'b10,
        ERROR   = 2'b11
    } state_t;

    state_t state;
    logic [31:0] acc;
    logic signed [31:0] acc_re, acc_im;
    logic [7:0] cnt;
    logic [7:0] dot_length_reg;
    logic a_complex_reg;
    logic b_complex_reg;
    logic vector_a_valid_in_prev;
    logic vector_b_valid_in_prev;

    wire signed [15:0] a_re, a_im;
    wire signed [15:0] b_re, b_im;

    logic               start_d1;
    logic       [7:0]   dot_length_d1;
    logic       [31:0]  vector_a_d1;
    logic               vector_a_valid_d1;
    logic       [31:0]  vector_b_d1;
    logic               vector_b_valid_d1;
    logic               a_complex_d1;
    logic               b_complex_d1;

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            start_d1           <= 1'b0;
            dot_length_d1      <= 8'b0;
            vector_a_d1        <= 32'b0;
            vector_a_valid_d1  <= 1'b0;
            vector_b_d1        <= 32'b0;
            vector_b_valid_d1  <= 1'b0;
            a_complex_d1      <= 1'b0;
            b_complex_d1       <= 1'b0;
        end else begin
            start_d1           <= start_in;
            dot_length_d1      <= dot_length_in;
            vector_a_d1        <= vector_a_in;
            vector_a_valid_d1  <= vector_a_valid_in;
            vector_b_d1        <= vector_b_in;
            vector_b_valid_d1  <= vector_b_valid_in;
            a_complex_d1       <= a_complex_in;
            b_complex_d1       <= b_complex_in;
        end
    end

    assign a_re = a_complex_reg ? vector_a_d1[15:0] : vector_a_d1;
    assign a_im = a_complex_reg ? vector_a_d1[31:16] : 0;
    assign b_re = b_complex_reg ? vector_b_d1[15:0] : vector_b_d1;
    assign b_im = b_complex_reg ? vector_b_d1[31:16] : 0;

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            state <= IDLE;
            acc <= 0;
            acc_re <= 0;
            acc_im <= 0;
            cnt <= 0;
            dot_product_out <= 0;
            dot_product_valid_out <= 0;
            dot_length_reg <= 0;
            a_complex_reg <= 0;
            b_complex_reg <= 0;
        end else begin
            case (state)
                IDLE: begin
                    dot_product_valid_out <= 0;
                    dot_length_reg <= dot_length_d1;
                    a_complex_reg <= a_complex_d1;
                    b_complex_reg <= b_complex_d1;
                    if (start_d1) begin
                        state <= COMPUTE;
                        acc <= 0;
                        acc_re <= 0;
                        acc_im <= 0;
                        cnt <= 0;
                    end
                end
                COMPUTE: begin
                    if (vector_a_valid_d1 && vector_b_valid_d1) begin
                        if (a_complex_reg || b_complex_reg) begin
                            if (a_complex_reg && b_complex_reg) begin
                                acc_re <= acc_re + (a_re * b_re - a_im * b_im);
                                acc_im <= acc_im + (a_re * b_im + a_im * b_re);
                            end else if (a_complex_reg) begin
                                acc_re <= acc_re + (a_re * b_re);
                                acc_im <= acc_im + (a_im * b_re);
                            end else if (b_complex_reg) begin
                                acc_re <= acc_re + (a_re * b_re);
                                acc_im <= acc_im + (a_re * b_im);
                            end
                        end else begin
                            acc <= acc + (vector_a_d1 * vector_b_d1);
                        end
                        cnt <= cnt + 1;
                    end
                    if (cnt == dot_length_reg - 1) begin
                        state <= OUTPUT;
                    end else if (dot_product_error_out) begin
                        state <= ERROR;
                    end else begin
                        state <= COMPUTE;
                    end
                end
                OUTPUT: begin
                    if (a_complex_reg || b_complex_reg) begin
                        dot_product_out <= {acc_im[15:0], acc_re[15:0]};
                    end else begin
                        dot_product_out <= acc;
                    end
                    dot_product_valid_out <= 1;
                    state <= IDLE;
                end
                ERROR: begin
                    dot_product_out <= 0;
                    dot_product_valid_out <= 0;
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            dot_product_error_out <= 0;
        end else begin
            if (state == IDLE && start_d1) begin
                dot_product_error_out <= 0;
            end
            if (state == COMPUTE) begin
                if ((vector_a_valid_in_prev && !vector_a_valid_d1) || (vector_b_valid_in_prev && !vector_b_valid_d1)) begin
                    dot_product_error_out <= 1;
                end
            end
        end
    end

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            vector_a_valid_in_prev <= 0;
            vector_b_valid_in_prev <= 0;
        end else begin
            vector_a_valid_in_prev <= vector_a_valid_d1;
            vector_b_valid_in_prev <= vector_b_valid_d1;
        end
    end
    
endmodule