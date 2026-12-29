`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/11 17:29:04
// Design Name: 
// Module Name: otcontroller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Other Controller, which play a role as Progranmmable Plugin
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`include "mips_para.v"
`include "otcontroller_para.v"

module otcontroller#(parameter otc = 12)(
    input [5:0] op,
    input [5:0] funct,
    output reg [otc-1:0] controls
    );

    // controls = {ExtZero, BrType[1:0], Link, PCSrc[1:0], MemtoReg[1:0],
    //             AluSrcB[1:0], AluSrcA, RegDst}
    always @(*) begin
        case (op)
            `R_TYPE : begin
                case (funct)
                    `JR                 : controls = {1'b0, 2'b00, 1'b0, 2'b11, 2'b00, 2'b00, 1'b0, 1'b0};
                    `JALR               : controls = {1'b0, 2'b00, 1'b0, 2'b11, 2'b11, 2'b00, 1'b0, 1'b1};
                    `SLL, `SRL, `SRA    : controls = {1'b0, 2'b00, 1'b0, 2'b00, 2'b00, 2'b10, 1'b1, 1'b1};
                    `SLLV, `SRLV, `SRAV : controls = {1'b0, 2'b00, 1'b0, 2'b00, 2'b00, 2'b11, 1'b1, 1'b1};
                    default             : controls = {1'b0, 2'b00, 1'b0, 2'b00, 2'b00, 2'b00, 1'b0, 1'b1};
                endcase
            end
            `ADDI, `ADDIU, `SLTI, `SLTIU
                                : controls = {1'b0, 2'b00, 1'b0, 2'b00, 2'b00, 2'b01, 1'b0, 1'b0};
            `ANDI, `ORI, `XORI  : controls = {1'b1, 2'b00, 1'b0, 2'b00, 2'b00, 2'b01, 1'b0, 1'b0};
            `LW     : controls = {1'b0, 2'b00, 1'b0, 2'b00, 2'b01, 2'b01, 1'b0, 1'b0};
            `SW     : controls = {1'b0, 2'b00, 1'b0, 2'b00, 2'b00, 2'b01, 1'b0, 1'b0};
            `LUI    : controls = {1'b0, 2'b00, 1'b0, 2'b00, 2'b10, 2'b01, 1'b0, 1'b0};
            `BEQ    : controls = {1'b0, 2'b00, 1'b0, 2'b10, 2'b00, 2'b00, 1'b0, 1'b0};
            `BNE    : controls = {1'b0, 2'b01, 1'b0, 2'b10, 2'b00, 2'b00, 1'b0, 1'b0};
            `BLEZ   : controls = {1'b0, 2'b10, 1'b0, 2'b10, 2'b00, 2'b00, 1'b0, 1'b0};
            `BGTZ   : controls = {1'b0, 2'b11, 1'b0, 2'b10, 2'b00, 2'b00, 1'b0, 1'b0};
            `J      : controls = {1'b0, 2'b00, 1'b0, 2'b01, 2'b00, 2'b00, 1'b0, 1'b0};
            `JAL    : controls = {1'b0, 2'b00, 1'b1, 2'b01, 2'b11, 2'b00, 1'b0, 1'b0};
            default : controls = 12'b0;
        endcase
    end

endmodule
