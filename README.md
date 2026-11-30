# 32-bit-Five-Stage-Pipelined-MIPS-Processor
A functional RTL implementation of a 32-bit, five-stage pipelined MIPS processor supporting a subset of the MIPS instruction set, with data forwarding, load-use hazard detection, branch handling, and jump support.

The project focuses on understanding how a pipelined processor works at the RTL level, from instruction fetching to register writeback.

## 1. Overview

This project implements a simplified MIPS processor using a five-stage pipeline:

1. **IF – Instruction Fetch:** Fetches instructions from instruction memory using the Program Counter (PC).
2. **ID – Instruction Decode:** Decodes instructions, reads source registers, generates control signals, and sign-extends immediate values.
3. **EX – Execute:** Performs arithmetic and logical operations using the ALU. Branch conditions are also evaluated here.
4. **MEM – Memory Access:** Handles data memory read and write operations.
5. **WB – Write Back:** Writes the final result back into the register file.

Pipeline registers are used between consecutive stages to hold instruction data and control signals.

## 2. Architecture

The processor is organized around the following datapath:

```mermaid
flowchart LR
    A["Instruction Fetch (IF)"] --> B["Instruction Decode (ID)"]
    B --> C["Execute (EX)"]
    C --> D["Memory Access (MEM)"]
    D --> E["Write Back (WB)"]

    E -.-> B
    F["Hazard Detection Unit"] -.-> A
    F -.-> B
    G["Forwarding Unit"] -.-> C
    C -.-> A
    B -.-> A
```


The major components include:

- Program Counter and Instruction Memory
- Register File and Control Unit
- ALU and ALU Control
- Forwarding Unit
- Hazard Detection Unit
- Data Memory
- Four pipeline registers: IF/ID, ID/EX, EX/MEM and MEM/WB

### Reference datapath diagram

The following diagram is included as a learning reference for understanding the overall MIPS datapath.

![MIPS datapath reference](docs/reference_datapath.png)

*Reference diagram by Padriac Edington, from his MIPS processor YouTube playlist. The diagram illustrates a related five-stage architecture and is not an exact representation of this project's RTL. In this implementation, branch resolution takes place in the EX stage.*

## 3. Pipeline Implementation

### 3.1 Instruction Fetch (IF)

The first stage retrieves instructions from instruction memory.

- The Program Counter stores the address of the current instruction.
- A PC incrementer calculates the next sequential address (PC + 4).
- Instruction Memory provides the 32-bit instruction corresponding to the current address.

The instruction memory contains 1024 words of 32 bits each. Instructions are selected using `address[11:2]`.

**Main modules:**
- `pc.v`
- `pc_plus4.v`
- `instruction_memory.v`

### 3.2 Instruction Decode (ID)

The fetched instruction is decoded to determine the operation to be performed.

This stage includes:

- Control Unit: Generates control signals based on the instruction opcode.
- Register File: Reads source operands from the register file.
- Sign Extension: Extends 16-bit immediate values to 32 bits.
- Destination Register Selection: Selects the destination register for register-writing instructions.

The register file contains 32 registers, each 32 bits wide. Register `$zero` is maintained at zero.

The register file also implements write-through behavior. When a register is being written back while the same register is being read, the newly calculated writeback value is supplied directly to the read output.

**Main modules:**
- `control_unit.v`
- `registers.v`
- `sign_extend.v`
- `mux2.v`

### 3.3 Execute (EX)

The Execute stage performs the actual arithmetic and logical operations.

The ALU supports:

| Operation | Function |
|---|---|
| ADD | Addition |
| SUB | Subtraction |
| AND | Bitwise AND |
| OR | Bitwise OR |
| SLT | Set Less Than |

The ALU Control Unit determines the ALU operation using the decoded ALU operation and, for R-type instructions, the function field.

This stage also includes the forwarding multiplexers, which select the appropriate operands for the ALU.

Branch decisions are resolved in this stage using the ALU zero flag.

The branch target is calculated as:

`Branch Target = ID/EX PC+4 + (Sign-Extended Immediate << 2)`

**Main modules:**
- `alu.v`
- `alu_control.v`
- `branch_target_adder.v`
- `forwarding_unit.v`
- `mux3.v`

### 3.4 Memory Access (MEM)

This stage handles memory operations.

The processor uses a 256 × 32-bit data memory.

- For `sw`, data is written into memory on the rising edge of the clock.
- For `lw`, the selected memory location provides data to the next pipeline stage.

Memory read data is selected for register writeback when the instruction is a load.

**Main module:**
- `data_memory.v`

### 3.5 Write Back (WB)

