`timescale 1ns/1ps

module tb_fifo_full;

    reg wr_clk;
    reg rst_n;
    reg [4:0] wr_gray_next;
    reg [4:0] rd_gray_sync;

    wire full;

    fifo_full uut (
        .wr_clk(wr_clk),
        .rst_n(rst_n),
        .wr_gray_next(wr_gray_next),
        .rd_gray_sync(rd_gray_sync),
        .full(full)
    );

    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        $monitor("Time=%0t | Write Gray Next=%b | Read Gray Sync=%b | Full=%b",
                 $time, wr_gray_next, rd_gray_sync, full);

        rst_n = 0;
        wr_gray_next = 0;
        rd_gray_sync = 0;

        #12;
        rst_n = 1;

        // Different values: FIFO is not full
        @(negedge wr_clk);
        rd_gray_sync = 5'b01011;
        wr_gray_next = 5'b00001;

        // Matching full condition
        @(negedge wr_clk);
        wr_gray_next = 5'b10011;

        #10;
        $finish;
    end

endmodule
