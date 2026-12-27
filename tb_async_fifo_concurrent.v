`timescale 1ns/1ps

module tb_async_fifo_concurrent;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;

    reg wr_clk;
    reg rd_clk;
    reg rst_n;

    reg wr_en;
    reg rd_en;

    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;

    integer i;
    integer read_count;
    reg [7:0] expected_data [0:7];
    reg test_pass;
    reg overlap_seen;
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
    // Waveform generation
    initial begin
        $dumpfile("async_fifo_concurrent_wave.vcd");
        $dumpvars(0, tb_async_fifo_concurrent);
    end
    // Initialize signals and expected data
    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        read_count = 0;
        test_pass = 1;
	overlap_seen = 0;

        expected_data[0] = 8'hA1;
        expected_data[1] = 8'hB2;
        expected_data[2] = 8'hC3;
        expected_data[3] = 8'hD4;
        expected_data[4] = 8'hE5;
        expected_data[5] = 8'hF6;
        expected_data[6] = 8'h17;
        expected_data[7] = 8'h28;

        #20;
        rst_n = 1;
    end
    // Write eight values into the FIFO
    initial begin
        wait(rst_n == 1);

        for (i = 0; i < 8; i = i + 1) begin
            @(negedge wr_clk);
            data_in = expected_data[i];
            wr_en = 1;

            @(negedge wr_clk);
            wr_en = 0;

            $display("WRITE: Data %h", expected_data[i]);
        end
    end
    // Read and verify eight values
    initial begin
        wait(rst_n == 1);
        wait(empty == 0);

        while (read_count < 8) begin
	wait(empty == 0);
            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out === expected_data[read_count]) begin
                $display("PASS: Read data %h", data_out);
                read_count = read_count + 1;
            end
            else begin
                $display("FAIL: Expected %h, Got %h",
                         expected_data[read_count], data_out);
                test_pass = 0;
                $finish;
            end

            @(negedge rd_clk);
            rd_en = 0;
        end
    end
    // Detect overlapping read and write requests
    always @(wr_en or rd_en) begin
        if (wr_en && rd_en)
            overlap_seen = 1;
    end
    // Check final test result
    initial begin
        wait(read_count == 8);
        wait(empty == 1);
        #1;

        if (overlap_seen) begin
            $display("PASS: Read and write operations overlapped");
            $display("PASS: All eight values verified");
            $display("PASS: Concurrent FIFO test completed");
        end
        else begin
            $display("FAIL: No overlapping read and write operations detected");
            test_pass = 0;
        end

        $finish;
    end

endmodule
