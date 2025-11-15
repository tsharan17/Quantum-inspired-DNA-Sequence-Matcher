# Quick Reference Truth Table - Quantum DNA Matcher

## DNA Base Encoding (ASCII → Binary)

| Base | ASCII Hex | Binary Code | Complement |
|------|-----------|-------------|------------|
| **A** | 0x41 | **00** | T (11) |
| **C** | 0x43 | **01** | G (10) |
| **G** | 0x47 | **10** | C (01) |
| **T** | 0x54 | **11** | A (00) |

---

## Amplitude Calculation (Single Base Pair)

| Base1 | Base2 | XOR | Overlap | Match Type |
|-------|-------|-----|---------|------------|
| A (00) | A (00) | 00 | **+256** | Perfect |
| A (00) | C (01) | 01 | **+128** | Partial |
| A (00) | G (10) | 10 | **+128** | Partial |
| A (00) | T (11) | 11 | **+0** | None |
| C (01) | C (01) | 00 | **+256** | Perfect |
| C (01) | A (00) | 01 | **+128** | Partial |
| C (01) | G (10) | 11 | **+0** | None |
| C (01) | T (11) | 10 | **+128** | Partial |
| G (10) | G (10) | 00 | **+256** | Perfect |
| G (10) | A (00) | 10 | **+128** | Partial |
| G (10) | C (01) | 11 | **+0** | None |
| G (10) | T (11) | 01 | **+128** | Partial |
| T (11) | T (11) | 00 | **+256** | Perfect |
| T (11) | A (00) | 11 | **+0** | None |
| T (11) | C (01) | 10 | **+128** | Partial |
| T (11) | G (10) | 01 | **+128** | Partial |

**Rules:**
- Perfect match (b1 == b2): +256
- 1-bit difference (XOR = 01 or 10): +128
- 2-bit difference (XOR = 11): +0

---

## Detection Thresholds

| Mode | Distance Threshold | Fidelity Threshold | Formula |
|------|-------------------|-------------------|---------|
| **Medical** (00) | ≤ 2 mutations | ≥ 512 (25%) | `(dist ≤ 2) && (fid ≥ 512)` |
| **Forensic** (01) | = 0 (exact) | = 2048 (100%) | `(dist == 0) && (fid == 2048)` |

---

## Example Sequences (L=8)

| Sequence | Binary (16-bit) | Max Fidelity |
|----------|-----------------|--------------|
| AAAA AAAA | 00_00_00_00_00_00_00_00 | 2048 |
| ACGT ACGT | 00_01_10_11_00_01_10_11 | 2048 |
| CATGATCG | 01_00_11_10_00_11_01_10 | 2048 |

---

## Medical Database Quick Lookup

| Index | Disease | Binary (MSB→LSB) |
|-------|---------|------------------|
| 0 | TP53 | 00_10_10_01_11_01_01_11 |
| 1 | BRCA1 | 00_11_10_10_01_01_01_11 |
| 2 | BRCA2 | 00_11_10_11_01_10_01_11 |
| 3 | HBB | 11_10_01_11_00_10_01_10 |
| 4 | CFTR | 00_01_11_01_10_00_10_11 |
| 5 | EGFR | 01_11_00_10_01_11_10_00 |
| 6 | KRAS | 10_00_11_11_00_01_11_10 |
| 7 | G6PD | 00_11_01_10_10_01_11_00 |
| 8 | APOE4 | 01_10_10_11_00_11_01_10 |
| 9 | MTHFR | 00_11_01_01_10_11_00_10 |
| 10 | F5 | 00_01_11_01_10_01_11_00 |
| 11 | F2 | 01_11_00_10_01_11_10_01 |
| 12 | TNF | 11_00_10_01_11_01_00_11 |
| 13 | ACE | 10_11_01_10_01_11_00_10 |
| 14 | ESR1 | 01_00_11_10_00_11_01_10 |
| 15 | VHL | 00_11_10_11_01_10_11_00 |
| 16 | RET | 11_01_10_00_11_01_10_00 |
| 17 | MLH1 | 10_11_01_11_10_01_10_11 |
| 18 | SARS-CoV2 | 00_11_10_01_11_10_11_01 |
| 19 | MYH7 | 11_00_01_10_11_01_10_01 |

---

## Forensic Database Quick Lookup

| Index | Sample | Binary (MSB→LSB) |
|-------|--------|------------------|
| 0 | SampleA | 01_00_10_11_00_10_01_11 |
| 1 | SampleB | 10_01_11_00_10_11_00_01 |
| 2 | SampleC | 11_10_00_01_11_00_10_01 |
| 3 | SampleD | 00_11_10_01_00_11_10_11 |

---

## Control Signals

| Signal | Active State | Effect |
|--------|--------------|--------|
| **rst** | High (1) | Reset all outputs to 0 |
| **valid_in** | High (1) | Process input on next clock |
| **valid_out** | High (1) | Output is valid |
| **mode** | 00 | Medical mode |
| **mode** | 01 | Forensic mode |
| **detected** | High (1) | Match found (meets thresholds) |

---

## Common Test Cases

| Input | Mode | Expected Behavior |
|-------|------|-------------------|
| "CATGATCG" | 00 | Compare against 20 medical entries |
| "CAGTACAT" | 01 | Compare against 4 forensic entries |
| "AGGCTCCT" | 00 | Should match TP53 (exact) |
| "AAAAAAAA" | 00 | Unknown sequence, find closest |
| "TTTTTTTT" | 01 | Unknown sequence, find closest |

---

## Key Formulas

```
Superposition = base_code XOR 2'b11
Amplitude = Σ(overlap_per_position)
  where overlap = 256 if perfect, 128 if 1-bit diff, 0 if 2-bit diff
Distance = count of mismatched positions
Max Fidelity (L=8) = 8 × 256 = 2048
```

---

*Quick Reference for Quantum DNA Sequence Matcher*

