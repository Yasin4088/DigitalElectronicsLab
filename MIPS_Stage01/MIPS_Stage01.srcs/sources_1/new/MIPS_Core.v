`timescale 1ns/1ps

module maindec #(parameter EXT=0)(input [5:0] op,
  output reg regwrite,signext,output reg [2:0] aluop);
  always @* begin
    regwrite=0; signext=1; aluop=0;
    case(op)
      6'h08: regwrite=1; // addi
      6'h09: if(EXT) regwrite=1; // addiu
      6'h0c: if(EXT) begin regwrite=1; signext=0; aluop=1; end
      6'h0d: if(EXT) begin regwrite=1; signext=0; aluop=2; end
      6'h0e: if(EXT) begin regwrite=1; signext=0; aluop=3; end
      6'h0a: if(EXT) begin regwrite=1; aluop=4; end
      6'h0b: if(EXT) begin regwrite=1; aluop=5; end
      default: begin regwrite=0; signext=1; aluop=0; end
    endcase
  end
endmodule

module Aludec(input [2:0] aluop,input [5:0] funct,output reg [3:0] ctrl);
  always @* begin
    case(aluop)
      0: ctrl=0; 1: ctrl=2; 2: ctrl=3; 3: ctrl=4;
      4: ctrl=6; 5: ctrl=7;
      7: case(funct) // reserved for later R-type datapath
        6'h20,6'h21: ctrl=0;
        6'h22,6'h23: ctrl=1;
        6'h24: ctrl=2; 6'h25: ctrl=3;
        6'h26: ctrl=4; 6'h27: ctrl=5;
        6'h2a: ctrl=6; 6'h2b: ctrl=7;
        6'h00,6'h04: ctrl=8;
        6'h02,6'h06: ctrl=9;
        6'h03,6'h07: ctrl=10;
        default: ctrl=15;
      endcase
      default: ctrl=15;
    endcase
  end
endmodule

module mips_core_observe #(parameter EXT=0)(input clk,rst,input [4:0] dbg_sel,
  output [31:0] pc,instr,dbg_data,output done,
  output [31:0] srca,signimm,aluresult,
  output regwrite, output [3:0] alu_ctrl);
  wire [31:0] a,rd2,imm,y; wire rw,signext,zero;
  wire [2:0] aluop; wire [3:0] ctrl;
  assign done=(pc>=(EXT?32'd40:32'd16));
  fetch #(.EXT(EXT)) u_fetch(clk,rst,!done,pc,instr);
  maindec #(.EXT(EXT)) u_main(instr[31:26],rw,signext,aluop);
  Aludec u_dec(aluop,instr[5:0],ctrl);
  assign imm=signext?{{16{instr[15]}},instr[15:0]}:{16'b0,instr[15:0]};
  regfile u_rf(clk,rst,regwrite,instr[25:21],instr[20:16],instr[20:16],dbg_sel,y,a,rd2,dbg_data);
  alu u_alu(a,imm,ctrl,y,zero);
  assign srca=a;
  assign signimm=imm;
  assign aluresult=y;
  assign regwrite=rw && !done && !rst;
  assign alu_ctrl=ctrl;
endmodule

// Preserve the original seven-port interface for existing Testbenches.
module mips_core #(parameter EXT=0)(input clk,rst,input [4:0] dbg_sel,
  output [31:0] pc,instr,dbg_data,output done);
  mips_core_observe #(.EXT(EXT)) u_core(
    .clk(clk), .rst(rst), .dbg_sel(dbg_sel),
    .pc(pc), .instr(instr), .dbg_data(dbg_data), .done(done),
    .srca(), .signimm(), .aluresult(), .regwrite(), .alu_ctrl());
endmodule
