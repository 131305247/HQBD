module ahb_lite_srom 
 #(
    parameter AHB_DATA_WIDTH    = 64,
    parameter AHB_ADDR_WIDTH    = 32,
    parameter CLIENT_ADDR_WIDTH = 32,
    parameter H_OKAY=1'b0,
    parameter H_ERROR=1'b1)(

    input logic                          hclk,
    input logic                          hreset_n,
    input logic [AHB_ADDR_WIDTH-1:0]     haddr_i,
    input logic [AHB_DATA_WIDTH-1:0]     hwdata_i,
    input logic                          hsel_i,
    input logic                          hwrite_i,
    input logic                          hready_i,
    input logic [1:0]                    htrans_i,
    input logic [2:0]                    hsize_i,
    input logic [AHB_DATA_WIDTH-1:0]     rdata,
    
    output logic                         hresp_o,
    output logic                         hreadyout_o,
    output logic [AHB_DATA_WIDTH-1:0]    hrdata_o,
    output logic                         cs,
    output logic [CLIENT_ADDR_WIDTH-1:0] addr
);

    logic    sram_error, sram_error_data_ph, sram_error_data_ph_f;

    assign cs = hready_i & hsel_i & ((htrans_i == 2'b10) || (htrans_i == 2'b11));
    assign addr = haddr_i >> $clog2(AHB_DATA_WIDTH/8);

    assign sram_error = cs & hwrite_i; 

    assign hrdata_o = rdata;

    always@(*) begin : response_block
      hreadyout_o = 1'b1;
      hresp_o = H_OKAY;
      if (sram_error_data_ph & ~sram_error_data_ph_f) begin
        hreadyout_o = 1'b0;
        hresp_o = H_ERROR;
      end else if (sram_error_data_ph_f) begin
        hreadyout_o = 1'b1;
        hresp_o = H_ERROR;
      end
    end

    always@(posedge hclk or negedge hreset_n) begin
      if (~hreset_n) begin
        sram_error_data_ph <= '0;
        sram_error_data_ph_f <= '0;
      end else begin
        sram_error_data_ph <= sram_error;
        sram_error_data_ph_f <= sram_error_data_ph;
      end
    end

    
endmodule