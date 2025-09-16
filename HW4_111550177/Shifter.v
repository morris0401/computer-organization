module Shifter (
    result,
    leftRight,
    shamt,
    sftSrc
);

  //I/O ports
  output [32-1:0] result;

  input leftRight;
  input [5-1:0] shamt;
  input [32-1:0] sftSrc;

  //Internal Signals
  wire [32-1:0] result;

  //Main function
  /*your code here*/
  wire [31:0] leftShift_0bit;
  wire [31:0] leftShift_1bit;
  wire [31:0] leftShift_2bit;
  wire [31:0] leftShift_3bit;
  wire [31:0] leftShift_4bit;

  assign leftShift_0bit = (shamt[0]) ? {sftSrc[30:0], 1'b0} : sftSrc;
  assign leftShift_1bit = (shamt[1]) ? {leftShift_0bit[29:0], 2'b00} : leftShift_0bit;
  assign leftShift_2bit = (shamt[2]) ? {leftShift_1bit[27:0], 4'b0000} : leftShift_1bit;
  assign leftShift_3bit = (shamt[3]) ? {leftShift_2bit[23:0], 8'b00000000} : leftShift_2bit;
  assign leftShift_4bit = (shamt[4]) ? {leftShift_3bit[15:0], 16'b0000000000000000} : leftShift_3bit;
  

  wire [31:0] rightShift_0bit;
  wire [31:0] rightShift_1bit;
  wire [31:0] rightShift_2bit;
  wire [31:0] rightShift_3bit;
  wire [31:0] rightShift_4bit;

  assign rightShift_0bit = (shamt[0]) ? {1'b0, sftSrc[31:1]} : sftSrc;
  assign rightShift_1bit = (shamt[1]) ? {2'b00, rightShift_0bit[31:2]} : rightShift_0bit;
  assign rightShift_2bit = (shamt[2]) ? {4'b0000, rightShift_1bit[31:4]} : rightShift_1bit;
  assign rightShift_3bit = (shamt[3]) ? {8'b00000000, rightShift_2bit[31:8]} : rightShift_2bit;
  assign rightShift_4bit = (shamt[4]) ? {16'b0000000000000000, rightShift_3bit[31:16]} : rightShift_3bit;

  assign result = (leftRight) ? rightShift_4bit : leftShift_4bit;

endmodule
