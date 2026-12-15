package axi_dsp_op_pkg;

    localparam ADDR_W = 2;
    localparam DATA_W = 32;
    localparam STRB_W = 4;
    localparam OPR_A_W = 32;
    localparam OPR_B_W = 32;
    localparam OPR_C_W = 32;
    localparam OPR_O_W = 32;

    typedef enum logic [1:0] { 
        IDLE = 2'b00,
        ON   = 2'b01,
        BUSY = 2'b10,
        DONE = 2'b11
    } st_state_t;

    typedef enum logic [1:0] { 
        RD_IDLE=2'b00,
        RD_ADDR=2'b01,
        RD_DATA=2'b10
    } rd_state_t;

endpackage : axi_dsp_op_pkg

module axi_dsp_op
    import axi_dsp_op_pkg::*;
#(
    parameter ADDR_W = axi_dsp_op_pkg::ADDR_W
) (
    input logic ACLK,
    input logic ARESET_n,
    
    // AXI Interface Signals
    input  logic [ADDR_W-1:0] AWADDR,
    input  logic AWVALID,
    output logic AWREADY,
    
    input  logic [DATA_W-1:0] WDATA,
    input  logic [STRB_W-1:0] WSTRB,
    input  logic WVALID,
    output logic WREADY,
    
    output logic [1:0] BRESP,
    output logic BVALID,
    input  logic BREADY,
    
    input  logic [ADDR_W-1:0] ARADDR,
    input  logic ARVALID,
    output logic ARREADY,
    
    output logic [DATA_W-1:0] RDATA,
    output logic [1:0] RRESP,
    output logic RVALID,
    input  logic RREADY,

    // To Trigger Control Unit
    input  logic trigger_ctrl
);

    //--- Out of range Address Check Function ---
    function automatic logic is_out_of_range_addr(logic [ADDR_W-1:0] addr);
        return (addr >= (2**ADDR_W));
    endfunction

    // We can write operands upto 'd3 [opr_a = 0, opr_b = 1, opr_c = 2, opr_o = 3]
    function automatic logic is_invalid_wr(logic [ADDR_W-1:0] addr);
        return (addr > 'd3);
    endfunction

    // Internal Signals
    logic start;
    logic stop;
    st_state_t status;
    logic [DATA_W-1:0] wdata_with_strb, wdata;
    logic we_dsp, we_axi, busy_dsp, w_val;
    logic [ADDR_W-1:0] addr_dsp, addr_axi;
    logic [DATA_W-1:0] din_dsp, din_axi;
    logic [DATA_W-1:0] dout_dsp, dout_axi;
    logic [STRB_W-1:0] wstrb;
    rd_state_t         rd_state;
    logic              aw_done;

    // Control and Status Unit
    control_status_unit #(
        .ADDR_W (ADDR_W)
    ) ctrl_unit (
        .clk         (ACLK),
        .rst_n       (ARESET_n),
        .trigger_ctrl(trigger_ctrl),
        .start       (start),
        .status      (status),
        .stop        (stop),
        .addr_dpram  (addr_dsp),
        .busy        (busy_dsp)
    );
    
    // DSP Operation Block
    dsp_operation_unit #(
        .ADDR_W (ADDR_W)
    ) dsp_unit (
        .clk        (ACLK),
        .rst_n      (ARESET_n),
        .start      (start),
        .stop       (stop),
        .status     (status),
        .addr_dpram (addr_dsp),
        .opr_dpram  (dout_dsp),
        .busy       (busy_dsp),
        .opr_o      (din_dsp),
        .opr_o_val  (we_dsp)
    );
    
    // Dual Port RAM
    dual_port_ram #(
        .ADDR_W (ADDR_W)
    ) dpram (
        .clk  (ACLK),
        .rst_n(ARESET_n),
        .we_dsp(we_dsp),
        .we_axi(we_axi),
        .addr_dsp(addr_dsp),
        .addr_axi(addr_axi),
        .din_dsp(din_dsp),
        .din_axi(din_axi),
        .dout_dsp(dout_dsp),
        .dout_axi(dout_axi)
    );

    // AXI <---> DPRAM
    // AWREADY and WREADY control
    always_ff @(posedge ACLK or negedge ARESET_n) begin
        if (!ARESET_n) begin
            AWREADY <= 1'b1;
            WREADY <= 1'b1;
        end
        else begin
            if (AWVALID && AWREADY) begin
                AWREADY <= 1'b0;
            end

            if (WVALID && WREADY) begin
                WREADY <= 1'b0;
            end
            else if (BVALID && BREADY) begin
                WREADY <= 1'b1;
                AWREADY <= 1'b1;
            end
        end
    end
    // WSTRB masking combinational logic
    always_comb begin
        wdata_with_strb = dout_axi; // Retain unmasked bytes from memory
        for (int i = 0; i < STRB_W; i++) begin
            if (wstrb[i]) begin
                wdata_with_strb[(i*8) +: 8] = wdata[(i*8) +: 8];
            end
        end
    end

    always_ff @(posedge ACLK or negedge ARESET_n) begin
        if (!ARESET_n) begin
            rd_state   <= RD_IDLE;
            addr_axi   <= 'd0;
            ARREADY    <= 1'b1;
            RVALID     <= 'd0;
            RDATA      <= 'd0;
            RRESP      <= 2'b00;
            BRESP      <= 2'b00;
            BVALID     <= 1'b0;
            din_axi    <= 'd0;
            we_axi     <= 1'b0;
            aw_done    <= 0;
            wdata      <= 'd0;
            wstrb      <= 'd0;
            w_val      <= 0;
        end 
        else begin           
            // Handle write address
            if (AWVALID && AWREADY) begin
                if (is_out_of_range_addr(AWADDR) || is_invalid_wr(AWADDR)) begin
                    BRESP <= 2'b10; // SLVERR
                    BVALID <= 1'b1;
                    aw_done <= 0;
                end
                else begin
                    addr_axi <= AWADDR;
                    `ifndef BUG_1
                        BRESP <= 2'b00;
                    `else
                        BRESP <= 2'b10;
                    `endif
                    aw_done <= 1;
                end
            end
            else
            begin
                aw_done <= 0;
            end

           // Handle write data
            if (WVALID && WREADY) begin
                wdata   <= WDATA;
                wstrb   <= WSTRB;
                w_val   <= 1;
            end

            if (aw_done & w_val) begin
                din_axi <= wdata_with_strb;
                we_axi <= 1;
                BVALID <= 1'b1;
            end
            else begin
                we_axi <= 0;
            end

            // Clear BVALID when handshake completes
            if (BVALID && BREADY) begin
                BVALID <= 1'b0;
            end

            // Read Address/Data Handling
            case (rd_state)
                RD_IDLE: begin
                    if (ARVALID && ARREADY) begin
                        if (is_out_of_range_addr(ARADDR)) begin
                            RRESP <= 2'b10; // SLVERR
                            RVALID <= 1'b1;
                        end
                        else begin
                            addr_axi <= ARADDR;
                            rd_state <= RD_DATA;
                            ARREADY <= 1'b0;
                        end
                    end
                end

                RD_DATA: begin
                    RVALID <= 1'b1;
                    RDATA <= dout_axi;
                    `ifndef BUG_0
                        RRESP   <= 2'b00;
                    `else
                        RRESP   <= 2'b10;
                    `endif

                    if (RVALID && RREADY) begin
                        RVALID <= 1'b0;
                        ARREADY <= 1'b1;
                        rd_state <= RD_IDLE;
                    end
                end
                default: rd_state <= RD_IDLE;
            endcase
        end
    end

    
