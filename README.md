# 32-bit Five-Stage Pipelined RISC-V Processor

A subset of RV32I written in Verilog, simulated and implemented in Vivado.

## Features
- Five stages: IF, ID, EX, MEM, WB
- Data forwarding from EX/MEM and MEM/WB
- One-cycle stall for load-use hazards
- Flush on taken branches and jumps
- Same-cycle register write and read

## Supported Instructions
| Type | Instructions |
|---|---|
| Register | add, sub, and, or, xor |
| Immediate | addi, andi, ori, xori |
| Memory | lw, sw |
| Branch and jump | beq, bne, jal |

## Block Diagram
```mermaid
flowchart LR
  IF["IF<br>PC, instruction memory"] --> R1[IF/ID]
  R1 --> ID["ID<br>control, registers,<br>immediate generator"]
  ID --> R2[ID/EX]
  R2 --> EX["EX<br>forwarding, ALU,<br>branch decision"]
  EX --> R3[EX/MEM]
  R3 --> MEM["MEM<br>data memory"]
  MEM --> R4[MEM/WB]
  R4 -- write back --> ID
  R3 -. forward .-> EX
  R4 -. forward .-> EX
  EX -. branch target, flush .-> IF
  HZ["Load-use stall"] -.-> IF
  HZ -.-> R1
  HZ -. bubble .-> R2
```

## Files
| File | Description |
|---|---|
| ALU.v | Arithmetic and logic unit |
| registers.v | 32 x 32-bit register file |
| instr_mem.v, data_mem.v | Instruction and data memory |
| imm_gen.v | Immediate generator |
| control.v, alu_control.v | Control logic |
| riscv_pipeline.v | Top module with pipeline registers |
| riscv_pipeline_tb.v | Testbench |
| synthesis/ | Synthesis version, constraint and reports |

## Simulation Results
The test program covers forwarding, a load-use stall and a taken branch.

| Register | x3 | x4 | x5 | x6 | x7 |
|---|---|---|---|---|---|
| Value | 26 | 14 | 26 | 0 | 52 |

x6 stays 0 because the branch skips that instruction.

![Waveform](Assets/vivado_waveform.png)

## FPGA Implementation Results
Vivado 2018.1, Artix-7 xc7a35tcpg236-1 (speed grade -1)

### Timing
| Metric | Result |
|---|---|
| Clock constraint | 100 MHz (10 ns) |
| Worst setup slack (WNS) | 0.421 ns |
| Worst hold slack (WHS) | 0.028 ns |
| Failing endpoints | 0 |
| Estimated Fmax | about 104 MHz |

![Timing summary](Assets/timing_summary.png)

Critical path: forwarding, ALU, branch decision, IF/ID clear
(8.98 ns, 13 logic levels).

### Utilization
| Resource | Used | Available | Utilization |
|---|---|---|---|
| Slice LUTs | 1,160 | 20,800 | 5.58% |
| LUTs used as memory (included above) | 128 | 9,600 | 1.33% |
| Flip-flops | 1,382 | 41,600 | 3.32% |
| Block RAM | 0 | 50 | 0% |

![Utilization](Assets/utilization.png)

## RTL Schematic
Processor core without instruction memory.

![RTL schematic](Assets/block_diagram.png)

## Limitations
- Timing and utilization exclude the instruction memory.
- Input and output delays are not constrained.
- Not yet tested on a physical FPGA board.
- Not every supported instruction is covered by the testbench.

## Note
Built step by step with AI assistance.
