
`timescale 1ns / 1ps

module vga_display (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] num1,
    input  logic [3:0] num2,
    input  logic [3:0] num3,
    input  logic [3:0] num4,

    output logic       hsync,
    output logic       vsync,
    output logic [3:0] vgaRed,
    output logic [3:0] vgaGreen,
    output logic [3:0] vgaBlue
);

    // 100 MHz to 25 MHz pixel clock
    logic [1:0] clk_div;
    logic pixel_tick;

    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            clk_div <= 2'b00;
        else
            clk_div <= clk_div + 1'b1;
    end

    assign pixel_tick = (clk_div == 2'b11);

    // VGA 640x480 timing
    logic [9:0] h_count;
    logic [9:0] v_count;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            h_count <= 10'd0;
            v_count <= 10'd0;
        end
        else if (pixel_tick) begin
            if (h_count == 10'd799) begin
                h_count <= 10'd0;

                if (v_count == 10'd524)
                    v_count <= 10'd0;
                else
                    v_count <= v_count + 1'b1;
            end
            else begin
                h_count <= h_count + 1'b1;
            end
        end
    end

    // VGA synchronization (active low)
    assign hsync = ~((h_count >= 656) &&
                     (h_count < 752));

    assign vsync = ~((v_count >= 490) &&
                     (v_count < 492));

    logic active_video;
    assign active_video = (h_count < 640) &&
                          (v_count < 480);

    // Four reel rectangles
    logic [3:0] current_num;
    logic       in_reel;
    logic [9:0] reel_x;
    logic [9:0] reel_y;

    always_comb begin
        in_reel = 1'b0;
        current_num = 4'd0;
        reel_x = 10'd0;
        reel_y = 10'd0;

        if ((h_count >= 60) && (h_count < 180) &&
            (v_count >= 170) && (v_count < 310)) begin
            in_reel = 1'b1;
            current_num = num1;
            reel_x = h_count - 60;
            reel_y = v_count - 170;
        end
        else if ((h_count >= 200) && (h_count < 320) &&
                 (v_count >= 170) && (v_count < 310)) begin
            in_reel = 1'b1;
            current_num = num2;
            reel_x = h_count - 200;
            reel_y = v_count - 170;
        end
        else if ((h_count >= 340) && (h_count < 460) &&
                 (v_count >= 170) && (v_count < 310)) begin
            in_reel = 1'b1;
            current_num = num3;
            reel_x = h_count - 340;
            reel_y = v_count - 170;
        end
        else if ((h_count >= 480) && (h_count < 600) &&
                 (v_count >= 170) && (v_count < 310)) begin
            in_reel = 1'b1;
            current_num = num4;
            reel_x = h_count - 480;
            reel_y = v_count - 170;
        end
    end

    // Seven-segment-style digit graphics
    logic [6:0] segments;
    logic digit_pixel;

    always_comb begin
        case (current_num)
            4'd0: segments = 7'b1111110;
            4'd1: segments = 7'b0110000;
            4'd2: segments = 7'b1101101;
            4'd3: segments = 7'b1111001;
            4'd4: segments = 7'b0110011;
            4'd5: segments = 7'b1011011;
            4'd6: segments = 7'b1011111;
            4'd7: segments = 7'b1110000;
            4'd8: segments = 7'b1111111;
            4'd9: segments = 7'b1111011;
            default: segments = 7'b0000001;
        endcase
    end

    always_comb begin
        digit_pixel = 1'b0;

        // Segment A (top)
        if (segments[6] &&
            reel_x >= 40 && reel_x < 80 &&
            reel_y >= 25 && reel_y < 35)
            digit_pixel = 1'b1;

        // Segment B (upper right)
        if (segments[5] &&
            reel_x >= 75 && reel_x < 85 &&
            reel_y >= 30 && reel_y < 70)
            digit_pixel = 1'b1;

        // Segment C (lower right)
        if (segments[4] &&
            reel_x >= 75 && reel_x < 85 &&
            reel_y >= 70 && reel_y < 110)
            digit_pixel = 1'b1;

        // Segment D (bottom)
        if (segments[3] &&
            reel_x >= 40 && reel_x < 80 &&
            reel_y >= 105 && reel_y < 115)
            digit_pixel = 1'b1;

        // Segment E (lower left)
        if (segments[2] &&
            reel_x >= 35 && reel_x < 45 &&
            reel_y >= 70 && reel_y < 110)
            digit_pixel = 1'b1;

        // Segment F (upper left)
        if (segments[1] &&
            reel_x >= 35 && reel_x < 45 &&
            reel_y >= 30 && reel_y < 70)
            digit_pixel = 1'b1;

        // Segment G (middle)
        if (segments[0] &&
            reel_x >= 40 && reel_x < 80 &&
            reel_y >= 65 && reel_y < 75)
            digit_pixel = 1'b1;
    end

    // RGB output
    always_comb begin
        vgaRed   = 4'h0;
        vgaGreen = 4'h0;
        vgaBlue  = 4'h0;

        if (active_video) begin
            // Dark blue background
            vgaRed   = 4'h1;
            vgaGreen = 4'h2;
            vgaBlue  = 4'h4;

            if (in_reel) begin
                // White reel background
                vgaRed   = 4'hF;
                vgaGreen = 4'hF;
                vgaBlue  = 4'hF;

                if (digit_pixel) begin
                    // Red reel digits
                    vgaRed   = 4'hF;
                    vgaGreen = 4'h0;
                    vgaBlue  = 4'h0;
                end
            end
        end
    end

endmodule
