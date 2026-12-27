`timescale 1ns/1ps

module tb_async_fifo_clock_ratio;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter TOTAL_VALUES = 32;

    reg wr_clk, rd_clk;
    reg rst_n, wr_en, rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full, empty;

    reg [DATA_WIDTH-1:0] expected [0:TOTAL_VALUES-1];

    integer i;
    integer total_written;
    integer total_read;

    reg wr_clock_enable;
    reg rd_clock_enable;
    integer wr_half_period;
    integer rd_half_period;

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
        wr_clk = 0;
        rd_clk = 0;
        wr_clock_enable = 1;
        rd_clock_enable = 1;
        wr_half_period = 5;
        rd_half_period = 10;
    end

    always begin
        #(wr_half_period);
        if (wr_clock_enable)
            wr_clk = ~wr_clk;
        else
            wr_clk = 0;
    end

    always begin
        #(rd_half_period);
        if (rd_clock_enable)
            rd_clk = ~rd_clk;
        else
            rd_clk = 0;
    end

    task reset_fifo;
    begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;
        #30;
        rst_n = 1;
        #30;
    end
    endtask

    task run_test;
        input [7:0] base_value;
    begin
        total_written = 0;
        total_read = 0;

        // Write 8 values, then read 8 values.
        // Repeat four times to avoid filling the FIFO before reading.
        for (i = 0; i < 4; i = i + 1) begin

            // Write 8 values
            repeat (8) begin
                wait(full == 0);
                @(negedge wr_clk);
                wr_en = 1;
                data_in = base_value + total_written;
                expected[total_written] = base_value + total_written;
                total_written = total_written + 1;
                @(negedge wr_clk);
                wr_en = 0;
            end

            // Read the same 8 values
            repeat (8) begin
                wait(empty == 0);
                @(negedge rd_clk);
                rd_en = 1;
                @(posedge rd_clk);
                #1;

                if (data_out !== expected[total_read]) begin
                    $display("FAIL: Expected = %h, Actual = %h",
                             expected[total_read], data_out);
                    $finish;
                end
                else begin
                    $display("PASS: Expected = %h, Actual = %h",
                             expected[total_read], data_out);
                end

                total_read = total_read + 1;
                @(negedge rd_clk);
                rd_en = 0;
            end
        end

        wait(empty == 1);

        if (total_written == TOTAL_VALUES &&
            total_read == TOTAL_VALUES)
            $display("PASS: All %0d values verified", TOTAL_VALUES);
        else
            $display("FAIL: Count mismatch");
    end
    endtask

    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        $display("\n===== DIFFERENT CLOCK FREQUENCY RATIO TEST =====");

        // Mode 1: Write clock faster
        wr_half_period = 5;
        rd_half_period = 10;

        reset_fifo();

        $display("\n===== MODE 1: WRITE CLOCK FASTER =====");
        $display("Write clock period = 10 ns");
        $display("Read clock period  = 20 ns");

        run_test(8'h20);

        // Stop clocks before changing their periods.
        wr_clock_enable = 0;
        rd_clock_enable = 0;
        #20;

        wr_half_period = 10;
        rd_half_period = 5;

        wr_clock_enable = 1;
        rd_clock_enable = 1;

        reset_fifo();

        // Mode 2: Read clock faster
        $display("\n===== MODE 2: READ CLOCK FASTER =====");
        $display("Write clock period = 20 ns");
        $display("Read clock period  = 10 ns");

        run_test(8'h60);

        $display("\n===== FINAL RESULTS =====");
        $display("PASS: Different clock frequency ratio test completed");

        $finish;
    end

    initial begin
        #50000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
