module read_pointer #(
    parameter ADDR_WIDTH = 4
)(
    input  wire                  rd_clk,
    input  wire                  rst_n,
    input  wire                  rd_en,
    input  wire                  empty,

    output reg  [ADDR_WIDTH:0]   rd_bin,
    output wire [ADDR_WIDTH:0]   rd_gray,
    output wire [ADDR_WIDTH:0]   rd_bin_next,
    output wire [ADDR_WIDTH:0]   rd_gray_next
);

    wire rd_accept;

    assign rd_accept = rd_en && !empty;

    assign rd_bin_next = rd_bin + rd_accept;
    assign rd_gray_next = rd_bin_next ^ (rd_bin_next >> 1);

    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n)
            rd_bin <= 0;
        else
            rd_bin <= rd_bin_next;
    end

    assign rd_gray = rd_bin ^ (rd_bin >> 1);

endmodule
