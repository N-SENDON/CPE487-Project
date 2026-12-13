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
  output wire [3:0] random_number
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

  reg [3:0] num;

initial begin
    num <= 4'd0;
end
always @(posedge clk or posedge rst) begin
    if (rst) begin
        num <= {2'b00, CHERRY};
    end else begin
        if (start) begin
            num <= {2'b00, random_value[1:0]};
        end
    end
end


assign random_number = num;

endmodule

