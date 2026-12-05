`timescale 1ns/1ps
module fpga_top #(
    parameter EXT=1,
    parameter RESET_ACTIVE_LOW=0,
    parameter PC_WIDTH=(EXT ? 6 : 5)
)(
    input clk,rst,
    output [PC_WIDTH-1:0] pc,
    output [3:0] srca,signimm,aluresult,
    output regwrite,
    output [3:0] aluop
);
    wire cpu_rst = RESET_ACTIVE_LOW ? ~rst : rst;
    wire [31:0] pc32, instr, dbg_data, a32, imm32, y32;
    wire done;
    mips_core_observe #(.EXT(EXT)) u_cpu(
        .clk(clk), .rst(cpu_rst), .dbg_sel(5'd0),
        .pc(pc32), .instr(instr), .dbg_data(dbg_data), .done(done),
        .srca(a32), .signimm(imm32), .aluresult(y32),
        .regwrite(regwrite), .alu_ctrl(aluop)
    );
    assign pc=pc32[PC_WIDTH-1:0];
    assign srca=a32[3:0];
    assign signimm=imm32[3:0];
    assign aluresult=y32[3:0];
endmodule
