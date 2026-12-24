
`timescale 1ns/1ps

module tb_binary_pointer;

    reg clk;
    reg rst_n;
    reg enable;

    wire [4:0] pointer;

    binary_pointer uut (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .pointer(pointer)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        $monitor("Time=%0t | Reset=%b | Enable=%b | Pointer=%b",
                 $time, rst_n, enable, pointer);

        rst_n = 0;
        enable = 0;

        #12 rst_n = 1;

        #3 enable = 1;
        #30 enable = 0;

        #10 enable = 1;
        #20 enable = 0;

        #10 $finish;
    end

endmodule
