`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: sine
// Description: sin(x) in signed Q16.16 fixed point (x in radians)
//              a : x, value = a / 2^16
//              y : sin(x), value = y / 2^16
//
//   1) n = round(x / (2*pi)), r = x - n*2*pi, r in [-pi, pi]
//   2) fold r into [-pi/2, pi/2]
//   3) sin(r) = r - r^3/6 + r^5/120 - r^7/5040 + r^9/362880
//////////////////////////////////////////////////////////////////////////////////

module sine(
    input  [31:0] a,
    output [31:0] y
    );

    wire signed [63:0] a64;
    wire signed [63:0] tprod;
    wire signed [63:0] t;
    wire signed [63:0] n;
    wire signed [63:0] nterm;
    wire signed [63:0] r0;
    wire signed [63:0] r1;
    wire signed [31:0] r;

    assign a64   = {{32{a[31]}}, a};
    assign tprod = a64 * 64'sd10430;          // 1/(2*pi) in Q16.16
    assign t     = tprod >>> 16;
    assign n     = (t + 64'sd32768) >>> 16;
    assign nterm = n * 64'sd411775;           // 2*pi in Q16.16
    assign r0    = a64 - nterm;
    assign r1    = (r0 > 64'sd102944) ? (64'sd205887 - r0) :
                   (r0 < -64'sd102944) ? (-64'sd205887 - r0) : r0;
    assign r     = r1[31:0];

    // odd powers of r, kept in the minimum signed width that holds them
    wire signed [17:0] r18;
    wire signed [35:0] pr2;
    wire signed [18:0] r2;
    wire signed [36:0] pr3;
    wire signed [18:0] r3;
    wire signed [37:0] pr5;
    wire signed [20:0] r5;
    wire signed [39:0] pr7;
    wire signed [21:0] r7;
    wire signed [40:0] pr9;
    wire signed [22:0] r9;

    assign r18 = r[17:0];
    assign pr2 = r18 * r18;
    assign r2  = (pr2 + 36'sd32768) >>> 16;

    assign pr3 = r2 * r18;
    assign r3  = (pr3 + 37'sd32768) >>> 16;

    assign pr5 = r3 * r2;
    assign r5  = (pr5 + 38'sd32768) >>> 16;

    assign pr7 = r5 * r2;
    assign r7  = (pr7 + 40'sd32768) >>> 16;

    assign pr9 = r7 * r2;
    assign r9  = (pr9 + 41'sd32768) >>> 16;

    // constant terms, 2^32 scaled reciprocals
    wire signed [63:0] r3_64, r5_64, r7_64, r9_64;
    wire signed [63:0] t3p, t5p, t7p, t9p;
    wire signed [31:0] t3, t5, t7, t9;

    assign r3_64 = {{45{r3[18]}}, r3};
    assign t3p   = r3_64 * 64'sd715827883;
    assign t3    = t3p >>> 32;

    assign r5_64 = {{43{r5[20]}}, r5};
    assign t5p   = r5_64 * 64'sd35791394;
    assign t5    = t5p >>> 32;

    assign r7_64 = {{42{r7[21]}}, r7};
    assign t7p   = r7_64 * 64'sd852176;
    assign t7    = t7p >>> 32;

    assign r9_64 = {{41{r9[22]}}, r9};
    assign t9p   = r9_64 * 64'sd11836;
    assign t9    = t9p >>> 32;

    assign y = r - t3 + t5 - t7 + t9;

endmodule
