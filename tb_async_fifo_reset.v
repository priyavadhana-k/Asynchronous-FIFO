
`timescale 1ns/1ps

module tb_async_fifo_reset;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter DEPTH = 16;

    reg wr_clk;
    reg rd_clk;
    reg rst_n;

    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;

    integer i;
    reg test_pass;

    // Write clock: 10 ns period
    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    // Read clock: 14 ns period
    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    // FIFO instantiation
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) uut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    initial begin
        test_pass = 1;
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        // Initial reset
        #30;
        rst_n = 1;

        // Check initial FIFO status
        wait(empty == 1);
        #1;

        if (full == 0)
            $display("PASS: Initial reset successful");
        else begin
            $display("FAIL: Full flag incorrect after reset");
            test_pass = 0;
        end

        // Write eight values
        for (i = 0; i < 8; i = i + 1) begin
            @(negedge wr_clk);
            data_in = i + 8'hA0;
            wr_en = 1;

            @(negedge wr_clk);
            wr_en = 0;
        end

        // Wait until FIFO contains data
        wait(empty == 0);

        $display("PASS: FIFO accepted data before reset");

        // Apply reset while FIFO contains data
        @(negedge wr_clk);
        rst_n = 0;

        wr_en = 0;
        rd_en = 0;

        #30;

        // Check FIFO status after reset
        if (empty == 1 && full == 0) begin
            $display("PASS: Reset cleared FIFO status");
        end
        else begin
            $display("FAIL: FIFO status incorrect after reset");
            test_pass = 0;
        end

        // Release reset
        @(negedge wr_clk);
        rst_n = 1;

        // Wait for reset synchronization
        wait(empty == 1);
        #1;

        $display("PASS: FIFO ready after reset release");

        // Write new data after reset
        @(negedge wr_clk);
        data_in = 8'h55;
        wr_en = 1;

        @(negedge wr_clk);
        wr_en = 0;

        // Wait for data availability
        wait(empty == 0);

        // Read and verify new data
        @(negedge rd_clk);
        rd_en = 1;

        @(posedge rd_clk);
        #1;

        if (data_out === 8'h55) begin
            $display("PASS: FIFO works correctly after reset");
        end
        else begin
            $display("FAIL: Expected 55, Got %h", data_out);
            test_pass = 0;
        end

        @(negedge rd_clk);
        rd_en = 0;

        wait(empty == 1);
        #1;

        if (test_pass)
            $display("PASS: Reset functionality test completed");
        else
            $display("FAIL: Reset functionality test failed");

        $finish;
    end

    // Simulation timeout
    initial begin
        #5000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
