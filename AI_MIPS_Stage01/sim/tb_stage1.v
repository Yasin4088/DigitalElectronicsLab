`timescale 1ns/1ps
module tb_pc;
 reg clk=0,rst=1,en=1; wire [31:0] pc; always #5 clk=~clk;
 pc_reg dut(clk,rst,en,pc+32'd4,pc);
 initial begin #12 rst=0; #40 en=0; #10 rst=1; #10 $finish; end
endmodule
module tb_im;
 reg [31:0] addr=0; wire [31:0] instr; im dut(addr,instr);
 initial begin #10 addr=4; #10 addr=8; #10 addr=12; #10 addr=16;
 #10 addr=2; #10 $finish; end
endmodule
module tb_regfile;
 reg clk=0,rst=1,we=0; reg [4:0] ra1=1,ra2=0,wa=1,dbg_sel=1;
 reg [31:0] wd=32'h12345678; wire [31:0] rd1,rd2,dbg_data;
 always #5 clk=~clk;
 regfile dut(clk,rst,we,ra1,ra2,wa,dbg_sel,wd,rd1,rd2,dbg_data);
 initial begin #12 rst=0; we=1; #10 wa=0; wd=32'hffffffff;
 #10 we=0; wa=1; wd=0; #10 ra1=0; ra2=1; #10 $finish; end
endmodule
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
module tb_dm;
 reg clk=0,we=0; reg [31:0] addr=0,wd=32'h12345678; wire [31:0] rd;
 always #5 clk=~clk; dm dut(clk,we,addr,wd,rd);
 initial begin #2 we=1; #10 addr=4; wd=32'hdeadbeef; #10 we=0;
 addr=0; #10 addr=4; #10 addr=2; #10 addr=256; #10 $finish; end
endmodule
module tb_fetch;
 reg clk=0,rst=1,en=1; wire [31:0] pc,instr; always #5 clk=~clk;
 fetch dut(clk,rst,en,pc,instr);
 initial begin #12 rst=0; #60 $finish; end
endmodule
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
module tb_mips_ext;
 reg clk=0,rst=1; reg [4:0] dbg_sel=17; wire [31:0] pc,instr,dbg_data; wire done;
 always #5 clk=~clk;
 mips_core #(.EXT(1)) dut(clk,rst,dbg_sel,pc,instr,dbg_data,done);
 task check; input [4:0] r; input [31:0] expected;
 begin dbg_sel=r; #1; if(dbg_data!==expected) $fatal(1,"reg %d expected %h got %h",r,expected,dbg_data); end endtask
 initial begin #12 rst=0; wait(done); #1;
 check(17,4); check(18,3); check(19,0); check(20,5); check(21,7); check(22,0);
 check(23,0); check(7,1); check(8,5); check(9,1); check(0,0);
 $display("EXT PASS"); #10 $finish; end
 initial begin #500; $fatal(1,"timeout"); end
endmodule
