`timescale 1ns/1ps

module sobel_sqrt (
    input  wire [20:0] S,
    output reg  [7:0]  result
);

    localparam [20:0] SEUIL_255_SQ = 21'd65025;

    integer r;
    reg [20:0] r_sq;

    always @* begin
        if (S >= SEUIL_255_SQ) begin
            result = 8'd255;
        end else begin
            result = 8'd0;
            for (r = 0; r <= 254; r = r + 1) begin
                r_sq = r * r;
                if (r_sq <= S) begin
                    result = r[7:0];
                end
            end
        end
    end

endmodule
