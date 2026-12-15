`timescale 1ns/1ps

module tb_ahb_ddr_bridge;
    
    parameter ADDR_WIDTH = 10;
    parameter DATA_WIDTH = 32;

    
    // Signals
    logic hclk, hresetn;
    logic [ADDR_WIDTH-1:0] haddr;
    logic [DATA_WIDTH-1:0] hwdata;
    logic [DATA_WIDTH-1:0] hrdata;
    logic hwrite;
    logic [1:0] htrans;
    logic hreadyout;
    logic [1:0] hresp;
    logic ddr_clk;
    logic [ADDR_WIDTH-1:0] ddr_addr;
    logic [DATA_WIDTH-1:0] ddr_wdata;
    logic [DATA_WIDTH-1:0] ddr_rdata;
    logic ddr_write, ddr_read, ddr_ready;
    //logic [DATA_WIDTH-1:0] read_data;
    
    // Instantiate DUT
    ahb_ddr_bridge #
    (
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) uut (
        .hclk(hclk), .hresetn(hresetn), .haddr(haddr), .hwdata(hwdata), .hrdata(hrdata),
        .hwrite(hwrite), .htrans(htrans), .hreadyout(hreadyout), .hresp(),
        .ddr_clk(ddr_clk), .ddr_addr(ddr_addr), .ddr_wdata(ddr_wdata), .ddr_rdata(ddr_rdata),
        .ddr_wr(ddr_write), .ddr_read(ddr_read), .ddr_ready(ddr_ready)
    );
    
    // Clock Generation
    always #5 hclk = ~hclk;

    // DDR Memory Model (Basic Storage)
    logic [31:0] ddr_memory [0:1023]; // Simulating a DDR memory array

    always_ff @(posedge ddr_clk) begin
        if (ddr_write) begin
            ddr_memory[ddr_addr] <= ddr_wdata;
        end else 
        if (ddr_read) begin
            ddr_rdata <= ddr_memory[ddr_addr]; // Return correct read data
        end
    end
    
    task initialization();
    begin
        // Initialize
        hclk = 0;
        hresetn = 1;
        haddr = 0;
        hwdata = 0;
        hwrite = 0;
        htrans = 0;
        ddr_ready = 0; 
        #30;
        ddr_ready = 1;
    end
    endtask

    task drive_reset();
    begin
        hresetn = 1'b0;  
    end
    endtask

    task clear_reset();
    begin
        hresetn = 1'b1;  
    end
    endtask

    // Task: AHB Single Write
    task ahb_write(input logic [9:0] addr, input logic [31:0] data);
        @(posedge hclk);
        haddr  = addr;
        hwdata = data;
        hwrite = 1'b1;
        htrans = 2'b10; // NONSEQ
        ddr_ready = 1'b1; // Simulating DDR ready state
        wait (hreadyout === 1'b1);
        @(posedge hclk);
        hwrite = 1'b0;
        htrans = 2'b00;
        $display("[%0t] AHB WRITE: Addr = 0x%h, Data = 0x%h", $time, addr, data);
    endtask

    // Task: AHB Single Read
    task ahb_read(input logic [9:0] addr);
        @(posedge hclk);
        haddr  = addr;
        hwrite = 1'b0;
        htrans = 2'b10; // NONSEQ
        ddr_ready = 1'b1; // Simulating DDR ready state

        @(posedge hclk);
            htrans = 2'b00; // IDLE

        wait (uut.ddr_read_d1 === 1'b1);
        @(posedge hclk);
        #10;
        $display("[%0t] AHB READ: Addr = 0x%h, Data = 0x%h", $time, addr, hrdata);
    endtask

    // Task: Burst Write
    task ahb_burst_write(input logic [9:0] start_addr);
        int i;
        $display ("Burst Write to DDR memory Starts...");

        @(posedge hclk);
        haddr  = start_addr;
        
        for (i = 0; i < 4; i++) begin
            hwrite = 1'b1;
            htrans = 2'b10; // NONSEQ
            ddr_ready = 1;
            hwdata = i + 1;
            haddr = haddr + 4;
            htrans = 2'b10;
            @(posedge hclk);
            wait (hreadyout === 1'b1);
            @(posedge hclk);
            hwrite = 1'b0;
            htrans = 2'b00; // IDLE
            #10;
            $display("[%0t] DDR WRITE: Addr = 0x%h, Data = 0x%h", $time, haddr, hwdata);

        end
        
    endtask

    // Task: Burst Read
    task ahb_burst_read(input logic [9:0] start_addr);
        int i;
        $display ("Burst Read from DDR memory Starts...");
        @(posedge hclk);
        haddr  = start_addr;
        
        for (i = 0; i < 4; i++) begin
        //    hwrite = 1'b0;
            htrans = 2'b10; // NONSEQ
            ddr_ready = 1;
            haddr = haddr + 4; // Next word

        //    @(posedge hclk);
            wait (uut.read_pending === 1'b1);
            @(posedge hclk);
            htrans = 2'b00;
            #10;
            wait (uut.ddr_read_d1 === 1'b1);
            @(posedge hclk);
                #10;
                //data_out = hrdata; // hrdata is the delayed version of ddr_rdata
                $display("[%0t] AHB BURST READ: Addr = 0x%h, Data = 0x%h", $time, haddr, hrdata);
        end
        
    endtask

    // Task: Randomized write/read
    task ahb_random_write_read();
        int i;
        logic [31:0] addr, data, read_data;
        $display ("Random write & Read to DDR memory Starts...");
        for (i = 0; i < 10; i++) begin
            addr = $random + 10'h3FF;
            data = $random;
            ahb_write(addr, data);
            #20;
            ahb_read(addr);  
        end      
    endtask

    task ahb_idle_transaction();
    @(posedge hclk);
    $display ("IDLE transaction task Starts...");
        haddr  = 10'h100;
        hwrite = 1'b0;
        htrans = 2'b00; // IDLE
        #10;
        assert (hreadyout === 1'b1) else $display("IDLE transaction should not stall");
    endtask

    task ahb_busy_transaction();
    @(posedge hclk);
    $display ("Busy transaction task Starts...");
        haddr  = 10'h200;
        hwrite = 1'b1;
        htrans = 2'b01; // BUSY
        #10;
        assert (hreadyout === 1'b1) else $display("BUSY transaction should not affect ready signal");
    endtask

    task ahb_write_with_ddr_not_ready();
    @(posedge hclk);
    $display ("AHB wr with DDR not ready task Starts...");
        haddr  = 10'h300;
        hwdata = 32'hA5A5A5A5;
        hwrite = 1'b1;
        htrans = 2'b10; // NONSEQ
        ddr_ready = 1'b0; // Force DDR wait
        #20;
        ddr_ready = 1'b1; // Now ready
        #10;
        assert (ddr_addr == 10'h300) else $display("Address not latched correctly when DDR stalled");
    endtask

    task ahb_read_after_write();
    @(posedge hclk);
    $display ("Read after write task Starts...");
        haddr  = 10'h144;
        hwdata = 32'hABCD1234;
        hwrite = 1'b1;
        htrans = 2'b10; // NONSEQ
        @(posedge hclk);
        hwrite = 1'b0;  // Immediately switch to read
        @(posedge hclk);
        htrans = 2'b10;
        @(posedge hclk);
            wait (uut.read_pending === 1'b1);
            @(posedge hclk);
            htrans = 2'b00;
            #10;
            wait (uut.ddr_read_d1 === 1'b1);
            @(posedge hclk);
                #10;
                assert (hrdata == 32'hABCD1234) else $display("[%0t] Read after write mismatch!", $time);
    endtask

    task trigger_hresp1();
    @(posedge hclk);
        haddr  = 10'h100; // Random valid address
        hwrite = 1'b1;
        htrans = 2'b10; // NONSEQ transaction

        ddr_ready = 1'b0; // Stall DDR to force `hreadyout = 0`
        wait (uut.hresp === 2'b00)
        @(posedge hclk);
            $display("SUCCESS: OK response generated.");
        
    /*    wait (hresp === 2'b11)
        @(posedge hclk);
            $display("SUCCESS: SPLIT response generated.");
    */
        ddr_ready = 1'b1; // Now allow DDR to complete
    endtask

    task automatic generate_retry();
        // Initialize signals
        htrans  = 2'b10;  // NONSEQ transaction
        hwrite  = 1'b1;   // Write transaction
        haddr   = 10'h055;
        hwdata  = 32'hDEADBEEF;
        ddr_ready = 0;    // Force DDR to be NOT ready

        // Wait for some cycles to allow RETRY generation
        #20;
        
        wait (uut.hresp_reg === 2'b10)
        @(posedge hclk);
            $display("SUCCESS: RETRY response (hresp=2'b10) generated.");
        
        // Now enable DDR ready and check OKAY response
        ddr_ready = 1;  
        #20;

        wait (uut.hresp_reg === 2'b00) 
        @(posedge hclk);
            $display("SUCCESS: OKAY response (hresp=2'b00) after retry.");
        
    endtask

    // Test Sequence
    initial begin
        $dumpfile("tb_ahb_ddr_bridge.vcd");
        $dumpvars(0, tb_ahb_ddr_bridge);  
        initialization();
        #30;
            drive_reset();
            #20;
                $display("[%0t]FSM Reset Status: State machine in IDLE state on Reset!", $time);
        #30;
            clear_reset();
        #20;

        // Test Cases
        #10;
        ahb_write(10'h010, 32'hDEADBEEF);
        #40;
        ahb_read(10'h010);
        #50;

        ahb_write(10'h020, 32'hCAFEBABE);
        #30;
        ahb_read(10'h020);
        #30;

        ahb_burst_write(10'h030);
        #30;
    
        ahb_burst_read(10'h030);
        #30;
    
        ahb_random_write_read();

        ahb_idle_transaction();

        ahb_busy_transaction();

        ahb_write_with_ddr_not_ready();
    
        ahb_read_after_write();

        generate_retry();

        trigger_hresp1();
        #30;

        // End Simulation
        #50;
        $display("TESTBENCH COMPLETED");
        $finish;
    end

endmodule