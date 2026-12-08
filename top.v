`timescale 1ns/1ps

module top (
    input  wire       clk,
    input  wire       rst_n,

    input  wire [7:0] s_tdata,
    input  wire       s_tvalid,
    output wire       s_tready,

    output wire [7:0] m_tdata,
    output wire       m_tvalid,
    input  wire       m_tready
);

    // TODO 4 : fils entre FIFO d'entree et sobel_core
    wire [7:0] fifo_in_to_core_tdata;
    wire       fifo_in_to_core_tvalid;
    wire       fifo_in_to_core_tready;

    // TODO 5 : fils entre sobel_core et FIFO de sortie
    wire [7:0] core_to_fifo_out_tdata;
    wire       core_to_fifo_out_tvalid;
    wire       core_to_fifo_out_tready;

    // TODO 6 : FIFO d'entree
    axis_fifo #(
        .ADDR_WIDTH(4),
        .C_AXIS_TDATA_WIDTH(8)
    ) u_fifo_in (
        .s00_axis_aclk(clk),
        .s00_axis_aresetn(rst_n),
        .s00_axis_tdata(s_tdata),
        .s00_axis_tstrb(1'b1),
        .s00_axis_tvalid(s_tvalid),
        .s00_axis_tready(s_tready),
        .s00_axis_tlast(1'b0),

        .m00_axis_aclk(clk),
        .m00_axis_aresetn(rst_n),
        .m00_axis_tdata(fifo_in_to_core_tdata),
        .m00_axis_tstrb(),
        .m00_axis_tvalid(fifo_in_to_core_tvalid),
        .m00_axis_tready(fifo_in_to_core_tready),
        .m00_axis_tlast()
    );

    // TODO 7 : sobel_core
    sobel_core u_core (
        .clk(clk),
        .rst_n(rst_n),
        .in_tdata(fifo_in_to_core_tdata),
        .in_tvalid(fifo_in_to_core_tvalid),
        .in_tready(fifo_in_to_core_tready),
        .out_tdata(core_to_fifo_out_tdata),
        .out_tvalid(core_to_fifo_out_tvalid),
        .out_tready(core_to_fifo_out_tready)
    );

    // TODO 8 : FIFO de sortie
    axis_fifo #(
        .ADDR_WIDTH(4),
        .C_AXIS_TDATA_WIDTH(8)
    ) u_fifo_out (
        .s00_axis_aclk(clk),
        .s00_axis_aresetn(rst_n),
        .s00_axis_tdata(core_to_fifo_out_tdata),
        .s00_axis_tstrb(1'b1),
        .s00_axis_tvalid(core_to_fifo_out_tvalid),
        .s00_axis_tready(core_to_fifo_out_tready),
        .s00_axis_tlast(1'b0),

        .m00_axis_aclk(clk),
        .m00_axis_aresetn(rst_n),
        .m00_axis_tdata(m_tdata),
        .m00_axis_tstrb(),
        .m00_axis_tvalid(m_tvalid),
        .m00_axis_tready(m_tready),
        .m00_axis_tlast()
    );

endmodule
