`timescale 1ns/1ps

module tb_read_pointer;

    reg rd_clk;
    reg rst_n;
    reg rd_en;
    reg empty;

    wire [4:0] rd_bin;
    wire [4:0] rd_gray;
    wire [4:0] rd_bin_next;
    wire [4:0] rd_gray_next;

    read_pointer uut (
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .rd_en(rd_en),
        .empty(empty),
        .rd_bin(rd_bin),
        .rd_gray(rd_gray),
        .rd_bin_next(rd_bin_next),
        .rd_gray_next(rd_gray_next)
    );

    initial begin
        rd_clk = 0;
        forever #5 rd_clk = ~rd_clk;
    end

    initial begin
        $monitor("Time=%0t | Reset=%b | Enable=%b | Empty=%b | Bin=%b | Gray=%b | Bin Next=%b | Gray Next=%b",
                 $time, rst_n, rd_en, empty,
                 rd_bin, rd_gray, rd_bin_next, rd_gray_next);

        rst_n = 0;
        rd_en = 0;
        empty = 1;

        #12 rst_n = 1;

        #3 empty = 0;
        rd_en = 1;

        #30 rd_en = 0;

        #10 empty = 1;
        #10 rd_en = 1;

        #20 empty = 0;

        #20 $finish;
    end

endmodule
