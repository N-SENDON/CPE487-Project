`timescale 1ns / 1ps
module tb_stop;
    reg clk = 0;
    reg reset = 1;
    reg btnS = 0;
    reg is_broke = 0;
    reg [13:0] score = 100, wager = 10;
    reg round_won = 0, outcome_valid = 0;
    wire stop1, stop2, stop3, stop4, to_score, spinning, start_round;
    wire [2:0] loss_streak;
    integer starts = 0, settlements = 0;
    integer i, j;
    reg [3:0] expected_stops;

    stop #(.CLK_FREQ(10)) dut (
        .clk(clk), .reset(reset), .btnS(btnS), .is_broke(is_broke),
        .score(score), .wager(wager), .round_won(round_won),
        .outcome_valid(outcome_valid), .stop1(stop1), .stop2(stop2),
        .stop3(stop3), .stop4(stop4), .to_score(to_score),
        .spinning(spinning), .start_round(start_round), .loss_streak(loss_streak)
    );

    always #5 clk = ~clk;
    always @(posedge clk) begin
        if (start_round) starts = starts + 1;
        if (to_score) settlements = settlements + 1;
    end

    task press;
        begin
            @(negedge clk); btnS = 1;
            @(negedge clk); btnS = 0;
        end
    endtask

    task play;
        input win;
        input [2:0] expected_streak;
        integer old_starts, old_settlements;
        begin
            old_starts = starts;
            old_settlements = settlements;
            press;
            if (!spinning || starts != old_starts + 1)
                $fatal(1, "Spin not accepted");
            repeat (35) @(negedge clk);
            if ({stop4,stop3,stop2,stop1} !== 4'b0000)
                $fatal(1, "Reels stopped before outcome ready");
            round_won = win;
            outcome_valid = 1;
            @(negedge clk); outcome_valid = 0;
            for (j = 1; j <= 30; j = j + 1) begin
                if (j == 3) btnS = 1;
                if (j == 5) btnS = 0;
                if (j == 28) btnS = 1;
                @(negedge clk);
                expected_stops = {j >= 30, j >= 25, j >= 20, j >= 15};
                if ({stop4,stop3,stop2,stop1} !== expected_stops)
                    $fatal(1, "Incorrect reel timing at cycle %0d", j);
            end
            if (!to_score) $fatal(1, "Missing settlement pulse");
            repeat (5) @(negedge clk);
            if (starts != old_starts + 1 || settlements != old_settlements + 1 ||
                loss_streak !== expected_streak || spinning || to_score)
                $fatal(1, "Incorrect settlement, lockout or loss streak");
            btnS = 0;
            repeat (2) @(negedge clk);
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        btnS = 1;
        reset = 0;
        repeat (4) @(negedge clk);
        if (starts != 0) $fatal(1, "Held button accepted after reset");
        btnS = 0;
        repeat (2) @(negedge clk);
        score = 5;
        press;
        if (starts != 0) $fatal(1, "Unaffordable spin accepted");
        score = 100;
        wager = 0;
        press;
        if (starts != 0) $fatal(1, "Zero wager accepted");
        wager = 10;
        is_broke = 1;
        press;
        if (starts != 0) $fatal(1, "Broke spin accepted");
        is_broke = 0;
        for (i = 1; i <= 7; i = i + 1)
            play(0, (i > 6) ? 3'd6 : i[2:0]);
        play(1, 3'd0);
        press;
        reset = 1;
        @(negedge clk);
        if (spinning || to_score || loss_streak != 0 ||
            {stop4,stop3,stop2,stop1} != 4'b1111)
            $fatal(1, "Reset failed");
        $display("Game controller checks passed");
        $finish;
    end
endmodule
