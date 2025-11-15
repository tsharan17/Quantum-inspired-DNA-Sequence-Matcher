# Truth Tables for Quantum DNA Sequence Matcher

This document contains comprehensive truth tables for all modules in the Quantum DNA Sequence Matcher Vivado project.

---

## Table of Contents
1. [DNA Encoder Truth Table](#1-dna-encoder-truth-table)
2. [Base Encoding Table](#2-base-encoding-table)
3. [Watson-Crick Complement Table](#3-watson-crick-complement-table)
4. [Quantum Amplitude Calculator Truth Table](#4-quantum-amplitude-calculator-truth-table)
5. [Single Base Pair Comparison](#5-single-base-pair-comparison)
6. [DNA Analyzer Examples](#6-dna-analyzer-examples)
7. [Medical Database Encoding](#7-medical-database-encoding)
8. [Forensic Database Encoding](#8-forensic-database-encoding)

---

## 1. DNA Encoder Truth Table

### Module: `quantum_dna_encoder`

**Input/Output Mapping for Single Character (L=1):**

| Input ASCII (hex) | Input ASCII (char) | valid_in | rst | Output Binary (2-bit) | Superposition (2-bit) | valid_out |
|-------------------|-------------------|----------|-----|----------------------|----------------------|-----------|
| 0x41              | 'A'               | 0        | X   | 00 (prev)            | 00 (prev)            | 0         |
| 0x41              | 'A'               | 1        | 0   | 00                   | 11                   | 1         |
| 0x43              | 'C'               | 1        | 0   | 01                   | 10                   | 1         |
| 0x47              | 'G'               | 1        | 0   | 10                   | 01                   | 1         |
| 0x54              | 'T'               | 1        | 0   | 11                   | 00                   | 1         |
| X                 | Invalid           | 1        | 0   | 00 (default)         | 11                   | 1         |
| X                 | X                 | X        | 1   | 00                   | 00                   | 0         |

**Note:** For L=8, the encoder processes 8 characters MSB-first.

---

## 2. Base Encoding Table

### ASCII to Binary DNA Base Encoding

| DNA Base | ASCII Hex | ASCII Binary | Binary Code (2-bit) | Description |
|----------|-----------|--------------|---------------------|-------------|
| A        | 0x41      | 01000001     | 00                  | Adenine     |
| C        | 0x43      | 01000011     | 01                  | Cytosine    |
| G        | 0x47      | 01000111     | 10                  | Guanine     |
| T        | 0x54      | 01010100     | 11                  | Thymine     |
| Default  | Other     | N/A          | 00                  | Defaults to A |

---

## 3. Watson-Crick Complement Table

### Base Complement Mapping (Superposition State)

| Original Base | Binary Code | Complement Base | Complement Binary | XOR Operation |
|---------------|-------------|-----------------|-------------------|---------------|
| A (00)        | 00          | T (11)          | 11                | 00 ⊕ 11 = 11  |
| C (01)        | 01          | G (10)          | 10                | 01 ⊕ 11 = 10  |
| G (10)        | 10          | C (01)          | 01                | 10 ⊕ 11 = 01  |
| T (11)        | 11          | A (00)          | 00                | 11 ⊕ 11 = 00  |

**Formula:** `superposition = base_code XOR 2'b11`

---

## 4. Quantum Amplitude Calculator Truth Table

### Module: `quantum_amplitude_calc`

**Single Base Pair Comparison (for one position j):**

| state1[j] | state2[j] | b1 | b2 | XOR Result | Match Type | Overlap Contribution | Notes |
|-----------|-----------|----|----|------------|------------|---------------------|-------|
| 00 (A)    | 00 (A)    | 00 | 00 | 00         | Perfect    | +256                | Identical bases |
| 00 (A)    | 01 (C)    | 00 | 01 | 01         | Partial    | +128                | 1 bit different |
| 00 (A)    | 10 (G)    | 00 | 10 | 10         | Partial    | +128                | 1 bit different |
| 00 (A)    | 11 (T)    | 00 | 11 | 11         | No match   | +0                  | 2 bits different |
| 01 (C)    | 00 (A)    | 01 | 00 | 01         | Partial    | +128                | 1 bit different |
| 01 (C)    | 01 (C)    | 01 | 01 | 00         | Perfect    | +256                | Identical bases |
| 01 (C)    | 10 (G)    | 01 | 10 | 11         | No match   | +0                  | 2 bits different |
| 01 (C)    | 11 (T)    | 01 | 11 | 10         | Partial    | +128                | 1 bit different |
| 10 (G)    | 00 (A)    | 10 | 00 | 10         | Partial    | +128                | 1 bit different |
| 10 (G)    | 01 (C)    | 10 | 01 | 11         | No match   | +0                  | 2 bits different |
| 10 (G)    | 10 (G)    | 10 | 10 | 00         | Perfect    | +256                | Identical bases |
| 10 (G)    | 11 (T)    | 10 | 11 | 01         | Partial    | +128                | 1 bit different |
| 11 (T)    | 00 (A)    | 11 | 00 | 11         | No match   | +0                  | 2 bits different |
| 11 (T)    | 01 (C)    | 11 | 01 | 10         | Partial    | +128                | 1 bit different |
| 11 (T)    | 10 (G)    | 11 | 10 | 01         | Partial    | +128                | 1 bit different |
| 11 (T)    | 11 (T)    | 11 | 11 | 00         | Perfect    | +256                | Identical bases |

**Complete Sequence Example (L=8):**

| Query Sequence | Database Sequence | Position Matches | Perfect | Partial | No Match | Total Amplitude |
|----------------|-------------------|------------------|---------|---------|----------|-----------------|
| AAAA AAAA      | AAAA AAAA         | 8                | 8       | 0       | 0        | 2048 (8×256)    |
| AAAA AAAA      | AAAA AAAC         | 7                | 7       | 1       | 0        | 1920 (7×256+128)|
| AAAA AAAA      | AAAA AAAT         | 7                | 7       | 0       | 1        | 1792 (7×256)    |
| AAAA AAAA      | CCCC CCCC         | 0                | 0       | 0       | 8        | 0               |
| ACGT ACGT      | ACGT ACGT         | 8                | 8       | 0       | 0        | 2048            |
| ACGT ACGT      | ACGT ACGC         | 7                | 7       | 1       | 0        | 1920            |

---

## 5. Single Base Pair Comparison

### Detailed Bit-Level Analysis

| Base1 | Base2 | b1[1] | b1[0] | b2[1] | b2[0] | XOR[1] | XOR[0] | Hamming Distance | Overlap Score |
|-------|-------|-------|-------|-------|-------|--------|--------|------------------|---------------|
| A     | A     | 0     | 0     | 0     | 0     | 0      | 0      | 0                | 256           |
| A     | C     | 0     | 0     | 0     | 1     | 0      | 1      | 1                | 128           |
| A     | G     | 0     | 0     | 1     | 0     | 1      | 0      | 1                | 128           |
| A     | T     | 0     | 0     | 1     | 1     | 1      | 1      | 2                | 0             |
| C     | A     | 0     | 1     | 0     | 0     | 0      | 1      | 1                | 128           |
| C     | C     | 0     | 1     | 0     | 1     | 0      | 0      | 0                | 256           |
| C     | G     | 0     | 1     | 1     | 0     | 1      | 1      | 2                | 0             |
| C     | T     | 0     | 1     | 1     | 1     | 1      | 0      | 1                | 128           |
| G     | A     | 1     | 0     | 0     | 0     | 1      | 0      | 1                | 128           |
| G     | C     | 1     | 0     | 0     | 1     | 1      | 1      | 2                | 0             |
| G     | G     | 1     | 0     | 1     | 0     | 0      | 0      | 0                | 256           |
| G     | T     | 1     | 0     | 1     | 1     | 0      | 1      | 1                | 128           |
| T     | A     | 1     | 1     | 0     | 0     | 1      | 1      | 2                | 0             |
| T     | C     | 1     | 1     | 0     | 1     | 1      | 0      | 1                | 128           |
| T     | G     | 1     | 1     | 1     | 0     | 0      | 1      | 1                | 128           |
| T     | T     | 1     | 1     | 1     | 1     | 0      | 0      | 0                | 256           |

---

## 6. DNA Analyzer Examples

### Module: `quantum_dna_analyzer`

#### 6.1 Medical Mode (mode = 2'b00)

**Example 1: Query "CATGATCG" (Binary: 01_00_11_10_00_11_01_10)**

| Database Index | Disease Name | Database Binary | Hamming Distance | Fidelity | Detected? |
|----------------|--------------|-----------------|------------------|----------|-----------|
| 0              | TP53         | 00_10_10_01_11_01_01_11 | 6 | 512 | No (dist>2) |
| 1              | BRCA1        | 00_11_10_10_01_01_01_11 | 5 | 640 | No (dist>2) |
| 2              | BRCA2        | 00_11_10_11_01_10_01_11 | 5 | 640 | No (dist>2) |
| ...            | ...          | ... | ... | ... | ... |

**Detection Logic:**
- `detected = (best_distance <= 2) && (best_fidelity >= 512)`
- Allows up to 2 mutations
- Requires ≥25% fidelity (512/2048)

#### 6.2 Forensic Mode (mode = 2'b01)

**Example 2: Query "CAGTACAT" (Binary: 01_00_10_11_00_01_00_11)**

| Database Index | Sample Name | Database Binary | Hamming Distance | Fidelity | Detected? |
|----------------|-------------|-----------------|------------------|----------|-----------|
| 0              | SampleA     | 01_00_10_11_00_10_01_11 | 1 | 1792 | No (not exact) |
| 1              | SampleB     | 10_01_11_00_10_11_00_01 | 8 | 0 | No |
| 2              | SampleC     | 11_10_00_01_11_00_10_01 | 8 | 0 | No |
| 3              | SampleD     | 00_11_10_01_00_11_10_11 | 5 | 768 | No |

**Detection Logic:**
- `detected = (best_distance == 0) && (best_fidelity == 2048)`
- Requires exact match (0 mutations)
- Requires 100% fidelity (L×256 = 2048 for L=8)

---

## 7. Medical Database Encoding

### Complete Medical Database (P_MED = 20)

| Index | Disease Name | DNA Sequence (ASCII) | Binary Encoding (16-bit) | Notes |
|-------|--------------|---------------------|---------------------------|-------|
| 0     | TP53         | AGGCTCCT            | 00_10_10_01_11_01_01_11   | Cancer suppressor |
| 1     | BRCA1        | ATGCCTCT            | 00_11_10_10_01_01_01_11   | Breast cancer |
| 2     | BRCA2        | ATGCGTCT            | 00_11_10_11_01_10_01_11   | Breast cancer |
| 3     | HBB          | TGACTGCA            | 11_10_01_11_00_10_01_10   | Sickle cell |
| 4     | CFTR         | ACTGCTGC            | 00_01_11_01_10_00_10_11   | Cystic fibrosis |
| 5     | EGFR         | CTGACTGA            | 01_11_00_10_01_11_10_00   | Lung cancer |
| 6     | KRAS         | GATTCTGC            | 10_00_11_11_00_01_11_10   | Colorectal cancer |
| 7     | G6PD         | ATCTGCGA            | 00_11_01_10_10_01_11_00   | G6PD deficiency |
| 8     | APOE4        | CTGCGTCA            | 01_10_10_11_00_11_01_10   | Alzheimer's |
| 9     | MTHFR        | ATCTCTGA            | 00_11_01_01_10_11_00_10   | Cardiovascular |
| 10    | F5           | ACTGCTGA            | 00_01_11_01_10_01_11_00   | Thrombophilia |
| 11    | F2           | CTGACTGC            | 01_11_00_10_01_11_10_01   | Prothrombin |
| 12    | TNF          | TGACTGCT            | 11_00_10_01_11_01_00_11   | Inflammation |
| 13    | ACE          | GTCTGCTG            | 10_11_01_10_01_11_00_10   | Hypertension |
| 14    | ESR1         | CATTCTCA            | 01_00_11_10_00_11_01_10   | Osteoporosis |
| 15    | VHL          | ATGCGTGA            | 00_11_10_11_01_10_11_00   | Kidney cancer |
| 16    | RET          | TCTGCTGA            | 11_01_10_00_11_01_10_00   | Thyroid cancer |
| 17    | MLH1         | GTCTGTCG            | 10_11_01_11_10_01_10_11   | Lynch syndrome |
| 18    | SARS-CoV2    | ATGCGTGC            | 00_11_10_01_11_10_11_01   | COVID-19 |
| 19    | MYH7         | TGACTGCA            | 11_00_01_10_11_01_10_01   | Cardiomyopathy |

**Encoding Method:**
- Each character is encoded as 2 bits: A=00, C=01, G=10, T=11
- MSB-first: First character goes to MSB pair (bits [15:14])
- Format: `[pos7][pos6][pos5][pos4][pos3][pos2][pos1][pos0]`

---

## 8. Forensic Database Encoding

### Complete Forensic Database (P_FOR = 4)

| Index | Sample Name | DNA Sequence (ASCII) | Binary Encoding (16-bit) | Notes |
|-------|-------------|---------------------|---------------------------|-------|
| 0     | SampleA     | CAGTACAT            | 01_00_10_11_00_10_01_11   | Forensic Sample A |
| 1     | SampleB     | GCTCGATC            | 10_01_11_00_10_11_00_01   | Forensic Sample B |
| 2     | SampleC     | TGCATACG            | 11_10_00_01_11_00_10_01   | Forensic Sample C |
| 3     | SampleD     | ATGCATGC            | 00_11_10_01_00_11_10_11   | Forensic Sample D |

---

## 9. Complete System Truth Table

### End-to-End Example: "CATGATCG" in Medical Mode

| Stage | Signal | Value | Description |
|-------|--------|-------|-------------|
| Input | dna_in | "CATGATCG" | ASCII input (64 bits) |
| Input | valid_in | 1 | Valid input flag |
| Input | mode | 2'b00 | Medical mode |
| Encoder | encoded_query | 01_00_11_10_00_11_01_10 | Binary encoding |
| Encoder | superposition_state | 10_11_00_01_11_00_10_01 | Watson-Crick complement |
| Analyzer | best_distance | 2-8 | Hamming distance to best match |
| Analyzer | best_fidelity | 0-2048 | Quantum fidelity score |
| Analyzer | best_index | 0-19 | Index of best match |
| Analyzer | detected | 0 or 1 | Detection flag |

---

## 10. Control Signal Truth Table

### Module Control Signals

| Signal | Width | Values | Description |
|--------|-------|--------|-------------|
| clk | 1 | 0, 1 | Clock signal |
| rst | 1 | 0, 1 | Reset (active high) |
| valid_in | 1 | 0, 1 | Input valid flag |
| mode | 2 | 00, 01, 10, 11 | Mode selection (00=Medical, 01=Forensic) |
| valid_out | 1 | 0, 1 | Output valid flag |
| detected | 1 | 0, 1 | Match detected flag |

**Reset Behavior:**
- When `rst = 1`: All outputs reset to 0, `valid_out = 0`
- When `rst = 0`: Normal operation

**Valid Signal Behavior:**
- `valid_in = 1`: Process input, set `valid_out = 1` on next clock
- `valid_in = 0`: Hold previous outputs, `valid_out = 0`

---

## 11. Test Case Truth Table

### Testbench Test Cases

| Test # | Input DNA | Mode | Expected Best Match | Expected Distance | Expected Fidelity | Expected Detected |
|--------|-----------|------|---------------------|-------------------|-------------------|-------------------|
| 1      | "CATGATCG" | 00 (Medical) | Varies | ≤8 | 0-2048 | 0 or 1 |
| 2      | "CAGTACAT" | 01 (Forensic) | SampleA (if exact) | 0-8 | 0-2048 | 0 or 1 |
| 3      | "AAAAAAAA" | 00 (Medical) | Closest match | 0-8 | 0-2048 | 0 or 1 |
| 4      | "TTTTTTTT" | 01 (Forensic) | Closest match | 0-8 | 0-2048 | 0 or 1 |
| 5      | "AGGCTCCT" | 00 (Medical) | TP53 (exact) | 0 | 2048 | 1 |

---

## 12. Summary of Key Formulas

### Encoding Formulas
- **Base to Binary:** 
  - A → 00, C → 01, G → 10, T → 11
- **Superposition:** 
  - `superposition = base_code XOR 2'b11`
  - A(00) → T(11), C(01) → G(10), G(10) → C(01), T(11) → A(00)

### Amplitude Calculation
- **Perfect Match:** `overlap += 256` (when b1 == b2)
- **Partial Match:** `overlap += 128` (when XOR == 01 or 10, i.e., 1 bit different)
- **No Match:** `overlap += 0` (when XOR == 11, i.e., 2 bits different)

### Detection Thresholds
- **Medical Mode:** `detected = (distance ≤ 2) && (fidelity ≥ 512)`
- **Forensic Mode:** `detected = (distance == 0) && (fidelity == 2048)`

### Maximum Values (L=8)
- **Maximum Fidelity:** 2048 (8 positions × 256)
- **Maximum Distance:** 8 (all positions different)
- **Database Size:** 20 medical, 4 forensic

---

## Notes

1. **MSB-First Encoding:** The encoder processes characters from MSB to LSB, placing the first character at the MSB pair position.

2. **Bit Ordering:** For L=8, positions are numbered 0-7, where position 7 is MSB and position 0 is LSB.

3. **Default Behavior:** Invalid ASCII characters default to 'A' (00).

4. **Synchronous Operation:** All outputs are registered on the positive edge of the clock.

5. **Combinational Logic:** The amplitude calculator and analyzer use combinational logic for real-time calculations.

---

*Generated for Quantum DNA Sequence Matcher Vivado Project*
*Last Updated: Based on Verilog-2001 compliant code*

