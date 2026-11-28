# 🧠 RISC-V 5-Stage Pipeline Processor

A modular SystemVerilog implementation of a **classic 5-stage pipelined RISC-V processor**, built for learning and experimentation.

This project was developed as part of the **Computer Architecture and Organization** course at the **University of São Paulo (USP)**, with the goal of applying core concepts such as pipelining, hazard handling and instruction-level parallelism in a practical hardware implementation. It is the pipelined evolution of the single-cycle processor from *Digital Design and Computer Architecture: RISC-V Edition* (Harris & Harris), whose building blocks (ALU, register file, decoder, memories) are reused here.

---

## 📌 Overview

```
        ┌──────┐   ┌──────┐   ┌──────┐   ┌──────┐   ┌──────┐
 PC ──▶ │  IF  │──▶│  ID  │──▶│  EX  │──▶│ MEM  │──▶│  WB  │
        └──────┘ ▲ └──────┘ ▲ └──────┘ ▲ └──────┘ ▲ └──────┘
              IF/ID      ID/EX      EX/MEM     MEM/WB
```

| Stage | Module | What it does |
|-------|--------|--------------|
| **IF**  | [`if_cycle_2`](src/if_cycle_2.sv)   | PC register, PC+4, instruction memory, IF/ID register |
| **ID**  | [`id_cycle_2`](src/id_cycle_2.sv)   | Control unit, register file read, immediate extension, ID/EX register |
| **EX**  | [`ex_cycle_2`](src/ex_cycle_2.sv)   | Forwarding muxes, ALU, branch/jump target and decision, EX/MEM register |
| **MEM** | [`mem_cycle_2`](src/mem_cycle_2.sv) | Data memory access, MEM/WB register |
| **WB**  | [`wb_cycle_2`](src/wb_cycle_2.sv)   | Selects the value written back (ALU result, loaded data or PC+4) |

The stages are connected in [`pipeline_top`](src/pipeline_top.sv), and the [`hazard_unit`](src/hazard_unit.sv) controls forwarding and stalls.

A more detailed description (signals, hazard logic, timing) lives in [docs/architecture.md](docs/architecture.md).

---

## ✨ Features

- 5-stage pipelined datapath (IF, ID, EX, MEM, WB)
- **Data forwarding** from the MEM and WB stages into EX
- **Load-use hazard detection** with a 1-cycle stall
- **Control hazard handling**: branches and jumps are resolved in EX and the two younger instructions are flushed
- Register file written in the first half of the cycle and read in the second, so there's no extra WB→ID hazard
- Modular SystemVerilog design with one module per stage
- Testbench that runs a test program and checks the final memory write

### Supported instructions

The processor implements a **subset of RV32I** (13 instructions):

| Type | Instructions |
|------|--------------|
| R-type | `add`, `sub`, `and`, `or`, `slt` |
| I-type ALU | `addi`, `andi`, `ori`, `slti` |
| Load / Store | `lw`, `sw` |
| Branch | `beq` |
| Jump | `jal` |

