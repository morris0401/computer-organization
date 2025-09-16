module ALU (
    aluSrc1,
    aluSrc2,
    ALU_operation_i,
    result,
    zero,
    overflow
);

  //I/O ports
  input [32-1:0] aluSrc1;
  input [32-1:0] aluSrc2;
  input [4-1:0] ALU_operation_i;

  output [32-1:0] result;
  output zero;
  output overflow;

  //Internal Signals
  wire [32-1:0] result;
  wire zero;
  wire overflow;

  //Main function
  /*your code here*/

  wire invertA;
  wire invertB;
  wire[1:0] operation;
  wire less;

  assign invertA = ALU_operation_i[3];
  assign invertB = ALU_operation_i[2];
  assign operation = ALU_operation_i[1:0];

  ALU_ G1(
    aluSrc1,
    aluSrc2,
    invertA,
    invertB,
    operation,
    result,
    zero,
    overflow
  );

endmodule



  module ALU_ (
    aluSrc1,
    aluSrc2,
    invertA,
    invertB,
    operation,
    result,
    zero,
    overflow
);

  //I/O ports
  input [32-1:0] aluSrc1;
  input [32-1:0] aluSrc2;
  input invertA;
  input invertB;
  input [2-1:0] operation;

  output [32-1:0] result;
  output zero;
  output overflow;

  //Internal Signals
  wire [32-1:0] result;
  wire zero;
  wire overflow;

  //Main function
  /*your code here*/
  wire [32-1:0] carryOut;
  wire set;
  wire carryOutTemp;
  wire overflowTemp;

  ALU_1bit ALU0(.a(aluSrc1[0]), .b(aluSrc2[0]), .invertA(invertA), .invertB(invertB), .operation(operation), .carryIn(invertB), .less(set), .result(result[0]), .carryOut(carryOut[0]));
  ALU_1bit ALU31_1[31:1]( .a(aluSrc1[31:1]), .b(aluSrc2[31:1]), .invertA(invertA), .invertB(invertB), .operation(operation), .carryIn(carryOut[30:0]), .less(1'b0), .result(result[31:1]), .carryOut(carryOut[31:1]));

  nor zero_output(zero, result[0], result[1], result[2], result[3], result[4], result[5], result[6], result[7], result[8], result[9], result[10], result[11], result[12], result[13], result[14], result[15], result[16], result[17], result[18], result[19], result[20], result[2], result[21], result[22], result[23], result[24], result[25], result[26], result[27], result[28], result[29], result[30], result[31]);
  
  xor temp_overflow(overflowTemp, carryOut[30], carryOut[31]);
  and check_op_overflow(overflow, overflowTemp, operation[1]);
  
  xor invertA_checked(mux_a, aluSrc1[31], invertA);
  xor invertB_checked(mux_b, aluSrc2[31], invertB);
  Full_adder set_output(carryOut[31], mux_a, mux_b, set, carryOutTemp);

endmodule

module ALU_1bit (
    a,
    b,
    invertA,
    invertB,
    operation,
    carryIn,
    less,
    result,
    carryOut
);

  //I/O ports
  input a;
  input b;
  input invertA;
  input invertB;
  input [2-1:0] operation;
  input carryIn;
  input less;

  output result;
  output carryOut;

  //Internal Signals
  wire result;
  wire carryOut;

  //Main function
  /*your code here*/

  wire a_input_invert_checked;
  wire b_input_invert_checked;
  
  xor InvertCheckA(a_input_invert_checked, a, invertA);
  xor InvertCheckB(b_input_invert_checked, b, invertB);

  wire op2_and_result;
  wire op1_or_result;
  wire op3_add_result;

  and Op2And(op2_and_result, a_input_invert_checked, b_input_invert_checked);
  or Op1Or(op1_or_result, a_input_invert_checked, b_input_invert_checked);
  Full_adder Op3Add(carryIn, a_input_invert_checked, b_input_invert_checked, op3_add_result, carryOut);
  
  wire not_op_0;
  wire not_op_1;

  wire or_op1_result;
  wire and_op2_result;
  wire add_op3_result;
  wire less_op4_result;

  wire control_op1;
  wire control_op2;
  wire control_op3;
  wire control_op4;

  not G0(not_op_0, operation[0]);
  not G1(not_op_1, operation[1]);

  and ControlOp1(control_op1, not_op_0, not_op_1);
  and ControlOp2(control_op2, not_op_1, operation[0]);
  and ControlOp3(control_op3, operation[1], not_op_0);
  and ControlOp4(control_op4, operation[1], operation[0]);

  and OP1(or_op1_result, op1_or_result, control_op1);
  and OP2(and_op2_result, op2_and_result, control_op2);
  and OP3(add_op3_result, op3_add_result, control_op3);
  and OP4(less_op4_result, less, control_op4);

  wire temp0;
  wire temp1;

  or G3(temp0, or_op1_result, and_op2_result);
  or G4(temp1, add_op3_result, less_op4_result);
  or G5(result, temp0, temp1);

endmodule


module Full_adder (
    carryIn,
    input1,
    input2,
    sum,
    carryOut
);

  //I/O ports
  input carryIn;
  input input1;
  input input2;

  output sum;
  output carryOut;

  //Internal Signals
  wire sum;
  wire carryOut;
  wire w1, w2, w3;

  //Main function
  xor x1 (w1, input1, input2);
  xor x2 (sum, w1, carryIn);
  and a1 (w2, input1, input2);
  and a2 (w3, w1, carryIn);
  or o1 (carryOut, w2, w3);

endmodule

