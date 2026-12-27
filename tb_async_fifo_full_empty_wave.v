`timescale 1ns/1ps

module tb_async_fifo_full_empty_wave;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter DEPTH = 1 << ADDR_WIDTH;

    reg wr_clk, rd_clk;
    reg rst_n;
    reg wr_en, rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full, empty;

    integer i;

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

    // Waveform generation
    initial begin
        $dumpfile("async_fifo_full_empty_wave.vcd");
        $dumpvars(0, tb_async_fifo_full_empty_wave);
    end

    // Test sequence
    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        #20;
        rst_n = 1;

        // Wait for reset synchronization
        repeat (2) @(negedge wr_clk);

        // Write until FIFO is full
        $display("Starting FIFO write operation");

        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge wr_clk);
            data_in = i;
            wr_en = 1;
        end

        @(negedge wr_clk);
        wr_en = 0;

        wait(full == 1'b1);
        $display("PASS: FIFO FULL flag asserted");

        // Read all entries until FIFO becomes empty
        $display("Starting FIFO read operation");

        @(negedge rd_clk);
        rd_en = 1;

        wait(empty == 1'b1);

        @(negedge rd_clk);
        rd_en = 0;

        $display("PASS: FIFO EMPTY flag asserted");

        #20;
        $display("FULL and EMPTY waveform test completed");

        $finish;
    end

endmodule
