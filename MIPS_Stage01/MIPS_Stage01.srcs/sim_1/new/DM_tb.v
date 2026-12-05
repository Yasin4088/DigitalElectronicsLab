`timescale 1ns / 1ps
module tb_dm;
 reg clk=0,we=0; reg [31:0] addr=0,wd=32'h12345678; wire [31:0] rd;
 always #5 clk=~clk; dm dut(clk,we,addr,wd,rd);
 initial begin #2 we=1; #10 addr=4; wd=32'hdeadbeef; #10 we=0;
 addr=0; #10 addr=4; #10 addr=2; #10 addr=256; #10 $finish; end
endmodule
