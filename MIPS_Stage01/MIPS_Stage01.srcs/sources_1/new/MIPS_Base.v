`timescale 1ns / 1ps
module fpga_top #(parameter EXT=1)(input clk,rst,input [4:0] dbg_sel,
  output [7:0] led);
  wire [31:0] pc,instr,dbg_data; wire done;
  mips_core #(.EXT(EXT)) u_cpu(clk,rst,dbg_sel,pc,instr,dbg_data,done);
  assign led=dbg_data[7:0];
endmodule
