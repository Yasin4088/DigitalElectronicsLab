`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/10 17:06:36
// Design Name: 
// Module Name: Programme Counter
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments: 
// 
//////////////////////////////////////////////////////////////////////////////////


module PC(
    input clk,
    input rst_n,
    input [31:0] pcnext,
    output reg [31:0] pc
    );
    
    always@(negedge rst_n , posedge clk) begin
    	if(!rst_n)
    	// Low is OK
    		pc <= 32'b0;
    	else
    		pc <= pcnext;
    end
    
    
endmodule
