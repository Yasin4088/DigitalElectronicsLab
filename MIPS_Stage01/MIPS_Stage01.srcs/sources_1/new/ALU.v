`timescale 1ns / 1ps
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
