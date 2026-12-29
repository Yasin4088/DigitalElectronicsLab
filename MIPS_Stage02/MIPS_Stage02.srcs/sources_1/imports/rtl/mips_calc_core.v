`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: mips_calc_core
// Description: The original single-cycle MIPS core, with only three memory-side
//              adaptations for the C calculator:
//                - large asynchronous instruction ROM (PC -> imem unchanged)
//                - 4096-word data RAM (low address bits address it)
//                - memory-mapped I/O window 0xFFFF0000..0xFFFF00FF
//              PC fetch, instruction decode, register file, ALU, branch rules
//              and the absence of branch delay slots are unchanged.
//////////////////////////////////////////////////////////////////////////////////

`include "mips_para.v"
`include "otcontroller_para.v"

module mips_calc_core#(parameter otc = 12)(
    input  clk,
    input  rst_n,
    input  [31:0] io_rdata,
    output [31:0] io_addr,
    output        io_we,
    output        io_load,
    output [31:0] io_wdata,
    output [31:0] pc_out
    );

    wire [1023:0] regs_all;

    wire [31:0] pcnext, pc, instr, signimm, immext, aluresult;
    wire [31:0] rs_val, rt_val, srcb, wd_data, readdata;
    wire [31:0] pcplus4, pcjump, pcbranch, srca;
    wire [4:0]  regwra_mux, regwra;
    wire [5:0]  aluop;
    wire [1:0]  selB, memtoreg, pcsrc, brtype;
    wire        brcond, br_taken;
    wire        regwrite, memwrite, zero;
    wire [otc-1:0] otcons;
    wire        is_mmio;
    wire        is_lw;
    wire [31:0] dmem_readdata;

    PC p1(.clk(clk), .rst_n(rst_n), .pcnext(pcnext), .pc(pc));
    imem_calc m1(.addr(pc), .instr(instr));

    controller #(otc) con(.op(instr[31:26]), .funct(instr[5:0]),
                          .regwrite(regwrite), .memwrite(memwrite),
                          .aluop(aluop), .controls(otcons));

    mux2 #(5) m1a(.a(instr[20:16]), .b(instr[15:11]),
                  .s(otcons[`RegDst]), .y(regwra_mux));
    assign regwra = otcons[`Link] ? 5'd31 : regwra_mux;

    regfile rf(.clk(clk), .we(regwrite),
               .a1(instr[25:21]), .a2(instr[20:16]), .a3(regwra),
               .wd(wd_data), .r1(rs_val), .r2(rt_val), .rf_out(regs_all));

    assign pc_out = pc;

    signextend ex(.imm(instr[15:0]), .signimm(signimm));
    assign immext = otcons[`ExtZero] ? {16'b0, instr[15:0]} : signimm;

    assign srca = otcons[`AluSrcA] ? rt_val : rs_val;
    assign selB = otcons[`AluSrcB +: 2];
    assign srcb = (selB == 2'b00) ? rt_val :
                  (selB == 2'b01) ? immext :
                  (selB == 2'b10) ? {27'b0, instr[10:6]} :
                                    rs_val;

    alu al(.srca_i(srca), .srcb_i(srcb), .aluop_i(aluop),
           .zero(zero), .aluresult(aluresult));

    assign is_mmio = (aluresult[31:8] == 24'hFFFF00);
    assign is_lw   = (instr[31:26] == `LW);

    dmem_calc dm(.clk(clk), .we(memwrite && !is_mmio),
                 .addr(aluresult), .writedata(rt_val),
                 .readdata(dmem_readdata));

    assign readdata = is_mmio ? io_rdata : dmem_readdata;

    assign io_addr  = aluresult;
    assign io_we    = memwrite && is_mmio;
    assign io_load  = is_lw && is_mmio;
    assign io_wdata = rt_val;

    assign memtoreg = otcons[`MemtoReg +: 2];
    assign wd_data  = (memtoreg == 2'b00) ? aluresult :
                      (memtoreg == 2'b01) ? readdata :
                      (memtoreg == 2'b10) ? {instr[15:0], 16'b0} :
                                            pcplus4;
    assign pcsrc    = otcons[`PCSrc +: 2];
    assign brtype   = otcons[`BrType +: 2];
    assign pcplus4  = pc + 32'd4;
    assign pcjump   = {pcplus4[31:28], instr[25:0], 2'b00};
    assign pcbranch = pcplus4 + (signimm << 2);
    assign brcond = (brtype == 2'b00) ? zero :
                    (brtype == 2'b01) ? ~zero :
                    (brtype == 2'b10) ? (zero | aluresult[31]) :
                                        (~zero & ~aluresult[31]);
    assign br_taken = (pcsrc == 2'b10) && brcond;
    assign pcnext = (pcsrc == 2'b11) ? rs_val :
                    (pcsrc == 2'b01) ? pcjump :
                    (pcsrc == 2'b10) ? (br_taken ? pcbranch : pcplus4) :
                                       pcplus4;

endmodule
