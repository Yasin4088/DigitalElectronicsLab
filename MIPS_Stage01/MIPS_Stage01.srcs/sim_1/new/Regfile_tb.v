`timescale 1ns / 1ps
module tb_regfile;
 reg clk=0,rst=1,we=0; reg [4:0] ra1=1,ra2=0,wa=1,dbg_sel=1;
 reg [31:0] wd=32'h12345678; wire [31:0] rd1,rd2,dbg_data;
 always #5 clk=~clk;
 regfile dut(clk,rst,we,ra1,ra2,wa,dbg_sel,wd,rd1,rd2,dbg_data);
 initial begin #12 rst=0; we=1; #10 wa=0; wd=32'hffffffff;
 #10 we=0; wa=1; wd=0; #10 ra1=0; ra2=1; #10 $finish; end
endmodule
