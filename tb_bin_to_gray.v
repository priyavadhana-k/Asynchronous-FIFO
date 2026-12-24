
`timescale 1ns/1ps

module tb_bin_to_gray;

    reg  [4:0] binary;
    wire [4:0] gray;

    bin_to_gray uut (
        .binary(binary),
        .gray(gray)
    );

    initial begin

        $monitor("Time=%0t | Binary=%b | Gray=%b",
                  $time, binary, gray);

        binary = 5'b00000;
        #10;

        binary = 5'b00001;
        #10;

        binary = 5'b00010;
        #10;

        binary = 5'b00011;
        #10;

        binary = 5'b00100;
        #10;

        binary = 5'b00101;
        #10;

        binary = 5'b00110;
        #10;

        binary = 5'b00111;
        #10;

        binary = 5'b01000;
        #10;

        $finish;

    end

endmodule
