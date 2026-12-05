`timescale 1ns / 1ps
module dm(input clk,we,input [31:0] addr,wd,output [31:0] rd);
  reg [31:0] mem[0:63];
  wire valid=(addr[31:8]==0 && addr[1:0]==0);
  always @(posedge clk) if(we && valid) mem[addr[7:2]]<=wd;
  assign rd=valid?mem[addr[7:2]]:32'b0;
endmodule
