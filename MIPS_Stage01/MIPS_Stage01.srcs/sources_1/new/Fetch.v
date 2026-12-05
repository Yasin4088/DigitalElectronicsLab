`timescale 1ns / 1ps
module fetch #(parameter EXT=0)(input clk,rst,en,output [31:0] pc,instr);
  wire [31:0] next_pc=pc+32'd4;
  pc_reg u_pc(clk,rst,en,next_pc,pc);
  im #(.EXT(EXT)) u_im(pc,instr);
endmodule
