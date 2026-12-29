`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: logarithm
// Description: Natural logarithm in signed Q16.16 fixed point
//              a : x, value = a / 2^16  (x > 0)
//              y : ln(x), value = y / 2^16
//              a <= 0 returns 0
//
//   x = m * 2^k,  m in [1,2),  ln(x) = k*ln(2) + ln(m)
//   ln(m) = 2 * ( z + z^3/3 + z^5/5 + z^7/7 + z^9/9 + z^11/11 )
//   z = (m - 1) / (m + 1),  0 <= z < 1/3
//////////////////////////////////////////////////////////////////////////////////

module logarithm(
    input  [31:0] a,
    output reg  [31:0] y
    );

    // locate the most significant bit of a, then normalize to m in [1,2)
    reg [5:0]  p;
    reg [31:0] m_q;
    reg signed [5:0] k;
    integer i;

    always @(*) begin
        p = 6'd0;
        for (i = 0; i < 32; i = i + 1)
            if (a[i]) p = i;
        k = p - 6'd16;
        if (k >= 0)
            m_q = a >> k;
        else
            m_q = a << (-k);
    end

    // z = (m - 1) / (m + 1), rounded to Q16.16
    wire [31:0] num32;
    wire [31:0] den32;
    wire [33:0] num_shift;
    wire [33:0] den34;
    wire [33:0] zdiv;
    wire signed [31:0] z;
    wire signed [15:0] z16;
    wire signed [31:0] z2_w;
    wire signed [14:0] z2;

    assign num32     = m_q - 32'd65536;
    assign den32     = m_q + 32'd65536;
    assign num_shift = {18'b0, num32[15:0]} << 16;
    assign den34     = {2'b0, den32};
    assign zdiv      = (num_shift + (den34 >> 1)) / den34;
    assign z         = $signed({16'b0, zdiv[15:0]});
    assign z16       = z[15:0];
    assign z2_w      = ((z16 * z16) + 32'sd32768) >>> 16;
    assign z2        = z2_w[14:0];

    // odd powers of z
    wire signed [31:0] p1_w, p2_w, p3_w, p4_w, p5_w;
    wire signed [15:0] p1, p2, p3, p4, p5;

    assign p1_w = ((z16 * z2) + 32'sd32768) >>> 16;
    assign p1   = p1_w[15:0];
    assign p2_w = ((p1 * z2) + 32'sd32768) >>> 16;
    assign p2   = p2_w[15:0];
    assign p3_w = ((p2 * z2) + 32'sd32768) >>> 16;
    assign p3   = p3_w[15:0];
    assign p4_w = ((p3 * z2) + 32'sd32768) >>> 16;
    assign p4   = p4_w[15:0];
    assign p5_w = ((p4 * z2) + 32'sd32768) >>> 16;
    assign p5   = p5_w[15:0];

    // divide each odd power by 3,5,7,9,11 using 2^32 scaled reciprocals
    wire signed [63:0] t1p, t2p, t3p, t4p, t5p;
    wire signed [31:0] t1, t2, t3, t4, t5;

    assign t1p = $signed(p1) * 32'sd1431655765;
    assign t1  = (t1p + 64'sd32768) >>> 32;
    assign t2p = $signed(p2) * 32'sd858993459;
    assign t2  = (t2p + 64'sd32768) >>> 32;
    assign t3p = $signed(p3) * 32'sd613566757;
    assign t3  = (t3p + 64'sd32768) >>> 32;
    assign t4p = $signed(p4) * 32'sd477218588;
    assign t4  = (t4p + 64'sd32768) >>> 32;
    assign t5p = $signed(p5) * 32'sd390451572;
    assign t5  = (t5p + 64'sd32768) >>> 32;

    wire signed [31:0] zsum;
    wire signed [31:0] lnm;
    wire signed [31:0] k32;
    wire signed [31:0] kterm;
    wire signed [31:0] lnres;

    assign zsum  = z + t1 + t2 + t3 + t4 + t5;
    assign lnm   = zsum <<< 1;
    assign k32   = {{26{k[5]}}, k};
    assign kterm = k32 * 32'sd45426;
    assign lnres = lnm + kterm;

    always @(*) begin
        if (a[31] || (a == 32'd0))
            y = 32'd0;
        else
            y = lnres;
    end

endmodule
