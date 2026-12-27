
`timescale 1ns/1ps

module tb_async_fifo_overflow_underflow;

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
    reg test_pass;
    reg [ADDR_WIDTH:0] saved_wr_bin;
    reg [ADDR_WIDTH:0] saved_rd_bin;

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
        test_pass = 1;
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        #30;
        rst_n = 1;

        wait(empty == 1);

        // Fill FIFO with 16 values
        $display("\n===== OVERFLOW TEST =====");

        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge wr_clk);
            data_in = i + 8'h40;
            wr_en = 1;

            @(negedge wr_clk);
            wr_en = 0;
        end

        wait(full == 1);
        #1;

        $display("PASS: FIFO reached full condition");

        // Save write pointer
        saved_wr_bin = uut.wr_bin;

        // Attempt an extra write
        @(negedge wr_clk);
        data_in = 8'hFF;
        wr_en = 1;

        @(posedge wr_clk);
        #1;

        wr_en = 0;

        if (uut.wr_bin === saved_wr_bin) begin
            $display("PASS: Extra write rejected");
        end
        else begin
            $display("FAIL: Write pointer changed during overflow");
            test_pass = 0;
        end

        if (full == 1)
            $display("PASS: Full flag remained asserted");
        else begin
            $display("FAIL: Full flag unexpectedly deasserted");
            test_pass = 0;
        end

        // Read all 16 valid values
        $display("\n===== DATA INTEGRITY TEST =====");

        for (i = 0; i < DEPTH; i = i + 1) begin
            wait(empty == 0);

            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out === (i + 8'h40)) begin
                $display("PASS: Read data %h", data_out);
            end
            else begin
                $display("FAIL: Expected %h, Got %h",
                         i + 8'h40, data_out);
                test_pass = 0;
                $finish;
            end

            @(negedge rd_clk);
            rd_en = 0;
        end

        wait(empty == 1);
        #1;

        $display("PASS: All 16 valid values preserved");

        // Save read pointer
        saved_rd_bin = uut.rd_bin;

        // Attempt an extra read
        $display("\n===== UNDERFLOW TEST =====");

        @(negedge rd_clk);
        rd_en = 1;

        @(posedge rd_clk);
        #1;

        rd_en = 0;

        if (uut.rd_bin === saved_rd_bin) begin
            $display("PASS: Extra read rejected");
        end
        else begin
            $display("FAIL: Read pointer changed during underflow");
            test_pass = 0;
        end

        if (empty == 1)
            $display("PASS: Empty flag remained asserted");
        else begin
            $display("FAIL: Empty flag unexpectedly deasserted");
            test_pass = 0;
        end

        // Final result
        if (test_pass)
            $display("\nPASS: Overflow and underflow protection test completed");
        else
            $display("\nFAIL: Overflow and underflow protection test failed");

        $finish;
    end

    // Simulation timeout
    initial begin
        #10000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
