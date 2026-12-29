`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: squareroot
// Description: square root in signed Q16.16 fixed point
//              a : x, value = a / 2^16  (x >= 0)
//              y : sqrt(x), value = y / 2^16
//              a <= 0 returns 0
//
//   y = floor(sqrt((a << 16)))  computed by a 24-step
//   restoring square-root algorithm (no multiplier needed)
//////////////////////////////////////////////////////////////////////////////////

module squareroot(
    input  [31:0] a,
    output [31:0] y
    );

    function [23:0] isqrt48;
        input [47:0] v;
        integer i;
        reg [47:0] rem;
        reg [23:0] root;
        reg [47:0] vs;
        reg [24:0] cand;
        begin
            rem  = 48'd0;
            root = 24'd0;
            vs   = v;
            for (i = 0; i < 24; i = i + 1) begin
                rem  = (rem << 2) | {46'd0, vs[47:46]};
                vs   = vs << 2;
                root = root << 1;
                cand = {root, 1'b0} + 25'd1;
                if (rem >= cand) begin
                    rem  = rem - cand;
                    root = root + 1;
                end
            end
            isqrt48 = root;
        end
    endfunction

    wire [47:0] radicand;
    assign radicand = {a, 16'b0};

    assign y = (a[31] || (a == 32'd0)) ? 32'd0
                                       : {8'b0, isqrt48(radicand)};

endmodule
