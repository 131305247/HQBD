module tb_axi_dsp_op;

    // ----------------------------------------
    // - Local Parameters
    // ----------------------------------------
    localparam ADDR_W         = 2;
    localparam DATA_W         = 32;
    localparam STRB_W         = 4;
    localparam OPR_A_W        = 32;
    localparam OPR_B_W        = 32;
    localparam OPR_C_W        = 32;
    localparam OPR_O_W        = 32;
    localparam RES_RD_LATENCY = 5;

    // ----------------------------------------
    // - Interface Signals
    // ----------------------------------------
    logic                 clk;
    logic                 arst_n;
    
    // AXI-Lite Write Address Channel
    logic [ADDR_W-1:0]    awaddr;
    logic                 awvalid;
    logic                 awready;

    // AXI-Lite Write Data Channel
    logic [DATA_W-1:0]    wdata;
    logic [STRB_W-1:0]    wstrb;
    logic                 wvalid;
    logic                 wready;

    // AXI-Lite Write Response Channel
    logic [1:0]           bresp;
    logic                 bvalid;
    logic                 bready;

    // AXI-Lite Read Address Channel
    logic [ADDR_W-1:0]    araddr;
    logic                 arvalid;
    logic                 arready;

    // AXI-Lite Read Data Channel
    logic [DATA_W-1:0]    rdata;
    logic [1:0]           rresp;
    logic                 rvalid;
    logic                 rready;

    // External Trigger
    logic                 trigger_ctrl;

    // ----------------------------------------
    // - DUT Instantiation
    // ----------------------------------------
    axi_dsp_op #(
        .ADDR_W   (ADDR_W)
    ) u_axi_dsp_op (
        .ACLK       (clk),
        .ARESET_n   (arst_n),
        .AWADDR     (awaddr),
        .AWVALID    (awvalid),
        .AWREADY    (awready),
        .WDATA      (wdata),
        .WSTRB      (wstrb),
        .WVALID     (wvalid),
        .WREADY     (wready),
        .BRESP      (bresp),
        .BVALID     (bvalid),
        .BREADY     (bready),
        .ARADDR     (araddr),
        .ARVALID    (arvalid),
        .ARREADY    (arready),
        .RDATA      (rdata),
        .RRESP      (rresp),
        .RVALID     (rvalid),
        .RREADY     (rready),
        .trigger_ctrl (trigger_ctrl)
    );

    // ----------------------------------------
    // - Clock & Reset
    // ----------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 10 ns period
    end

    // Active-low reset sequence
    initial begin
        arst_n = 0;
        #50; // Wait 50 ns
        arst_n = 1;
    end

    // ----------------------------------------
    // - AXI Write Task
    // ----------------------------------------
    task axi_write(
        input logic [ADDR_W-1:0] write_addr,
        input logic [DATA_W-1:0] write_data,
        input logic [STRB_W-1:0] write_strb
    );
        // Address phase
        @(posedge clk);
        awvalid <= 1'b1;
        awaddr  <= write_addr;

        // Data phase
        wvalid  <= 1'b1;
        wdata   <= write_data;
        wstrb   <= write_strb;
        
        // Deassert signals
        @(posedge clk);
        awvalid <= 1'b0;
        wvalid  <= 1'b0;
        awaddr  <= '0;
        wdata   <= '0;
        wstrb   <= '0;
        
        // random delay before asserting BREADY
        repeat($urandom_range(1,10)) @(posedge clk);
        bready <= 1'b1;

        // Wait for valid BVALID
        while (bvalid !== 1'b1) begin
            @(posedge clk);
        end
        $display("[WRITE] Address=%0d Data=0x%h", write_addr, write_data);
        // Deassert BREADY after handshake
        @(posedge clk);
        bready <= 1'b0;
    endtask

    // ----------------------------------------
    // - AXI Read Task
    // ----------------------------------------
    task axi_read(
        input  logic [ADDR_W-1:0] read_addr
    );
        // Address phase
        @(posedge clk);
        arvalid <= 1'b1;
        araddr  <= read_addr;

        // Deassert ARVALID
        @(posedge clk);
        arvalid <= 1'b0;
        araddr  <= '0;

        while (rvalid !== 1'b1) begin
            @(posedge clk);
        end
        // Wait for result read latency
        repeat(RES_RD_LATENCY) @(posedge clk);
        // Random delay before asserting RREADY
        repeat($urandom_range(1,10)) @(posedge clk);
        rready <= 1'b1;

        // Display Rd Addr and Data
        $display("[READ ] Address=%0d Data=0x%h", read_addr, rdata);

        // Deassert RREADY
        @(posedge clk);
        rready <= 1'b0;
    endtask

    // ----------------------------------------
    // - Test Sequences
    // ----------------------------------------
    initial begin
        // Wait until reset de-asserts
        @(posedge arst_n);
        @(posedge clk);

        // 1) Simple writes & read-back
        $display("\n--- Test 1: Simple writes and read-back");
        axi_write(0, 32'h0000_0005, 4'hF);
        axi_write(1, 32'h0000_000A, 4'hF);
        axi_write(2, 32'h0000_000F, 4'hF);

        // Trigger Control
        $display("[CTRL ] Triggering Control Unit");
        trigger_ctrl <= 1'b1;
        @(posedge clk);
        trigger_ctrl <= 1'b0;

        // Read result
        axi_read(3);

        // 2) Random tests (multiple transactions)
        $display("\n--- Test 2: Multiple random transactions");
        for (int i = 0; i < 5; i++) begin

            // Write transactions
            axi_write(0, $urandom, $urandom_range(0,15));
            axi_write(1, $urandom, $urandom_range(0,15));
            axi_write(2, $urandom, $urandom_range(0,15));

            // Trigger
            trigger_ctrl <= 1'b1;
            @(posedge clk);
            trigger_ctrl <= 1'b0;
            axi_read(3);
        end

        // 3) Edge cases: 0, max values
        $display("\n--- Test 3: Edge cases (0 and max 32'hFFFF_FFFF)");
        axi_write(0, 32'h0000_0000, 4'hF);
        axi_write(1, 32'hFFFF_FFFF, 4'hF);
        axi_write(2, 32'h0000_0000, 4'hF);
        trigger_ctrl <= 1'b1;
        @(posedge clk);
        trigger_ctrl <= 1'b0;
        axi_read(3);

        // Edge case 2
        axi_write(0, 32'hFFFF_FFFF, 4'hF);
        axi_write(1, 32'hFFFF_FFFF, 4'hF);
        axi_write(2, 32'hFFFF_FFFF, 4'hF);
        trigger_ctrl <= 1'b1;
        @(posedge clk);
        trigger_ctrl <= 1'b0;
        axi_read(3);

        // 4) Invalid address writes
        $display("\n--- Test 4: Invalid address writes");
        // As address space is at default = 2b, so no invalid addresses 
        axi_write(2'b11, 32'h12345678, 4'hF); 
        axi_write(2'b10, 32'hA5A5A5A5, 4'hF);
        axi_read(3);

        // 5) Consecutive reads/writes
        $display("\n--- Test 5: Consecutive read/write to the same addresses");
        for (int j = 0; j < 3; j++) begin
            axi_write(0, 32'h0000_000A, 4'hF);
        end
        // Read back from the same address
        for (int k = 0; k < 3; k++) begin
            axi_read(0);
        end

        $display("\nAll tests completed.");
        arst_n = 0;
        $finish;
    end

    // ----------------------------------------
    // - Dump
    // ----------------------------------------
    initial begin
        $dumpfile("tb_axi_dsp_op.vcd");
        $dumpvars(0, tb_axi_dsp_op);
    end

    // Initialize signals
    initial begin
        awvalid     = 0;
        awaddr      = '0;
        wvalid      = 0;
        wdata       = '0;
        wstrb       = '0;
        bready      = 0;
        arvalid     = 0;
        araddr      = '0;
        rready      = 0;
        trigger_ctrl= 0;
    end

endmodule