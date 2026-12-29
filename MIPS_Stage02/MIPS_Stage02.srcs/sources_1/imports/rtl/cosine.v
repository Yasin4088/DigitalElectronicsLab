`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: cosine
// Description: cos(x) in signed Q16.16 fixed point
//              cos(x) = sin(x + pi/2)
//////////////////////////////////////////////////////////////////////////////////

module cosine(
    input  [31:0] a,
    output [31:0] y
    );

    wire [31:0] shifted;
    assign shifted = a + 32'd102944;    // pi/2 in Q16.16

    sine u_sin(.a(shifted), .y(y));

endmodule
