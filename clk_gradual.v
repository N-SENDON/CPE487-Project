`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2023 01:12:20 PM
// Design Name: 
// Module Name: clk_gradual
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



module clk_gradual #(
    parameter ANIMATION_HZ = 100
)(
    input wire clk,
    input wire reset,
    input wire tick_animation,
    input wire is_spinning,
    input wire stop1,
    input wire stop2,
    input wire stop3,
    input wire stop4,
    output wire update1,
    output wire update2,
    output wire update3,
    output wire update4
);

    // Convert milliseconds to animation ticks, rounding up to at least one.
    function integer ticks;
        input integer ms;
        begin
            ticks = (ANIMATION_HZ * ms + 999) / 1000;
            if (ticks < 1)
                ticks = 1;
        end
    endfunction

    localparam FAST_DELAY = ticks(40),
               MEDIUM_DELAY = ticks(60),
               NORMAL_DELAY = ticks(100),
               SLOW_DELAY = ticks(150),
               VERY_SLOW_DELAY = ticks(250);

    localparam STOP_TIME_1 = ticks(1500),
               STOP_TIME_2 = ticks(2000),
               STOP_TIME_3 = ticks(2500),
               STOP_TIME_4 = ticks(3000);

    // Slow each reel during the last second of its spin.
    function integer reel_delay;
        input integer elapsed;
        input integer stop_time;
        integer remaining;
        begin
            remaining = stop_time - elapsed;
            if (remaining > ticks(1000))
                reel_delay = FAST_DELAY;
            else if (remaining > ticks(750))
                reel_delay = MEDIUM_DELAY;
            else if (remaining > ticks(500))
                reel_delay = NORMAL_DELAY;
            else if (remaining > ticks(250))
                reel_delay = SLOW_DELAY;
            else
                reel_delay = VERY_SLOW_DELAY;
        end
    endfunction

    // The game controller owns the stop signals.
    assign update1 = !reset && is_spinning && !stop1 && tick_animation;
    assign update2 = !reset && is_spinning && !stop2 && tick_animation;
    assign update3 = !reset && is_spinning && !stop3 && tick_animation;
    assign update4 = !reset && is_spinning && !stop4 && tick_animation;

endmodule
