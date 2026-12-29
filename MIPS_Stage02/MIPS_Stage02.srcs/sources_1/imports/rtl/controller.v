`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/11 14:18:51
// Design Name: 
// Module Name: controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Instruction Main Controller,Control Both ALU and MainDec
// 
// Dependencies: ALU,ALUop,MainDec,Otcontroller
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`include "otcontroller_para.v"

module controller#(parameter ots = 2)(
    input [5:0] op,
    input [5:0] funct,
    output regwrite,
    output memwrite,
    output [5:0] aluop,
    output [ots - 1:0] controls
    );
    
    maindec md(.op(op),.funct(funct),.regwrite(regwrite),.memwrite(memwrite));
    aluop ao(.op(op),.funct(funct),.aluop(aluop));
    
    // Other Controll Decoder,which instructs MUXs
    otcontroller #(ots) otc(.op(op),.funct(funct),.controls(controls));
    
endmodule
