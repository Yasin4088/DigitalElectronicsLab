`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/11 13:46:45
// Design Name: 
// Module Name: aluop
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: ALU Operator Decoder
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

// we need include the MIPS HEAD
`include "mips_para.v"

module aluop(
    input [5:0] op,
    input [5:0] funct,
    output reg [5:0] aluop
    );
    
    always @(*) begin
    	aluop = `alu_add; // default instruction is ADD
    	
    	case (op)
    		`R_TYPE : begin
    			// R Instruction is too much...
    			case (funct) 
    				`ADD , `ADDU : aluop = `alu_add;   // alu_add in ALU is signed, so we merge ADD and ADDU
    				`SUB,  `SUBU : aluop = `alu_sub;   // alu_sub in ALU is signed, so we merge SUB and SUBU
                    `AND         : aluop = `alu_and;
                    `OR          : aluop = `alu_or;
                    `XOR         : aluop = `alu_xor;
                    `NOR         : aluop = `alu_nor;
                    `SLT         : aluop = `alu_slt;
                    `SLTU        : aluop = `alu_sltu;
                    `SLL,  `SLLV : aluop = `alu_shl;	// SLL and SLLV only diffrent at SRCB_I in ALU,so we merge them
                    `SRL,  `SRLV : aluop = `alu_shr;	// SRL and SRLV only diffrent at SRCB_I in ALU,so we merge them
                    `SRA,  `SRAV : aluop = `alu_sar;	// SRA and SRAV only diffrent at SRCB_I in ALU,so we merge them
                    `QMUL        : aluop = `alu_mul;
                    `QDIV        : aluop = `alu_div;
                    `QPOW        : aluop = `alu_pow;
                    `QSIN        : aluop = `alu_sin;
                    `QCOS        : aluop = `alu_cos;
                    `QEXP        : aluop = `alu_exp;
                    `QLN         : aluop = `alu_ln;
                    `QSQRT       : aluop = `alu_sqrt;
                    `QTAN        : aluop = `alu_tan;
                    `QASIN       : aluop = `alu_asin;
                    `QACOS       : aluop = `alu_acos;
                    `QATAN       : aluop = `alu_atan;
                    `QSQ         : aluop = `alu_sq;
                    `QNEG        : aluop = `alu_neg;
                    default      : aluop = `alu_add;
    			endcase
    		end
    		
    		`LW, `SW, `ADDI, `ADDIU : aluop = `alu_add;	// LW and SW are Access-Memory, need add RS address and immediate number
            `SLTI                   : aluop = `alu_slt; 
            `SLTIU                  : aluop = `alu_sltu;
            `ANDI                   : aluop = `alu_and;
            `ORI                    : aluop = `alu_or;
            `XORI                   : aluop = `alu_xor;
            `LUI                    : aluop = `alu_shl;	// LUI means let [rt] = {imm, 16b'0},so we need SHL to help it
            `BEQ, `BNE, `BLEZ, `BGTZ : aluop = `alu_sub;	// branches use SUB in ALU to compare
            default                 : aluop = `alu_add;
    	
    	endcase
    	
    
    end
    
    
endmodule
