`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2023 12:27:39 PM
// Design Name: 
// Module Name: stop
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


module stop #(
    parameter CLK_FREQ = 100_000_000
)(
    input wire clk,
    input wire reset,
    input wire btnS,
    input wire is_broke,
    input wire [13:0] score,
    input wire [13:0] wager,
    input wire round_won,
    input wire outcome_valid,
    output reg stop1,
    output reg stop2,
    output reg stop3,
    output reg stop4,
    output wire to_score,
    output wire spinning,
    output wire start_round,
    output reg [2:0] loss_streak
);

    localparam IDLE = 2'd0,
               SPINNING = 2'd1,
               EVALUATE = 2'd2,
               RESULT = 2'd3;

    localparam [31:0] STOP_TIME_1 = CLK_FREQ + CLK_FREQ/2,
                      STOP_TIME_2 = CLK_FREQ * 2,
                      STOP_TIME_3 = CLK_FREQ * 2 + CLK_FREQ/2,
                      STOP_TIME_4 = CLK_FREQ * 3;

    reg [31:0] spin_counter;
    reg [1:0] state;
    reg outcome_ready;
    reg won;

    // Require a fresh press, including after reset.
    reg btn_prev;
    reg button_armed;

    always @(posedge clk) begin
        if (reset) begin
            btn_prev <= 1'b0;
            button_armed <= 1'b0;
        end else begin
            btn_prev <= btnS;
            if (!btnS)
                button_armed <= 1'b1;
        end
    end

    wire spin_pressed = button_armed && btnS && !btn_prev;
    wire valid_spin = spin_pressed && !is_broke &&
                      (wager != 0) && (score >= wager);

    assign start_round = !reset && valid_spin &&
                         ((state == IDLE) || (state == RESULT));
    assign to_score = !reset && (state == EVALUATE);
    assign spinning = !reset && (state == SPINNING);

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            spin_counter <= 32'd0;
            outcome_ready <= 1'b0;
            won <= 1'b0;
            loss_streak <= 3'd0;
            {stop4, stop3, stop2, stop1} <= 4'b1111;
        end else begin
            case (state)
                IDLE, RESULT: begin
                    if (start_round) begin
                        state <= SPINNING;
                        spin_counter <= 32'd0;
                        outcome_ready <= 1'b0;
                        {stop4, stop3, stop2, stop1} <= 4'b0000;
                    end
                end

                SPINNING: begin
                    if (outcome_valid) begin
                        outcome_ready <= 1'b1;
                        won <= round_won;
                    end
                    if (outcome_ready) begin
                        spin_counter <= spin_counter + 32'd1;
                        if (spin_counter == STOP_TIME_1 - 1)
                            stop1 <= 1'b1;
                        if (spin_counter == STOP_TIME_2 - 1)
                            stop2 <= 1'b1;
                        if (spin_counter == STOP_TIME_3 - 1)
                            stop3 <= 1'b1;
                        if (spin_counter == STOP_TIME_4 - 1) begin
                            stop4 <= 1'b1;
                            state <= EVALUATE;
                        end
                    end
                end

                EVALUATE: begin
                    // Update the loss streak once per completed round.
                    if (won)
                        loss_streak <= 3'd0;
                    else if (loss_streak < 3'd6)
                        loss_streak <= loss_streak + 3'd1;
                    state <= RESULT;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
