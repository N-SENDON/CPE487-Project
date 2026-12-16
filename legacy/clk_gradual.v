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

    localparam ELAPSED_WIDTH = $clog2(STOP_TIME_4 + 1);
    localparam DELAY_WIDTH = $clog2(VERY_SLOW_DELAY + 1);
    reg [ELAPSED_WIDTH-1:0] elapsed_ticks;
    reg [DELAY_WIDTH-1:0] counter1, counter2, counter3, counter4;
    reg [3:0] updates;

    wire [DELAY_WIDTH-1:0] delay1 = reel_delay(elapsed_ticks, STOP_TIME_1);
    wire [DELAY_WIDTH-1:0] delay2 = reel_delay(elapsed_ticks, STOP_TIME_2);
    wire [DELAY_WIDTH-1:0] delay3 = reel_delay(elapsed_ticks, STOP_TIME_3);
    wire [DELAY_WIDTH-1:0] delay4 = reel_delay(elapsed_ticks, STOP_TIME_4);

    always @(posedge clk) begin
        updates <= 4'b0000;
        if (reset || !is_spinning) begin
            elapsed_ticks <= 0;
            counter1 <= 0;
            counter2 <= 0;
            counter3 <= 0;
            counter4 <= 0;
        end else if (tick_animation) begin
            if (elapsed_ticks < STOP_TIME_4)
                elapsed_ticks <= elapsed_ticks + 1'b1;

            if (stop1) begin
                counter1 <= 0;
            end else if (counter1 >= delay1 - 1'b1) begin
                counter1 <= 0;
                updates[0] <= 1'b1;
            end else begin
                counter1 <= counter1 + 1'b1;
            end

            if (stop2) begin
                counter2 <= 0;
            end else if (counter2 >= delay2 - 1'b1) begin
                counter2 <= 0;
                updates[1] <= 1'b1;
            end else begin
                counter2 <= counter2 + 1'b1;
            end

            if (stop3) begin
                counter3 <= 0;
            end else if (counter3 >= delay3 - 1'b1) begin
                counter3 <= 0;
                updates[2] <= 1'b1;
            end else begin
                counter3 <= counter3 + 1'b1;
            end

            if (stop4) begin
                counter4 <= 0;
            end else if (counter4 >= delay4 - 1'b1) begin
                counter4 <= 0;
                updates[3] <= 1'b1;
            end else begin
                counter4 <= counter4 + 1'b1;
            end
        end
    end

    // Stop flags take priority even if a reel update coincides with a stop.
    assign update1 = !reset && is_spinning && !stop1 && updates[0];
    assign update2 = !reset && is_spinning && !stop2 && updates[1];
    assign update3 = !reset && is_spinning && !stop3 && updates[2];
    assign update4 = !reset && is_spinning && !stop4 && updates[3];

endmodule
