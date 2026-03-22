
```
# 🧠 RISC-V 5-Stage Pipeline Processor

This project was developed as part of a **Computer Architecture and Organization Course** at the **University of São Paulo**, with the goal of applying core concepts such as pipelining, hazard handling, and instruction-level parallelism in a practical hardware implementation.

It serves both as an academic project and as a foundation for further exploration in processor design.

A modular implementation of a **RISC-V RV32I processor** with a classic **5-stage pipeline**, designed for learning and experimentation.

---

## 📌 Overview

Pipeline stages:

1. **IF** – Instruction Fetch  
2. **ID** – Decode & Register Read  
3. **EX** – Execute (ALU)  
4. **MEM** – Memory Access  
5. **WB** – Write Back  

---

## ✨ Features

- RV32I base instruction set
- 5-stage pipelined architecture
- Hazard detection unit
- Data forwarding (bypassing)
- Control hazard handling (flush / branch)
- Modular Verilog/SystemVerilog design

---

## ⚠️ Hazard Handling

- **Data hazards**: forwarding + stalls (load-use)
- **Control hazards**: branch resolution in EX + pipeline flush

---

## 📂 Structure

```

.
├── src/          # Hardware source files
└── README.md

````

---

## ⚙️ Prerequisites

- Verilator, ModelSim, or VCS  

---

## 🚀 Getting Started

```bash
git clone https://github.com/leodiasc/riscv-5stage-pipeline.git
cd riscv-5stage-pipeline/src
````

---

## 📄 License

MIT License

```
```
