`timescale 1ns / 1ps

module top(
    input clk,
    input btnR,
    input btnD,
    input [1:0] sw,
    output [6:0] seg,
    output [7:0] an,
    output dp,
    output [3:0] vgaRed,
    output [3:0] vgaGreen,
    output [3:0] vgaBlue,
    output hsync,
    output vsync
);

    wire reset;
    wire spin;
    wire [31:0] random_value;
    wire [1:0] reel1, reel2, reel3, reel4;
    wire [13:0] score;
    wire [13:0] payout;
    wire [6:0] wager;
    wire [2:0] loss_streak;

    wire stop1, stop2, stop3, stop4;
    wire start_round;
    wire to_score;
    wire spinning;
    wire round_won;
    wire outcome_valid;
    wire scoring_broke;

    // Button debouncing
    debounce reset_db (
        .clk(clk),
        .btn(btnR),
        .debounced(reset)
    );

    debounce spin_db (
        .clk(clk),
        .btn(btnD),
        .debounced(spin)
    );

    // 32-bit pseudorandom generator
    lfsr u_lfsr (
        .clk(clk),
        .reset(reset),
        .out(random_value)
    );

    // Generate the result of each round
    RandomNumberGenerator u_random (
        .clk(clk),
        .rst(reset),
        .start(start_round),
        .random_value(random_value),
        .loss_streak(loss_streak),
        .reel1(reel1),
        .reel2(reel2),
        .reel3(reel3),
        .reel4(reel4),
        .round_won(round_won),
        .outcome_valid(outcome_valid)
    );

    // Game controller and finite state machine
    stop u_controller (
        .clk(clk),
        .reset(reset),
        .btnS(spin),
        .is_broke(score < {7'b0, wager}),
        .score(score),
        .wager({7'b0, wager}),
        .round_won(round_won),
        .outcome_valid(outcome_valid),
        .stop1(stop1),
        .stop2(stop2),
        .stop3(stop3),
        .stop4(stop4),
        .to_score(to_score),
        .spinning(spinning),
        .start_round(start_round),
        .loss_streak(loss_streak)
    );

    // Credit management and scoring
    scoring u_scoring (
        .clk(clk),
        .rst(reset),
        .spin(start_round),
        .to_score(to_score),
        .wager_sel(sw),
        .num1({2'b00, reel1}),
        .num2({2'b00, reel2}),
        .num3({2'b00, reel3}),
        .num4({2'b00, reel4}),
        .score(score),
        .payout(payout),
        .wager(wager),
        .is_broke(scoring_broke)
    );

    // Eight-digit seven-segment display
    seven_seg u_display (
        .clk(clk),
        .rst(reset),
        .credits(score),
        .wager(wager),
        .seg(seg),
        .an(an),
        .dp(dp)
    );
    
    // VGA display controller
    vga_display u_vga (
        .clk(clk),
        .rst(reset),
    
        .num1({2'b00, reel1}),
        .num2({2'b00, reel2}),
        .num3({2'b00, reel3}),
        .num4({2'b00, reel4}),
    
        .spinning(spinning),
        .stop1(stop1),
        .stop2(stop2),
        .stop3(stop3),
        .stop4(stop4),
    
        .hsync(hsync),
        .vsync(vsync),
        .vgaRed(vgaRed),
        .vgaGreen(vgaGreen),
        .vgaBlue(vgaBlue)
    );
endmodule