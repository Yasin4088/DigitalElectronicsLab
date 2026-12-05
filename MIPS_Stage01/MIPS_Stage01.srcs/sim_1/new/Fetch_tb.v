`timescale 1ns / 1ps
module tb_fetch;
 reg clk=0,rst=1,en=1; wire [31:0] pc,instr; always #5 clk=~clk;
 fetch dut(clk,rst,en,pc,instr);
 initial begin #12 rst=0; #60 $finish; end
endmodule
