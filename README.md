<div align="center">

<img src="docs/images/banner.svg" alt="Quantum-Inspired DNA Sequence Matcher" width="100%">

# Quantum-Inspired DNA Sequence Matcher

## ***"Twenty genetic markers, compared in parallel hardware"***

**A DNA sequence matcher written in Verilog-2001 for medical screening and forensic identification.**<br>
An 8-base query is encoded, then compared with every entry in the database at the same time.

📄 **Published in IEEE Xplore**, presented at IEEE GSEACT 2026

![language: Verilog-2001](https://img.shields.io/badge/language-Verilog--2001-5c6bc0)
![simulated: Vivado 2019.1 and Icarus 12](https://img.shields.io/badge/simulated-Vivado%202019.1%20and%20Icarus%2012-2ea44f)
![target: Artix-7 xc7a35t](https://img.shields.io/badge/target-Artix--7%20xc7a35t-e01f27)
![published: IEEE GSEACT 2026](https://img.shields.io/badge/published-IEEE%20GSEACT%202026-00629b?logo=ieee&logoColor=white)
![license: proprietary](https://img.shields.io/badge/license-proprietary-lightgrey)

**[See it](#see-it)** · **[How it works](#how-it-works)** · **[Run it yourself](#run-it-yourself)** · **[Results](#results-from-the-tools)**

<table>
  <tr>
    <td align="center" width="25%"><h3>🧬 Encode</h3><sub>A, C, G and T become 2 bits each</sub></td>
    <td align="center" width="25%"><h3>⚡ Compare</h3><sub>20 medical markers at once, in combinational logic</sub></td>
    <td align="center" width="25%"><h3>🩺 Medical</h3><sub>Allows up to 2 differing bases</sub></td>
    <td align="center" width="25%"><h3>🔎 Forensic</h3><sub>Accepts only an exact match</sub></td>
  </tr>
</table>

> **What makes it different:** software walks through a database one entry at a time. Here every comparison is its own
> piece of hardware, so adding entries uses more area, not more steps.

</div>

---

## Contents

[Publication](#publication) · [The problem](#the-problem) · [See it](#see-it) · [How it works](#how-it-works) · [Run it yourself](#run-it-yourself) · [Results from the tools](#results-from-the-tools) · [What is and is not verified](#what-is-and-is-not-verified) · [Documentation](#documentation) · [Repository map](#repository-map) · [What is next](#what-is-next) · [Tech stack](#tech-stack) · [Licence](#licence)

## Publication

📄 **Quantum-Inspired DNA Sequence Matcher for Real-Time Medical and Forensic Analysis**, presented at **IEEE GSEACT 2026** and
published in IEEE Xplore.

## The problem

> [!IMPORTANT]
> Matching DNA is a search problem, and software searches step by step. Portable medical and forensic devices need an answer with
> little delay and little power.

**This design moves the search into logic gates**, and gives each use its own rule: tolerant of small mutations in medicine,
strict in forensics.

## See it

Output of the included testbench:

```text
Input DNA Sequence:  CATGATAT          mode: medical
[14]              ESR1 (Osteoporosis)        2         1792    * YES
>> BEST MATCH: ESR1 · 2 bases different · fidelity 1792 of 2048 · DETECTED

Input DNA Sequence:  CAGTACAT          mode: forensic
[ 2]                Forensic Sample C        0         2048    * EXACT
```

| Test | Input | Result |
|---|---|---|
| Medical scan | `CATGATAT` | ESR1, distance 2, detected |
| Forensic scan | `CAGTACAT` | Sample C, exact match |
| Unknown, medical | `AAAAAAAA` | Best is CFTR at distance 6, **not detected** |
| Unknown, forensic | `TTTTTTTT` | Best is Sample D at distance 5, **no match** |
| Exact marker | `AGGCTCCT` | TP53, distance 0, detected |

## How it works

```mermaid
flowchart LR
    Q([8 bases<br/>ASCII]) --> E[Encoder<br/>1 clock edge]
    E -->|16-bit query| A[Analyzer<br/>combinational]
    DB[(20 medical markers<br/>4 forensic samples)] --> A
    M([Mode]) --> A
    A --> R([Best index · distance ·<br/>fidelity · detected])
```

| Module | What it does |
|---|---|
| `quantum_dna_encoder` | Turns ASCII into 2 bits per base (A=00, C=01, G=10, T=11) and forms the Watson-Crick complement by inverting them |
| `quantum_amplitude_calc` | Scores two sequences: +256 for an equal base, +128 when one bit differs, +0 when both differ. The maximum is 2048 |
| `quantum_dna_analyzer` | Counts differing bases, scores fidelity, and picks the closest entry |

### The two modes

| | 🩺 Medical (`2'b00`) | 🔎 Forensic (`2'b01`) |
|---|---|---|
| **Database** | 20 markers | 4 samples |
| **Allowed differences** | Up to 2 bases | None |
| **Fidelity needed** | At least 512 of 2048 (25%) | 2048 of 2048 |
| **Tie-break** | Higher fidelity wins | First closest entry |

> [!NOTE]
> **"Quantum-inspired" describes the ideas, not the hardware.** The complement plays the part of a paired state and the weighted score
> that of an overlap. Everything runs on ordinary digital logic. In the current analyzer the complement is an input but does not affect the decision.

<details>
<summary><b>The marker database</b></summary>

**Medical (20):** TP53, BRCA1, BRCA2, HBB, CFTR, EGFR, KRAS, G6PD, APOE4, MTHFR, F5, F2, TNF, ACE, ESR1, VHL, RET, MLH1, SARS-CoV2, MYH7.

**Forensic (4):** SampleA, SampleB, SampleC, SampleD.

Each entry is a short 8-base demonstration pattern. Eight bases cannot identify a gene, disease or person in practice.

</details>

<details>
<summary><b>Ports and parameters</b></summary>

**Encoder** (`L = 8`): in `clk`, `rst`, `valid_in`, `dna_in[8*L-1:0]`; out `valid_out`, `dna_bin[2*L-1:0]`, `superposition_state[2*L-1:0]`.

**Amplitude calculator** (`L = 8`): in `state1`, `state2` (`[2*L-1:0]`); out `amplitude[15:0]`.

**Analyzer** (`L = 8`, `P_MED = 20`, `P_FOR = 4`): in `query`, `query_superposition` (`[2*L-1:0]`), `mode[1:0]`; out `distances[P_MED*8-1:0]`,
`fidelities[P_MED*16-1:0]`, `best_distance[7:0]`, `best_fidelity[15:0]`, `best_index[4:0]`, `detected`.

</details>

## Run it yourself

**Icarus Verilog**

```bash
iverilog -g2005 -o dna_matcher Source_Code.txt
vvp dna_matcher
```

**Vivado:** open `qdnamatcher/qdnamatcher.xpr` (made with 2019.1) and run the behavioural simulation. The testbench is `quantum_dna_tb`.

To try your own sequence, change `dna_in` in the testbench. Use exactly 8 capital letters; anything other than A, C, G or T is read as A.

## Results from the tools

| Measure | Value | Source |
|---|---|---|
| Analyzer LUTs | **1,027 of 20,800 (4.94%)** | Vivado synthesis report, 16 Jan 2026 |
| Registers, block RAM | 0 | Same report; the analyzer is purely combinational |
| Comparisons in parallel | 20 | The design |
| Simulation clock | 100 MHz (10 ns) | Testbench |
| Whole testbench | Ends at 170 ns | Vivado and Icarus logs |

## What is and is not verified

| Piece | Status |
|---|---|
| Function | Testbench passes in Vivado 2019.1, and again in Icarus Verilog 12 on 22 Dec 2026 |
| Synthesis | Completes for `xc7a35ticsg324-1L` |
| Place and route | **Failed in the stored run.** The analyzer alone brings out 528 pins and has no pin constraints. It needs a wrapper, for example a serial interface |
| Speed on a chip | **Not established.** There is no timing report. Behavioural simulation does not include gate delay |
| Speed, energy and accuracy against BLAST, GPUs and others | Estimates discussed in [INNOVATION_AND_ADVANTAGES.md](INNOVATION_AND_ADVANTAGES.md), **not measurements** from this repository |
| Clinical or legal use | Not validated. For research and teaching only |

## Documentation

| Document | What is in it |
|---|---|
| [ABSTRACT.md](ABSTRACT.md) | Short overview |
| [CODE_EXPLANATION.md](CODE_EXPLANATION.md) | Beginner-friendly walk through the code |
| [INNOVATION_AND_ADVANTAGES.md](INNOVATION_AND_ADVANTAGES.md) | Design ideas and estimated comparisons |
| [TRUTH_TABLES.md](TRUTH_TABLES.md) · [CSV](TRUTH_TABLES.csv) · [quick reference](QUICK_REFERENCE_TRUTH_TABLE.md) | Truth tables |

## Repository map

| Path | What is in it |
|---|---|
| `Source_Code.txt` | All modules and the testbench in one file |
| `qdnamatcher/qdnamatcher.srcs/sources_1/new/pll_comparator.v` | The same modules inside the Vivado project |
| `qdnamatcher/qdnamatcher.srcs/sources_1/new/hamming_distance.v` | Separate bit-level distance module |
| `qdnamatcher/qdnamatcher.runs/`, `qdnamatcher.sim/` | Stored synthesis, implementation and simulation output |

## What is next

- [ ] Wrapper with few pins, then place, route and timing
- [ ] Longer and variable-length sequences
- [ ] More markers
- [ ] FPGA deployment guide and live display

## Tech stack

Verilog-2001 · Vivado 2019.1 · Icarus Verilog · Xilinx Artix-7

## Licence

**Proprietary, all rights reserved.** You may view the code, and fork it only to send contributions back. You may not copy, reuse or
redistribute it elsewhere. See [LICENSE](LICENSE). (An earlier version of this page said MIT; the LICENSE file is what applies.)
