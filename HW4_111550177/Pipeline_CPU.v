`include "Program_Counter.v"
`include "Adder.v"
`include "Instr_Memory.v"
`include "Mux2to1.v"
`include "Mux3to1.v"
`include "Reg_File.v"
`include "Decoder.v"
`include "ALU_Ctrl.v"
`include "Sign_Extend.v"
`include "Zero_Filled.v"
`include "ALU.v"
`include "Shifter.v"
`include "Data_Memory.v"
`include "Pipe_Reg.v"

module Pipeline_CPU( clk_i, rst_n );

//I/O port
input         clk_i;
input         rst_n;

//Internal Signles
wire [32-1:0] instr, PC_i, PC_o, ReadData1, ReadData2, WriteData;
wire [32-1:0] signextend, zerofilled, ALUinput2, ALUResult, ShifterResult, Mux3Result;
wire [5-1:0] WriteReg_addr, Shifter_shamt;
wire [4-1:0] ALU_operation;
wire [3-1:0] ALUOP;
wire [2-1:0] FURslt;
wire MemtoReg, RegDst, RegWrite, ALUSrc, zero, overflow;
wire Jump, Branch, BranchType, MemWrite, MemRead, left_right;
wire [32-1:0] PC_add1, PC_add2, PC_no_jump, PC_t, DM_ReadData;
wire Jr;
wire PCSrc;
wire [5-1:0] Mux_Write_o;
wire [64-1:0] IFID_o;
wire [160-1:0] IDEX_o;
wire [107-1:0] EXMEM_o;
wire [71-1:0] MEMWB_o;
assign Jr = ((instr[31:26] == 6'b000000) && (instr[20:0] == 21'd8)) ? 1 : 0;

//modules
Program_Counter PC(
    .clk_i(clk_i),
    .rst_n(rst_n),
    .pc_in_i(PC_i),
    .pc_out_o(PC_o)
);

Adder Adder1(
    .src1_i(PC_o), 
	.src2_i(32'd4),
	.sum_o(PC_add1)
);

		
Adder Adder2(
    .src1_i(IDEX_o[148:117]),   // ID\EX [149-1 : 117] store PC+4(PC_add2)
	.src2_i({IDEX_o[50:21], 2'b00}),    // ID\EX [51-1 : 21] stroe signextend(30bit and 2bit shift)
	.sum_o(PC_add2)
);

and And(PCSrc, EXMEM_o[104], EXMEM_o[69]);  //EXMEM_o [104] store Branch, EXMEM_o store andinput2(BranchType choose zero or zero)

Mux2to1 #(.size(32)) Mux_branch(
    .data0_i(PC_add1),
    .data1_i(EXMEM_o[101:70]),  // EXMEM [101 : 70] store PC_addr2
    .select_i(PCSrc),
    .data_o(PC_i)
);

Instr_Memory IM(
    .pc_addr_i(PC_o),
    .instr_o(instr)
);

Pipe_Reg #(.size(64)) IFID( 
    .clk_i(clk_i),
	.rst_n(rst_n),
    .data_i({PC_add1, instr}),
    .data_o(IFID_o) //concatence Pc_add1 and instruction
);

Reg_File RF(
    .clk_i(clk_i),
	.rst_n(rst_n),
    .RSaddr_i(IFID_o[25:21]),   //IFID_o [26-1 : 21] store Rs
    .RTaddr_i(IFID_o[20:16]),   //IFID_o [21-1 : 16] store Rt
    .RDaddr_i(MEMWB_o[4:0]),    //MEMWB [5-1 : 0] store WriteReg_addr
    .RDdata_i(WriteData),
    .RegWrite_i(MEMWB_o[70]),   //MEMWB_o [70] store RegWrite
    .RSdata_o(ReadData1),
    .RTdata_o(ReadData2)
);

Decoder Decoder(
    .instr_op_i(IFID_o[31:26]), //IFID_o [32-1 : 26] store instruction op code
    .RegWrite_o(RegWrite),
    .ALUOp_o(ALUOP),
    .ALUSrc_o(ALUSrc),
    .RegDst_o(RegDst),
    .Jump_o(Jump),
    .Branch_o(Branch),
    .BranchType_o(BranchType),
    .MemWrite_o(MemWrite),
    .MemRead_o(MemRead),
    .MemtoReg_o(MemtoReg)
);

ALU_Ctrl AC(
    .funct_i(IDEX_o[5:0]),  //IDEX_o [6-1 : 0] store function code
    .ALUOp_i(IDEX_o[152:150]),  //IDEX_o [153 - 1 : 150] store ALUOp 
    .ALU_operation_o(ALU_operation),
	.FURslt_o(FURslt),
    .leftRight_o(left_right)
);

	
Sign_Extend SE(
    .data_i(IFID_o[15:0]),  //IFID_o [16-1 : 0] store signextend bit
    .data_o(signextend)
);

		
Mux2to1 #(.size(32)) Reg_to_ALU(
    .data0_i(IDEX_o[84:53]),    //IDEX_o [85-1 : 53] store ReadData2
    .data1_i(IDEX_o[52:21]),    //IDEX_o [53-1 : 21] store signextend
    .select_i(IDEX_o[149]),     //IDEX_o [149] store ALUsrc 
    .data_o(ALUinput2)
);	


