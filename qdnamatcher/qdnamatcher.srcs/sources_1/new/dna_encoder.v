`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.10.2025 20:51:18
// Design Name: 
// Module Name: dna_encoder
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


module dna_encoder #(parameter L = 8)(
    input clk,
    input rst,
    input valid_in,
    input [8*L-1:0] dna_in,   // ASCII input
    output reg valid_out,
    output reg [2*L-1:0] dna_bin
);
    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dna_bin <= 0;
            valid_out <= 0;
        end else if (valid_in) begin
            for (i = 0; i < L; i = i + 1) begin
                case (dna_in[8*(L-1-i) +: 8])
                    "A": dna_bin[2*(L-1-i) +: 2] <= 2'b00;
                    "C": dna_bin[2*(L-1-i) +: 2] <= 2'b01;
                    "G": dna_bin[2*(L-1-i) +: 2] <= 2'b10;
                    "T": dna_bin[2*(L-1-i) +: 2] <= 2'b11;
                    default: dna_bin[2*(L-1-i) +: 2] <= 2'b00; // default A
                endcase
            end
            valid_out <= 1;
        end else begin
            valid_out <= 0;
        end
    end
endmodule
