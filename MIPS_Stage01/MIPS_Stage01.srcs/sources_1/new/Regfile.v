`timescale 1ns/1ps
module regfile(input clk,rst,we,input [4:0] ra1,ra2,wa,dbg_sel,
               input [31:0] wd,output [31:0] rd1,rd2,dbg_data);
  reg [31:0] rf[0:31]; integer i;
  always @(posedge clk or posedge rst) begin
    if(rst) for(i=0;i<32;i=i+1) rf[i]<=0;
    else if(we && wa!=0) rf[wa]<=wd;
  end
  assign rd1=(ra1==0)?32'b0:rf[ra1];
  assign rd2=(ra2==0)?32'b0:rf[ra2];
  assign dbg_data=(dbg_sel==0)?32'b0:rf[dbg_sel];
endmodule