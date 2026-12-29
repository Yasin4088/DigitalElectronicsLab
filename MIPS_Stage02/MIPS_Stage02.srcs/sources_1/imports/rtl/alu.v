`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/10 20:02:31
// Design Name: 
// Module Name: ALU
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Arithmetic Logic Unit
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// First,we will define a lot of DEFINE
`include "mips_para.v"

module alu(
    input [31:0] srca_i,
    input [31:0] srcb_i,
    input [5:0] aluop_i,
    output reg zero,
    output reg [31:0] aluresult
    );

    // Extended ALU for the scientific calculator instructions
    wire [31:0] otalu_y;
    otalu u_otalu(.op(aluop_i), .a(srca_i), .b(srcb_i), .y(otalu_y));

    always @(*) begin
    	case (aluop_i)
    	`alu_shl : aluresult = srca_i << srcb_i[4:0];
    	`alu_shr : aluresult = srca_i >> srcb_i[4:0];
    	`alu_sar : aluresult = ($signed(srca_i)) >>> srcb_i[4:0];
    	`alu_add : aluresult = srca_i + srcb_i;
    	`alu_sub : aluresult = srca_i - srcb_i;
    	`alu_and : aluresult = srca_i & srcb_i;
    	`alu_or  : aluresult = srca_i | srcb_i;
    	`alu_xor : aluresult = srca_i ^ srcb_i;
    	`alu_nor : aluresult = ~(srca_i | srcb_i);
    	`alu_slt : aluresult = (($signed(srca_i)) < ($signed(srcb_i))) ? 32'b1 : 32'b0;
    	`alu_sltu : aluresult = srca_i < srcb_i ? 32'b1 : 32'b0;
    	`alu_mul : aluresult = otalu_y;
    	`alu_div : aluresult = otalu_y;
    	`alu_pow : aluresult = otalu_y;
    	`alu_sin : aluresult = otalu_y;
    	`alu_cos : aluresult = otalu_y;
    	`alu_exp : aluresult = otalu_y;
    	`alu_ln  : aluresult = otalu_y;
    	`alu_sqrt: aluresult = otalu_y;
    	`alu_tan : aluresult = otalu_y;
    	`alu_asin: aluresult = otalu_y;
    	`alu_acos: aluresult = otalu_y;
    	`alu_atan: aluresult = otalu_y;
    	`alu_sq  : aluresult = otalu_y;
    	`alu_neg : aluresult = otalu_y;
    	default : aluresult = 32'b0;
    	endcase
    	
    	zero = (aluresult == 0) ? 1 : 0 ;
    end
    
endmodule
