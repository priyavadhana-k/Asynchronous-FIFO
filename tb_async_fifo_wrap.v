`timescale 1ns/1ps

module tb_async_fifo_wrap;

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

    // Initialize inputs and apply reset
    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        #20;
        rst_n = 1;
    end

    // Test pointer wraparound
    initial begin
        test_pass = 1;

        wait(rst_n == 1);

        // Write 16 values
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge wr_clk);
            data_in = i;
            wr_en = 1;
        end

        @(negedge wr_clk);
        wr_en = 0;

        // Wait until FIFO becomes full
        wait(full == 1);
        #1;

        if (full == 1'b1 && uut.wr_bin == 5'b10000)
            $display("PASS: FIFO accepted 16 values");
        else begin
            $display("FAIL: FIFO did not reach expected full state");
            $finish;
        end

        $display("Write pointer: %b", uut.wr_bin);

        // Wait until FIFO is ready for reading
        wait(empty == 0);

        // Read and verify all 16 values
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out === i[7:0])
                $display("PASS: Read data %h", data_out);
            else begin
                $display("FAIL: Expected %h, Got %h",
                         i[7:0], data_out);
                test_pass = 0;
                $finish;
            end

            @(negedge rd_clk);
            rd_en = 0;
        end

        // Wait until FIFO becomes empty
        wait(empty == 1);
        #1;

        // Check write pointer
        if (uut.wr_bin == 5'b10000)
            $display("PASS: Write pointer wrapped correctly");
        else begin
            $display("FAIL: Write pointer = %b", uut.wr_bin);
            test_pass = 0;
        end

        // Check read pointer
        if (uut.rd_bin == 5'b10000)
            $display("PASS: Read pointer wrapped correctly");
        else begin
            $display("FAIL: Read pointer = %b", uut.rd_bin);
            test_pass = 0;
        end

        // Final result
        if (test_pass)
            $display("PASS: FIFO pointer wraparound test completed");
        else
            $display("FAIL: FIFO pointer wraparound test failed");

        $finish;
    end

endmodule