endmodule : axi_dsp_op

// Control and Status Unit
module control_status_unit
    import axi_dsp_op_pkg::*;
#(
    parameter ADDR_W = axi_dsp_op_pkg::ADDR_W
)
(
    input  logic clk,
    input  logic rst_n,
    input  logic trigger_ctrl,
    output logic start,
    output st_state_t status,
    output logic stop,
    output logic [ADDR_W-1:0] addr_dpram,
    input  logic busy
);
    st_state_t next_status;
    logic [ADDR_W-1:0] next_addr_dpram;
    logic              control_reg;
    logic              next_control_reg;

    assign start = control_reg;
    assign stop  = (status==DONE) || (status==IDLE);

    always_comb begin
        next_status = status;
        next_addr_dpram = addr_dpram;
        next_control_reg = control_reg;
        case (status)
            IDLE:
            begin
                next_status = st_state_t'((trigger_ctrl) ? ON : IDLE);
                next_addr_dpram = (trigger_ctrl) ? 'd0 : addr_dpram;
            end
            ON:
            begin
                next_status = st_state_t'((start) ? BUSY : ON);
                next_addr_dpram =  (next_status == ON) ? addr_dpram + 'd1 : addr_dpram;
                next_control_reg = (next_addr_dpram == 'd3);
            end
            BUSY:
            begin
                next_status = st_state_t'((busy) ? BUSY : DONE);
            end
            DONE:
            begin
                next_status = IDLE;
                next_control_reg = 'd0;
            end
            default: begin
                next_status = IDLE;
            end
        endcase
    end

    always_ff @(posedge clk or negedge rst_n)
    begin
        if(!rst_n)
        begin
            status      <= IDLE;
            addr_dpram  <= 'd0;
            control_reg <= 1'b0;
        end
        else
        begin
            status      <= next_status;
            addr_dpram  <= next_addr_dpram;
            control_reg <= next_control_reg;
        end
    end

endmodule

// DSP Operation Unit
module dsp_operation_unit
    import axi_dsp_op_pkg::*;
#(
    parameter ADDR_W = axi_dsp_op_pkg::ADDR_W
)
(
    input logic                clk,
    input logic                rst_n,
    input logic                start,
    input logic                stop,
    input st_state_t           status,
    input logic [ADDR_W-1:0]   addr_dpram,
    input logic [DATA_W-1:0]   opr_dpram,
    output logic               busy,
    output logic [OPR_O_W-1:0] opr_o,
    output logic               opr_o_val
);

    logic [OPR_A_W-1:0] opr_a;
    logic [OPR_B_W-1:0] opr_b;
    logic [OPR_C_W-1:0] opr_c;
    logic [OPR_O_W-1:0] next_opr_o;
    logic               next_opr_o_val;
    logic [64:0]        accum;
    logic [31:0]        truncated_accum;
    `ifndef BUG_2
        assign accum = (opr_a * opr_b) + opr_c;
    `else
        assign accum = (opr_a * opr_b);
    `endif
    assign truncated_accum = accum[31:0];
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n)
        begin
            opr_a <= 0;
            opr_b <= 0;
            opr_c <= 0;
            busy <= 'b0;
        end
        else
        begin
            case (addr_dpram)
                2'h0:
                begin
                    opr_a   <= opr_dpram;
                    busy <= 1'b1;
                end
                2'h1:
                begin
                    opr_b   <= opr_dpram;
                    busy <= 1'b1;
                end
                2'h2:
                begin
                    opr_c   <= opr_dpram;
                    busy <= 1'b0;
                end
                default: ;
            endcase
        end
    end

    // Result Registering
    always_comb
    begin
        next_opr_o     = opr_o;
        next_opr_o_val = opr_o_val;
        if(start)
        begin
            next_opr_o     = truncated_accum;
            next_opr_o_val = 1'b1;
        end
        else if (stop)
        begin
            next_opr_o     = 'd0;
            next_opr_o_val = 1'b0;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n)
        begin
            opr_o     <= 'd0;
            opr_o_val <= 'b0;
        end
        else
        begin
            opr_o     <= next_opr_o;
            opr_o_val <= next_opr_o_val;
        end
    end

endmodule

// Dual Port RAM
module dual_port_ram
    import axi_dsp_op_pkg::*;
#(
    parameter ADDR_W = axi_dsp_op_pkg::ADDR_W
)(
    input logic clk,
    input logic rst_n,
    input logic we_dsp,
    input logic we_axi,
    input logic [ADDR_W-1:0] addr_dsp,
    input logic [ADDR_W-1:0] addr_axi,
    input logic [DATA_W-1:0] din_dsp,
    input logic [DATA_W-1:0] din_axi,
    output logic [DATA_W-1:0] dout_dsp,
    output logic [DATA_W-1:0] dout_axi
);
    logic [DATA_W-1:0] ram [0:(2**ADDR_W)-1];

    assign dout_axi = ram[addr_axi];
    assign dout_dsp = ram[addr_dsp];
    
    always_ff @(posedge clk, negedge rst_n) begin
        if(!rst_n)
        begin
            for (int i=0; i<(2**ADDR_W); ++i) begin
                ram[i] <= 'd0;
            end
        end
        else
        begin
            if (we_dsp)
            begin
                ram[addr_dsp] <= din_dsp;
            end
            if (we_axi)
            begin
                ram[addr_axi] <= din_axi;
            end
        end
    end
endmodule
