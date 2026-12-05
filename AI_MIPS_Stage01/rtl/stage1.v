`timescale 1ns/1ps
module pc_reg(input clk,rst,en,input [31:0] next_pc,output reg [31:0] pc);
  always @(posedge clk or posedge rst)
    if(rst) pc <= 0; else if(en) pc <= next_pc;
endmodule
module im #(parameter EXT=0)(input [31:0] addr,output reg [31:0] instr);
  // 64 word slots, 0..252; unused words read as zero.
  always @* begin
    instr=32'h00000000;
    if(addr[31:8]==0 && addr[1:0]==0) begin
      if(EXT==0) begin
        case(addr[7:2])
          0: instr=32'h20110004;
          1: instr=32'h2232ffff;
          2: instr=32'h22530005;
          3: instr=32'h2274fff6;
          default: instr=0;
        endcase
      end else begin
        case(addr[7:2])
          0: instr=32'h20110004;
          1: instr=32'h2232ffff;
          2: instr=32'h32530000;
          3: instr=32'h36740005;
          4: instr=32'h3a950002;
          5: instr=32'h2ab6ffff;
          6: instr=32'h2ab70007;
          7: instr=32'h2aa70008;
          8: instr=32'h26a8fffe;
          9: instr=32'h2ea9ffff;
          default: instr=0;
        endcase
      end
    end
  end
endmodule
module fetch #(parameter EXT=0)(input clk,rst,en,output [31:0] pc,instr);
  wire [31:0] next_pc=pc+32'd4;
  pc_reg u_pc(clk,rst,en,next_pc,pc);
  im #(.EXT(EXT)) u_im(pc,instr);
endmodule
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
module alu(input [31:0] a,b,input [3:0] ctrl,output reg [31:0] y,output zero);
  always @* begin
    case(ctrl)
      4'd0: y=a+b;
      4'd1: y=a-b;
      4'd2: y=a&b;
      4'd3: y=a|b;
      4'd4: y=a^b;
      4'd5: y=~(a|b);
      4'd6: y={31'b0,($signed(a)<$signed(b))};
      4'd7: y={31'b0,(a<b)};
      4'd8: y=b<<a[4:0];
      4'd9: y=b>>a[4:0];
      4'd10: y=$signed(b)>>>a[4:0];
      default: y=0;
    endcase
  end
  assign zero=(y==0);
endmodule
module mux2 #(parameter W=32)(input [W-1:0] a,b,input s,output [W-1:0] y);
  assign y=s?b:a;
endmodule
module dm(input clk,we,input [31:0] addr,wd,output [31:0] rd);
  reg [31:0] mem[0:63];
  wire valid=(addr[31:8]==0 && addr[1:0]==0);
  always @(posedge clk) if(we && valid) mem[addr[7:2]]<=wd;
  assign rd=valid?mem[addr[7:2]]:32'b0;
endmodule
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
module mips_core #(parameter EXT=0)(input clk,rst,input [4:0] dbg_sel,
  output [31:0] pc,instr,dbg_data,output done);
  wire [31:0] a,rd2,imm,y; wire rw,signext,zero;
  wire [2:0] aluop; wire [3:0] ctrl;
  assign done=(pc>=(EXT?32'd40:32'd16));
  fetch #(.EXT(EXT)) u_fetch(clk,rst,!done,pc,instr);
  maindec #(.EXT(EXT)) u_main(instr[31:26],rw,signext,aluop);
  Aludec u_dec(aluop,instr[5:0],ctrl);
  assign imm=signext?{{16{instr[15]}},instr[15:0]}:{16'b0,instr[15:0]};
  regfile u_rf(clk,rst,rw&&!done,instr[25:21],instr[20:16],instr[20:16],dbg_sel,y,a,rd2,dbg_data);
  alu u_alu(a,imm,ctrl,y,zero);
endmodule
module fpga_top #(parameter EXT=1)(input clk,rst,input [4:0] dbg_sel,
  output [7:0] led);
  wire [31:0] pc,instr,dbg_data; wire done;
  mips_core #(.EXT(EXT)) u_cpu(clk,rst,dbg_sel,pc,instr,dbg_data,done);
  assign led=dbg_data[7:0];
endmodule
