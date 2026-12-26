module write_pointer #(
    parameter ADDR_WIDTH = 4
)(
    input  wire                  wr_clk,
    input  wire                  rst_n,
    input  wire                  wr_en,
    input  wire                  full,

    output reg  [ADDR_WIDTH:0]   wr_bin,
    output wire [ADDR_WIDTH:0]   wr_gray,
    output wire [ADDR_WIDTH:0]   wr_bin_next,
    output wire [ADDR_WIDTH:0]   wr_gray_next
);

    wire wr_accept;

    assign wr_accept = wr_en && !full;

    assign wr_bin_next = wr_bin + wr_accept;
    assign wr_gray_next = wr_bin_next ^ (wr_bin_next >> 1);

    always @(posedge wr_clk or negedge rst_n) begin
        if (!rst_n)
            wr_bin <= 0;
        else
            wr_bin <= wr_bin_next;
    end

    assign wr_gray = wr_bin ^ (wr_bin >> 1);

endmodule
