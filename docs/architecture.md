# Architecture Notes

This document describes how the pipeline is wired, how hazards are detected and resolved, and the main control signals. For a quick overview, see the [README](../README.md).

Signal naming follows Harris & Harris: the suffix gives the stage the signal belongs to (`F`, `D`, `E`, `M`, `W`). `PCMais4` means *PC + 4* ("mais" is Portuguese for "plus").

---

## 1. Datapath

```
                       ┌──────────── PCTargetE / PCSrcE (branch, jal) ─────────────┐
                       ▼                                                           │
 ┌──────── IF ────────┐   ┌──────── ID ─────────┐   ┌──────── EX ─────────┐   ┌─── MEM ───┐   ┌── WB ──┐
 │ PC mux → PCF       │   │ controller          │   │ ForwardA/B muxes    │   │ dmem      │   │ result │
 │ PCF + 4            │──▶│ regfile (rs1, rs2)  │──▶│ ALUSrc mux, ALU     │──▶│           │──▶│ mux    │
 │ imem[PCF]          │   │ extend (imm)        │   │ PCE + Imm → target  │   │           │   │        │
 └────────────────────┘   └─────────────────────┘   └─────────────────────┘   └───────────┘   └────────┘
        IF/ID reg               ID/EX reg                EX/MEM reg            MEM/WB reg        │
                                    ▲                                                            │
                                    └──────────────── ResultW, RD_W, RegWriteW ──────────────────┘
```

Each `*_cycle_2` module contains the combinational logic of its stage **and** the pipeline register at its output:

| Module | Pipeline register it owns |
|--------|---------------------------|
| `if_cycle_2`  | PC and IF/ID (`InstrD`, `PCD`, `PCMais4D`) |
| `id_cycle_2`  | ID/EX (control + `RD1_E`, `RD2_E`, `Imm_Ext_E`, `RD_E`, `RS1_E`, `RS2_E`, `PCE`, `PCMais4E`) |
| `ex_cycle_2`  | EX/MEM (`ALU_ResultM`, `WriteDataM`, `RD_M`, `PCMais4M`, control) |
| `mem_cycle_2` | MEM/WB (`ALU_ResultW`, `ReadDataW`, `RD_W`, `PCMais4W`, control) |
| `wb_cycle_2`  | Combinational only |

### Register file timing

`regfile` (in `riscvsingle.sv`) writes on **both** clock edges (`always_ff @(posedge clk or negedge clk)`). This mimics the textbook "write in the first half, read in the second half" convention, so an instruction in ID reads the value that WB writes in the same cycle. No forwarding path from WB to ID is needed.

### Memories

- `imem`: 64 × 32-bit, read-only, loaded from `riscvtest.txt` with `$readmemh` (relative path, so run the simulator from `src/`).
- `dmem`: 64 × 32-bit, combinational read, synchronous write.
- Both are word-addressed through `a[31:2]` and support only word access.

---

## 2. Control signals

Generated in ID by `controller` → `maindec` + `aludec`:

| Signal | Width | Meaning |
|--------|-------|---------|
| `RegWrite`   | 1 | Write `ResultW` into `rd` |
| `ImmSrc`     | 2 | Immediate format: `00` I, `01` S, `10` B, `11` J |
| `ALUSrc`     | 1 | ALU operand B: `0` register, `1` immediate |
| `MemWrite`   | 1 | Store to data memory |
| `ResultSrc`  | 2 | Write-back source: `00` ALU, `01` memory (load), `10` PC+4 (`jal`) |
| `Branch`     | 1 | Instruction is `beq` |
| `Jump`       | 1 | Instruction is `jal` |
| `ALUControl` | 3 | `000` add, `001` sub, `010` and, `011` or, `101` slt |

The ALU also implements `100` xor, `110` sll and `111` srl, but the decoder never produces these codes yet.

### Main decoder

