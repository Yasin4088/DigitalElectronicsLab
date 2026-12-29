`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: multiply
// Description: Signed Q16.16 fixed-point multiplier
//              a, b : signed fixed-point numbers, value = a / 2^16
//              y    : (a * b) / 2^16, saturated to signed 32-bit
//////////////////////////////////////////////////////////////////////////////////

module multiply(
    input  [31:0] a,
    input  [31:0] b,
    output reg  [31:0] y,
    output reg  ovf
    );

    wire signed [63:0] prod;
    wire signed [63:0] shifted;

    assign prod    = $signed(a) * $signed(b);
    assign shifted = (prod + 64'sd32768) >>> 16;

    always @(*) begin
        if (shifted > 64'sd2147483647) begin
            y   = 32'h7fffffff;
            ovf = 1'b1;
        end else if (shifted < -64'sd2147483648) begin
            y   = 32'h80000000;
            ovf = 1'b1;
        end else begin
            y   = shifted[31:0];
            ovf = 1'b0;
        end
    end

endmodule
