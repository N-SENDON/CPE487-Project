
`timescale 1ns / 1ps

module vga_display (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] num1,
    input  logic [3:0] num2,
    input  logic [3:0] num3,
    input  logic [3:0] num4,
    input logic spinning,
    input logic stop1,
    input logic stop2,
    input logic stop3,
    input logic stop4,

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
    logic [2:0] anim_count;
    logic [1:0] anim_phase;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            anim_count <= 0;
            anim_phase <= 0;
        end
        else if (pixel_tick &&
                 h_count == 799 &&
                 v_count == 524) begin
    
            if (anim_count == 5) begin
                anim_count <= 0;
                anim_phase <= anim_phase + 2'd1;
            end
            else begin
                anim_count <= anim_count + 1'b1;
            end
        end
    end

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
            current_num = (spinning && !stop1)
                        ? {2'b00, anim_phase} : num1;
            reel_x = h_count - 60;
            reel_y = v_count - 170;
        end
        else if ((h_count >= 200) && (h_count < 320) &&
                 (v_count >= 170) && (v_count < 310)) begin
            in_reel = 1'b1;
            current_num = (spinning && !stop2)
                        ? {2'b00, (anim_phase + 2'd1)} : num2;
            reel_x = h_count - 200;
            reel_y = v_count - 170;
        end
        else if ((h_count >= 340) && (h_count < 460) &&
                 (v_count >= 170) && (v_count < 310)) begin
            in_reel = 1'b1;
            current_num = (spinning && !stop3)
                        ? {2'b00, (anim_phase + 2'd2)} : num3;
            reel_x = h_count - 340;
            reel_y = v_count - 170;
        end
        else if ((h_count >= 480) && (h_count < 600) &&
                 (v_count >= 170) && (v_count < 310)) begin
            in_reel = 1'b1;
            current_num = (spinning && !stop4)
                        ? {2'b00, (anim_phase + 2'd3)} : num4;
            reel_x = h_count - 480;
            reel_y = v_count - 170;
        end
    end

    // Slot machine symbol graphics
    logic [63:0] sprite;
    logic [2:0] sprite_row;
    logic [2:0] sprite_col;
    logic symbol_pixel;

    assign sprite_col = (reel_x - 10'd28) >> 3;
    assign sprite_row = (reel_y - 10'd38) >> 3;

    always_comb begin
        case (current_num)

            // Cherries
            4'd0: sprite = {
                8'b00011000,
                8'b00100100,
                8'b01000010,
                8'b01100110,
                8'b11100111,
                8'b11100111,
                8'b11100111,
                8'b01000010
            };

            // Bell
            4'd1: sprite = {
                8'b00011000,
                8'b00111100,
                8'b00111100,
                8'b00111100,
                8'b01111110,
                8'b01111110,
                8'b11111111,
                8'b00011000
            };

            // Diamond
            4'd2: sprite = {
                8'b00111100,
                8'b01111110,
                8'b11111111,
                8'b11111111,
                8'b01111110,
                8'b00111100,
                8'b00011000,
                8'b00000000
            };

            // Lucky seven
            4'd3: sprite = {
                8'b11111111,
                8'b11111111,
                8'b00000110,
                8'b00001100,
                8'b00011000,
                8'b00110000,
                8'b00110000,
                8'b00110000
            };

            default: sprite = 64'b0;

        endcase
    end

    assign symbol_pixel =
        reel_x >= 28 && reel_x < 92 &&
        reel_y >= 38 && reel_y < 102 &&
        sprite[6'd63 - {sprite_row, sprite_col}];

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

                if (symbol_pixel) begin

                    case (current_num)

                        // Red cherries, green stems
                        4'd0: begin
                            if (sprite_row < 3) begin
                                vgaRed   = 4'h0;
                                vgaGreen = 4'hA;
                                vgaBlue  = 4'h0;
                            end
                            else begin
                                vgaRed   = 4'hF;
                                vgaGreen = 4'h0;
                                vgaBlue  = 4'h0;
                            end
                        end

                        // Golden bell
                        4'd1: begin
                            vgaRed   = 4'hF;
                            vgaGreen = 4'hC;
                            vgaBlue  = 4'h0;
                        end

                        // Blue diamond
                        4'd2: begin
                            vgaRed   = 4'h0;
                            vgaGreen = 4'h9;
                            vgaBlue  = 4'hF;
                        end

                        // Red lucky seven
                        4'd3: begin
                            vgaRed   = 4'hF;
                            vgaGreen = 4'h0;
                            vgaBlue  = 4'h0;
                        end

                        default: begin
                            vgaRed   = 4'h0;
                            vgaGreen = 4'h0;
                            vgaBlue  = 4'h0;
                        end

                    endcase
                end
            end
        end
    end

endmodule
