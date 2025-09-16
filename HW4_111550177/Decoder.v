module Decoder (
    instr_op_i,
    RegWrite_o,
    ALUOp_o,
    ALUSrc_o,
    RegDst_o,
    Jump_o,
    Branch_o,
    BranchType_o,
    MemRead_o,
    MemWrite_o,
    MemtoReg_o
);

  //I/O ports
  input [6-1:0] instr_op_i;

  output RegWrite_o;
  output [3-1:0] ALUOp_o;
  output ALUSrc_o;
  output RegDst_o;
  output Jump_o;
  output Branch_o;
  output BranchType_o;
  output MemRead_o;
  output MemWrite_o;
  output MemtoReg_o;

  //Internal Signals
  wire RegWrite_o;
  wire [3-1:0] ALUOp_o;
  wire ALUSrc_o;
  wire RegDst_o;
  wire Jump_o;
  wire Branch_o;
  wire BranchType_o;
  wire MemRead_o;
  wire MemWrite_o;
  wire MemtoReg_o;

  //Main function
  /*your code here*/

assign RegWrite_o = (instr_op_i == 6'b000000) ? 1 :     //R = 1
                    (instr_op_i == 6'b010011) ? 1 :     //addi = 1
                    (instr_op_i == 6'b011000) ? 1 :     //lw = 1
                    (instr_op_i == 6'b101000) ? 0 :     //sw = 0
                    (instr_op_i == 6'b011001) ? 0 :     //beq = 0
                    (instr_op_i == 6'b011010) ? 0 :     //bne = 0
                    (instr_op_i == 6'b011101) ? 0 :     //bnez = 0
                    (instr_op_i == 6'b001100) ? 0 :     //jump = 0
                    (instr_op_i == 6'b001111) ? 1 :     //jal = 1
                    (instr_op_i == 6'b011100) ? 0 :     //blt = 0
                    (instr_op_i == 6'b011110) ? 0 :     //bgez = 0
                                                0;      //other = 0;

assign ALUOp_o =    (instr_op_i == 6'b000000) ? 3'b010 :	          //R = 010
			              (instr_op_i == 6'b010011) ? 3'b011 :            //addi = 011
                    (instr_op_i == 6'b011000) ? 3'b000 :            //lw = 000     
                    (instr_op_i == 6'b101000) ? 3'b000 :            //sw = 000
                    (instr_op_i == 6'b011001) ? 3'b001 :            //beq = 001
                    (instr_op_i == 6'b011010) ? 3'b110 :            //bne = 110
                    (instr_op_i == 6'b011101) ? 3'b110 :            //bnez = 110
                    (instr_op_i == 6'b001100) ? 3'b101 :            //jump=x
                    (instr_op_i == 6'b001111) ? 3'b101 :            //jal=x
                    (instr_op_i == 6'b011100) ? 3'b111 :            //blt = 111
                    (instr_op_i == 6'b011110) ? 3'b111 :            //bgez = 111
                                                3'b101;             //lui=101

assign ALUSrc_o =   (instr_op_i == 6'b000000) ? 0 :     //R = 0
                    (instr_op_i == 6'b010011) ? 1 :     //addi = 1
                    (instr_op_i == 6'b011000) ? 1 :     //lw = 1
                    (instr_op_i == 6'b101000) ? 1 :     //sw = 1
                    (instr_op_i == 6'b011001) ? 0 :     //beq = 0
                    (instr_op_i == 6'b011010) ? 0 :     //bne = 0
                    (instr_op_i == 6'b011101) ? 0 :     //bnez = 0
                    (instr_op_i == 6'b001100) ? 0 :     //jump = 0
                    (instr_op_i == 6'b001111) ? 0 :     //jal = 0
                    (instr_op_i == 6'b011100) ? 0 :     //blt = 0
                    (instr_op_i == 6'b011110) ? 0 :     //bgez = 0
                                                0;      //other = 0


assign RegDst_o =   (instr_op_i == 6'b000000) ? 1 :     //R = 1
                                                0;	    //other = 0

assign Branch_o =   (instr_op_i == 6'b011001) ? 1 :     // beq = 1
                    (instr_op_i == 6'b011010) ? 1 :     // bne = 1
                    (instr_op_i == 6'b011101) ? 1 :     // bnez = 1
                    (instr_op_i == 6'b011100) ? 1 :     // blt = 1
                    (instr_op_i == 6'b011110) ? 1 :     // bgez = 1
                                                0;      //other = 0

assign BranchType_o=(instr_op_i == 6'b011001) ? 0 :     // beq = 0
                    (instr_op_i == 6'b011010) ? 1 :     // bne = 1
                    (instr_op_i == 6'b011101) ? 1 :     // bnez = 1
                    (instr_op_i == 6'b011100) ? 0 :     // blt = 0
                    (instr_op_i == 6'b011110) ? 1 :     // bgez = 1
                                                0;      //other = 0

assign MemWrite_o = (instr_op_i == 6'b000000) ? 0 :     //R = 0
                    (instr_op_i == 6'b010011) ? 0 :     //addi = 0
                    (instr_op_i == 6'b011000) ? 0 :     //lw = 0
                    (instr_op_i == 6'b101000) ? 1 :     //sw = 1
                    (instr_op_i == 6'b011001) ? 0 :     //beq = 0
                    (instr_op_i == 6'b011010) ? 0 :     //bne = 0
                    (instr_op_i == 6'b011101) ? 0 :     //bnez = 0
                    (instr_op_i == 6'b001100) ? 0 :     //jump = 0
                    (instr_op_i == 6'b001111) ? 0 :     //jal = 0
                    (instr_op_i == 6'b011100) ? 0 :     //blt = 0
                    (instr_op_i == 6'b011110) ? 0 :     //bgez = 0
                                                0;      //other = 0

assign MemRead_o =  (instr_op_i == 6'b000000) ? 0 :     //R = 0
                    (instr_op_i == 6'b010011) ? 0 :     //addi = 0
                    (instr_op_i == 6'b011000) ? 1 :     //lw = 1
                    (instr_op_i == 6'b101000) ? 0 :     //sw = 0
                    (instr_op_i == 6'b011001) ? 0 :     //beq = 0
                    (instr_op_i == 6'b011010) ? 0 :     //bne = 0
                    (instr_op_i == 6'b011101) ? 0 :     //bnez = 0
                    (instr_op_i == 6'b001100) ? 0 :     //jump = 0
                    (instr_op_i == 6'b001111) ? 0 :     //jal = 0
                    (instr_op_i == 6'b011100) ? 0 :     //blt = 0
                    (instr_op_i == 6'b011110) ? 0 :     //bgez = 0
                                                0;      //other = 0

assign MemtoReg_o = (instr_op_i == 6'b000000) ? 0 :     //R = 0
                    (instr_op_i == 6'b010011) ? 0 :     //addi = 0
                    (instr_op_i == 6'b011000) ? 1 :     //lw = 1
                    (instr_op_i == 6'b101000) ? 0 :     //sw = 0
                    (instr_op_i == 6'b011001) ? 0 :     //beq = 0
                    (instr_op_i == 6'b011010) ? 0 :     //bne = 0
                    (instr_op_i == 6'b011101) ? 0 :     //bnez = 0
                    (instr_op_i == 6'b001100) ? 0 :     //jump = 0
                    (instr_op_i == 6'b001111) ? 0 :     //jal = 0
                    (instr_op_i == 6'b011100) ? 0 :     //blt = 0
                    (instr_op_i == 6'b011110) ? 0 :     //bgez = 0
                                                0;      //other = 0
        
assign Jump_o =     (instr_op_i == 6'b000000) ? 0 :     //R = 0
                    (instr_op_i == 6'b010011) ? 0 :     //addi = 0
                    (instr_op_i == 6'b011000) ? 0 :     //lw = 0
                    (instr_op_i == 6'b101000) ? 0 :     //sw = 0
                    (instr_op_i == 6'b011001) ? 0 :     //beq = 0
                    (instr_op_i == 6'b011010) ? 0 :     //bne = 0
                    (instr_op_i == 6'b011101) ? 0 :     //bnez = 0
                    (instr_op_i == 6'b001100) ? 1 :     //jump = 1
                    (instr_op_i == 6'b001111) ? 1 :     //jal = 1
                    (instr_op_i == 6'b011100) ? 0 :     //blt = 0
                    (instr_op_i == 6'b011110) ? 0 :     //bgez = 0
                                                0;      //other = 0

endmodule
