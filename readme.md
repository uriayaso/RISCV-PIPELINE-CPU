# 🚀 RISC-V 32I Pipelined Processor (5-Stage)

A full custom 32-bit RISC-V processor (RV32I Base Integer Instruction Set) written in standard Verilog. 
Designed with a focus on high-performance architecture, robust hazard handling, and modular RTL coding practices suitable for ASIC/FPGA synthesis.

## 📌 Project Highlights
* **Architecture:** 5-Stage Pipeline (Fetch, Decode, Execute, Memory, Writeback).
* **Early Branch Resolution:** Branch comparison and target calculation moved to the Decode (`ID`) stage to minimize branch penalty (1-cycle flush).
* **Full Data Bypassing:** Comprehensive `Forwarding Unit` handling EX, MEM, and WB data hazards, including specialized forwarding for early branch resolution.
* **Stall Control:** Dedicated `Hazard Detection Unit` handling Load-Use dependencies and Control hazards synchronously.

## 📜 Supported Instruction Set (RV32I Subset)
The core implements a focused subset of the RISC-V RV32I unprivileged ISA, covering all essential instruction formats required to validate the 5-stage pipeline and hazard resolution:

* **R-Type (Register-Register):** `add`, `sub`, `and`, `or`, `xor`, `slt`
* **I-Type (Register-Immediate):** `addi`, `andi`, `ori`, `xori`
* **Memory (Load/Store):** `lw` (I-Type), `sw` (S-Type)
* **B-Type (Branches):** `beq`, `bne`
* **Jumps & Upper Immediate:** `jal` (J-Type), `jalr` (I-Type), `lui` (U-Type)

## 🏗️ Micro-Architecture Block Diagram

![Block Diagram](./docs/architecture/pipeline_datapath.png)

## 📊 Verification & Waveforms
The core was rigorously verified using a comprehensive Assembly system-test designed to push the pipeline to its limits and validate all hazard handling mechanisms. The primary testbench executes a 3-phase algorithmic stress test:

1. **Fibonacci Generation (Data Forwarding & Looping):** Generates and stores 20 Fibonacci numbers in memory. This phase heavily stresses the `Forwarding Unit` with continuous back-to-back data dependencies and frequent branching (`jal`, `beq`).
2. **Array Summation (Load-Use Hazards):** Reads the generated numbers from memory to compute a total sum. This phase intentionally executes `lw` instructions followed immediately by dependent `add` instructions, strictly validating the `Hazard Detection Unit`'s ability to insert a synchronous 1-cycle stall.
3. **Subroutines & Bitwise Logic (Control Hazards):** Iterates through the array to count odd numbers using function calls. This rigorously tests branch flushing and PC redirection via `jal` (function calls), `jalr` (returns), conditional branches (`bne`, `beq`), and immediate logic (`andi`).

*Below are the waveform captures demonstrating the core seamlessly handling these exact extreme scenarios:*

### 1. Data Forwarding (ALU-to-ALU & MEM-to-ALU)
![Data Forwarding](./docs/waves/data_forwarding.png)
> Demonstrating seamless data bypass without stalling the pipeline.

### 2. Load-Use Hazard Detection
![Load-Use Stall](./docs/waves/load_use_stall.png)
> Pipeline stalled correctly for 1 cycle while waiting for `lw` data from memory, inserting a synchronous bubble into the ID/EX register.

### 3. Control Hazard (Branch Flush)
![Branch Flush](./docs/waves/branch_flush.png)
> `IF/ID` register flushed successfully upon taking a branch, fetching the correct target address immediately.

## 🛠️ How to Run (Simulation)
The project includes a unified ModelSim execution script for immediate verification.
1. Clone the repository.
2. Open ModelSim/QuestaSim and navigate to the `sim` directory.
3. Run the following command in the transcript:
   ```tcl
   do run.do
   
## 🔮 Future Roadmap (Scaling Up)
This core is designed as a scalable foundation. Upcoming architectural expansions include:
- [ ] **Full ISA Support:** Expanding the control unit and datapath to support the complete RV32I base integer instruction set.
- [ ] **Advanced Verification:** Transitioning from directed Assembly tests to **UVM** (Universal Verification Methodology) with constrained random testing.

- [ ] **Bus Interface:** Wrapping the memory interfaces with standard AXI4-Lite or Wishbone protocols for SoC integration.   
