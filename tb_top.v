`timescale 1ns/1ps

module tb_top;
    reg        clk;
    reg        rst_n;

    reg  [7:0] s_tdata;
    reg        s_tvalid;
    wire       s_tready;

    wire [7:0] m_tdata;
    wire       m_tvalid;
    reg        m_tready;

    top DUT (
        .clk(clk),
        .rst_n(rst_n),
        .s_tdata(s_tdata),
        .s_tvalid(s_tvalid),
        .s_tready(s_tready),
        .m_tdata(m_tdata),
        .m_tvalid(m_tvalid),
        .m_tready(m_tready)
    );

    // Horloge unique : periode 10 ns (demi-periode 5 ns)
    always #5 clk = ~clk;

    // Envoie 1 pixel sur un front d'horloge ou s_tvalid et s_tready sont actifs
    task send_pixel(input [7:0] pix);
        begin
            while (!s_tready) begin
                @(posedge clk);
            end
            s_tdata  <= pix;
            s_tvalid <= 1'b1;
            @(posedge clk);
        end
    endtask

    // Envoie une fenetre complete de 9 pixels (3x3) puis repasse s_tvalid a 0
    task send_window_9(
        input [7:0] p0_v, input [7:0] p1_v, input [7:0] p2_v,
        input [7:0] p3_v, input [7:0] p4_v, input [7:0] p5_v,
        input [7:0] p6_v, input [7:0] p7_v, input [7:0] p8_v
    );
        begin
            send_pixel(p0_v);
            send_pixel(p1_v);
            send_pixel(p2_v);
            send_pixel(p3_v);
            send_pixel(p4_v);
            send_pixel(p5_v);
            send_pixel(p6_v);
            send_pixel(p7_v);
            send_pixel(p8_v);

            s_tvalid <= 1'b0;
            s_tdata  <= 8'd0;
        end
    endtask

    // Lecture effective en sortie uniquement quand m_tvalid == 1 et m_tready == 1
    always @(posedge clk) begin
        if (rst_n && m_tvalid && m_tready) begin
            $display("t=%0d ns | OUT m_tdata=%0d", $time, m_tdata);
        end
    end

    initial begin
        clk      = 1'b0;
        rst_n    = 1'b0;
        s_tdata  = 8'd0;
        s_tvalid = 1'b0;
        m_tready = 1'b0;

        // 1. Reset actif avec m_tready = 0
        #50;
        @(posedge clk);
        rst_n <= 1'b1;

        // 2. Activer m_tready apres le reset et attendre que l'entree soit prete
        repeat (2) @(posedge clk);
        m_tready <= 1'b1;

        @(posedge clk);
        while (!s_tready) begin
            @(posedge clk);
        end

        // 3. Test 1 -> fenetre officielle du groupe (attendu : 255)
        $display("--- Test 1 (attendu : 255) ---");
        send_window_9(
            8'd27, 8'd53,  8'd65,
            8'd27, 8'd154, 8'd217,
            8'd29, 8'd184, 8'd252
        );
        repeat (15) @(posedge clk);

        // 4. Test 2 -> derniere ligne 10 10 10 (attendu : 40)
        $display("--- Test 2 (attendu : 40) ---");
        send_window_9(
            8'd0,  8'd0,  8'd0,
            8'd0,  8'd0,  8'd0,
            8'd10, 8'd10, 8'd10
        );
        repeat (15) @(posedge clk);

        // 5. Test 3 -> a=10, d=10, g=10, reste a 0 (attendu : 40)
        $display("--- Test 3 (attendu : 40) ---");
        send_window_9(
            8'd10, 8'd0, 8'd0,
            8'd10, 8'd0, 8'd0,
            8'd10, 8'd0, 8'd0
        );
        repeat (15) @(posedge clk);

        $finish;
    end
endmodule
