`timescale 1ns/1ps

module tb_synchronizer;

    reg clk;
    reg rst_n;
    reg [4:0] async_in;

    wire [4:0] sync_out;

    synchronizer uut (
        .clk(clk),
        .rst_n(rst_n),
        .async_in(async_in),
        .sync_out(sync_out)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $monitor("Time=%0t | Async Input=%b | Sync Output=%b",
                 $time, async_in, sync_out);

        rst_n = 0;
        async_in = 5'b00000;

        #12 rst_n = 1;

        #3 async_in = 5'b00001;
        #10 async_in = 5'b00011;
        #10 async_in = 5'b00110;
        #10 async_in = 5'b00100;

        #20 $finish;

    end

endmodule
