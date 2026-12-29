`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: imem_calc
// Description: 8192-word asynchronous instruction ROM holding the C program.
//              The original MIPS fetch path (PC -> asynchronous imem) is kept;
//              only the memory size/content changes.
//////////////////////////////////////////////////////////////////////////////////

module imem_calc #(
    parameter DEPTH = 8192,
    parameter AW    = 13
)(
    input  [31:0] addr,
    output [31:0] instr
    );

    (* rom_style = "distributed" *) reg [31:0] rom [0:DEPTH-1];

    initial begin
        $readmemh("C:/Users/lenovo/Desktop/MIPS/software_calc/machine/memfile_calc.bat", rom);
    end

    assign instr = rom[addr[AW+1:2]];

endmodule
