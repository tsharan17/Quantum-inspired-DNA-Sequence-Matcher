# Complete Code Explanation for Beginners

## Table of Contents

1. [Introduction](#introduction)
2. [Module 1: Quantum DNA Encoder](#module-1-quantum-dna-encoder)
3. [Module 2: Quantum Amplitude Calculator](#module-2-quantum-amplitude-calculator)
4. [Module 3: Quantum DNA Analyzer](#module-3-quantum-dna-analyzer)
5. [Module 4: Testbench](#module-4-testbench)
6. [Glossary](#glossary)

---

## Introduction

This document explains **every single line** of the Quantum DNA Sequence Matcher code in beginner-friendly language. If you're new to Verilog or DNA sequence matching, this guide will help you understand how the system works.

### What You'll Learn

- How DNA sequences are encoded into binary
- How quantum-inspired superposition states work
- How DNA sequences are compared
- How the system finds the best match
- How to read and understand Verilog code

### Prerequisites

- Basic understanding of binary numbers (0s and 1s)
- Basic understanding of DNA (A, C, G, T bases)
- Willingness to learn Verilog concepts

---

## Module 1: Quantum DNA Encoder

**Purpose**: Converts DNA sequences from text (like "ACGT") into binary numbers that computers can process.

### Lines 1-9: Header Comments

```verilog
// ========================
// Quantum DNA Encoder with Superposition - UPDATED
// VERILOG-2001 COMPLIANT
// ========================
```

**Explanation**: These are comments (notes for humans). The `//` means "ignore everything after this on this line." These lines tell us:
- What this module does: Encodes DNA with quantum-inspired features
- It follows Verilog-2001 standard (a specific version of the Verilog language)

### Line 11: Module Declaration

```verilog
module quantum_dna_encoder #(parameter L = 8)(
```

**Explanation**: 
- `module` = This is the start of a Verilog module (like a function or class)
- `quantum_dna_encoder` = The name of this module
- `#(parameter L = 8)` = A parameter (like a variable) that can be changed. `L = 8` means the default DNA sequence length is 8 bases
- `(` = Start of the input/output list

**Beginner Tip**: Think of a module like a black box with inputs and outputs. You put DNA in, get binary out.

### Lines 12-18: Inputs and Outputs

```verilog
    input clk,
    input rst,
    input valid_in,
    input [8*L-1:0] dna_in,
    output reg valid_out,
    output reg [2*L-1:0] dna_bin,
    output reg [2*L-1:0] superposition_state
);
```

**Explanation**:

- `input clk` = Clock signal (like a heartbeat for the circuit)
- `input rst` = Reset signal (starts everything at zero)
- `input valid_in` = A flag saying "I have valid data to process"
- `input [8*L-1:0] dna_in` = The DNA input. `[8*L-1:0]` means it's a bus (collection of wires) that's `8*L` bits wide. Since L=8, that's 64 bits (8 bases × 8 bits per ASCII character)
- `output reg valid_out` = A flag saying "I have valid output data"
- `output reg [2*L-1:0] dna_bin` = Binary-encoded DNA output. `2*L` = 16 bits (8 bases × 2 bits per base)
- `output reg [2*L-1:0] superposition_state` = The complement (mirror) DNA sequence

**Beginner Tip**: `reg` means "register" - it can store a value. `wire` would be just a connection.

### Lines 21-32: Internal Variables

```verilog
    integer i;
    reg [7:0] base_ascii;
    reg [1:0] base_code;

    reg valid_out_next;
    reg [2*L-1:0] dna_bin_next;
    reg [2*L-1:0] superposition_state_next;

    reg [2*L-1:0] dna_bin_acc;
    reg [2*L-1:0] super_acc;

    integer pos; // 0..L-1, where pos= L-1 is MSB pair
```

**Explanation**:

- `integer i` = A loop counter (for counting 0, 1, 2, 3...)
- `reg [7:0] base_ascii` = Stores one ASCII character (8 bits). ASCII is how computers represent letters (A = 65 = 0x41)
- `reg [1:0] base_code` = Stores the 2-bit code for a DNA base (A=00, C=01, G=10, T=11)
- `reg valid_out_next` = Temporary storage for the next output value
- `reg [2*L-1:0] dna_bin_next` = Temporary storage for the next binary DNA
- `reg [2*L-1:0] superposition_state_next` = Temporary storage for the next complement state
- `reg [2*L-1:0] dna_bin_acc` = Accumulator (temporary storage) for building the binary DNA
- `reg [2*L-1:0] super_acc` = Accumulator for building the complement DNA
- `integer pos` = Position in the sequence (0 to L-1). MSB = Most Significant Bit (leftmost)

**Beginner Tip**: The `_next` variables are used in a two-stage process: calculate first, then update on clock edge.

### Lines 34-37: Combinational Logic Start

```verilog
    always @(*) begin
        dna_bin_next = dna_bin;
        superposition_state_next = superposition_state;
        valid_out_next = 1'b0;
```

**Explanation**:

- `always @(*)` = "Always execute this block whenever ANY input changes" (combinational logic - no clock needed)
- `dna_bin_next = dna_bin` = Default: keep the current value
- `superposition_state_next = superposition_state` = Default: keep the current value
- `valid_out_next = 1'b0` = Default: output is not valid. `1'b0` means "1 bit, binary, value 0"

**Beginner Tip**: `always @(*)` creates combinational logic - it runs instantly when inputs change, like a calculator.

### Lines 39-41: Check if Input is Valid

```verilog
        if (valid_in) begin
            dna_bin_acc = {2*L{1'b0}};
            super_acc   = {2*L{1'b0}};
```

**Explanation**:

- `if (valid_in)` = "If the input is valid (ready to process)..."
- `dna_bin_acc = {2*L{1'b0}}` = Initialize accumulator to all zeros. `{2*L{1'b0}}` means "repeat `1'b0` (a single zero bit) `2*L` times" = 16 zeros
- `super_acc = {2*L{1'b0}}` = Initialize complement accumulator to all zeros

**Beginner Tip**: `{N{value}}` is Verilog's way of repeating a value N times. `{4{1'b1}}` = `1111`.

### Lines 45-53: Loop Through Each DNA Base

```verilog
            for (i = 0; i < L; i = i + 1) begin
                base_ascii = dna_in[8*(L-1-i) +: 8];
                case (base_ascii)
                    8'h41: base_code = 2'b00; // 'A'
                    8'h43: base_code = 2'b01; // 'C'
                    8'h47: base_code = 2'b10; // 'G'
                    8'h54: base_code = 2'b11; // 'T'
                    default: base_code = 2'b00; // default 'A'
                endcase
```

**Explanation**:

- `for (i = 0; i < L; i = i + 1)` = Loop from 0 to L-1 (0 to 7 for L=8)
- `base_ascii = dna_in[8*(L-1-i) +: 8]` = Extract 8 bits starting at position `8*(L-1-i)`. The `+: 8` means "take 8 bits starting here, going up"
  - When i=0: position = 8*(8-1-0) = 56, so bits [63:56] (first character)
  - When i=1: position = 8*(8-1-1) = 48, so bits [55:48] (second character)
  - This reads MSB-first (leftmost character first)
- `case (base_ascii)` = "Check the value of base_ascii and do different things"
- `8'h41` = Hexadecimal 41 = 65 decimal = ASCII 'A'
- `8'h43` = Hexadecimal 43 = 67 decimal = ASCII 'C'
- `8'h47` = Hexadecimal 47 = 71 decimal = ASCII 'G'
- `8'h54` = Hexadecimal 54 = 84 decimal = ASCII 'T'
- `2'b00`, `2'b01`, `2'b10`, `2'b11` = 2-bit binary codes: 00, 01, 10, 11
- `default` = If it's not A, C, G, or T, treat it as 'A'

**Beginner Tip**: The `+: 8` syntax is Verilog's "part select" - it takes a range of bits.

### Lines 55-58: Calculate Position and Encode Base

```verilog
                pos = L - 1 - i;

                // Place encoded base at 2*pos
                dna_bin_acc = (dna_bin_acc & ~(2'b11 << (2*pos))) | (base_code << (2*pos));
```

**Explanation**:

- `pos = L - 1 - i` = Calculate position. For i=0, pos=7 (MSB position). For i=7, pos=0 (LSB position)
- `dna_bin_acc = (dna_bin_acc & ~(2'b11 << (2*pos))) | (base_code << (2*pos))` = This is a bit manipulation trick:
  1. `2'b11 << (2*pos)` = Create a mask: shift `11` (binary) left by `2*pos` positions
  2. `~(2'b11 << (2*pos))` = Invert the mask (NOT operation) - creates zeros where we want to clear
  3. `dna_bin_acc & ~(...)` = Clear the 2 bits at position `pos` (AND with inverted mask)
  4. `base_code << (2*pos)` = Shift the new base code to the correct position
  5. `|` = OR operation - insert the new base code into the cleared position

**Example**: If pos=3, we want to place base_code at bits [7:6]:
- Mask: `2'b11 << 6` = `11000000` (in binary)
- Inverted: `00111111`
- Clear: `dna_bin_acc & 00111111` = clears bits [7:6]
- Insert: `base_code << 6` = shifts base_code to position [7:6]
- Combine: cleared bits OR shifted base_code

**Beginner Tip**: This is like erasing 2 bits and writing new ones in their place.

### Lines 60-61: Generate Complement (Superposition State)

```verilog
                // Watson-Crick complement (XOR 2'b11) at same position
                super_acc   = (super_acc   & ~(2'b11 << (2*pos))) | ((base_code ^ 2'b11) << (2*pos));
```

**Explanation**:

- `base_code ^ 2'b11` = XOR operation. XOR with `11` (binary) flips both bits:
  - `00 ^ 11 = 11` (A → T)
  - `01 ^ 11 = 10` (C → G)
  - `10 ^ 11 = 01` (G → C)
  - `11 ^ 11 = 00` (T → A)
- This creates the Watson-Crick complement (A pairs with T, C pairs with G)
- The rest is the same bit manipulation as above

**Beginner Tip**: XOR with `11` flips both bits, which gives us the complement base.

### Lines 64-66: Update Output Values

```verilog
            dna_bin_next = dna_bin_acc;
            superposition_state_next = super_acc;
            valid_out_next = 1'b1;
```

**Explanation**:

- Copy the accumulated values to the "next" registers
- Set `valid_out_next = 1'b1` to indicate output is ready

### Lines 70-79: Clocked Logic (Sequential)

```verilog
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dna_bin <= {2*L{1'b0}};
            superposition_state <= {2*L{1'b0}};
            valid_out <= 1'b0;
        end else begin
            dna_bin <= dna_bin_next;
            superposition_state <= superposition_state_next;
            valid_out <= valid_out_next;
        end
    end
```

**Explanation**:

- `always @(posedge clk or posedge rst)` = Execute on rising edge of clock OR reset
- `if (rst)` = If reset is high, clear everything to zero
- `else` = Otherwise, update outputs with the "next" values
- `<=` = Non-blocking assignment (used in clocked logic)

**Beginner Tip**: This creates a flip-flop - values only update on clock edges, making the circuit synchronous.

---

## Module 2: Quantum Amplitude Calculator

**Purpose**: Calculates how similar two DNA sequences are (fidelity score).

### Lines 91-95: Module Declaration

```verilog
module quantum_amplitude_calc #(parameter L=8)(
    input [2*L-1:0] state1,
    input [2*L-1:0] state2,
    output reg [15:0] amplitude
);
```

**Explanation**:
- Takes two DNA sequences (state1 and state2) as inputs
- Outputs an amplitude (similarity score) from 0 to 2048

### Lines 96-99: Internal Variables

```verilog
    integer j;
    reg [1:0] b1, b2;
    reg [15:0] overlap;
    reg [1:0] xor_result;
```

**Explanation**:
- `j` = Loop counter
- `b1, b2` = Individual bases from state1 and state2 (2 bits each)
- `overlap` = Accumulated similarity score
- `xor_result` = Result of XOR operation (shows how different bases are)

### Lines 101-102: Initialize

```verilog
    always @(*) begin
        overlap = 16'd0;
```

**Explanation**:
- Combinational logic (runs instantly)
- Start with zero similarity

### Lines 103-106: Loop Through Each Base Position

```verilog
        for (j = 0; j < L; j = j + 1) begin
            b1 = (state1 >> (2*j)) & 2'b11;
            b2 = (state2 >> (2*j)) & 2'b11;
            xor_result = b1 ^ b2;
```

**Explanation**:
- `for (j = 0; j < L; j = j + 1)` = Loop through each base position (0 to 7)
- `state1 >> (2*j)` = Right-shift state1 by `2*j` bits to get the j-th base to the rightmost position
- `& 2'b11` = Mask to keep only the rightmost 2 bits (the base code)
- `xor_result = b1 ^ b2` = XOR shows differences:
  - `00` = no difference (same base)
  - `01` or `10` = 1 bit different (partial match)
  - `11` = 2 bits different (completely different)

**Example**: If state1 = `00101100` and j=1:
- `state1 >> 2` = `00001011`
- `& 2'b11` = `11` (keeps only rightmost 2 bits)
- So b1 = `11` (base T)

### Lines 108-113: Calculate Similarity Score

```verilog
            if (b1 == b2)
                overlap = overlap + 16'd256; // Perfect match
            else if (xor_result == 2'b01 || xor_result == 2'b10)
                overlap = overlap + 16'd128; // Partial match (1 bit different)
            else
                overlap = overlap + 16'd0;   // No match (2 bits different)
```

**Explanation**:
- `if (b1 == b2)` = If bases are identical, add 256 points (perfect match)
- `else if (xor_result == 2'b01 || xor_result == 2'b10)` = If only 1 bit is different, add 128 points (partial match)
- `else` = If 2 bits are different, add 0 points (no match)
- `16'd256` = 16-bit decimal value 256

**Scoring System**:
- Perfect match: 256 points
- Partial match: 128 points
- No match: 0 points
- Maximum score (8 perfect matches): 8 × 256 = 2048

### Line 115: Output Result

```verilog
        amplitude = overlap;
```

**Explanation**: Output the final similarity score.

---

## Module 3: Quantum DNA Analyzer

**Purpose**: Compares a query DNA sequence against a database and finds the best match.

### Lines 126-142: Module Declaration

```verilog
module quantum_dna_analyzer #(
    parameter L=8,
    parameter P_MED=20,
    parameter P_FOR=4
)(
    input [2*L-1:0] query,
    input [2*L-1:0] query_superposition,
    input [1:0] mode,
    output reg [P_MED*8-1:0] distances,
    output reg [P_MED*16-1:0] fidelities,
    output reg [7:0] best_distance,
    output reg [15:0] best_fidelity,
    output reg [4:0] best_index,
    output reg detected
);
```

**Explanation**:
- `L=8` = Sequence length (8 bases)
- `P_MED=20` = 20 medical markers in database
- `P_FOR=4` = 4 forensic samples in database
- `query` = The DNA sequence to search for
- `query_superposition` = The complement of the query
- `mode` = Operation mode: `00` = Medical, `01` = Forensic
- `distances` = Flat bus containing all Hamming distances
- `fidelities` = Flat bus containing all fidelity scores
- `best_distance` = Distance of best match
- `best_fidelity` = Fidelity of best match
- `best_index` = Index of best match in database
- `detected` = Flag indicating if a match was found

### Lines 145-157: Internal Variables

```verilog
    integer i, j;
    reg [2*L-1:0] quantum_medical_db [0:P_MED-1];
    reg [2*L-1:0] quantum_forensic_db [0:P_FOR-1];
    reg [1:0] q_base, db_base;
    wire [P_MED*16-1:0] amplitude_bus;
    reg [7:0] distances_internal [0:P_MED-1];
    reg [15:0] fidelities_internal [0:P_MED-1];
```

**Explanation**:
- `i, j` = Loop counters
- `quantum_medical_db` = Array of 20 medical DNA sequences
- `quantum_forensic_db` = Array of 4 forensic DNA sequences
- `q_base, db_base` = Individual bases from query and database
- `amplitude_bus` = Wire bus connecting all amplitude calculators
- `distances_internal` = Internal array for distances
- `fidelities_internal` = Internal array for fidelities

### Lines 160-181: Initialize Medical Database

```verilog
    initial begin
        quantum_medical_db[0]  = 16'b00_10_10_01_11_01_01_11; // TP53
        quantum_medical_db[1]  = 16'b00_11_10_10_01_01_01_11; // BRCA1
        // ... continues for all 20 markers
    end
```

**Explanation**:
- `initial begin` = Execute once at simulation start
- `16'b00_10_10_01_11_01_01_11` = 16-bit binary value
  - `00` = A (first base)
  - `10` = G (second base)
  - `10` = G (third base)
  - `01` = C (fourth base)
  - `11` = T (fifth base)
  - `01` = C (sixth base)
  - `01` = C (seventh base)
  - `11` = T (eighth base)
- Each entry represents a disease marker's DNA sequence

### Lines 191-200: Generate Parallel Amplitude Calculators

```verilog
    genvar g;
    generate
        for (g = 0; g < P_MED; g = g + 1) begin : amp_calc_gen
            quantum_amplitude_calc #(L) qac (
                .state1(query),
                .state2(quantum_medical_db[g]),
                .amplitude(amplitude_bus[16*g +: 16])
            );
        end
    endgenerate
```

**Explanation**:
- `genvar g` = Generate variable (for generate loops)
- `generate ... endgenerate` = Create hardware at compile time
- Creates 20 instances of `quantum_amplitude_calc` in parallel
- Each compares query against one database entry
- `amplitude_bus[16*g +: 16]` = Connect each calculator's output to a 16-bit slice of the bus

**Beginner Tip**: This creates 20 calculators that all work simultaneously - that's why it's so fast!

### Lines 202-207: Initialize Defaults

```verilog
    always @(*) begin
        best_distance = 8'hFF;
        best_fidelity = 16'd0;
        best_index    = 5'd0;
        detected      = 1'b0;
```

**Explanation**:
- `8'hFF` = 255 (maximum 8-bit value, meaning "worst possible")
- `16'd0` = 0 (minimum fidelity)
- `5'd0` = Index 0
- `1'b0` = Not detected

### Lines 210-213: Clear Internal Arrays

```verilog
        for (i = 0; i < P_MED; i = i + 1) begin
            distances_internal[i]  = 8'd0;
            fidelities_internal[i] = 16'd0;
        end
```

**Explanation**: Initialize all distance and fidelity values to zero.

### Lines 215-239: Medical Mode Processing

```verilog
        if (mode == 2'b00) begin
            // MEDICAL MODE
            for (i = 0; i < P_MED; i = i + 1) begin
                distances_internal[i] = 8'd0;

                for (j = 0; j < L; j = j + 1) begin
                    q_base  = (query >> (2*j)) & 2'b11;
                    db_base = (quantum_medical_db[i] >> (2*j)) & 2'b11;
                    if (q_base != db_base)
                        distances_internal[i] = distances_internal[i] + 8'd1;
                end

                fidelities_internal[i] = (amplitude_bus >> (16*i)) & 16'hFFFF;

                if ((distances_internal[i] < best_distance) ||
                    ((distances_internal[i] == best_distance) && (fidelities_internal[i] > best_fidelity))) begin
                    best_distance = distances_internal[i];
                    best_fidelity = fidelities_internal[i];
                    best_index    = i[4:0];
                end
            end

            detected = (best_distance <= 8'd2) && (best_fidelity >= 16'd512);
```

**Explanation**:

1. **Outer Loop** (i): Check each of the 20 medical markers
2. **Inner Loop** (j): Check each base position
   - Extract base from query and database
   - If different, increment distance (Hamming distance)
3. **Get Fidelity**: Extract pre-calculated fidelity from amplitude_bus
4. **Find Best Match**: Update best match if:
   - Distance is smaller, OR
   - Distance is equal but fidelity is higher
5. **Detection**: Match is detected if:
   - Distance ≤ 2 (allows up to 2 mutations)
   - Fidelity ≥ 512 (≥25% similarity)

### Lines 241-270: Forensic Mode Processing

```verilog
        end else if (mode == 2'b01) begin
            // FORENSIC MODE
            for (i = 0; i < P_FOR; i = i + 1) begin
                distances_internal[i]  = 8'd0;
                fidelities_internal[i] = 16'd0;

                for (j = 0; j < L; j = j + 1) begin
                    q_base  = (query >> (2*j)) & 2'b11;
                    db_base = (quantum_forensic_db[i] >> (2*j)) & 2'b11;

                    if (q_base != db_base)
                        distances_internal[i] = distances_internal[i] + 8'd1;
                    else
                        fidelities_internal[i] = fidelities_internal[i] + 16'd256;
                end

                if (distances_internal[i] < best_distance) begin
                    best_distance = distances_internal[i];
                    best_fidelity = fidelities_internal[i];
                    best_index    = i[4:0];
                end
            end

            for (i = P_FOR; i < P_MED; i = i + 1) begin
                distances_internal[i]  = 8'hFF;
                fidelities_internal[i] = 16'd0;
            end

            detected = (best_distance == 8'd0) && (best_fidelity == (L*16'd256));
```

**Explanation**:

1. **Loop Through Forensic Samples**: Check 4 forensic samples
2. **Calculate Distance and Fidelity**: 
   - Count mismatches (distance)
   - Count matches (fidelity: +256 per match)
3. **Find Best Match**: Update if distance is smaller
4. **Mark Unused Entries**: Set unused array positions to invalid values
5. **Detection**: Exact match required:
   - Distance = 0 (no differences)
   - Fidelity = 2048 (8 perfect matches × 256)

### Lines 273-279: Flatten Outputs

```verilog
        distances  = {P_MED{8'h00}};
        fidelities = {P_MED{16'h0000}};
        for (i = 0; i < P_MED; i = i + 1) begin
            distances  = (distances  & ~(8'hFF      << (8*i)))   | (distances_internal[i]  << (8*i));
            fidelities = (fidelities & ~(16'hFFFF   << (16*i)))  | (fidelities_internal[i] << (16*i));
        end
```

**Explanation**:
- Convert internal arrays to flat buses (Verilog-2001 requirement)
- Pack each distance (8 bits) and fidelity (16 bits) into a single bus
- Similar bit manipulation as in the encoder

---

## Module 4: Testbench

**Purpose**: Tests the system with example DNA sequences.

### Lines 290-301: Testbench Setup

```verilog
`timescale 1ns/1ps
module quantum_dna_tb;
    parameter L     = 8;
    parameter P_med = 20;
    parameter P_for = 4;

    reg clk, rst, valid_in;
    reg [8*L-1:0] dna_in;
    wire valid_out;
    wire [2*L-1:0] encoded_query;
    wire [2*L-1:0] superposition_state;
    reg [1:0] mode;
```

**Explanation**:
- `` `timescale 1ns/1ps` `` = Time unit is 1 nanosecond, precision is 1 picosecond
- Testbench instantiates the encoder and analyzer modules
- Creates signals to connect them

### Lines 320-347: Disease Name Lookup Function

```verilog
    function [255:0] get_disease_name;
        input [4:0] index;
        begin
            case (index)
                0:  get_disease_name = "TP53 (Cancer suppressor)";
                1:  get_disease_name = "BRCA1 (Breast cancer)";
                // ... more cases
            endcase
        end
    endfunction
```

**Explanation**:
- Function that converts index number to disease name string
- Used for displaying results in a human-readable format

### Lines 362-386: Module Instantiation

```verilog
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
```

**Explanation**:
- Creates instances of encoder and analyzer modules
- Connects signals between them
- `.signal_name(wire_name)` = Named port connection

### Lines 388-389: Clock Generation

```verilog
    initial clk = 1'b0;
    always #5 clk = ~clk;
```

**Explanation**:
- Start clock at 0
- Toggle clock every 5 time units (5ns)
- Creates a 100MHz clock (period = 10ns)

### Lines 402-444: Medical Mode Test

```verilog
    initial begin
        rst = 1; #10; rst = 0; #10;
        // ... setup code ...
        dna_in = "CATGATCG";
        mode = 2'b00;
        valid_in = 1; #10; valid_in = 0; #10;
        // ... display results ...
    end
```

**Explanation**:
- `rst = 1; #10;` = Set reset high, wait 10ns
- `rst = 0; #10;` = Set reset low, wait 10ns
- `dna_in = "CATGATCG"` = Input DNA sequence
- `mode = 2'b00` = Medical mode
- `valid_in = 1; #10;` = Enable processing, wait 10ns
- `$display(...)` = Print messages to console

### Lines 451-483: Forensic Mode Test

Similar structure but with `mode = 2'b01` (forensic mode).

---

## Glossary

### Verilog Terms

- **Module**: A building block of hardware (like a function)
- **Parameter**: A configurable value (like a constant)
- **Reg**: A register (can store a value)
- **Wire**: A connection (cannot store, just passes signals)
- **Always Block**: Code that executes under certain conditions
- **Combinational Logic**: Logic without clock (instant execution)
- **Sequential Logic**: Logic with clock (updates on clock edge)
- **Bit Manipulation**: Operations on individual bits
- **Bus**: A collection of wires (like an array of bits)

### DNA Terms

- **Base**: A single DNA letter (A, C, G, or T)
- **Sequence**: A string of bases (like "ACGT")
- **Complement**: The matching pair (A↔T, C↔G)
- **Hamming Distance**: Number of positions where sequences differ
- **Fidelity**: Measure of similarity between sequences

### Binary Terms

- **Bit**: Single binary digit (0 or 1)
- **Binary**: Base-2 number system
- **Hexadecimal**: Base-16 number system (0-9, A-F)
- **MSB**: Most Significant Bit (leftmost)
- **LSB**: Least Significant Bit (rightmost)
- **XOR**: Exclusive OR (1 if different, 0 if same)
- **AND**: Both must be 1 to get 1
- **OR**: Either can be 1 to get 1
- **NOT**: Invert (0 becomes 1, 1 becomes 0)

---

## Summary

This code implements a complete DNA sequence matching system:

1. **Encoder**: Converts text DNA to binary and generates complement
2. **Amplitude Calculator**: Calculates similarity between two sequences
3. **Analyzer**: Compares query against database and finds best match
4. **Testbench**: Tests the system with example sequences

The system uses:
- **Hardware acceleration** for speed
- **Parallel processing** for efficiency
- **Quantum-inspired concepts** for accuracy
- **Dual-mode operation** for versatility

All code is explained line-by-line to help beginners understand how it works!

