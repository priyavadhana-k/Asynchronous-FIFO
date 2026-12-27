
`timescale 1ns/1ps

module tb_async_fifo_random;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter DEPTH = 16;
    parameter ROUNDS = 10;

    reg wr_clk;
    reg rd_clk;
    reg rst_n;

    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;

    reg [DATA_WIDTH-1:0] expected [0:255];

    integer i;
    integer j;
    integer burst_count;
    integer total_written;
    integer total_read;
    integer test_pass;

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
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        total_written = 0;
        total_read = 0;
        test_pass = 1;

        #30;
        rst_n = 1;

        wait(empty == 1);

        $display("\n===== RANDOMIZED FIFO TEST =====");

        for (i = 0; i < ROUNDS; i = i + 1) begin

            // Generate a random burst size from 1 to 8
            burst_count = (($random & 32'h7fffffff) % 8) + 1;

            $display("\nRound %0d: Burst size = %0d",
                     i + 1, burst_count);

            // Randomized write operations
            for (j = 0; j < burst_count; j = j + 1) begin

                wait(full == 0);

                @(negedge wr_clk);

                data_in = $random;
                expected[total_written] = data_in;
                wr_en = 1;

                @(posedge wr_clk);
                #1;

                total_written = total_written + 1;

                @(negedge wr_clk);
                wr_en = 0;
            end

            // Randomized burst has been written
            $display("Written %0d values", burst_count);

            // Read and verify all values in this burst
            for (j = 0; j < burst_count; j = j + 1) begin

                wait(empty == 0);

                @(negedge rd_clk);
                rd_en = 1;

                @(posedge rd_clk);
                #1;

                if (data_out === expected[total_read]) begin
                    $display("PASS: Expected = %h, Actual = %h",
                             expected[total_read], data_out);
                end
                else begin
                    $display("FAIL: Expected = %h, Actual = %h",
                             expected[total_read], data_out);

                    test_pass = 0;
                    $finish;
                end

                total_read = total_read + 1;

                @(negedge rd_clk);
                rd_en = 0;
            end

            $display("Round %0d completed", i + 1);

        end

        wait(empty == 1);
        #1;

        $display("\n===== FINAL RESULTS =====");
        $display("Total values written : %0d", total_written);
        $display("Total values read    : %0d", total_read);

        if ((test_pass == 1) &&
            (total_written == total_read)) begin
            $display("\nPASS: Randomized FIFO verification completed");
        end
        else begin
            $display("\nFAIL: Randomized FIFO verification failed");
        end

        $finish;
    end

    // Simulation timeout
    initial begin
        #20000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
