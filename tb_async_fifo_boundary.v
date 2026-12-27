
`timescale 1ns/1ps

module tb_async_fifo_boundary;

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

    integer i;
    integer test_pass;

    reg [ADDR_WIDTH:0] saved_wr_bin;
    reg [ADDR_WIDTH:0] saved_rd_bin;

    // Both clock inputs have the same phase for
    // controlled simultaneous boundary testing.
    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        rd_clk = 0;
        forever #5 rd_clk = ~rd_clk;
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
        test_pass = 1;

        #30;
        rst_n = 1;

        wait(empty == 1);

        // =====================================
        // TEST 1: SIMULTANEOUS READ AND WRITE
        // WHEN FIFO IS EMPTY
        // =====================================

        $display("\n===== EMPTY BOUNDARY TEST =====");

        saved_wr_bin = uut.wr_bin;
        saved_rd_bin = uut.rd_bin;

        @(negedge wr_clk);
        data_in = 8'hA5;
        wr_en = 1;
        rd_en = 1;

        @(posedge wr_clk);
        #1;

        if (uut.wr_bin == saved_wr_bin + 1)
            $display("PASS: Write accepted when FIFO was empty");
        else begin
            $display("FAIL: Write pointer did not advance");
            test_pass = 0;
        end

        if (uut.rd_bin == saved_rd_bin)
            $display("PASS: Read rejected when FIFO was empty");
        else begin
            $display("FAIL: Read pointer advanced during empty condition");
            test_pass = 0;
        end

        @(negedge wr_clk);
        wr_en = 0;
        rd_en = 0;

        // Wait for write pointer synchronization
        wait(empty == 0);

        // =====================================
        // TEST 2: FILL FIFO TO FULL
        // =====================================

        $display("\n===== FILL FIFO TO FULL =====");

        for (i = 0; i < DEPTH - 1; i = i + 1) begin
            @(negedge wr_clk);
            data_in = 8'h10 + i;
            wr_en = 1;

            @(negedge wr_clk);
            wr_en = 0;
        end

        wait(full == 1);
        #1;

        $display("PASS: FIFO reached full condition");

        // =====================================
        // TEST 3: SIMULTANEOUS READ AND WRITE
        // WHEN FIFO IS FULL
        // =====================================

        $display("\n===== FULL BOUNDARY TEST =====");

        saved_wr_bin = uut.wr_bin;
        saved_rd_bin = uut.rd_bin;

        @(negedge wr_clk);
        data_in = 8'hEE;
        wr_en = 1;
        rd_en = 1;

        @(posedge wr_clk);
        #1;

        if (uut.wr_bin == saved_wr_bin)
            $display("PASS: Write rejected when FIFO was full");
        else begin
            $display("FAIL: Write pointer advanced during full condition");
            test_pass = 0;
        end

        if (uut.rd_bin == saved_rd_bin + 1)
            $display("PASS: Read accepted when FIFO was full");
        else begin
            $display("FAIL: Read pointer did not advance");
            test_pass = 0;
        end

        if (data_out === 8'hA5)
            $display("PASS: Correct first data read = %h", data_out);
        else begin
            $display("FAIL: Incorrect first data read = %h", data_out);
            test_pass = 0;
        end

        @(negedge wr_clk);
        wr_en = 0;
        rd_en = 0;

        // Wait for read pointer synchronization
        wait(full == 0);

        // =====================================
        // TEST 4: VERIFY REMAINING DATA
        // =====================================

        $display("\n===== REMAINING DATA VERIFICATION =====");

        for (i = 0; i < DEPTH - 1; i = i + 1) begin

            wait(empty == 0);

            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out === (8'h10 + i))
                $display("PASS: Expected = %h, Actual = %h",
                         8'h10 + i, data_out);
            else begin
                $display("FAIL: Expected = %h, Actual = %h",
                         8'h10 + i, data_out);
                test_pass = 0;
            end

            @(negedge rd_clk);
            rd_en = 0;
        end

        wait(empty == 1);
        #1;

        if (empty == 1)
            $display("PASS: FIFO returned to empty condition");

        // =====================================
        // FINAL RESULT
        // =====================================

        if (test_pass)
            $display("\nPASS: Simultaneous boundary verification completed");
        else
            $display("\nFAIL: Simultaneous boundary verification failed");

        $finish;
    end

    // Simulation timeout
    initial begin
        #10000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
