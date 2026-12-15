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

    // The game controller owns the stop signals.
    assign update1 = !reset && is_spinning && !stop1 && tick_animation;
    assign update2 = !reset && is_spinning && !stop2 && tick_animation;
    assign update3 = !reset && is_spinning && !stop3 && tick_animation;
    assign update4 = !reset && is_spinning && !stop4 && tick_animation;

endmodule
