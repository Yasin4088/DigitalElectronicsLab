`timescale 1ns / 1ps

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