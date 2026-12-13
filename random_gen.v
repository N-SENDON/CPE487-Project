`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2023 12:23:52 PM
// Design Name: 
// Module Name: random_gen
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

  localparam [1:0] CHERRY = 2'b00,
                   BELL = 2'b01,
                   DIAMOND = 2'b10,
                   SEVEN = 2'b11;

  reg [6:0] win_probability;
  wire [6:0] random_percent = random_value % 32'd100;
  wire win_selected = random_percent < win_probability;

  always @(*) begin
      case (loss_streak)
          3'd0: win_probability = 7'd23;
          3'd1: win_probability = 7'd27;
          3'd2: win_probability = 7'd31;
          3'd3: win_probability = 7'd35;
          3'd4: win_probability = 7'd39;
          3'd5: win_probability = 7'd43;
          default: win_probability = 7'd44;
      endcase
  end

  // Use separate bits for the win type and symbol selection.
  wire [6:0] win_type = random_value[31:16] % 16'd100;
  wire [1:0] symbol = random_value[9:8];
  wire [1:0] position = random_value[11:10];
  wire [1:0] different_symbol = symbol + 2'd1
                                + (random_value[13:12] % 2'd3);
  wire [1:0] regular_symbol = random_value[15:14] % 2'd3;
  reg [1:0] next_reel1, next_reel2, next_reel3, next_reel4;

  always @(*) begin
      // Losing patterns have at most two of any symbol.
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
          end else if (win_type < 7'd25) begin
              next_reel1 = regular_symbol;
              next_reel2 = regular_symbol;
              next_reel3 = regular_symbol;
              next_reel4 = regular_symbol;
          end else begin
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
      end else begin
          outcome_valid <= 1'b0;
          if (start) begin
              reel1 <= next_reel1;
              reel2 <= next_reel2;
              reel3 <= next_reel3;
              reel4 <= next_reel4;
              round_won <= win_selected;
              outcome_valid <= 1'b1;
          end
      end
  end

endmodule

