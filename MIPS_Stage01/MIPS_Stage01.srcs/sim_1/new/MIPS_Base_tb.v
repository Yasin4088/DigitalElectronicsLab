`timescale 1ns / 1ps
module tb_mips_base;
 reg clk=0,rst=1; reg [4:0] dbg_sel=17; wire [31:0] pc,instr,dbg_data; wire done;
 always #5 clk=~clk;
 mips_core dut(clk,rst,dbg_sel,pc,instr,dbg_data,done);
 task check; input [4:0] r; input [31:0] expected;
 begin dbg_sel=r; #1; if(dbg_data!==expected) $fatal(1,"reg %d expected %h got %h",r,expected,dbg_data); end endtask
 initial begin #12 rst=0; wait(done); #1;
 check(17,4); check(18,3); check(19,8); check(20,32'hfffffffe); check(0,0);
 $display("BASE PASS"); #10 $finish; end
 initial begin #500; $fatal(1,"timeout"); end
endmodule
