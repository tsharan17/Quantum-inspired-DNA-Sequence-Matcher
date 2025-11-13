# Abstract

## Quantum-Based DNA Sequence Matcher: A Simple Explanation

### What is this project?

This project is a **DNA matching system** built using hardware (computer chips) that can quickly compare DNA sequences. Think of it like a super-fast search engine, but instead of searching for words on the internet, it searches for matching DNA patterns in a database.

### What does it do?

The system has **two main uses**:

1. **Medical Diagnostics**: Helps doctors identify if someone has genetic markers linked to diseases like cancer, heart disease, or COVID-19. It can find matches even when the DNA isn't exactly the same (allowing for small differences or mutations).

2. **Forensic Identification**: Helps police and investigators match DNA samples from crime scenes to known suspects. This mode requires an exact match to be confident about the identification.

### How does it work?

The system has **three main parts**:

1. **DNA Encoder**: Takes DNA sequences (like "ACGT") and converts them into computer code (binary numbers) that the system can work with. It also creates a "complement" version of the DNA (like creating a mirror image), which is useful for matching.

2. **Similarity Calculator**: Compares two DNA sequences and calculates how similar they are. It gives a score based on how many parts match exactly, partially match, or don't match at all.

3. **DNA Analyzer**: This is the "brain" of the system. It takes a DNA sequence you want to check, compares it against all the DNA sequences in the database at the same time (very fast!), and tells you which one matches best.

### What makes it special?

- **Fast**: Because it uses special hardware, it can check many DNA sequences simultaneously (all at once), making it much faster than regular computer software.

- **Smart Matching**: In medical mode, it's flexible - it can find matches even when there are small differences in the DNA. This is important because people's DNA can have small variations.

- **Accurate**: In forensic mode, it only reports a match when the DNA is exactly the same, which is crucial for legal cases.

- **Database**: The system comes with a database of 20 different disease markers (like genes linked to breast cancer, heart disease, etc.) and 4 forensic samples that can be compared against.

### Why is this useful?

- **Medical**: Doctors can use this to quickly check if a patient has genetic markers for certain diseases, helping with early diagnosis and treatment planning.

- **Forensic**: Investigators can use this to match DNA evidence from crime scenes, helping solve crimes faster and more accurately.

- **Speed**: Since it's built in hardware, it can process DNA comparisons much faster than software running on regular computers, which is important when time matters.

### Technical Details (Simple Version)

The system is built using Verilog (a language for designing computer chips) and follows standard design rules. It can be programmed into special chips (FPGAs or ASICs) that can process DNA sequences very quickly. The system is designed to be flexible, allowing you to change the length of DNA sequences and the size of the database as needed.

