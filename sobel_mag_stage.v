`timescale 1ns/1ps

module sobel_mag_stage (
    input  wire signed [10:0] Gx,
    input  wire signed [10:0] Gy,
    output wire        [20:0] S
);

    wire signed [21:0] gx2_s = Gx * Gx;
    wire signed [21:0] gy2_s = Gy * Gy;

    wire [20:0] gx2_u = gx2_s[20:0];
    wire [20:0] gy2_u = gy2_s[20:0];

    assign S = gx2_u + gy2_u;

endmodule
