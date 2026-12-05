`timescale 1ns/1ps
module tb_fpga_observe;
 reg clk=0, rst=0;
 wire [4:0] pc;
 wire [3:0] srca,signimm,aluresult,aluop;
 wire regwrite;
 fpga_top #(.EXT(0),.RESET_ACTIVE_LOW(0)) dut(
   .clk(clk),.rst(rst),.pc(pc),.srca(srca),.signimm(signimm),
   .aluresult(aluresult),.regwrite(regwrite),.aluop(aluop));
 always #5 clk=~clk;
 task check;
   input [4:0] p;
   input [3:0] a,imm,y;
   input rw;
   input [3:0] ctrl;
   begin
     if ({pc,srca,signimm,aluresult,regwrite,aluop} !== {p,a,imm,y,rw,ctrl})
       $fatal(1,"pc=%h a=%h imm=%h y=%h rw=%b ctrl=%h expected pc=%h a=%h imm=%h y=%h rw=%b ctrl=%h",pc,srca,signimm,aluresult,regwrite,aluop,p,a,imm,y,rw,ctrl);
   end
 endtask
 initial begin
   #1 rst=1;
   #11 rst=0;
   #1;
   check(5'h0,4'h0,4'h4,4'h4,1'b1,4'h0);
   @(posedge clk); #1;
   check(5'h4,4'h4,4'hf,4'h3,1'b1,4'h0);
   if (dut.u_cpu.u_rf.rf[17] !== 32'h00000004) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(5'h8,4'h3,4'h5,4'h8,1'b1,4'h0);
   if (dut.u_cpu.u_rf.rf[18] !== 32'h00000003) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(5'hc,4'h8,4'h6,4'he,1'b1,4'h0);
   if (dut.u_cpu.u_rf.rf[19] !== 32'h00000008) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(5'h10,4'h0,4'h0,4'h0,1'b0,4'h0);
   if (dut.u_cpu.u_rf.rf[20] !== 32'hfffffffe) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(5'h10,4'h0,4'h0,4'h0,1'b0,4'h0);
   $display("FPGA OBSERVE BASE PASS");
   $finish;
 end
 initial begin #500; $fatal(1,"timeout"); end
endmodule
module tb_fpga_observe_ext;
 reg clk=0, rst=0;
 wire [5:0] pc;
 wire [3:0] srca,signimm,aluresult,aluop;
 wire regwrite;
 fpga_top #(.EXT(1),.RESET_ACTIVE_LOW(0)) dut(
   .clk(clk),.rst(rst),.pc(pc),.srca(srca),.signimm(signimm),
   .aluresult(aluresult),.regwrite(regwrite),.aluop(aluop));
 always #5 clk=~clk;
 task check;
   input [5:0] p;
   input [3:0] a,imm,y;
   input rw;
   input [3:0] ctrl;
   begin
     if ({pc,srca,signimm,aluresult,regwrite,aluop} !== {p,a,imm,y,rw,ctrl})
       $fatal(1,"pc=%h a=%h imm=%h y=%h rw=%b ctrl=%h expected pc=%h a=%h imm=%h y=%h rw=%b ctrl=%h",pc,srca,signimm,aluresult,regwrite,aluop,p,a,imm,y,rw,ctrl);
   end
 endtask
 initial begin
   #1 rst=1;
   #11 rst=0;
   #1;
   check(6'h0,4'h0,4'h4,4'h4,1'b1,4'h0);
   @(posedge clk); #1;
   check(6'h4,4'h4,4'hf,4'h3,1'b1,4'h0);
   if (dut.u_cpu.u_rf.rf[17] !== 32'h00000004) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h8,4'h3,4'h0,4'h0,1'b1,4'h2);
   if (dut.u_cpu.u_rf.rf[18] !== 32'h00000003) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'hc,4'h0,4'h5,4'h5,1'b1,4'h3);
   if (dut.u_cpu.u_rf.rf[19] !== 32'h00000000) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h10,4'h5,4'h2,4'h7,1'b1,4'h4);
   if (dut.u_cpu.u_rf.rf[20] !== 32'h00000005) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h14,4'h7,4'hf,4'h0,1'b1,4'h6);
   if (dut.u_cpu.u_rf.rf[21] !== 32'h00000007) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h18,4'h7,4'h7,4'h0,1'b1,4'h6);
   if (dut.u_cpu.u_rf.rf[22] !== 32'h00000000) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h1c,4'h7,4'h8,4'h1,1'b1,4'h6);
   if (dut.u_cpu.u_rf.rf[23] !== 32'h00000000) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h20,4'h7,4'he,4'h5,1'b1,4'h0);
   if (dut.u_cpu.u_rf.rf[7] !== 32'h00000001) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h24,4'h7,4'hf,4'h1,1'b1,4'h7);
   if (dut.u_cpu.u_rf.rf[8] !== 32'h00000005) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h28,4'h0,4'h0,4'h0,1'b0,4'h0);
   if (dut.u_cpu.u_rf.rf[9] !== 32'h00000001) $fatal(1,"register writeback failed");
   @(posedge clk); #1;
   check(6'h28,4'h0,4'h0,4'h0,1'b0,4'h0);
   $display("FPGA OBSERVE EXT PASS");
   $finish;
 end
 initial begin #500; $fatal(1,"timeout"); end
endmodule

