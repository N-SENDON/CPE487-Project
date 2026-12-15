
`timescale 1ns / 1ps

module seven_seg (
    input  logic        clk,
    input  logic        rst,
    input  logic [13:0] credits,
    input  logic [6:0]  wager,
    output logic [6:0]  seg,
    output logic [7:0]  an,
    output logic        dp
);

    logic [16:0] refresh_counter;
    logic [2:0] digit_select;
    logic [3:0] digit_value;

    logic [13:0] credit_value;
    logic [6:0]  wager_value;

    // Refresh counter for multiplexing all 8 digits
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            refresh_counter <= 17'd0;
        else
            refresh_counter <= refresh_counter + 1'b1;
    end

    assign digit_select = refresh_counter[16:14];

    // Select which decimal digit to display
    always_comb begin
        credit_value = credits;
        wager_value  = wager;

        case (digit_select)
            3'd0: digit_value = wager_value % 10;
            3'd1: digit_value = (wager_value / 10) % 10;
            3'd2: digit_value = (wager_value / 100) % 10;
            3'd3: digit_value = 4'd0;

            3'd4: digit_value = credit_value % 10;
            3'd5: digit_value = (credit_value / 10) % 10;
            3'd6: digit_value = (credit_value / 100) % 10;
            3'd7: digit_value = (credit_value / 1000) % 10;

            default: digit_value = 4'd0;
        endcase
    end

    // Active-low digit enable
    always_comb begin
        an = 8'b11111111;
        an[digit_select] = 1'b0;
    end

    // Active-low seven-segment decoder
    always_comb begin
        case (digit_value)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end

    // Decimal point off
    assign dp = 1'b1;

endmodule
