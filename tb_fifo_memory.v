`timescale 1ns/1ps

module tb_fifo_memory;

    reg wr_clk;
    reg rd_clk;
    reg wr_en;
    reg rd_en;

    reg [3:0] wr_addr;
    reg [3:0] rd_addr;

    reg [7:0] data_in;
    wire [7:0] data_out;

    fifo_memory uut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wr_addr(wr_addr),
        .rd_addr(rd_addr),
        .data_in(data_in),
        .data_out(data_out)
    );

    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    initial begin

        $monitor("Time=%0t | Write Enable=%b | Read Enable=%b | Write Address=%d | Read Address=%d | Data In=%h | Data Out=%h",
                 $time, wr_en, rd_en, wr_addr, rd_addr, data_in, data_out);

        wr_en = 0;
        rd_en = 0;
        wr_addr = 0;
        rd_addr = 0;
        data_in = 0;

        // Write data into memory location 3
        @(negedge wr_clk);
        wr_addr = 3;
        data_in = 8'hA5;
        wr_en = 1;

        @(negedge wr_clk);
        wr_en = 0;

        // Read data from memory location 3
        @(negedge rd_clk);
        rd_addr = 3;
        rd_en = 1;

        @(negedge rd_clk);
        rd_en = 0;

        #10 $finish;

    end

endmodule
