`timescale 1ns/1ps

module sobel_core (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] in_tdata,
    input  wire       in_tvalid,
    output wire       in_tready,
    output wire [7:0] out_tdata,
    output wire       out_tvalid,
    input  wire       out_tready
);

    localparam [1:0] S_RECEPTION = 2'd0,
                     S_CALCUL    = 2'd1,
                     S_SORTIE    = 2'd2;

    reg [7:0] p0, p1, p2, p3, p4, p5, p6, p7, p8;
    reg [3:0] cnt;
    reg [1:0] state;

    // 1. Les 4 fils
    wire signed [10:0] Gx;
    wire signed [10:0] Gy;
    wire        [20:0] S;
    wire        [7:0]  resultat;

    // 2. Les 3 branchements
    sobel_calc u_sobel_calc (
        .a(p0),
        .b(p1),
        .c(p2),
        .d(p3),
        .e(p4),
        .f(p5),
        .g(p6),
        .h(p7),
        .i(p8),
        .Gx(Gx),
        .Gy(Gy)
    );

    sobel_mag_stage u_sobel_mag_stage (
        .Gx(Gx),
        .Gy(Gy),
        .S(S)
    );

    sobel_sqrt u_sobel_sqrt (
        .S(S),
        .result(resultat)
    );

    // 3. Les 3 assign
    assign in_tready  = (state == S_RECEPTION);
    assign out_tvalid = (state == S_SORTIE);
    assign out_tdata  = resultat;

    // 4. Machine a etats synchrone
    always @(posedge clk) begin
        if (!rst_n) begin
            state <= S_RECEPTION;
            cnt   <= 4'd0;
            p0    <= 8'd0;
            p1    <= 8'd0;
            p2    <= 8'd0;
            p3    <= 8'd0;
            p4    <= 8'd0;
            p5    <= 8'd0;
            p6    <= 8'd0;
            p7    <= 8'd0;
            p8    <= 8'd0;
        end else begin
            case (state)
                S_RECEPTION: begin
                    if (in_tvalid) begin
                        case (cnt)
                            4'd0: p0 <= in_tdata;
                            4'd1: p1 <= in_tdata;
                            4'd2: p2 <= in_tdata;
                            4'd3: p3 <= in_tdata;
                            4'd4: p4 <= in_tdata;
                            4'd5: p5 <= in_tdata;
                            4'd6: p6 <= in_tdata;
                            4'd7: p7 <= in_tdata;
                            4'd8: p8 <= in_tdata;
                            default: ;
                        endcase

                        if (cnt == 4'd8) begin
                            state <= S_CALCUL;
                        end else begin
                            cnt <= cnt + 4'd1;
                        end
                    end
                end

                S_CALCUL: begin
                    state <= S_SORTIE;
                end

                S_SORTIE: begin
                    if (out_tready) begin
                        cnt   <= 4'd0;
                        state <= S_RECEPTION;
                    end
                end

                default: begin
                    state <= S_RECEPTION;
                    cnt   <= 4'd0;
                end
            endcase
        end
    end

endmodule
