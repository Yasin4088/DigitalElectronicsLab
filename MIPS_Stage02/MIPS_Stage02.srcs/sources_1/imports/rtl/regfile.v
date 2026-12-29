`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/10 19:36:47
// Design Name: 
// Module Name: regfile
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Register File
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module regfile(
    input clk,
    input we,
    input [4:0] a1,
    input [4:0] a2,
    input [4:0] a3,
    input [31:0] wd,
    output [31:0] r1,
    output [31:0] r2,
    output [1023:0] rf_out
    );
    
    // we use 32 arrays of 32 bytes to simulate RegFile
    reg [31:0] rf [0:31];
    
    // write
    always@(posedge clk) if(we) rf[a3] <= wd;
    
    // Read,The rf[0] stores const 0.
    assign r1 = (a1!=5'b0) ? rf[a1] : 32'b0;
    assign r2 = (a2!=5'b0) ? rf[a2] : 32'b0;

    // expose all 32 registers: rf_out[i*32 +: 32] = rf[i]
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : g_export
            assign rf_out[i*32 +: 32] = (i == 0) ? 32'b0 : rf[i];
        end
    endgenerate
     
endmodule
