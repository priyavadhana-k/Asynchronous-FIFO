`timescale 1ns/1ps

module tb_async_fifo_repeat;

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

    integer cycle;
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
    // Initialize signals and apply reset
    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;
        test_pass = 1;

        #20;
        rst_n = 1;
    end
    // Repeated FIFO write and read operations
    initial begin
        wait(rst_n == 1);

        for (cycle = 0; cycle < 2; cycle = cycle + 1) begin

            $display("\n===== FIFO CYCLE %0d =====", cycle + 1);
   // Wait until FIFO can accept writes
            wait(full == 0);
            // Write 16 values
            for (i = 0; i < DEPTH; i = i + 1) begin
                @(negedge wr_clk);
                data_in = cycle * DEPTH + i;
                wr_en = 1;

                @(negedge wr_clk);
                wr_en = 0;
            end

            // Wait until FIFO becomes full
            wait(full == 1);
            #1;

            $display("PASS: FIFO became full in cycle %0d",
                     cycle + 1);

            // Read and verify 16 values
            for (i = 0; i < DEPTH; i = i + 1) begin
                wait(empty == 0);

                @(negedge rd_clk);
                rd_en = 1;

                @(posedge rd_clk);
                #1;

                if (data_out === (cycle * DEPTH + i)) begin
                    $display("PASS: Read data %h", data_out);
                end
                else begin
                    $display("FAIL: Expected %h, Got %h",
                             cycle * DEPTH + i, data_out);
                    test_pass = 0;
                    $finish;
                end

                @(negedge rd_clk);
                rd_en = 0;
            end

            wait(empty == 1);
            #1;

            $display("PASS: FIFO became empty in cycle %0d",
                     cycle + 1);
        end
    end
    // Verify multiple pointer wraparounds
    initial begin
        wait(cycle == 2);
        #1;

        if (uut.wr_bin == 5'b00000)
            $display("PASS: Write pointer completed two wraparounds");
        else begin
            $display("FAIL: Write pointer = %b", uut.wr_bin);
            test_pass = 0;
        end

        if (uut.rd_bin == 5'b00000)
            $display("PASS: Read pointer completed two wraparounds");
        else begin
            $display("FAIL: Read pointer = %b", uut.rd_bin);
            test_pass = 0;
        end

        if (test_pass)
            $display("PASS: Repeated FIFO operation test completed");
        else
            $display("FAIL: Repeated FIFO operation test failed");

        $finish;
    end
endmodule
