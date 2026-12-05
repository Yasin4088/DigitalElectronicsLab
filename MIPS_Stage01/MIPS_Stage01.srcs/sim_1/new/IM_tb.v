`timescale 1ns / 1ps

module tb_im;
 reg [31:0] addr=0; wire [31:0] instr; im dut(addr,instr);
 initial begin #10 addr=4; #10 addr=8; #10 addr=12; #10 addr=16;
 #10 addr=2; #10 $finish; end
endmodule