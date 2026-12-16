module RandomNumberGenerator (
    input wire clk,
    input wire rst,
    input wire start,
    input wire [31:0] random_value,
    input wire [2:0] loss_streak,

    output reg [1:0] reel1,
    output reg [1:0] reel2,
    output reg [1:0] reel3,
    output reg [1:0] reel4,
    output reg round_won,
    output reg outcome_valid
);

    localparam [1:0] CHERRY  = 2'b00,
                     BELL    = 2'b01,
                     DIAMOND = 2'b10,
                     SEVEN   = 2'b11;

    reg [1:0] stage;
    reg [6:0] upper_rem;
    reg [6:0] lower_rem;
    reg [11:0] combined;
    reg [6:0] random_percent;
    reg [7:0] sampled_bits;
    reg [2:0] sampled_loss_streak;

    reg [6:0] win_probability;

    always @(*) begin
        case (sampled_loss_streak)
            3'd0: win_probability = 7'd23;
            3'd1: win_probability = 7'd27;
            3'd2: win_probability = 7'd31;
            3'd3: win_probability = 7'd35;
            3'd4: win_probability = 7'd39;
            3'd5: win_probability = 7'd43;
            default: win_probability = 7'd44;
        endcase
    end

    wire win_selected =
        random_percent < win_probability;

    wire [6:0] win_type = upper_rem;

    wire [1:0] symbol = sampled_bits[1:0];
    wire [1:0] position = sampled_bits[3:2];

    wire [1:0] different_symbol =
        symbol + 2'd1 +
        (sampled_bits[5:4] % 2'd3);

    wire [1:0] regular_symbol =
        sampled_bits[7:6] % 2'd3;

    reg [1:0] next_reel1;
    reg [1:0] next_reel2;
    reg [1:0] next_reel3;
    reg [1:0] next_reel4;

    always @(*) begin

        next_reel1 = symbol;
        next_reel2 = different_symbol;
        next_reel3 = symbol + 2'd2;
        next_reel4 = symbol + 2'd3;

        if (win_selected) begin

            if (win_type == 7'd0) begin
                next_reel1 = SEVEN;
                next_reel2 = SEVEN;
                next_reel3 = SEVEN;
                next_reel4 = SEVEN;
            end

            else if (win_type < 7'd25) begin
                next_reel1 = regular_symbol;
                next_reel2 = regular_symbol;
                next_reel3 = regular_symbol;
                next_reel4 = regular_symbol;
            end

            else begin
                next_reel1 = symbol;
                next_reel2 = symbol;
                next_reel3 = symbol;
                next_reel4 = symbol;

                case (position)
                    2'd0: next_reel1 = different_symbol;
                    2'd1: next_reel2 = different_symbol;
                    2'd2: next_reel3 = different_symbol;
                    2'd3: next_reel4 = different_symbol;
                endcase
            end
        end
    end

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            reel1 <= CHERRY;
            reel2 <= BELL;
            reel3 <= DIAMOND;
            reel4 <= SEVEN;

            round_won <= 1'b0;
            outcome_valid <= 1'b0;

            stage <= 2'd0;
            upper_rem <= 0;
            lower_rem <= 0;
            combined <= 0;
            random_percent <= 0;
            sampled_bits <= 0;
            sampled_loss_streak <= 0;
        end

        else begin

            outcome_valid <= 1'b0;

            case (stage)

                2'd0: begin
                    if (start) begin
                        upper_rem <=
                            random_value[31:16] % 16'd100;

                        lower_rem <=
                            random_value[15:0] % 16'd100;

                        sampled_bits <= random_value[15:8];
                        sampled_loss_streak <= loss_streak;

                        stage <= 2'd1;
                    end
                end

                2'd1: begin
                    combined <=
                        ({5'b0, upper_rem} * 12'd36)
                        + {5'b0, lower_rem};

                    stage <= 2'd2;
                end

                2'd2: begin
                    random_percent <= combined % 12'd100;
                    stage <= 2'd3;
                end

                2'd3: begin
                    reel1 <= next_reel1;
                    reel2 <= next_reel2;
                    reel3 <= next_reel3;
                    reel4 <= next_reel4;

                    round_won <= win_selected;
                    outcome_valid <= 1'b1;

                    stage <= 2'd0;
                end

            endcase
        end
    end

endmodule