module fifo_empty #(
    parameter PTR_WIDTH = 5
)(
    input  wire                 rd_clk,
    input  wire                 rst_n,
    input  wire [PTR_WIDTH-1:0]  rd_gray_next,
    input  wire [PTR_WIDTH-1:0]  wr_gray_sync,

    output reg                  empty
);

    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n)
            empty <= 1'b1;
        else
            empty <= (rd_gray_next == wr_gray_sync);
    end

endmodule
