`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: exponential
// Description: Natural exponential in signed Q16.16 fixed point
//              a : x, value = a / 2^16
//              y : e^x, value = y / 2^16, saturated to signed 32-bit
//
//   x = k*ln(2) + r,  |r| <= ln(2)/2
//   e^x = 2^k * e^r
//   e^r = 1 + r + r^2/2! + ... + r^8/8!     (Horner form)
//////////////////////////////////////////////////////////////////////////////////

module exponential(
    input  [31:0] a,
    output reg  [31:0] y,
    output reg  ovf
    );

    wire signed [63:0] a64;
    wire signed [63:0] tp;
    wire signed [63:0] t;
    wire signed [63:0] kk;
    wire signed [63:0] kclamp;
    wire signed [63:0] kterm;
    wire signed [31:0] kterm32;
    wire signed [31:0] r;

    assign a64     = {{32{a[31]}}, a};
    assign tp      = a64 * 64'sd94548;          // 1/ln(2) in Q16.16
    assign t       = tp >>> 16;
    assign kk      = (t + 64'sd32768) >>> 16;   // round to nearest integer
    assign kclamp  = (kk > 64'sd20) ? 64'sd20 :
                     (kk < -64'sd20) ? -64'sd20 : kk;
    assign kterm   = kclamp * 64'sd45426;       // ln(2) in Q16.16
    assign kterm32 = kterm[31:0];
    assign r       = $signed(a) - kterm32;

    // Horner evaluation of e^r, r fits in signed 16-bit Q16.16
    wire signed [15:0] r16;
    assign r16 = r[15:0];

    wire signed [17:0] s0;
    wire signed [33:0] m1, m2, m3, m4, m5, m6, m7, m8;
    wire signed [31:0] q1, q2, q3, q4, q5, q6, q7, q8;
    wire signed [31:0] s1, s2, s3, s4, s5, s6, s7, s8;
    wire signed [17:0] s1w, s2w, s3w, s4w, s5w, s6w, s7w;

    assign s0  = 18'sd2;
    assign m1  = r16 * s0;
    assign q1  = (m1 + 34'sd32768) >>> 16;
    assign s1  = 32'sd13 + q1;

    assign s1w = s1[17:0];
    assign m2  = r16 * s1w;
    assign q2  = (m2 + 34'sd32768) >>> 16;
    assign s2  = 32'sd91 + q2;

    assign s2w = s2[17:0];
    assign m3  = r16 * s2w;
    assign q3  = (m3 + 34'sd32768) >>> 16;
    assign s3  = 32'sd546 + q3;

    assign s3w = s3[17:0];
    assign m4  = r16 * s3w;
    assign q4  = (m4 + 34'sd32768) >>> 16;
    assign s4  = 32'sd2731 + q4;

    assign s4w = s4[17:0];
    assign m5  = r16 * s4w;
    assign q5  = (m5 + 34'sd32768) >>> 16;
    assign s5  = 32'sd10923 + q5;

    assign s5w = s5[17:0];
    assign m6  = r16 * s5w;
    assign q6  = (m6 + 34'sd32768) >>> 16;
    assign s6  = 32'sd32768 + q6;

    assign s6w = s6[17:0];
    assign m7  = r16 * s6w;
    assign q7  = (m7 + 34'sd32768) >>> 16;
    assign s7  = 32'sd65536 + q7;

    assign s7w = s7[17:0];
    assign m8  = r16 * s7w;
    assign q8  = (m8 + 34'sd32768) >>> 16;
    assign s8  = 32'sd65536 + q8;

    wire signed [63:0] s8_64;
    wire signed [63:0] shifted;
    assign s8_64   = {{32{s8[31]}}, s8};
    assign shifted = (kclamp >= 0) ? (s8_64 <<< kclamp)
                                   : (s8_64 >>> (-kclamp));

    always @(*) begin
        if (kk > 64'sd20) begin
            y   = 32'h7fffffff;
            ovf = 1'b1;
        end else if (kk < -64'sd20) begin
            y   = 32'd0;
            ovf = 1'b0;
        end else if (shifted > 64'sd2147483647) begin
            y   = 32'h7fffffff;
            ovf = 1'b1;
        end else begin
            y   = shifted[31:0];
            ovf = 1'b0;
        end
    end

endmodule
