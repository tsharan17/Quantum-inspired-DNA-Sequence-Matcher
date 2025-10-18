`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.10.2025 22:21:55
// Design Name: 
// Module Name: dna_encoder_tb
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


module dna_encoder_tb;

    // Parameters
    parameter l= 8;

    // Inputs
    reg clk;
    reg rst;
    reg valid_in;
    reg [8*l-1:0] dna_in;

    // Outputs
    wire valid_out;
    wire [2*l-1:0] dna_bin;

    // Instantiate the DNA encoder
    dna_encoder #(l) DUT (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .dna_in(dna_in),
        .valid_out(valid_out),
        .dna_bin(dna_bin)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;  // 100MHz clock -> period 10ns

    // Test sequence
    initial begin
        // Initialize inputs
        rst = 1;
        valid_in = 0;
        dna_in = 0;

        // Release reset
        #10;
        rst = 0;

        // Test Case 1: "ACGTACGT"
        dna_in = "ACGTACGT"; // ASCII string input
        valid_in = 1;
        #10;                    // wait one clock cycle
        valid_in = 0;

        // Wait some time and display output
        #20;
        $display("Input: %s", dna_in);
        $display("Encoded Output: %b", dna_bin);

        // Test Case 2: Lowercase letters "acgtacgt"
        #10;
        dna_in = "acgtacgt";
        valid_in = 1;
        #10;
        valid_in = 0;
        #20;
        $display("Input: %s", dna_in);
        $display("Encoded Output: %b", dna_bin);

        // Test Case 3: Unknown characters "AXGTNCGT"
        #10;
        dna_in = "AXGTNCGT";
        valid_in = 1;
        #10;
        valid_in = 0;
        #20;
        $display("Input: %s", dna_in);
        $display("Encoded Output: %b", dna_bin);

        // Finish simulation
        #20;
        $finish;
    end

endmodule


