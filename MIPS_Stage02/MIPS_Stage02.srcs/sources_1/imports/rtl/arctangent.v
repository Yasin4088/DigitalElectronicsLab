`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: arctangent
// Description: atan(x) in signed Q16.16, CORDIC vectoring mode
//              x is expected in [-1, 1] (after range reduction in otalu)
//              internal rotation uses Q16.20, 21 iterations
//////////////////////////////////////////////////////////////////////////////////

module arctangent(
    input  [31:0] a,
    output [31:0] y
    );

    // atan(2^-i) in Q16.20
    function signed [31:0] atan_const;
        input integer idx;
        begin
            case (idx)
                0:  atan_const = 32'sd823550;
                1:  atan_const = 32'sd486170;
                2:  atan_const = 32'sd256879;
                3:  atan_const = 32'sd130396;
                4:  atan_const = 32'sd65451;
                5:  atan_const = 32'sd32757;
                6:  atan_const = 32'sd16383;
                7:  atan_const = 32'sd8192;
                8:  atan_const = 32'sd4096;
                9:  atan_const = 32'sd2048;
                10: atan_const = 32'sd1024;
                11: atan_const = 32'sd512;
                12: atan_const = 32'sd256;
                13: atan_const = 32'sd128;
                14: atan_const = 32'sd64;
                15: atan_const = 32'sd32;
                16: atan_const = 32'sd16;
                17: atan_const = 32'sd8;
                18: atan_const = 32'sd4;
                19: atan_const = 32'sd2;
                20: atan_const = 32'sd1;
                default: atan_const = 32'sd0;
            endcase
        end
    endfunction

    function signed [31:0] cordic_atan;
        input [31:0] xq;           // non-negative Q16.16, <= 1.0
        integer i;
        reg signed [31:0] X, Y, Z, Xn, Yn, Zn;
        begin
            X = 32'sd1048576;      // 1.0 in Q16.20
            Y = $signed(xq) <<< 4; // Q16.16 -> Q16.20
            Z = 32'sd0;
            for (i = 0; i < 21; i = i + 1) begin
                if (Y > 0) begin
                    Xn = X + (Y >>> i);
                    Yn = Y - (X >>> i);
                    Zn = Z + atan_const(i);
                end else if (Y < 0) begin
                    Xn = X - (Y >>> i);
                    Yn = Y + (X >>> i);
                    Zn = Z - atan_const(i);
                end else begin
                    Xn = X;
                    Yn = Y;
                    Zn = Z;
                end
                X = Xn;
                Y = Yn;
                Z = Zn;
            end
            cordic_atan = (Z + 32'sd8) >>> 4;
        end
    endfunction

    wire [31:0] abs_a;
    wire signed [31:0] ang;

    assign abs_a = a[31] ? (~a + 32'd1) : a;
    assign ang   = cordic_atan(abs_a);
    assign y     = a[31] ? (-ang) : ang;

endmodule
