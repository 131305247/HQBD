`timescale 1ns/1ps

module ahb_ddr_bridge_enc_dec #(
    parameter ADDR_WIDTH = 10,
    parameter DATA_WIDTH = 32
)(
    input  logic        hclk,
    input  logic        hresetn,

    // AHB-Lite Interface
    input  logic [ADDR_WIDTH-1:0] haddr,
    input  logic [DATA_WIDTH-1:0] hwdata,
    output logic [DATA_WIDTH-1:0] hrdata,
    input  logic        hwrite,
    input  logic [1:0]  htrans,
    output logic        hreadyout,
    output logic [1:0]  hresp,

    // DDR Memory Interface
    output logic        ddr_clk,
    output logic [ADDR_WIDTH-1:0] ddr_addr,
    output logic [DATA_WIDTH-1:0] ddr_wdata, 
    input  logic [DATA_WIDTH-1:0] ddr_rdata,
    output logic        ddr_wr,
    output logic        ddr_read,
    input  logic        ddr_ready
);

    // Internal Buffers
    logic [ADDR_WIDTH-1:0] addr_reg;
    logic [DATA_WIDTH-1:0] data_reg;
    logic        ddr_read_d1, ddr_wr_d1;
    logic        hwrite_d1;
    logic        ddr_read_d2;
    logic [1:0]  htrans_d1;
    logic        write_pending, read_pending;
    logic        ddr_write;

    // AES Encryption Module
    logic [DATA_WIDTH-1:0] encrypted_wdata;
    logic [DATA_WIDTH-1:0] decrypted_rdata;

    encrypt_module aes_enc_inst (
        .clk(hclk),
        .resetn(hresetn),
        .data_in(hwdata),
        .valid(hwrite),
        .data_out(encrypted_wdata)
    );

    decrypt_module aes_dec_inst (
        .clk(hclk),
        .resetn(hresetn),
        .data_in(ddr_rdata),
        .valid(ddr_read_d1),
        .data_out(decrypted_rdata)
    );

    // AHB State Tracking
    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        WRITE = 2'b01,
        READ  = 2'b10
    } state_t;

    state_t state;
    
    assign ddr_clk = hclk;

    // AHB Transaction Processing
    always_ff @(posedge hclk or negedge hresetn) begin
    `ifndef BUG_0
        if (!hresetn) begin
            state <= IDLE;
    `else
        if (!hresetn) begin
            state <= WRITE; //BUG 0
    `endif
            hreadyout    <= 1'b1;
            addr_reg     <= 'h0;
            data_reg     <= 'h0;
            write_pending <= 1'b0;
            read_pending  <= 1'b0;
            ddr_write     <= 1'b0;
            ddr_wdata    <= 'h0;
            ddr_addr     <= 'h0;
            ddr_read     <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    ddr_read  <= 1'b0;
                    ddr_write <= 1'b0;
                    hreadyout <= 1'b1;

                    if (htrans_d1[1] == 1'b1) begin // Check for valid transaction
                        addr_reg <= haddr;
                        if (hwrite_d1) begin
                            data_reg      <= encrypted_wdata; //hwdata avail after 1 clock delay;
                            state         <= WRITE;
                            write_pending <= 1'b1;
                        end else begin
                            state         <= READ;
                            read_pending  <= 1'b1;
                        end
                    end
                end

                WRITE: begin
                    if (ddr_ready) begin
                    `ifndef BUG_1
                        ddr_addr  <= addr_reg;
                        ddr_wdata <= data_reg; 
                    `else
                        ddr_addr  <= data_reg; // BUG 1
                        ddr_wdata <= addr_reg;
                    `endif
                        ddr_write <= 1'b1;
                        write_pending <= 1'b0;
                        hreadyout  <= 1'b1;
                        state      <= IDLE;
                    end else begin
                        hreadyout <= 1'b0;
                    end
                end

                READ: begin
                    if (ddr_ready) begin
                        ddr_addr  <= addr_reg;
                        ddr_read  <= 1'b1;
                        read_pending <= 1'b0;
                        hreadyout  <= 1'b1;
                        state      <= IDLE;
                    end else begin
                        hreadyout <= 1'b0;
                        ddr_read  <= 1'b0;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

    // Sequential Delay Registers for Read/Write Signals
    always_ff @(posedge hclk or negedge hresetn) begin
        if (!hresetn) begin
            ddr_read_d1 <= 1'b0;
            ddr_read_d2 <= 1'b0;
            ddr_wr_d1   <= 1'b0;
            hwrite_d1 <= 'b0;
            htrans_d1 <= 2'b0;
        end else begin
            ddr_read_d1 <= ddr_read;
            ddr_read_d2 <= ddr_read_d1;
            ddr_wr_d1   <= ddr_write;
            hwrite_d1 <= hwrite;
            htrans_d1 <= htrans;
        end
    end

    assign ddr_wr = ddr_write & ~ddr_wr_d1;  // Ensuring proper write pulse generation

    // Read Data Capture
    always_ff @(posedge hclk or negedge hresetn) begin
        if (!hresetn)
            hrdata <= 'h0;
        else if (ddr_read_d2)
            hrdata <= decrypted_rdata;
    end

    // HRESP Generation
    always_ff @(posedge hclk or negedge hresetn) begin
        if (!hresetn) begin
            hresp <= 2'b00; // OKAY
        end else if (state != IDLE && !hreadyout) begin
            hresp <= (!ddr_ready) ? 2'b10 : 2'b00; // RETRY if DDR is not ready, otherwise OKAY
        end else begin
            hresp <= 2'b00; // OKAY
        end
    end

endmodule