The final stage writes the result into the register file.

A multiplexer selects between:

- ALU result
- Data memory read result

The selected value is written into the destination register when the register write control signal is enabled.

**Main module:**
- `mem_wb.v`
- `mux2.v`
- `registers.v`

## 4. Handling Data Hazards

When instructions execute in a pipeline, dependencies can occur between instructions that use the same registers.

This implementation handles data hazards using forwarding and load-use hazard detection.

### 4.1 Data Forwarding

Consider the following instructions:

```verilog
addi $3, $0, 10
addi $4, $0, 20
add  $5, $3, $4
add  $6, $5, $3
add  $7, $6, $5
```

The fourth instruction requires the result produced by the third instruction. Similarly, the fifth instruction depends on results from earlier instructions.

Instead of waiting for those results to be written back into the register file, the forwarding unit supplies them directly from later pipeline stages.

The forwarding unit checks:

- EX/MEM destination register
- MEM/WB destination register
- Source registers of the instruction currently in EX

The forwarding selection is:

| Selection | Source |
|---|---|
| `00` | Original ID/EX register operand |
| `01` | MEM/WB writeback data |
| `10` | EX/MEM ALU result |

EX/MEM forwarding takes priority over MEM/WB forwarding when both match.

**Waveform: Arithmetic and Forwarding**

![Pipeline and forwarding waveform](simulation/waveforms/01_pipeline_forwarding.png)

The waveform shows the progression of instructions, destination register values, forwarding selection signals and ALU results.

The consecutive arithmetic dependencies demonstrate how the processor obtains the required operands without waiting for normal register writeback.

### 4.2 Load-Use Hazard Detection

Forwarding alone cannot immediately resolve every dependency.

Consider:

```verilog
sw  $5, 0($0)
lw  $8, 0($0)
add $9, $8, $3
```

The ADD instruction requires the value being loaded by the immediately preceding LW instruction.

The hazard detection unit checks whether the instruction in ID depends on a register that is currently being loaded in EX.

It also checks which source registers are actually used by the instruction, based on its opcode.

When a load-use hazard is detected:

1. The Program Counter is held.
2. The IF/ID pipeline register is held.
3. Control signals entering ID/EX are cleared, introducing a bubble.
4. The dependent instruction proceeds after the required stall.
5. Forwarding supplies the loaded value when it becomes available.

**Waveform: Load-Use Hazard**

![Load use hazard waveform](simulation/waveforms/02_load_use_hazard.png)

The waveform demonstrates the hazard detection signal, pipeline stall behavior and forwarding selection for the dependent instruction.

## 5. Branch and Jump Handling

Control hazards occur when the normal sequential flow of instructions changes.

This processor implements both conditional branches and unconditional jumps.

### 5.1 Branch Handling

The supported branch instruction is:

`beq rs, rt, offset`

The ALU subtracts the two source operands and checks the zero flag.

If both operands are equal, the branch is taken.

Branch resolution takes place in the EX stage.

When a branch is taken:

- The branch target is selected as the next PC.
- The IF/ID pipeline register is flushed.
- The ID/EX pipeline register is flushed.
- Instructions fetched along the wrong path are discarded.

The test program contains both a taken and a not-taken branch.

**Waveform: Branch Handling**

![Branch handling waveform](simulation/waveforms/03_branch_handling.png)

The waveform shows the branch control signal, ALU zero flag, branch target, PC selection and pipeline flush behavior.

### 5.2 Jump Handling

The processor also supports the MIPS `j` instruction.

Jump decoding takes place in the ID stage.

The jump target is calculated using the upper four bits of PC+4, the 26-bit instruction address field and two appended zero bits.

When a jump is taken:

- The jump target is selected as the next PC.
- The IF/ID pipeline register is flushed.
- Instructions from the wrong sequential path are discarded.

**Waveform: Jump Handling**

![Jump handling waveform](simulation/waveforms/04_jump_handling.png)

The waveform demonstrates jump decoding, jump target generation, PC redirection and flushing of the wrong-path instruction.

## 6. Memory Operations and Writeback

The test program verifies both store and load operations.

The following sequence is used:

```verilog
sw $5, 0($0)
lw $8, 0($0)
```

Register `$5` contains 30 at the time of the store operation.

The processor stores this value at memory location 0 and subsequently loads it into register `$8`.

Expected results:

- `Memory[0] = 30`
- `$8 = 30`

**Waveform: Memory and Writeback**

![Memory and writeback waveform](simulation/waveforms/05_memory_writeback.png)

The waveform shows memory read/write control signals, memory address, write data, read data and the register writeback path.

