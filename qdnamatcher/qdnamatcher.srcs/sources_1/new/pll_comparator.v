// ========================
// Quantum DNA Encoder with Superposition - FIXED
// VERILOG-2001 COMPLIANT
// ========================
module quantum_dna_encoder #(parameter L = 8)(
    input clk,
    input rst,
    input valid_in,
    input [8*L-1:0] dna_in,
    output reg valid_out,
    output reg [2*L-1:0] dna_bin,
    output reg [2*L-1:0] superposition_state
);

    integer i;
    reg [7:0] base;
    reg [1:0] phase [0:L-1];
    reg [2*L-1:0] dna_bin_next;
    reg [2*L-1:0] superposition_state_next;
    reg valid_out_next;

    always @(*) begin
        dna_bin_next = dna_bin;
        superposition_state_next = superposition_state;
        valid_out_next = 0;

        for (i=0; i<L; i=i+1) begin
            phase[i] = 2'b00;
        end

        if (valid_in) begin
            for (i=0; i<L; i=i+1) begin
                base = dna_in >> (8*i);  // Extract byte using shift
                
                case(base)
                    8'h41: begin // "A" -> 00
                        dna_bin_next = (dna_bin_next & ~(2'b11 << (2*i))) | (2'b00 << (2*i));
                        phase[i] = 2'b01;  // Phase: A->C rotation
                    end
                    8'h43: begin // "C" -> 01
                        dna_bin_next = (dna_bin_next & ~(2'b11 << (2*i))) | (2'b01 << (2*i));
                        phase[i] = 2'b10;  // Phase: C->G rotation
                    end
                    8'h47: begin // "G" -> 10
                        dna_bin_next = (dna_bin_next & ~(2'b11 << (2*i))) | (2'b10 << (2*i));
                        phase[i] = 2'b11;  // Phase: G->T rotation
                    end
                    8'h54: begin // "T" -> 11
                        dna_bin_next = (dna_bin_next & ~(2'b11 << (2*i))) | (2'b11 << (2*i));
                        phase[i] = 2'b00;  // Phase: T->A rotation (complementary)
                    end
                    default: begin
                        dna_bin_next = (dna_bin_next & ~(2'b11 << (2*i))) | (2'b00 << (2*i));
                        phase[i] = 2'b01;
                    end
                endcase
            end
            
            // Calculate superposition as complementary Watson-Crick pairs
            // A(00)<->T(11), C(01)<->G(10) - biological complement
            for (i=0; i<L; i=i+1) begin
                superposition_state_next = (superposition_state_next & ~(2'b11 << (2*i))) | 
                                          ((~phase[i]) << (2*i)); // Bitwise complement for Watson-Crick pairing
            end
            
            valid_out_next = 1;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dna_bin <= 0;
            superposition_state <= 0;
            valid_out <= 0;
        end else begin
            dna_bin <= dna_bin_next;
            superposition_state <= superposition_state_next;
            valid_out <= valid_out_next;
        end
    end

endmodule

// ========================
// Quantum Amplitude Calculator - FIXED
// VERILOG-2001 COMPLIANT
// ========================
module quantum_amplitude_calc #(parameter L=8)(
    input [2*L-1:0] state1,
    input [2*L-1:0] state2,
    output reg [15:0] amplitude
);
    integer j;
    reg [1:0] b1, b2;
    reg [15:0] overlap;
    reg [1:0] xor_result;
    
    always @(*) begin
        overlap = 0;
        for(j=0; j<L; j=j+1) begin
            b1 = (state1 >> (2*j)) & 2'b11;  // Extract 2 bits and mask
            b2 = (state2 >> (2*j)) & 2'b11;
            xor_result = b1 ^ b2;
            
            if(b1 == b2)
                overlap = overlap + 256;  // Perfect match
            else if(xor_result == 2'b01 || xor_result == 2'b10)
                overlap = overlap + 128;  // Partial match (1 bit different)
            else
                overlap = overlap + 0;    // No match (both bits different)
        end
        amplitude = overlap;
    end
endmodule

// ========================
// Quantum DNA Analyzer - FIXED
// VERILOG-2001 COMPLIANT - FLAT OUTPUTS ONLY
// ========================
module quantum_dna_analyzer #(
    parameter L=8,     
    parameter P_MED=20,     
    parameter P_FOR=4)(
    input [2*L-1:0] query,
    input [2*L-1:0] query_superposition,
    input [1:0] mode,
    
    // FLAT VECTOR OUTPUTS (Verilog-2001 compliant)
    output reg [P_MED*8-1:0] distances,      
    output reg [P_MED*16-1:0] fidelities,
    
    output reg [7:0] best_distance,
    output reg [15:0] best_fidelity,
    output reg [4:0] best_index,
    output reg detected
);
    integer i, j;
    
    reg [2*L-1:0] quantum_medical_db [0:P_MED-1];
    reg [2*L-1:0] quantum_forensic_db [0:P_FOR-1];
        
    reg [1:0] q_base, db_base;
    
    wire [15:0] amplitude_calc [0:P_MED-1];

    // Internal arrays for calculations
    reg [7:0] distances_internal [0:P_MED-1];
    reg [15:0] fidelities_internal [0:P_MED-1];
    
    initial begin
        quantum_medical_db[0]  = 16'b00_10_10_01_11_01_01_11; // TP53
        quantum_medical_db[1]  = 16'b00_11_10_10_01_01_01_11; // BRCA1
        quantum_medical_db[2]  = 16'b00_11_10_11_01_10_01_11; // BRCA2
        quantum_medical_db[3]  = 16'b11_10_01_11_00_10_01_10; // HBB
        quantum_medical_db[4]  = 16'b00_01_11_01_10_00_10_11; // CFTR
        quantum_medical_db[5]  = 16'b01_11_00_10_01_11_10_00; // EGFR
        quantum_medical_db[6]  = 16'b10_00_11_11_00_01_11_10; // KRAS
        quantum_medical_db[7]  = 16'b00_11_01_10_10_01_11_00; // G6PD
        quantum_medical_db[8]  = 16'b01_10_10_11_00_11_01_10; // APOE4
        quantum_medical_db[9]  = 16'b00_11_01_01_10_11_00_10; // MTHFR
        quantum_medical_db[10] = 16'b00_01_11_01_10_01_11_00; // F5
        quantum_medical_db[11] = 16'b01_11_00_10_01_11_10_01; // F2
        quantum_medical_db[12] = 16'b11_00_10_01_11_01_00_11; // TNF
        quantum_medical_db[13] = 16'b10_11_01_10_01_11_00_10; // ACE
        quantum_medical_db[14] = 16'b01_00_11_10_00_11_01_10; // ESR1
        quantum_medical_db[15] = 16'b00_11_10_11_01_10_11_00; // VHL
        quantum_medical_db[16] = 16'b11_01_10_00_11_01_10_00; // RET
        quantum_medical_db[17] = 16'b10_11_01_11_10_01_10_11; // MLH1
        quantum_medical_db[18] = 16'b00_11_10_01_11_10_11_01; // SARS-CoV2
        quantum_medical_db[19] = 16'b11_00_01_10_11_01_10_01; // MYH7    
    end
    
    initial begin
        quantum_forensic_db[0] = 16'b01_00_10_11_00_10_01_11; // SampleA
        quantum_forensic_db[1] = 16'b10_01_11_00_10_11_00_01; // SampleB
        quantum_forensic_db[2] = 16'b11_10_00_01_11_00_10_01; // SampleC
        quantum_forensic_db[3] = 16'b00_11_10_01_00_11_10_11; // SampleD    
    end
    
    genvar g;
    generate
        for(g=0; g<P_MED; g=g+1) begin : amp_calc_gen
            quantum_amplitude_calc #(L) qac (
                .state1(query_superposition),
                .state2(quantum_medical_db[g]),
                .amplitude(amplitude_calc[g])
            );
        end
    endgenerate

    always @(*) begin
        best_distance = 255;
        best_fidelity = 0;
        best_index = 0;
        detected = 0;
        
        if(mode == 2'b00) begin
            // MEDICAL MODE
            for(i=0; i<P_MED; i=i+1) begin
                distances_internal[i] = 0;
                for(j=0; j<L; j=j+1) begin
                    q_base = (query >> (2*j)) & 2'b11;  // Extract and mask
                    db_base = (quantum_medical_db[i] >> (2*j)) & 2'b11;
                    if(q_base != db_base)
                         distances_internal[i] = distances_internal[i] + 1;
                end
                
                fidelities_internal[i] = amplitude_calc[i];
                
                if(distances_internal[i] < best_distance ||
                   (distances_internal[i] == best_distance && fidelities_internal[i] > best_fidelity)) begin
                    best_distance = distances_internal[i];
                    best_fidelity = fidelities_internal[i];
                    best_index = i;
                end
            end
            
            // FIX: More reasonable detection threshold
            // Distance <= 2 (up to 2 mutations allowed)
            // Fidelity >= 512 (at least 25% match quality)
            detected = (best_distance <= 2 && best_fidelity >= 512);
        
        end else if(mode == 2'b01) begin
            // FORENSIC MODE
            for(i=0; i<P_FOR; i=i+1) begin
                distances_internal[i] = 0;
                fidelities_internal[i] = 0;
                
                for(j=0; j<L; j=j+1) begin
                    q_base = (query >> (2*j)) & 2'b11;  // Extract and mask
                    db_base = (quantum_forensic_db[i] >> (2*j)) & 2'b11;
                    if(q_base != db_base)
                         distances_internal[i] = distances_internal[i] + 1;
                    else
                        fidelities_internal[i] = fidelities_internal[i] + 256;
                end
                
                if(distances_internal[i] < best_distance) begin
                    best_distance = distances_internal[i];
                    best_fidelity = fidelities_internal[i];
                    best_index = i;
                end
            end
            
            // Clear unused entries
            for(i=P_FOR; i<P_MED; i=i+1) begin
                distances_internal[i] = 255;
                fidelities_internal[i] = 0;
            end
            
            detected = (best_distance == 0 && best_fidelity == L*256);
        end

        // Flatten internal arrays to output ports using shift
        for(i=0; i<P_MED; i=i+1) begin
            distances = (distances & ~(8'hFF << (8*i))) | (distances_internal[i] << (8*i));
            fidelities = (fidelities & ~(16'hFFFF << (16*i))) | (fidelities_internal[i] << (16*i));
        end
    end
endmodule

// ========================
// COMPLETE SCAN TESTBENCH - FIXED
// VERILOG-2001 COMPLIANT
// ========================
`timescale 1ns/1ps
module quantum_dna_tb;
    parameter L = 8;
    parameter P_med = 20;
    parameter P_for = 4;
    
    reg clk, rst, valid_in;
    reg [8*L-1:0] dna_in;
    wire valid_out;
    wire [2*L-1:0] encoded_query;
    wire [2*L-1:0] superposition_state;
    reg [1:0] mode;

    // FLAT WIRES (not arrays!)
    wire [P_med*8-1:0] distances_flat;
    wire [P_med*16-1:0] fidelities_flat;

    // Local regs to unpack flat data
    reg [7:0] dist_unpacked [0:P_med-1];
    reg [15:0] fidel_unpacked [0:P_med-1];
    
    wire [7:0] best_distance;
    wire [15:0] best_fidelity;
    wire [4:0] best_index;
    wire detected;
    integer i;
    
    // ========================================
    // STRING LOOKUP FUNCTIONS
    // ========================================
    function [255:0] get_disease_name;
        input [4:0] index;
        begin
            case(index)
                0:  get_disease_name = "TP53 (Cancer suppressor)";
                1:  get_disease_name = "BRCA1 (Breast cancer)";
                2:  get_disease_name = "BRCA2 (Breast cancer)";
                3:  get_disease_name = "HBB (Sickle cell)";
                4:  get_disease_name = "CFTR (Cystic fibrosis)";
                5:  get_disease_name = "EGFR (Lung cancer)";
                6:  get_disease_name = "KRAS (Colorectal cancer)";
                7:  get_disease_name = "G6PD (G6PD deficiency)";
                8:  get_disease_name = "APOE4 (Alzheimer's)";
                9:  get_disease_name = "MTHFR (Cardiovascular)";
                10: get_disease_name = "F5 (Thrombophilia)";
                11: get_disease_name = "F2 (Prothrombin)";
                12: get_disease_name = "TNF (Inflammation)";
                13: get_disease_name = "ACE (Hypertension)";
                14: get_disease_name = "ESR1 (Osteoporosis)";
                15: get_disease_name = "VHL (Kidney cancer)";
                16: get_disease_name = "RET (Thyroid cancer)";
                17: get_disease_name = "MLH1 (Lynch syndrome)";
                18: get_disease_name = "SARS-CoV2 (COVID-19)";
                19: get_disease_name = "MYH7 (Cardiomyopathy)";
                default: get_disease_name = "UNKNOWN";
            endcase
        end
    endfunction
    
    function [255:0] get_forensic_name;
        input [4:0] index;
        begin
            case(index)
                0: get_forensic_name = "Forensic Sample A";
                1: get_forensic_name = "Forensic Sample B";
                2: get_forensic_name = "Forensic Sample C";
                3: get_forensic_name = "Forensic Sample D";
                default: get_forensic_name = "UNKNOWN";
            endcase
        end
    endfunction
    
    quantum_dna_encoder #(L) encoder (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .dna_in(dna_in),
        .valid_out(valid_out),
        .dna_bin(encoded_query),
        .superposition_state(superposition_state)
    );
    
    quantum_dna_analyzer #(
        .L(L), 
        .P_MED(P_med),
        .P_FOR(P_for)
    ) analyzer (
        .query(encoded_query),
        .query_superposition(superposition_state),
        .mode(mode),
        .distances(distances_flat),
        .fidelities(fidelities_flat),
        .best_distance(best_distance),
        .best_fidelity(best_fidelity),
        .best_index(best_index),
        .detected(detected)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // Unpack flat wires into arrays for display using shift and mask
    always @(*) begin
        for(i=0; i<P_med; i=i+1) begin
            dist_unpacked[i] = (distances_flat >> (8*i)) & 8'hFF;
            fidel_unpacked[i] = (fidelities_flat >> (16*i)) & 16'hFFFF;
        end
    end
    
    // ========================================
    // MAIN TEST - MODIFY INPUT HERE
    // ========================================
    initial begin
        rst = 1; #10; rst = 0; #10;
        $display("\n+=============================================================+");
        $display("|     QUANTUM DNA SEQUENCE MATCHER - FULL SCAN MODE         |");
        $display("|     Compare your DNA against ALL diseases/samples         |");
        $display("+=============================================================+\n");
        
        // ========================================
        // TEST 1: MEDICAL SCAN
        // ========================================
        dna_in = "ATGCTGTC";  // <- MODIFY THIS
        mode = 2'b00;
        valid_in = 1; #10; valid_in = 0; #10;
        
        $display("===============================================================");
        $display("  MODE 0: MEDICAL DIAGNOSTICS - FULL DATABASE SCAN");
        $display("===============================================================");
        $display("Input DNA Sequence:  %s", dna_in);
        $display("Encoded Binary:      %b", encoded_query);
        $display("Quantum State:       %b", superposition_state);
        $display("---------------------------------------------------------------\n");
        
        $display("Scanning %0d Disease Markers...\n", P_med);
        $display("%-4s %-30s %-10s %-12s %-6s", "Rank", "Disease", "Distance", "Fidelity", "Match?");
        $display("-----------------------------------------------------------------------");
        
        for(i=0; i<P_med; i=i+1) begin
            $display("[%2d] %-30s %8d %12d    %s",
                     i,
                     get_disease_name(i),
                     dist_unpacked[i],
                     fidel_unpacked[i],
                     (dist_unpacked[i] <= 2 && fidel_unpacked[i] >= 512) ? "* YES" : "x No");
        end
        
        $display("-----------------------------------------------------------------------");
        $display("\n>> BEST MATCH:");
        $display("   Disease:          %s", get_disease_name(best_index));
        $display("   Hamming Distance: %0d bases different", best_distance);
        $display("   Quantum Fidelity: %0d (max: 2048)", best_fidelity);
        $display("   Match Quality:    %s", detected ? "DETECTED *" : "NOT DETECTED x");
        $display("   Confidence:       %0d%%", (best_fidelity * 100) / 2048);
        $display("===============================================================\n\n");

        #50;

        // ========================================
        // TEST 2: FORENSIC SCAN
        // ========================================
        dna_in = "CAGTACAT";  // <- MODIFY THIS
        mode = 2'b01;
        valid_in = 1; #10; valid_in = 0; #10;
        
        $display("===============================================================");
        $display("  MODE 1: FORENSIC IDENTIFICATION - FULL DATABASE SCAN");
        $display("===============================================================");
        $display("Input DNA Sequence:  %s", dna_in);
        $display("Encoded Binary:      %b", encoded_query);
        $display("Quantum State:       %b", superposition_state);
        $display("---------------------------------------------------------------\n");
        
        $display("Scanning %0d Forensic Samples...\n", P_for);
        $display("%-4s %-30s %-10s %-12s %-6s", "Rank", "Sample", "Distance", "Fidelity", "Match?");
        $display("-----------------------------------------------------------------------");
        
        for(i=0; i<P_for; i=i+1) begin
            $display("[%2d] %-30s %8d %12d    %s",
                     i,
                     get_forensic_name(i),
                     dist_unpacked[i],
                     fidel_unpacked[i],
                     (dist_unpacked[i] == 0 && fidel_unpacked[i] == L*256) ? "* EXACT" : "x No");
        end
        
        $display("-----------------------------------------------------------------------");
        $display("\n>> BEST MATCH:");
        $display("   Sample:           %s", get_forensic_name(best_index));
        $display("   Hamming Distance: %0d bases different", best_distance);
        $display("   Quantum Fidelity: %0d (max: %0d)", best_fidelity, L*256);
        $display("   Match Quality:    %s", detected ? "EXACT MATCH *" : "NO EXACT MATCH x");
        $display("   Accuracy:         %0d%%", (best_fidelity * 100) / (L*256));
        $display("===============================================================\n\n");
        
        // ========================================
        // ADDITIONAL TESTS
        // ========================================
        $display("\n+=============================================================+");
        $display("|                 ADDITIONAL TEST CASES                     |");
        $display("+=============================================================+\n");

        // Test 3: Unknown sequence (Medical)
        dna_in = "AAAAAAAA";
        mode = 2'b00;
        valid_in = 1; #10; valid_in = 0; #10;
        
        $display("Test 3: Unknown Medical Sequence");
        $display("Input: %s", dna_in);
        $display("Best Match: %s (Distance: %0d, Fidelity: %0d)",
                 get_disease_name(best_index), best_distance, best_fidelity);
        $display("Status: %s\n", detected ? "DETECTED" : "NOT DETECTED");

        // Test 4: Random forensic (Forensic)
        dna_in = "TTTTTTTT";
        mode = 2'b01;
        valid_in = 1; #10; valid_in = 0; #10;
        
        $display("Test 4: Unknown Forensic Sequence");
        $display("Input: %s", dna_in);
        $display("Best Match: %s (Distance: %0d, Fidelity: %0d)",
                 get_forensic_name(best_index), best_distance, best_fidelity);
        $display("Status: %s\n", detected ? "EXACT MATCH" : "NO MATCH");

        // Test 5: Exact match test (Medical - TP53)
        dna_in = "AGGCTCCT";  // This should match TP53 exactly
        mode = 2'b00;
        valid_in = 1; #10; valid_in = 0; #10;
        
        $display("Test 5: Testing Exact Match (TP53)");
        $display("Input: %s", dna_in);
        $display("Encoded: %b", encoded_query);
        $display("TP53 DB: 0010100111010111");
        $display("Best Match: %s (Distance: %0d, Fidelity: %0d)",
                 get_disease_name(best_index), best_distance, best_fidelity);
        $display("Status: %s", detected ? "DETECTED *" : "NOT DETECTED x");
        if(best_distance == 0 && !detected)
            $display("*** WARNING: Perfect match but not detected! Check threshold. ***");
        $display("");

        $display("\n* All Scans Complete!");
        $display("===============================================================\n");
        
        $finish;
    end
endmodule