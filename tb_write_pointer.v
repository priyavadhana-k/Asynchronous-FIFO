`timescale 1ns/1ps

module tb_write_pointer;

    reg wr_clk;
    reg rst_n;
    reg wr_en;
    reg full;

    wire [4:0] wr_bin;
    wire [4:0] wr_gray;
    wire [4:0] wr_bin_next;
    wire [4:0] wr_gray_next;

    write_pointer uut (
        .wr_clk(wr_clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .full(full),
        .wr_bin(wr_bin),
        .wr_gray(wr_gray),
        .wr_bin_next(wr_bin_next),
        .wr_gray_next(wr_gray_next)
    );

    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        $monitor("Time=%0t | Reset=%b | Enable=%b | Full=%b | Bin=%b | Gray=%b | Bin Next=%b | Gray Next=%b",
                 $time, rst_n, wr_en, full,
                 wr_bin, wr_gray, wr_bin_next, wr_gray_next);

        rst_n = 0;
        wr_en = 0;
        full = 0;

        #12 rst_n = 1;

        #3 wr_en = 1;
        #30 wr_en = 0;

        #10 full = 1;
        #10 wr_en = 1;

        #20 full = 0;

        #20 $finish;
    end

endmodule
