`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: otalu
// Description: Extended ALU for the scientific calculator experiments
//              a, b are signed Q16.16 operands (unary ops ignore b)
//              New operations share multiply/divide/sqrt/atan units.
//////////////////////////////////////////////////////////////////////////////////

`include "mips_para.v"

module otalu(
    input  [5:0]  op,
    input  [31:0] a,
    input  [31:0] b,
    output reg  [31:0] y,
    output reg  err
    );

    wire [31:0] mul_y, div_y, pow_y, sin_y, cos_y, exp_y, ln_y, sqrt_y;
    wire [31:0] atan_y;
    wire        mul_ovf, div_err, exp_ovf;

    // absolute value of a
    wire [31:0] ax;
    assign ax = a[31] ? (~a + 32'd1) : a;

    // shared multiply: qmul uses (a,b), square/asin/acos use (a,a),
    // and pow uses (ln(a),b)
    wire [31:0] mul_a, mul_b;
    assign mul_a = (op == `alu_pow) ? ln_y : a;
    assign mul_b = (op == `alu_sq || op == `alu_asin || op == `alu_acos) ? a : b;
    multiply u_mul(.a(mul_a), .b(mul_b), .y(mul_y), .ovf(mul_ovf));

    // shared square root: sqrt(a) or sqrt(1 - a^2) for asin/acos
    wire [31:0] one_minus_sq;
    wire [31:0] sqrt_in;
    assign one_minus_sq = 32'd65536 - mul_y;
    assign sqrt_in = (op == `alu_asin || op == `alu_acos) ? one_minus_sq : a;
    squareroot u_sqrt(.a(sqrt_in), .y(sqrt_y));

    // asin/acos argument reduction:
    //   w = min(ax, t) / max(ax, t),  t = sqrt(1 - ax^2)
    wire        asin_mode;
    wire [31:0] asin_num, asin_den;
    assign asin_mode = (ax > sqrt_y);
    assign asin_num  = asin_mode ? sqrt_y : ax;
    assign asin_den  = asin_mode ? ax : sqrt_y;

    // shared divide: qdiv, tan, asin/acos, atan range reduction
    wire [31:0] div_a, div_b;
    assign div_a = (op == `alu_tan) ? sin_y :
                   (op == `alu_atan) ? 32'd65536 :
                   (op == `alu_asin || op == `alu_acos) ? asin_num : a;
    assign div_b = (op == `alu_tan) ? cos_y :
                   (op == `alu_atan) ? ax :
                   (op == `alu_asin || op == `alu_acos) ? asin_den : b;
    divide u_div(.a(div_a), .b(div_b), .y(div_y), .err(div_err));

    // shared arctangent unit, input always reduced to |x| <= 1
    wire [31:0] atan_in;
    assign atan_in = (op == `alu_atan) ? ((ax > 32'd65536) ? div_y : a) :
                     (op == `alu_asin || op == `alu_acos) ? div_y : a;
    arctangent u_atan(.a(atan_in), .y(atan_y));

    // shared logarithm / exponential, also used by pow
    logarithm   u_ln  (.a(a), .y(ln_y));
    exponential u_exp (.a((op == `alu_pow) ? mul_y : a), .y(exp_y), .ovf(exp_ovf));

    // existing transcendental units
    sine        u_sin (.a(a), .y(sin_y));
    cosine      u_cos (.a(a), .y(cos_y));

    // pow: a^b = exp(b*ln(a)), a <= 0 returns 0
    assign pow_y = (a[31] || (a == 32'd0)) ? 32'd0 : exp_y;

    // result formatting
    wire [31:0] tan_res;
    wire [31:0] asin_mag, asin_res, acos_res;
    wire [31:0] atan_mag, atan_res;
    wire [31:0] neg_res;
    wire        in_domain;

    assign in_domain = (ax <= 32'd65536);

    assign tan_res = (cos_y == 32'd0) ?
                     (sin_y[31] ? 32'h80000000 : 32'h7fffffff) : div_y;

    assign asin_mag = asin_mode ? (32'd102944 - atan_y) : atan_y;
    assign asin_res = a[31] ? (~asin_mag + 32'd1) : asin_mag;
    assign acos_res = 32'd102944 - asin_res;

    assign atan_mag = 32'd102944 - atan_y;
    assign atan_res = (ax > 32'd65536) ?
                      (a[31] ? (~atan_mag + 32'd1) : atan_mag) : atan_y;

    assign neg_res = ~a + 32'd1;

    always @(*) begin
        err = 1'b0;
        case (op)
            `alu_mul  : begin y = mul_y; err = mul_ovf; end
            `alu_div  : begin y = div_y; err = div_err; end
            `alu_pow  : begin y = pow_y; err = (a[31] || (a == 32'd0)) || mul_ovf || exp_ovf; end
            `alu_sin  : y = sin_y;
            `alu_cos  : y = cos_y;
            `alu_exp  : begin y = exp_y; err = exp_ovf; end
            `alu_ln   : begin y = ln_y; err = (a[31] || (a == 32'd0)); end
            `alu_sqrt : begin y = sqrt_y; err = a[31]; end
            `alu_tan  : begin y = tan_res; err = (cos_y == 32'd0) || div_err; end
            `alu_asin : begin y = in_domain ? asin_res : 32'd0; err = ~in_domain; end
            `alu_acos : begin y = in_domain ? acos_res : 32'd0; err = ~in_domain; end
            `alu_atan : y = atan_res;
            `alu_sq   : begin y = mul_y; err = mul_ovf; end
            `alu_neg  : begin y = neg_res; err = (a == 32'h80000000); end
            default   : y = 32'd0;
        endcase
    end

endmodule
