`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/11 12:16:20
// Design Name: 
// Module Name: maindec
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Main Instuction Decoder
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

// We need include the MIPS HEAD
`include "mips_para.v"

module maindec(
    input [5:0] op,
    input [5:0] funct,
    output reg regwrite,
    output reg memwrite
    );
    
    always@(*) begin
    	regwrite = 1'b0; memwrite = 1'b0;
    	case (op)
   			// For all R Instruction, if funct is not 'jr', we need write REGFILE
   			// Because JR means put address in REGFILE to PROGRAMME COUNTER
    		`R_TYPE : regwrite = ( funct == `JR ) ? 1'b0 : 1'b1;
    		
    		// For all I Instruction
    		// Go to Register Instructions
    		// LW means Load Word,From DATAMEM read a word and write to REGFILE;SW means Save Word
    		`LW : regwrite = 1'b1;
    		`SW : memwrite = 1'b1;
    		// Immediate Instructions 
    		`ADDI,`ADDIU,`SLTI,`SLTIU,`ANDI,`ORI,`XORI,`LUI : regwrite = 1'b1;
    		
    		// For all J instruction
    		// JAL means Jump And Link,need writing REGFILE(REG #31)
    		`JAL : regwrite = 1'b1;
    		
    		// Not mentioned is defualt 0 and 0 
    		default : begin
    			regwrite = 1'b0; memwrite = 1'b0;
    		end
    	endcase
    end
endmodule
