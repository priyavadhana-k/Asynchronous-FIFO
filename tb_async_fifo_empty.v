`timescale 1ns/1ps

module tb_async_fifo_empty;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;

    reg wr_clk;
    reg rd_clk;
    reg rst_n;

    reg wr_en;
    reg rd_en;

    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;

    reg [ADDR_WIDTH:0] saved_rd_ptr;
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
    // Instantiate asynchronous FIFO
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
    // Initialize inputs and apply reset
    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        #20;
        rst_n = 1;
    end
    // Test FIFO empty condition
    initial begin
        wait(rst_n == 1);
        #1;

        if (empty == 1'b1)
            $display("PASS: FIFO is initially empty");
        else
            $display("FAIL: FIFO is not initially empty");
        // Save current read pointer
        saved_rd_ptr = uut.rd_bin;

        // Attempt to read while FIFO is empty
        @(negedge rd_clk);
        rd_en = 1;

        @(negedge rd_clk);
        rd_en = 0;

        #1;

        if (uut.rd_bin == saved_rd_ptr)
            $display("PASS: Read rejected when FIFO is empty");
        else
            $display("FAIL: Read pointer changed while FIFO was empty");

        $finish;
    end

endmodule