Not implemented yet: `bne`/`blt`/`bge`/`bltu`/`bgeu`, `jalr`, `lui`, `auipc`, `xor`/`xori`, `sltu`/`sltiu`, shifts, byte/halfword loads and stores, `fence`, `ecall`/`ebreak`, CSRs, exceptions and interrupts. See the [Roadmap](#-roadmap).

---

## ⚠️ Hazard Handling

| Hazard | Strategy | Penalty |
|--------|----------|---------|
| RAW, ALU → ALU | Forward from EX/MEM (`ALU_ResultM`) or MEM/WB (`ResultW`) | 0 cycles |
| Load-use (`lw` followed by a dependent instruction) | Stall IF and ID, insert a bubble into EX | 1 cycle |
| Taken branch / `jal` | Resolved in EX, flush IF/ID and ID/EX | 2 cycles |

> **There is no branch prediction.** The fetch stage always continues at PC+4, which effectively acts as a static *predict not-taken* policy. When a branch is taken, or on a `jal`, the two instructions fetched after it are discarded.

---

## 📂 Structure

```
.
├── docs/
│   └── architecture.md   # Detailed architecture notes
├── src/
│   ├── pipeline_top.sv   # Top level: connects all stages + hazard unit
│   ├── if_cycle_2.sv     # IF stage + IF/ID register
│   ├── id_cycle_2.sv     # ID stage + ID/EX register
│   ├── ex_cycle_2.sv     # EX stage + EX/MEM register
│   ├── mem_cycle_2.sv    # MEM stage + MEM/WB register
│   ├── wb_cycle_2.sv     # WB stage (result mux)
│   ├── hazard_unit.sv    # Forwarding + load-use stall logic
│   ├── riscvsingle.sv    # Shared building blocks (Harris & Harris single-cycle core):
│   │                     #   controller, maindec, aludec, alu, regfile, extend,
│   │                     #   adder, mux2, mux3, flopr, imem, dmem
│   ├── pipeline_tb.sv    # Pipeline testbench
│   └── riscvtest.txt     # Test program (hex), loaded into instruction memory
├── LICENSE
└── README.md
```

> `riscvsingle.sv` also contains the original single-cycle processor (`riscvsingle`, `top`, `testbench`). They are not used by the pipeline, but they are still compiled, so always select **`pipeline_tb`** as the top-level module.

---

## ⚙️ Prerequisites

A SystemVerilog simulator, e.g. **ModelSim / Questa** or **Icarus Verilog ≥ 11** (see the note below).

---

## 🚀 Getting Started

```bash
git clone https://github.com/leodiasc/riscv-5stage-pipeline.git
cd riscv-5stage-pipeline/src   # run from src/: imem loads "riscvtest.txt" by relative path
```

**ModelSim / Questa**

```bash
vlog -sv *.sv
vsim -c pipeline_tb -do "run -all; quit"
```

**Icarus Verilog**

```bash
iverilog -g2012 -s pipeline_tb -o pipeline.vvp *.sv
vvp pipeline.vvp
```

> ⚠️ Icarus currently rejects line 58 of `pipeline_tb.sv` (a `?:` mixing `$sformatf` and a string literal). Replacing that expression with a plain `if`/`else` makes it compile. This fix is on the roadmap.

### Expected result

The test program ([`riscvtest.txt`](src/riscvtest.txt)) is the standard program from Harris & Harris. It exercises every supported instruction, including forwarding, a load-use stall, taken and not-taken `beq`, and `jal`. A correct run writes `7` to address `0x60`, then `25` (`0x19`) to address `100` (`0x64`), and prints:

```
========================================
SIMULAÇÃO BEM-SUCEDIDA!
Valor 25 (0x19) escrito no endereço 100 (0x64)
========================================
```

The testbench also prints a per-cycle trace (PCs, instructions, ALU result, branch decision, write-back) and every memory write.

---

## 🗺️ Roadmap

### 1. Cleanup & tooling
- [ ] Fix `pipeline_tb.sv` so it compiles on Icarus Verilog (and Verilator `--timing`)
- [ ] Add a `Makefile` / script (`make sim`, `make wave`) and VCD/FST waveform dumping
- [ ] Move shared modules out of `riscvsingle.sv` into their own files
- [ ] Insert a canonical NOP (`0x00000013`) on flush and give the decoder safe (non-`x`) defaults
- [ ] Remove the unused `StallBranch` port
- [ ] GitHub Actions CI that runs the simulation on every push

### 2. Verification
- [ ] Self-checking testbench with several test programs (one per hazard scenario)
- [ ] Final register file / memory dump compared against expected values
- [ ] Run the official [riscv-tests](https://github.com/riscv-software-src/riscv-tests) / [riscv-arch-test](https://github.com/riscv-non-isa/riscv-arch-test) suites
- [ ] Co-simulation against a reference ISS (e.g. Spike)

### 3. Complete RV32I
- [ ] Remaining branches: `bne`, `blt`, `bge`, `bltu`, `bgeu`
- [ ] `jalr`, `lui`, `auipc`
- [ ] `xor`/`xori`, `sltu`/`sltiu`, shifts (`sll`, `srl`, `sra` and immediate forms)
- [ ] Byte/halfword memory access: `lb`, `lh`, `lbu`, `lhu`, `sb`, `sh`
- [ ] `fence`, `ecall`, `ebreak`

### 4. Performance
- [ ] Performance counters (cycles, retired instructions, stalls, flushes) to measure CPI
- [ ] Resolve branches in ID to cut the penalty from 2 cycles to 1
- [ ] Static prediction (e.g. backward-taken / forward-not-taken)
- [ ] Dynamic branch prediction: 2-bit saturating counter BHT + BTB
- [ ] Compare CPI across prediction strategies

### 5. Going further
- [ ] FPGA synthesis (e.g. on a DE-series or Basys board) with resource and timing report
- [ ] Zicsr extension, exceptions and interrupts
- [ ] M extension (multiply/divide) with a multi-cycle EX unit
- [ ] Instruction/data caches

---

## 🙏 Acknowledgements

The base components in `riscvsingle.sv` (ALU, register file, control decoder, memories and the test program) come from the single-cycle RISC-V processor in **Sarah L. Harris & David Harris, *Digital Design and Computer Architecture: RISC-V Edition***.

## 📄 License

[MIT License](LICENSE)