| Instr | Opcode | RegWrite | ImmSrc | ALUSrc | MemWrite | ResultSrc | Branch | ALUOp | Jump |
|-------|--------|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| `lw`     | `0000011` | 1 | 00 | 1 | 0 | 01 | 0 | 00 | 0 |
| `sw`     | `0100011` | 0 | 01 | 1 | 1 | 00 | 0 | 00 | 0 |
| R-type   | `0110011` | 1 | xx | 0 | 0 | 00 | 0 | 10 | 0 |
| `beq`    | `1100011` | 0 | 10 | 0 | 0 | 00 | 1 | 01 | 0 |
| I-ALU    | `0010011` | 1 | 00 | 1 | 0 | 00 | 0 | 10 | 0 |
| `jal`    | `1101111` | 1 | 11 | 0 | 0 | 10 | 0 | 00 | 1 |

Any other opcode drives all controls to `x`.

---

## 3. Hazard unit

[`hazard_unit.sv`](../src/hazard_unit.sv) is purely combinational.

### Forwarding (EX stage)

```systemverilog
ForwardAE = (RegWriteM && RD_M != 0 && RD_M == Rs1_E) ? 2'b10 :  // from MEM: ALU_ResultM
            (RegWriteW && RD_W != 0 && RD_W == Rs1_E) ? 2'b01 :  // from WB : ResultW
                                                        2'b00;   // register file
```

`ForwardBE` works the same way for `Rs2_E`. The MEM stage has priority because it holds the most recent value. The forwarded operand B (`SrcB`, before the `ALUSrc` mux) is also what gets stored by `sw` (`WriteDataM`).

### Load-use stall

```systemverilog
Stall = (ResultSrcE == 2'b01) && RD_E != 0 && (RD_E == Rs1_D || RD_E == Rs2_D);
```

When the instruction in EX is a load and the instruction in ID needs its result:

- **IF**: the PC and the IF/ID register hold their values.
- **ID**: the ID/EX register is cleared (control signals zeroed), which inserts a bubble.

On the next cycle the load is in MEM. One cycle later its value reaches WB and is forwarded through `ForwardXE = 01`.

```
cycle:        1     2     3     4     5
lw  x3,0(x4)  IF    ID    EX    MEM   WB
addi x2,x3,14       IF    ID    ID*   EX     ← ResultW forwarded
                                ^ stall, bubble enters EX
```

### Control hazards (branch / jump)

The branch decision is computed in EX:

```systemverilog
PCSrcE    = (ZeroE & BranchE) | JumpE;
PCTargetE = PCE + Imm_Ext_E;
```

When `PCSrcE = 1`:

- **IF**: the PC loads `PCTargetE`, and `InstrD` is cleared (flushes the instruction in ID).
- **ID**: the ID/EX register is cleared (flushes the instruction that would enter EX).

So every taken branch or `jal` costs **2 cycles**. There is **no branch prediction**: fetch always continues sequentially, which is equivalent to *predict not-taken*. Not-taken branches cost nothing.

`Stall` and `PCSrcE` can never be active at the same time, because one requires a load in EX and the other a branch/jump in EX.

---

## 4. Known issues / design notes

- **Flush value**: IF/ID is cleared to `0x00000000`, which is not a valid instruction. The decoder outputs `x` for it. Simulation works because `rd = x0` and `if (we)` with `x` doesn't write, but a canonical NOP (`0x00000013`) should be inserted instead.
- **`StallBranch`**: declared as an output of `hazard_unit` but never assigned or connected.
- **Reset styles**: the IF register uses asynchronous reset. The other pipeline registers use synchronous reset.
- **Unused modules**: `riscvsingle.sv` still contains the single-cycle `riscvsingle`, `top`, `testbench`, `datapath` and `flopr`. Always choose `pipeline_tb` as the top-level module.
- **Testbench trace**: some column labels in `pipeline_tb.sv` don't match the signals printed (e.g. `PC_IF` prints `IF.PCD`).

---

## 5. Test program

`riscvtest.txt` is the standard test from Harris & Harris (Section 7.6). In order, it:

1. initializes registers with `addi`;
2. runs R-type and I-type operations with back-to-back dependencies (forwarding);
3. runs not-taken and taken `beq` (flush);
4. stores and loads (`sw` 7 → `0x60`, then a `lw` with a dependent `add` → load-use stall);
5. runs a `jal` (with link) and a final `sw` of `25` to address `100`.

The testbench reports success when it sees `MemWrite` to `0x64` with data `0x19`. A run with Icarus Verilog 11 reaches this at t = 280.
