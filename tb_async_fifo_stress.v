`timescale 1ns/1ps

module tb_async_fifo_stress;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter DEPTH = 16;
    parameter ROUNDS = 100;

    reg wr_clk, rd_clk;
    reg rst_n;
    reg wr_en, rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full, empty;

    reg [DATA_WIDTH-1:0] expected [0:DEPTH-1];

    integer round_num;
    integer i;
    integer total_written;
    integer total_read;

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

    // Independent asynchronous clocks
    initial wr_clk = 0;
    initial rd_clk = 0;

    always #5 wr_clk = ~wr_clk;
    always #7 rd_clk = ~rd_clk;

    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;
        total_written = 0;
        total_read = 0;

        $display("\n===== LONG-DURATION FIFO STRESS TEST =====");
        $display("Total rounds = %0d", ROUNDS);
        $display("FIFO depth   = %0d", DEPTH);

        #30;
        rst_n = 1;

        for (round_num = 0; round_num < ROUNDS;
             round_num = round_num + 1) begin

            // Write one complete FIFO batch
            for (i = 0; i < DEPTH; i = i + 1) begin
                wait(full == 0);
                @(negedge wr_clk);

                wr_en = 1;
                data_in = (total_written + 8'h31);
                expected[i] = total_written + 8'h31;

                total_written = total_written + 1;

                @(negedge wr_clk);
                wr_en = 0;
            end

            // Read and verify the complete batch
            for (i = 0; i < DEPTH; i = i + 1) begin
                wait(empty == 0);
                @(negedge rd_clk);

                rd_en = 1;

                @(posedge rd_clk);
                #1;

                if (data_out !== expected[i]) begin
                    $display("\nFAIL: Round %0d, Index %0d",
                             round_num + 1, i);
                    $display("Expected = %h, Actual = %h",
                             expected[i], data_out);
                    $finish;
                end

                total_read = total_read + 1;

                @(negedge rd_clk);
                rd_en = 0;
            end

            wait(empty == 1);

            if ((round_num + 1) % 10 == 0)
                $display("PASS: Completed %0d rounds",
                         round_num + 1);
        end

        $display("\n===== FINAL RESULTS =====");
        $display("Total values written = %0d", total_written);
        $display("Total values read    = %0d", total_read);

        if (total_written == ROUNDS * DEPTH &&
            total_read == ROUNDS * DEPTH &&
            empty == 1)
            $display("PASS: Long-duration stress test completed");
        else
            $display("FAIL: Final count or FIFO status mismatch");

        $finish;
    end

    initial begin
        #1000000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
