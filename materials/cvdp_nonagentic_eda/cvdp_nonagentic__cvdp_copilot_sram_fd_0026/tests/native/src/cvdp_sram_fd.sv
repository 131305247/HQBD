`timescale 1ns/1ps
/**************************************************************************
FILENAME:    cvdp_sram_fd.sv
DESCRIPTION: This file contains the RTL for a full-duplex dual-port RAM in SystemVerilog.
LATENCY:     Write latency = 1 clk cycle
             Read  latency = 1 clk cycle
**************************************************************************/
module cvdp_sram_fd #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input                         clk     , // clock input
    input                         ce      , // chip enable
    input                         a_we    , // channel A write enable
    input                         a_oe    , // channel A output enable
    input        [ADDR_WIDTH-1:0] a_addr  , // channel A address
    input        [DATA_WIDTH-1:0] a_wdata , // channel A write data
    output logic [DATA_WIDTH-1:0] a_rdata , // channel A read data out
    input                         b_we    , // channel B write enable
    input                         b_oe    , // channel B output enable
    input        [ADDR_WIDTH-1:0] b_addr  , // channel B address
    input        [DATA_WIDTH-1:0] b_wdata , // channel B write data
    output logic [DATA_WIDTH-1:0] b_rdata   // channel B read data out
);
    // Setup RAM_DEPTH parameter
    localparam RAM_DEPTH = 1 << ADDR_WIDTH;
    // Memory array
    logic [DATA_WIDTH-1:0] mem [0:RAM_DEPTH-1];
    // Channel A operations
    always_ff @(posedge clk) begin
        if (ce) begin
            `ifndef BUG_3
            if (a_oe) begin
            `else
            if (a_we) begin
            `endif
                a_rdata     <= mem[a_addr];
            end
            `ifndef BUG_3
            if (a_we) begin
            `else
            if (a_oe) begin
            `endif
                mem[a_addr] <= a_wdata;
            end
        end
        `ifndef BUG_1
        else begin
            a_rdata         <= 'b0;
        end
        `endif
    end
    // Channel B operations
    always_ff @(posedge clk) begin
        if (ce) begin
            `ifndef BUG_2
            if (b_oe) begin
            `else
            if (b_we) begin
            `endif
                b_rdata     <= mem[b_addr];
            end
            `ifndef BUG_2
            if (b_we) begin
            `else
            if (b_oe) begin
            `endif
                mem[b_addr] <= b_wdata;
            end
        end
        `ifndef BUG_0
        else begin
            b_rdata         <= 'b0;
        end
        `endif
    end
endmodule