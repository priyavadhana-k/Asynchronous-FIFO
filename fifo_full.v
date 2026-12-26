module fifo_full #(
    parameter PTR_WIDTH = 5
)(
    input  wire                 wr_clk,
    input  wire                 rst_n,
    input  wire [PTR_WIDTH-1:0]  wr_gray_next,
    input  wire [PTR_WIDTH-1:0]  rd_gray_sync,

    output reg                  full
);

    always @(posedge wr_clk or negedge rst_n) begin
        if (!rst_n)
            full <= 1'b0;
        else
            full <= (wr_gray_next == {~rd_gray_sync[PTR_WIDTH-1:PTR_WIDTH-2],
                                      rd_gray_sync[PTR_WIDTH-3:0]});
    end

endmodule
