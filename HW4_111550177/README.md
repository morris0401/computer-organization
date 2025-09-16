# HW4_111550177

This directory contains the files for **HW4_111550177**.

## 📄 Project Introduction

### Project Introduction
This Lab4 report details the design and analysis of a pipelined processor, likely a MIPS-like architecture, focusing on the data and control signals transmitted between its various pipeline stages. The report is submitted by student 111550177 吳定霖.

### Methods Used
The core method involves defining the input fields for each inter-stage pipeline register:
*   **IF/ID Register:** PC + 4, Instruction.
*   **ID/EX Register:** RegWrite, MemtoReg, Branch, MemRead, MemWrite, RegDst, BranchType, ALUOP, ALUSrc, PC + 4, ReadData1, ReadData2, signextend, Instruction.
*   **EX/MEM Register:** RegWrite, MemtoReg, Branch, MemRead, MemWrite, PC_add2 (PC + 4 + signed_extend shift left 2), zero, Mux3Result (ALUResult, ShifterResult, or zerofilled), ReadData2, RegDst (Rt or Rd) data.
*   **MEM/WB Register:** RegWrite, MemtoReg, DatMemory_ReadData, Mux3Result (ALUResult, ShifterResult, or zerofilled), RegDst (Rt or Rd) data.

This comprehensive listing of register inputs indicates an in-depth understanding of pipeline stage interactions and control signal propagation.

### Experimental Procedures
Two test cases were conducted to validate the pipeline's behavior:
*   **test1:** A sequence of MIPS-like instructions including `addi`, `and`, `or`, and `slt` were processed. The pipeline stages (IF, ID, EX, MEM, WB) were traced for these instructions.
*   **test2:** A different sequence of instructions, primarily `addi` and `sw` (store word), were processed through the pipeline stages.

For each test case, the execution order across the pipeline stages and the resulting values of key control signals were recorded.

### Summary of Experimental Results
*   **test1 Results:** The instructions `addi`, `and`, `or`, `slt` were observed to execute across the pipeline stages. The specific pipeline execution order was determined as `slt`, `or`, `and`, `addi`, `addi`. Control signals were set as: `RegDst = 1`, `ALUOP = 0001`, `ALUSrc = 0`, `Branch = 0`, `MemWrite = 0`, `MemRead = 0`, `MemtoReg = 0`, `RegWrite = 1`.
*   **test2 Results:** The instructions `addi`, `sw` were observed. The pipeline execution order was `sw`, `sw`, `addi`, `addi`, `addi`, `addi`. Control signals were set as: `RegDst = 0`, `ALUOP = 0010`, `ALUSrc = 1`, `Branch = 0`, `MemWrite = 0`, `MemRead = 0`, `MemtoReg = 0`, `RegWrite = 1`.

These results demonstrate the correct functioning of the pipeline control logic and data path for different instruction types, showing how control signals govern the behavior of each stage.

## 📂 Files

- `ALU.v`
- `ALU_Ctrl.v`
- `Adder.v`
- `Data_Memory.v`
- `Decoder.v`
- `Instr_Memory.v`
- `Mux2to1.v`
- `Mux3to1.v`
- `Pipe_Reg.v`
- `Pipeline_CPU.v`
- `Program_Counter.v`
- `Reg_File.v`
- `Shifter.v`
- `Sign_Extend.v`
- `Testbench.v`
- `Zero_Filled.v`
- `report.pdf`

A detailed project description and summary can be found in the [main repository README](../README.md).