Pipe_Reg #(.size(160)) IDEX( 
    .clk_i(clk_i),
	.rst_n(rst_n),
    .data_i({RegWrite, MemtoReg, Branch, MemRead, MemWrite, RegDst, BranchType, ALUOP[2:0], ALUSrc, IFID_o[64-1:32], ReadData1, ReadData2, signextend, IFID_o[20:0]}),
    .data_o(IDEX_o)
);

ALU ALU(
    .aluSrc1(IDEX_o[116:85]),   //IDEX_o [117-1 : 85] store ReadData1
    .aluSrc2(ALUinput2),  
    .ALU_operation_i(ALU_operation),
    .result(ALUResult),
    .zero(zero),
    .overflow(overflow)
);



Mux2to1 #(.size(5)) Mux_write(
    .data0_i(IDEX_o[20:16]),    //IFID_o [21-1 : 16] store Rt
    .data1_i(IDEX_o[15:11]),    //IFID_o [16-1 : 11] store Rd
    .select_i(IDEX_o[154]), //IDEX_o [154] store RegDst
    .data_o(Mux_Write_o)    
);			

Pipe_Reg #(.size(107)) EXMEM(
    .clk_i(clk_i),
	.rst_n(rst_n),
    .data_i({IDEX_o[159:155], PC_add2, zero, Mux3Result, IDEX_o[84:53], Mux_Write_o}),
    .data_o(EXMEM_o)
);

Data_Memory DM(
    .clk_i(clk_i),
    .addr_i(EXMEM_o[68:37]),    //EXMEM_o [69-1 : 37] store ALUResult,(Mux3Result)
    .data_i(EXMEM_o[36:5]), //EXMEM_o [37 : 5] store ReadData2
    .MemRead_i(EXMEM_o[103]),   //EXMEM_o [103] store MemRead
    .MemWrite_i(EXMEM_o[102]),  //EXMEM_o [102] store MemWrite
    .data_o(DM_ReadData)
);

Pipe_Reg #(.size(71)) MEMWB( 
    .clk_i(clk_i),
	.rst_n(rst_n),
    .data_i({EXMEM_o[106:105], DM_ReadData, EXMEM_o[68:37], EXMEM_o[4:0]}), .data_o(MEMWB_o)
);


Mux2to1 #(.size(32)) Mux_Write( 
    .data1_i(MEMWB_o[68:37]),   //MEMWB_o[69-1 : 27] store ALUResult,(Mux3Result)
    .data0_i(MEMWB_o[36:5]),    //MEMWB_o [37-1:5] store DM_ReadData 
    .select_i(MEMWB_o[69]), //MEMWB_o [69] store MemtoReg
    .data_o(WriteData)
);

Shifter shf(
    .result(ShifterResult),
    .leftRight(left_right),
    .shamt(IDEX_o[11-1:6]), //IDEX_o [11-1 : 6] store shift amount
    .sftSrc(ALUinput2)  //IDEX_o [85-1 : 53] store ReadData2
);

Zero_Filled ze(
    .data_i(IDEX_o[16-1:0]),    ////IDEX_o [16-1 : 0] store imm
    .data_o(zerofilled)
);

Mux3to1 #(.size(32)) mux321(
    .data0_i(ALUResult),
    .data1_i(ShifterResult),
    .data2_i(zerofilled),
    .select_i(FURslt),
    .data_o(Mux3Result)
);


endmodule