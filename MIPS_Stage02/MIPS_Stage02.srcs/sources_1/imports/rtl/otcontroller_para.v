//////////////////////////////////////////////////////////////////////////////////
// HEAD VERILOG FILE
//////////////////////////////////////////////////////////////////////////////////

`define RegDst   0
`define AluSrcA  1
`define AluSrcB  2      // 2 bit: [3:2]  00: R2  01: ExtImm  10: shamt  11: rs
`define MemtoReg 4      // 2 bit: [5:4]  00: ALU  01: dmem    10: lui      11: PC+4
`define PCSrc    6      // 2 bit: [7:6]  00: PC+4 01: PCJump  10: branch  11: rs
`define Link     8      // 1: force A3 = $31 (jal)
`define BrType   9      // 2 bit: [10:9] 00: beq  01: bne  10: blez  11: bgtz
`define ExtZero  11     // 1: zero-extend immediate (andi/ori/xori), 0: sign-extend
