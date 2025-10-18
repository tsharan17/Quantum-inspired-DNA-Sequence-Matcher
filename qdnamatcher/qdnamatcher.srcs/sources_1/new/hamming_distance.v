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


module hamming_distance #(parameter L = 8)(
    input  [2*L-1:0] seq1,
    input  [2*L-1:0] seq2,
    output reg [7:0] distance
);
    integer i;
    reg [2*L-1:0] xor_bits;
    always @(*) begin
        xor_bits = seq1 ^ seq2;
        distance = 0;
        for(i=0; i<2*L; i=i+1) begin
            distance = distance + xor_bits[i];
        end
    end
endmodule

