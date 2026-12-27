`timescale 1ns/1ps

module tb_async_fifo_data;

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

    reg [DATA_WIDTH-1:0] expected_data [0:2];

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

        expected_data[0] = 8'hA5;
        expected_data[1] = 8'h3C;
        expected_data[2] = 8'h7F;

        #20;
        rst_n = 1;
    end
    // Write three data values into FIFO
    initial begin
        wait(rst_n == 1);

        for (i = 0; i < 3; i = i + 1) begin
            @(negedge wr_clk);
            data_in = expected_data[i];
            wr_en = 1;
        end

        @(negedge wr_clk);
        wr_en = 0;

        $display("Completed writing three data values");
        // Wait until FIFO is not empty
        wait(empty == 0);

        // Read and verify three data values
        for (i = 0; i < 3; i = i + 1) begin
            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out === expected_data[i])
                $display("PASS: Read data %h correctly", data_out);
            else begin
                $display("FAIL: Expected %h, Got %h",
                         expected_data[i], data_out);
                $finish;
            end

            @(negedge rd_clk);
            rd_en = 0;
        end

        $display("PASS: FIFO data integrity verified");
        $finish;
    end

endmodule
