`timescale 1ns/1ps

module tb_fifo_empty;

    reg rd_clk;
    reg rst_n;
    reg [4:0] rd_gray_next;
    reg [4:0] wr_gray_sync;

    wire empty;

    fifo_empty uut (
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .rd_gray_next(rd_gray_next),
        .wr_gray_sync(wr_gray_sync),
        .empty(empty)
    );

    initial begin
        rd_clk = 0;
        forever #5 rd_clk = ~rd_clk;
    end

    initial begin
        $monitor("Time=%0t | Read Gray Next=%b | Write Gray Sync=%b | Empty=%b",
                 $time, rd_gray_next, wr_gray_sync, empty);

        rst_n = 0;
        rd_gray_next = 0;
        wr_gray_sync = 0;

        #10;
        rst_n = 1;

        // Different pointers: FIFO is not empty
        @(negedge rd_clk);
        rd_gray_next = 5'b00001;
        wr_gray_sync = 5'b00000;

        // Equal pointers: FIFO is empty
        @(negedge rd_clk);
        rd_gray_next = 5'b00011;
        wr_gray_sync = 5'b00011;

        #10;
        $finish;
    end

endmodule
