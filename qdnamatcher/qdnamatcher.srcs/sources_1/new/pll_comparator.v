`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.10.2025 14:36:22
// Design Name: 
// Module Name: pll_comparator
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

// ============================================
// DNA Parallel Matcher (Comparator Module)
// ============================================
module dna_parallel_matcher_hd #(parameter L = 8, parameter P = 4)(
    input  [2*L-1:0] query,
    input  [2*L*P-1:0] db_all,
    input  [1:0] mode,             // 00,01,10,11
    output [P-1:0] match_flags,
    output [31:0] hamming_dist_flat // 4 distances x 8 bits
);

    wire [7:0] dist0, dist1, dist2, dist3;

    // Hamming distance for each DB sequence
    hamming_distance #(L) hd0(.seq1(query), .seq2(db_all[16*0 +: 16]), .distance(dist0));
    hamming_distance #(L) hd1(.seq1(query), .seq2(db_all[16*1 +: 16]), .distance(dist1));
    hamming_distance #(L) hd2(.seq1(query), .seq2(db_all[16*2 +: 16]), .distance(dist2));
    hamming_distance #(L) hd3(.seq1(query), .seq2(db_all[16*3 +: 16]), .distance(dist3));

    assign hamming_dist_flat = {dist3, dist2, dist1, dist0};

    // Match flags according to application mode
    assign match_flags[0] = (mode == 2'b00) ? (dist0 <= 1) :
                            (mode == 2'b01) ? (dist0 <= 2) :
                            (mode == 2'b10) ? (dist0 == 0) :
                            (mode == 2'b11) ? (dist0 <= 1) : 1'b0;

    assign match_flags[1] = (mode == 2'b00) ? (dist1 <= 1) :
                            (mode == 2'b01) ? (dist1 <= 2) :
                            (mode == 2'b10) ? (dist1 == 0) :
                            (mode == 2'b11) ? (dist1 <= 1) : 1'b0;

    assign match_flags[2] = (mode == 2'b00) ? (dist2 <= 1) :
                            (mode == 2'b01) ? (dist2 <= 2) :
                            (mode == 2'b10) ? (dist2 == 0) :
                            (mode == 2'b11) ? (dist2 <= 1) : 1'b0;

    assign match_flags[3] = (mode == 2'b00) ? (dist3 <= 1) :
                            (mode == 2'b01) ? (dist3 <= 2) :
                            (mode == 2'b10) ? (dist3 == 0) :
                            (mode == 2'b11) ? (dist3 <= 1) : 1'b0;

endmodule

// ============================================
// Testbench with Real DNA Patterns
// ============================================

`timescale 1ns/1ps
module dna_parallel_tb;
    parameter L = 8;
    parameter P = 4;

    reg clk, rst, valid_in;
    reg [8*L-1:0] dna_in_query;
    wire valid_out_query;
    wire [2*L-1:0] encoded_query;

    // --- Encoder instance ---
    dna_encoder #(L) enc_query(
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .dna_in(dna_in_query),
        .valid_out(valid_out_query),
        .dna_bin(encoded_query)
    );

    // --- Database sequences ---
    wire [2*L*P-1:0] db_all = {
        16'b00_01_10_11_11_10_01_00, // Cancer: ACGTTGCA
        16'b10_10_00_00_11_10_01_00, // Diabetes: GGAATGCA
        16'b01_11_11_10_00_01_10_11, // Malaria: CTTGACGT
        16'b00_11_10_01_11_10_01_00  // COVID: ATGCTGCA
    };

    reg [1:0] mode;
    wire [P-1:0] match_flags;
    wire [31:0] hamming_dist_flat;

    // --- Matcher instance ---
    dna_parallel_matcher_hd #(L,P) matcher(
        .query(encoded_query),
        .db_all(db_all),
        .mode(mode),
        .match_flags(match_flags),
        .hamming_dist_flat(hamming_dist_flat)
    );

    // --- Clock ---
    initial clk = 0;
    always #5 clk = ~clk;

    // --- Test sequence ---
    initial begin
        rst = 1; valid_in = 0; dna_in_query = 0;
        #10 rst = 0;

        // --- Test query ---
        dna_in_query = "GGAATGCA"; // Diabetes DNA
        valid_in = 1; #10; valid_in = 0;

        $display("\nQuery DNA: %s", dna_in_query);
        $display("Encoded Query: %b", encoded_query);

        // Run all modes
        mode = 2'b00; #10; display_results(mode, match_flags, hamming_dist_flat);
        mode = 2'b01; #10; display_results(mode, match_flags, hamming_dist_flat);
        mode = 2'b10; #10; display_results(mode, match_flags, hamming_dist_flat);
        mode = 2'b11; #10; display_results(mode, match_flags, hamming_dist_flat);

        #20 $finish;
    end

    // --- Display task ---
    task display_results;
        input [1:0] mode_in;
        input [P-1:0] flags;
        input [31:0] dist_flat;
        begin
            $display("\nMode: %b", mode_in);
            $display("DB Sequence Match Flags: %b", flags);
            $display("Hamming Distances (Cancer, Diabetes, Malaria, COVID): %0d %0d %0d %0d",
                dist_flat[7:0], dist_flat[15:8], dist_flat[23:16], dist_flat[31:24]);

            if(flags[0]) $display("Matched: Cancer (TP53)");
            if(flags[1]) $display("Matched: Diabetes (INS)");
            if(flags[2]) $display("Matched: Malaria (PfCRT)");
            if(flags[3]) $display("Matched: COVID (SARS-CoV-2)");
        end
    endtask
endmodule

