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
            outcome_ready <= 1'b0;
            won <= 1'b0;
            loss_streak <= 3'd0;
            {stop4, stop3, stop2, stop1} <= 4'b1111;
        end else begin
            case (state)
                IDLE, RESULT: begin
                    if (start_round) begin
                        state <= SPINNING;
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
                        {stop4, stop3, stop2, stop1} <= 4'b1111;
                        state <= EVALUATE;
                    end
                end

                EVALUATE: begin
                    state <= RESULT;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
