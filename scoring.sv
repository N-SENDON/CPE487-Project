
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

    // Detect button and result rising edges
    assign spin_edge   = spin && !spin_previous;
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

    // Credit and scoring logic
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            score          <= 14'd100;
            payout         <= 14'd0;
            is_broke       <= 1'b0;
            spin_previous  <= 1'b0;
            result_previous <= 1'b0;
            spin_pending   <= 1'b0;
        end
        else begin
            spin_previous   <= spin;
            result_previous <= to_score;

            // Accept a new spin
            if (spin_edge && !spin_pending) begin
                if (score >= wager) begin
                    score        <= score - wager;
                    payout       <= 14'd0;
                    is_broke     <= 1'b0;
                    spin_pending <= 1'b1;
                end
                else begin
                    is_broke <= 1'b1;
                end
            end

            // Calculate payout once the reels stop
            if (result_edge && spin_pending) begin
                spin_pending <= 1'b0;

                if (num1 == num2 &&
                    num2 == num3 &&
                    num3 == num4) begin

                    case (num1)
                        4'd0: payout <= 14'd5;
                        4'd1: payout <= 14'd10;
                        4'd2: payout <= 14'd15;
                        4'd3: payout <= 14'd20;
                        4'd4: payout <= 14'd25;
                        4'd5: payout <= 14'd30;
                        4'd6: payout <= 14'd40;
                        4'd7: payout <= 14'd70;
                        4'd8: payout <= 14'd200;
                        4'd9: payout <= 14'd400;
                        default: payout <= 14'd0;
                    endcase

                    case (num1)
                        4'd0: score <= score + 14'd5;
                        4'd1: score <= score + 14'd10;
                        4'd2: score <= score + 14'd15;
                        4'd3: score <= score + 14'd20;
                        4'd4: score <= score + 14'd25;
                        4'd5: score <= score + 14'd30;
                        4'd6: score <= score + 14'd40;
                        4'd7: score <= score + 14'd70;
                        4'd8: score <= score + 14'd200;
                        4'd9: score <= score + 14'd400;
                        default: score <= score;
                    endcase
                end
                else begin
                    payout <= 14'd0;
                end
            end
        end
    end

endmodule
