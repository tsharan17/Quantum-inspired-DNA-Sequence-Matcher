`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.10.2025 15:34:54
// Design Name: 
// Module Name: hamming_distance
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


// ===================================================
// Hamming Distance Calculator
// Counts differing bits between two DNA sequences
// ===================================================
module hamming_distance #(parameter L = 8)(
    input [2*L-1:0] seq1,
    input [2*L-1:0] seq2,
    output reg [4:0] distance
);
    integer i;
    always @(*) begin
        distance = 0;
        for (i = 0; i < 2*L; i = i + 1) begin
            if (seq1[i] != seq2[i])
                distance = distance + 1;
        end
    end
endmodule


