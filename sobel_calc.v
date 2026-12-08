`timescale 1ns/1ps

module sobel_calc (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [7:0] c,
    input  wire [7:0] d,
    input  wire [7:0] e,
    input  wire [7:0] f,
    input  wire [7:0] g,
    input  wire [7:0] h,
    input  wire [7:0] i,
    output wire signed [10:0] Gx,
    output wire signed [10:0] Gy
);

    // Extension non signee sur 11 bits avant soustraction signee :
    wire signed [10:0] pos_x = {3'b000, c} + ({2'b00, f, 1'b0}) + {3'b000, i};
    wire signed [10:0] neg_x = {3'b000, a} + ({2'b00, d, 1'b0}) + {3'b000, g};

    wire signed [10:0] pos_y = {3'b000, g} + ({2'b00, h, 1'b0}) + {3'b000, i};
    wire signed [10:0] neg_y = {3'b000, a} + ({2'b00, b, 1'b0}) + {3'b000, c};

    assign Gx = pos_x - neg_x;
    assign Gy = pos_y - neg_y;

endmodule
