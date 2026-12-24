
module bin_to_gray #(
    parameter PTR_WIDTH = 5
)(
    input  wire [PTR_WIDTH-1:0] binary,
    output wire [PTR_WIDTH-1:0] gray
);

    assign gray = binary ^ (binary >> 1);

endmodule