## 7. Supported Instructions

The current implementation supports the following instruction subset:

| Instruction | Type | Description |
|---|---|---|
| `add` | R-type | Register addition |
| `sub` | R-type | Register subtraction |
| `and` | R-type | Bitwise AND |
| `or` | R-type | Bitwise OR |
| `slt` | R-type | Set on less than |
| `addi` | I-type | Add immediate |
| `lw` | I-type | Load word |
| `sw` | I-type | Store word |
| `beq` | I-type | Branch if equal |
| `j` | J-type | Unconditional jump |

This is a subset of the MIPS instruction set, not a complete MIPS ISA implementation.

## 8. Simulation and Verification

The processor is verified using a dedicated Verilog testbench.

The test program is initialized directly in `instruction_memory.v`.

The testbench:

1. Generates the clock signal.
2. Applies and releases reset.
3. Runs the processor for the required simulation duration.
4. Displays the final register and memory values.
5. Compares the results against the expected values.
6. Reports an overall PASS or FAIL result.

### Test Program Coverage

The instruction memory is organized into the following test sections:

| Instruction indices | Test |
|---|---|
| 0–4 | Arithmetic operations and forwarding |
| 5–7 | Store, load and load-use hazard |
| 8–12 | Taken branch |
| 13–15 | Not-taken branch |
| 16–18 | Logical operations |
| 19–22 | Jump and wrong-path flushing |

### Expected Results

After execution, the testbench checks the following values:

| Register / Memory | Expected value |
|---|---:|
| `$3` | 10 |
| `$4` | 20 |
| `$5` | 99 |
| `$6` | 40 |
| `$7` | 70 |
| `$8` | 30 |
| `$9` | 40 |
| `$10` | 40 |
| `$11` | 0 |
| `$12` | 30 |
| `$13` | 1 |
| `Memory[0]` | 30 |

**Final Simulation Result**

![Final MIPS processor test result](simulation/waveforms/06_final_test_pass.png)

The testbench reports `OVERALL RESULT: PASS` when all the specified register and memory comparisons succeed.

### Simulation Tools

- Verilog HDL
- Icarus Verilog
- GTKWave

### Running the Simulation

Compile the Verilog source files and testbench using Icarus Verilog:

```bash
iverilog -g2012 -s top_tb -o mips_sim src/top.v src/IF/*.v src/ID/*.v src/EX/*.v src/MEM/*.v src/WB/*.v src/common/*.v testbench/top_tb.v
```

Run the simulation:

```bash
vvp mips_sim
```

The simulation generates:

```text
waveform.vcd
```

Open the waveform using GTKWave:

```bash
gtkwave waveform.vcd
```

The testbench uses `$dumpfile` and `$dumpvars` to record the simulation signals.

## 9. Project Structure

```text

32-bit-Five-Stage-MIPS-Processor/
│
├── README.md
│
├── src/
│   ├── top.v
│   ├── IF/
│   │   ├── pc.v
│   │   ├── pc_plus4.v
│   │   └── instruction_memory.v
│   ├── ID/
│   │   ├── control_unit.v
│   │   ├── if_id.v
│   │   ├── registers.v
│   │   └── sign_extend.v
│   ├── EX/
│   │   ├── alu.v
│   │   ├── alu_control.v
│   │   ├── branch_target_adder.v
│   │   ├── forwarding_unit.v
│   │   ├── hazard_detection_unit.v
│   │   └── id_ex.v
│   ├── MEM/
│   │   ├── data_memory.v
│   │   └── ex_mem.v
│   ├── WB/
│   │   └── mem_wb.v
│   └── common/
│       ├── mux2.v
│       └── mux3.v
│
├── testbench/
│   └── top_tb.v
│
├── simulation/
│   └── waveforms/
│       ├── 01_pipeline_forwarding.png
│       ├── 02_load_use_hazard.png
│       ├── 03_branch_handling.png
│       ├── 04_jump_handling.png
│       ├── 05_memory_writeback.png
│       └── 06_final_test_pass.png
│
└── docs/
    └── reference_datapath.png
```

## 10. Key Learnings

Working on this project provided practical experience with:

- Designing a five-stage pipelined processor.
- Understanding datapath organization and control signal generation.
- Implementing pipeline registers and instruction flow.
- Handling data dependencies through forwarding.
- Detecting load-use hazards and introducing pipeline stalls.
- Implementing branch and jump control flow.
- Debugging RTL using simulation waveforms.
- Verifying processor functionality using a dedicated testbench.

---

**Built using Verilog HDL | Simulated using Icarus Verilog and GTKWave**
