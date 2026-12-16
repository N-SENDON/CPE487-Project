`timescale 1ns / 1ps

module scoring (
    input  logic        clk,
    input  logic        rst,
    input  logic        spin,
    input  logic        to_score,

    input  logic [1:0]  wager_sel,

    input  logic [3:0]  num1,
    input  logic [3:0]  num2,
    input  logic [3:0]  num3,
    input  logic [3:0]  num4,

    output logic [13:0] score,
    output logic [13:0] payout,
    output logic [6:0]  wager,
    output logic        is_broke
);

    logic spin_previous;
    logic result_previous;
    logic spin_pending;

    logic spin_edge;
    logic result_edge;

    logic [6:0] round_wager;
    logic [13:0] bet;
    logic [13:0] award;

    logic four_match;
    logic three_match;
    logic jackpot;

    assign spin_edge = spin && !spin_previous;
    assign result_edge = to_score && !result_previous;

    // Select wager
    always_comb begin
        case (wager_sel)
            2'b00: wager = 7'd5;
            2'b01: wager = 7'd10;
            2'b10: wager = 7'd20;
            2'b11: wager = 7'd50;
            default: wager = 7'd5;
        endcase
    end

    assign is_broke = (score < wager);

    // Detect matching symbols
    assign four_match =
        (num1 == num2) &&
        (num2 == num3) &&
        (num3 == num4);

    assign three_match =
        ((num1 == num2) && (num2 == num3)) ||
        ((num1 == num2) && (num2 == num4)) ||
        ((num1 == num3) && (num3 == num4)) ||
        ((num2 == num3) && (num3 == num4));

    assign jackpot = four_match && (num1 == 4'd3);

    assign bet = {7'b0, round_wager};

    // Calculate payout
    always_comb begin
        if (jackpot)
            award = (bet << 4) + (bet << 2);

        else if (four_match)
            award = (bet << 2) + bet;

        else if (three_match)
            award = bet << 1;

        else
            award = 14'd0;
    end

    // Credit management
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            score           <= 14'd100;
            payout          <= 14'd0;
            round_wager     <= 7'd0;
            spin_pending    <= 1'b0;
            spin_previous   <= 1'b0;
            result_previous <= 1'b0;
        end

        else begin
            spin_previous   <= spin;
            result_previous <= to_score;

            // Deduct wager when spin begins
            if (spin_edge && !spin_pending &&
                !is_broke) begin

                score        <= score - wager;
                round_wager  <= wager;
                payout       <= 14'd0;
                spin_pending <= 1'b1;
            end

            // Award credits when spin finishes
            if (result_edge && spin_pending) begin
                payout       <= award;
                score        <= score + award;
                spin_pending <= 1'b0;
            end
        end
    end

endmodule
