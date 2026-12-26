`timescale 1ns/1ps

module tb_async_fifo_full;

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
    integer i;
    reg [ADDR_WIDTH:0] saved_wr_ptr;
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
    // Write 16 entries into FIFO
    initial begin
        wait(rst_n == 1);

        for (i = 0; i < 16; i = i + 1) begin
            @(negedge wr_clk);
            data_in = i;
            wr_en = 1;
        end

        @(negedge wr_clk);
        wr_en = 0;

        $display("Completed 16 write attempts");
        #1;

        if (full == 1'b1)
            $display("PASS: FIFO full flag asserted");
        else
            $display("FAIL: FIFO full flag not asserted");
        // Save current write pointer
        saved_wr_ptr = uut.wr_bin;

        // Attempt one more write while FIFO is full
        @(negedge wr_clk);
        data_in = 8'hFF;
        wr_en = 1;

        @(negedge wr_clk);
        wr_en = 0;

        #1;

        if (uut.wr_bin == saved_wr_ptr)
            $display("PASS: Extra write rejected when FIFO is full");
        else
            $display("FAIL: Write pointer changed while FIFO was full");

        $finish;
    end
endmodule
