`timescale 1ns / 1ns
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/08/2023 12:41:15 PM
// Design Name: 
// Module Name: clk_dv
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module clk_dv #(
    parameter CLK_FREQ = 100_000_000,
    parameter DISPLAY_HZ = 200,
    parameter BLINK_HZ = 4,
    parameter ANIMATION_HZ = 100
)(
    input wire clk,
    output reg clk_onehz = 0,
    output reg clk_twohz = 0,
    output reg clk_fast = 0,
    output reg clk_blink = 0,
    input wire reset,
    output reg tick_onehz = 0,
    output reg tick_twohz = 0,
    output reg tick_display = 0,
    output reg tick_animation = 0
);

    // Frequencies must be positive and divide CLK_FREQ exactly
    // (including the factor of two for square-wave outputs).
    localparam ONEHZ_COUNT = CLK_FREQ / 2;
    localparam TWOHZ_COUNT = CLK_FREQ / 4;
    localparam FAST_COUNT = CLK_FREQ / (2 * DISPLAY_HZ);
    localparam BLINK_COUNT = CLK_FREQ / (2 * BLINK_HZ);

    localparam ONEHZ_WIDTH = (ONEHZ_COUNT > 1) ? $clog2(ONEHZ_COUNT) : 1;
    reg [ONEHZ_WIDTH-1:0] counter_one = 0;

    always @(posedge clk) begin
        tick_onehz <= 1'b0;
        if (reset) begin
            counter_one <= 0;
            clk_onehz <= 1'b0;
        end else if (counter_one == ONEHZ_COUNT - 1) begin
            counter_one <= 0;
            clk_onehz <= ~clk_onehz;
            // Pulse once per full divided-clock period.
            tick_onehz <= !clk_onehz;
        end else begin
            counter_one <= counter_one + 1'b1;
        end
    end

    localparam TWOHZ_WIDTH = (TWOHZ_COUNT > 1) ? $clog2(TWOHZ_COUNT) : 1;
    reg [TWOHZ_WIDTH-1:0] counter_two = 0;

    always @(posedge clk) begin
        tick_twohz <= 1'b0;
        if (reset) begin
            counter_two <= 0;
            clk_twohz <= 1'b0;
        end else if (counter_two == TWOHZ_COUNT - 1) begin
            counter_two <= 0;
            clk_twohz <= ~clk_twohz;
            // Pulse once per full divided-clock period.
            tick_twohz <= !clk_twohz;
        end else begin
            counter_two <= counter_two + 1'b1;
        end
    end

    localparam FAST_WIDTH = (FAST_COUNT > 1) ? $clog2(FAST_COUNT) : 1;
    reg [FAST_WIDTH-1:0] counter_fast = 0;

    always @(posedge clk) begin
        tick_display <= 1'b0;
        if (reset) begin
            counter_fast <= 0;
            clk_fast <= 1'b0;
        end else if (counter_fast == FAST_COUNT - 1) begin
            counter_fast <= 0;
            clk_fast <= ~clk_fast;
            // Pulse once per full divided-clock period.
            tick_display <= !clk_fast;
        end else begin
            counter_fast <= counter_fast + 1'b1;
        end
    end

    localparam BLINK_WIDTH = (BLINK_COUNT > 1) ? $clog2(BLINK_COUNT) : 1;
    reg [BLINK_WIDTH-1:0] counter_blink = 0;

    always @(posedge clk) begin
        if (reset) begin
            counter_blink <= 0;
            clk_blink <= 1'b0;
        end else if (counter_blink == BLINK_COUNT - 1) begin
            counter_blink <= 0;
            clk_blink <= ~clk_blink;
        end else begin
            counter_blink <= counter_blink + 1'b1;
        end
    end

    // Base timing enable for gradual reel animation.
    localparam ANIMATION_COUNT = CLK_FREQ / ANIMATION_HZ;
    localparam ANIMATION_WIDTH = (ANIMATION_COUNT > 1) ?
                                 $clog2(ANIMATION_COUNT) : 1;
    reg [ANIMATION_WIDTH-1:0] counter_animation = 0;

    always @(posedge clk) begin
        tick_animation <= 1'b0;
        if (reset) begin
            counter_animation <= 0;
        end else if (counter_animation == ANIMATION_COUNT - 1) begin
            counter_animation <= 0;
            tick_animation <= 1'b1;
        end else begin
            counter_animation <= counter_animation + 1'b1;
        end
    end

endmodule
