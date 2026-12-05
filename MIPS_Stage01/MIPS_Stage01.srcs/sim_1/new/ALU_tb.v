`timescale 1ns / 1ps
module tb_alu;
 reg [31:0] a=3,b=5; reg [3:0] ctrl=0; wire [31:0] y; wire zero;
 alu dut(a,b,ctrl,y,zero);
 integer i;
 initial begin
  for(i=0;i<8;i=i+1) begin ctrl=i; #10; end
  a=32'hffffffff; b=1; ctrl=6; #10; ctrl=7; #10;
  a=4; b=32'h80000001; ctrl=8; #10; ctrl=9; #10; ctrl=10; #10;
  a=5; b=5; ctrl=1; #10; $finish;
 end
endmodule
