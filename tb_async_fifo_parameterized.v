`timescale 1ns/1ps

module tb_async_fifo_parameterized;

    parameter DATA_WIDTH = 16;
    parameter ADDR_WIDTH = 3;
    parameter DEPTH = (1 << ADDR_WIDTH);

    reg wr_clk, rd_clk;
    reg rst_n;
    reg wr_en, rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full, empty;

    reg [DATA_WIDTH-1:0] expected [0:DEPTH-1];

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

        $display("\n===== PARAMETERIZED FIFO VERIFICATION =====");
        $display("Data width = %0d bits", DATA_WIDTH);
        $display("Address width = %0d bits", ADDR_WIDTH);
        $display("FIFO depth = %0d entries", DEPTH);

        #30;
        rst_n = 1;

        // Write all FIFO entries
        $display("\n===== WRITE OPERATION =====");

        for (i = 0; i < DEPTH; i = i + 1) begin
            wait(full == 0);
            @(negedge wr_clk);

            wr_en = 1;
            data_in = (i * 13) + 'hA5;
            expected[i] = (i * 13) + 'hA5;

            total_written = total_written + 1;

            @(negedge wr_clk);
            wr_en = 0;
        end

        wait(full == 1);
        $display("PASS: FIFO filled with %0d entries", DEPTH);

        // Read and verify all FIFO entries
        $display("\n===== READ AND VERIFY OPERATION =====");

        for (i = 0; i < DEPTH; i = i + 1) begin
            wait(empty == 0);
            @(negedge rd_clk);

            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out !== expected[i]) begin
                $display("FAIL: Index %0d", i);
                $display("Expected = %h, Actual = %h",
                         expected[i], data_out);
                $finish;
            end
            else begin
                $display("PASS: Index %0d | Data = %h",
                         i, data_out);
            end

            total_read = total_read + 1;

            @(negedge rd_clk);
            rd_en = 0;
        end

        wait(empty == 1);

        $display("\n===== FINAL RESULTS =====");
        $display("Total values written = %0d", total_written);
        $display("Total values read    = %0d", total_read);

        if (total_written == DEPTH &&
            total_read == DEPTH &&
            empty == 1)
            $display("PASS: Parameterized FIFO verification completed");
        else
            $display("FAIL: Final verification failed");

        $finish;
    end

    initial begin
        #100000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
