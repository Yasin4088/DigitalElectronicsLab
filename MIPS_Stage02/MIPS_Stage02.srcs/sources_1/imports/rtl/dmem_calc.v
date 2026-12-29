`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: dmem_calc
// Description: expanded data memory for the MIPS software calculator.
//              2048 x 32-bit words, asynchronous read, synchronous write.
//              Only the low address bits are used; the C program places its
//              .bss at 0x80000000 and its stack near 0x80001F00.
//////////////////////////////////////////////////////////////////////////////////

module dmem_calc #(
    parameter DEPTH = 2048,
    parameter AW    = 11
)(
    input  clk,
    input  we,
    input  [31:0] addr,
    input  [31:0] writedata,
    output [31:0] readdata
    );

    (* ram_style = "distributed" *) reg [31:0] RAM [0:DEPTH-1];

    assign readdata = RAM[addr[AW+1:2]];

    always @(posedge clk) begin
        if (we)
            RAM[addr[AW+1:2]] <= writedata;
    end

endmodule
