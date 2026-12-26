module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input  wire                  wr_clk,
    input  wire                  rd_clk,
    input  wire                  rst_n,

    input  wire                  wr_en,
    input  wire                  rd_en,

    input  wire [DATA_WIDTH-1:0] data_in,
    output wire [DATA_WIDTH-1:0] data_out,

    output wire                  full,
    output wire                  empty
);
    // Binary pointers
    wire [ADDR_WIDTH:0] wr_bin;
    wire [ADDR_WIDTH:0] rd_bin;

    // Gray code pointers
    wire [ADDR_WIDTH:0] wr_gray;
    wire [ADDR_WIDTH:0] rd_gray;

    // Next pointer values
    wire [ADDR_WIDTH:0] wr_bin_next;
    wire [ADDR_WIDTH:0] rd_bin_next;
    wire [ADDR_WIDTH:0] wr_gray_next;
    wire [ADDR_WIDTH:0] rd_gray_next;

    // Synchronized Gray pointers
    wire [ADDR_WIDTH:0] wr_gray_sync;
    wire [ADDR_WIDTH:0] rd_gray_sync;

    // Memory addresses
    wire [ADDR_WIDTH-1:0] wr_addr;
    wire [ADDR_WIDTH-1:0] rd_addr;
    // Write pointer
    write_pointer #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) write_ptr (
        .wr_clk(wr_clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .full(full),
        .wr_bin(wr_bin),
        .wr_gray(wr_gray),
        .wr_bin_next(wr_bin_next),
        .wr_gray_next(wr_gray_next)
    );

    // Read pointer
    read_pointer #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) read_ptr (
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .rd_en(rd_en),
        .empty(empty),
        .rd_bin(rd_bin),
        .rd_gray(rd_gray),
        .rd_bin_next(rd_bin_next),
        .rd_gray_next(rd_gray_next)
    );
    // Synchronize write pointer into read clock domain
    synchronizer #(
        .WIDTH(ADDR_WIDTH+1)
    ) sync_wr_ptr (
        .clk(rd_clk),
        .rst_n(rst_n),
        .async_in(wr_gray),
        .sync_out(wr_gray_sync)
    );

    // Synchronize read pointer into write clock domain
    synchronizer #(
        .WIDTH(ADDR_WIDTH+1)
    ) sync_rd_ptr (
        .clk(wr_clk),
        .rst_n(rst_n),
        .async_in(rd_gray),
        .sync_out(rd_gray_sync)
    );
    // Full flag detection
    fifo_full #(
        .PTR_WIDTH(ADDR_WIDTH+1)
    ) full_check (
        .wr_clk(wr_clk),
        .rst_n(rst_n),
        .wr_gray_next(wr_gray_next),
        .rd_gray_sync(rd_gray_sync),
        .full(full)
    );

    // Empty flag detection
    fifo_empty #(
        .PTR_WIDTH(ADDR_WIDTH+1)
    ) empty_check (
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .rd_gray_next(rd_gray_next),
        .wr_gray_sync(wr_gray_sync),
        .empty(empty)
    );
    wire wr_accept;
    wire rd_accept;

    assign wr_accept = wr_en && !full;
    assign rd_accept = rd_en && !empty;

    assign wr_addr = wr_bin[ADDR_WIDTH-1:0];
    assign rd_addr = rd_bin[ADDR_WIDTH-1:0];
    // FIFO memory
    fifo_memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) fifo_mem (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .wr_en(wr_accept),
        .rd_en(rd_accept),
        .wr_addr(wr_addr),
        .rd_addr(rd_addr),
        .data_in(data_in),
        .data_out(data_out)
    );
endmodule
