`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: divide
// Description: Signed Q16.16 fixed-point divider
//              a, b : signed fixed-point numbers, value = a / 2^16
//              y    : (a / b) * 2^16, saturated to signed 32-bit
//              division by zero returns 0
//////////////////////////////////////////////////////////////////////////////////

module divide(
    input  [31:0] a,
    input  [31:0] b,
    output reg  [31:0] y,
    output reg  err
    );

    wire [31:0] abs_a, abs_b;
    wire [47:0] dividend;
    wire [47:0] quotient;
    wire signed [63:0] signed_q;

    assign abs_a    = a[31] ? (~a + 32'd1) : a;
    assign abs_b    = b[31] ? (~b + 32'd1) : b;
    assign dividend = {16'b0, abs_a} << 16;
    assign quotient = (abs_b == 32'd0) ? 48'd0
                                       : (dividend / {16'b0, abs_b});
    assign signed_q = (a[31] ^ b[31]) ? -$signed({16'b0, quotient})
                                      :  $signed({16'b0, quotient});

    always @(*) begin
        if (b == 32'd0) begin
            y   = 32'd0;
            err = 1'b1;
        end else if (signed_q > 64'sd2147483647) begin
            y   = 32'h7fffffff;
            err = 1'b1;
        end else if (signed_q < -64'sd2147483648) begin
            y   = 32'h80000000;
            err = 1'b1;
        end else begin
            y   = signed_q[31:0];
            err = 1'b0;
        end
    end

endmodule
