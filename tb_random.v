`timescale 1ns / 1ps
module tb_random;
    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    reg [31:0] random_value = 0;
    reg [2:0] loss_streak = 0;
    wire [1:0] reel1, reel2, reel3, reel4;
    wire round_won, outcome_valid;

    RandomNumberGenerator dut (
        .clk(clk), .rst(rst), .start(start),
        .random_value(random_value), .loss_streak(loss_streak),
        .reel1(reel1), .reel2(reel2), .reel3(reel3), .reel4(reel4),
        .round_won(round_won), .outcome_valid(outcome_valid)
    );

    always #5 clk = ~clk;

    integer i, j, k, threshold, wins, total_wins, streak;
    integer triples, fours, jackpots;
    reg [7:0] saved_reels;
    reg matched;
    reg [31:0] sample;

    task check_round;
        input [31:0] value;
        input [2:0] losses;
        input expected_win;
        begin
            @(negedge clk);
            random_value = value;
            loss_streak = losses;
            start = 1;
            @(posedge clk);
            #1;
            matched = ((reel1 == reel2) && (reel1 == reel3)) ||
                      ((reel1 == reel2) && (reel1 == reel4)) ||
                      ((reel1 == reel3) && (reel1 == reel4)) ||
                      ((reel2 == reel3) && (reel2 == reel4));
            if (outcome_valid !== 1'b1 || round_won !== expected_win ||
                matched !== expected_win)
                $fatal(1, "Outcome mismatch: value=%h losses=%d", value, losses);
            saved_reels = {reel1, reel2, reel3, reel4};
            @(negedge clk);
            start = 0;
            random_value = ~value;
            @(posedge clk);
            #1;
            if (outcome_valid !== 1'b0 ||
                {reel1, reel2, reel3, reel4} !== saved_reels ||
                round_won !== expected_win)
                $fatal(1, "Outcome changed without start");
        end
    endtask

    initial begin
        #20;
        rst = 0;

        // Check every percentage at each loss level, including the cap.
        for (i = 0; i < 8; i = i + 1) begin
            threshold = (i >= 6) ? 44 : 23 + 4*i;
            wins = 0;
            for (j = 0; j < 100; j = j + 1) begin
                check_round(j, i[2:0], j < threshold);
                wins = wins + round_won;
            end
            if (wins != threshold)
                $fatal(1, "Incorrect win threshold");
        end

        // Exercise all win categories with different symbol selections.
        // Choose low bits so that the full sample is divisible by 100.
        for (k = 0; k < 100; k = k + 1) begin
            sample = (k << 16) | 32'h0000A500;
            sample = sample + ((100 - sample % 100) % 100);
            check_round(sample, 3'd0, 1'b1);
            if (k == 0 && saved_reels !== 8'hFF)
                $fatal(1, "Expected jackpot");
            if (k > 0 && k < 25 &&
                (!(reel1 == reel2 && reel2 == reel3 && reel3 == reel4) ||
                 reel1 == 2'b11))
                $fatal(1, "Expected regular four-symbol win");
            if (k >= 25 && reel1 == reel2 && reel2 == reel3 && reel3 == reel4)
                $fatal(1, "Expected three-symbol win");
        end

        // Statistical smoke test using simulator-generated samples.
        // The loss counter here models the future FSM, not the DUT.
        total_wins = 0;
        streak = 0;
        triples = 0;
        fours = 0;
        jackpots = 0;
        for (i = 0; i < 100000; i = i + 1) begin
            sample = $random;
            threshold = (streak >= 6) ? 44 : 23 + 4*streak;
            check_round(sample, streak[2:0], (sample % 100) < threshold);
            if (round_won) begin
                total_wins = total_wins + 1;
                streak = 0;
                if (saved_reels == 8'hFF)
                    jackpots = jackpots + 1;
                else if (reel1 == reel2 && reel2 == reel3 && reel3 == reel4)
                    fours = fours + 1;
                else
                    triples = triples + 1;
            end else if (streak < 6)
                streak = streak + 1;
        end
        $display("Wins: %0d / 100000", total_wins);
        $display("Three: %0d Four: %0d Jackpot: %0d", triples, fours, jackpots);
        if (total_wins < 29000 || total_wins > 31000)
            $fatal(1, "Win rate outside expected smoke-test range");
        $display("Random outcome checks passed");
        $finish;
    end
endmodule
