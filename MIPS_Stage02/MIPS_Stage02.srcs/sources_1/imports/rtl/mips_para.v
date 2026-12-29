//////////////////////////////////////////////////////////////////////////////////
// HEAD VERILOG FILE

// provide some important AKAs for the PROGRAMME
//////////////////////////////////////////////////////////////////////////////////


`define J 6'h2
`define JAL 6'h3

`define BEQ 6'h4
`define BNE 6'h5
`define BLEZ 6'h6
`define BGTZ 6'h7
`define ADDI 6'h8
`define ADDIU 6'h9
`define SLTI 6'ha
`define SLTIU 6'hb
`define ANDI 6'hc
`define ORI 6'hd
`define XORI 6'he
`define LUI 6'hf
`define LW 6'h23
`define SW 6'h2b

`define R_TYPE 6'h0
`define SLL 6'h0
`define SRL 6'h2
`define SRA 6'h3
`define SLLV 6'h4
`define SRLV 6'h6
`define SRAV 6'h7

`define JR 6'h8     // not use ALU,so alu_op = 4'x
`define JALR 6'h9   // not use ALU,so alu_op = 4'bx

`define ADD 6'h20
`define ADDU 6'h21
`define SUB 6'h22
`define SUBU 6'h23
`define AND 6'h24
`define OR 6'h25
`define XOR 6'h26
`define NOR 6'h27
`define SLT 6'h2a
`define SLTU 6'h2b

// extended arithmetic instructions (scientific calculator)
`define QMUL 6'h30
`define QDIV 6'h31
`define QPOW 6'h32
`define QSIN 6'h33
`define QCOS 6'h34
`define QEXP 6'h35
`define QLN 6'h36
`define QSQRT 6'h37
`define QTAN 6'h38
`define QASIN 6'h39
`define QACOS 6'h3a
`define QATAN 6'h3b
`define QSQ 6'h3c
`define QNEG 6'h3d

// aluop

`define alu_shl 6'h0
`define alu_shr 6'h1
`define alu_sar 6'h2
`define alu_add 6'h3
`define alu_sub 6'h4
`define alu_and 6'h5
`define alu_or 6'h6
`define alu_xor 6'h7
`define alu_nor 6'h8
`define alu_slt 6'h9
`define alu_sltu 6'ha
`define alu_mul 6'hb
`define alu_div 6'hc
`define alu_pow 6'hd
`define alu_sin 6'he
`define alu_cos 6'hf
`define alu_exp 6'h10
`define alu_ln 6'h11
`define alu_sqrt 6'h12
`define alu_tan 6'h13
`define alu_asin 6'h14
`define alu_acos 6'h15
`define alu_atan 6'h16
`define alu_sq 6'h17
`define alu_neg 6'h18
