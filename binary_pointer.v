
module binary_pointer #(
    parameter PTR_WIDTH = 5
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  enable,
    output reg  [PTR_WIDTH-1:0]  pointer
);

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n)
            pointer <= 0;

        else if (enable)
            pointer <= pointer + 1'b1;

    end

endmodule
