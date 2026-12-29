`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: mips_calc_top
// Description: final MIPS-software scientific calculator top level.
//              Two 4x4 keypads feed a hardware key FIFO; the MIPS program
//              reads the FIFO through memory-mapped I/O and writes the result
//              and status registers through the same window.
//////////////////////////////////////////////////////////////////////////////////

module mips_calc_top(
    input  clk,
    input  rst_n,
    input  [3:0] kp1_r,
    input  [3:0] kp1_c,
    input  [3:0] kp2_r,
    input  [3:0] kp2_c,
    output [15:0] real_int,
    output [15:0] real_frac,
    output [7:0]  imag_int,
    output [7:0]  imag_frac,
    output [1:0]  status
    );

    wire [4:0] key_head;
    wire       key_nonempty;
    wire       key_full;
    wire       key_overflow;
    wire [7:0] key_count;
    wire       key_pop;
    wire       key_flush;

    keypad_fifo u_keypad(
        .clk(clk), .rst_n(rst_n),
        .kp1_r(kp1_r), .kp1_c(kp1_c),
        .kp2_r(kp2_r), .kp2_c(kp2_c),
        .pop(key_pop), .flush(key_flush),
        .head_key(key_head), .nonempty(key_nonempty),
        .full(key_full), .overflow(key_overflow), .count(key_count)
    );

    wire [31:0] io_rdata;
    wire [31:0] io_addr;
    wire        io_we;
    wire        io_load;
    wire [31:0] io_wdata;
    wire [31:0] out_real;
    wire [31:0] out_imag;
    wire [1:0]  out_status;

    calc_io u_io(
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_we(io_we), .io_load(io_load),
        .io_wdata(io_wdata), .io_rdata(io_rdata),
        .key_head(key_head), .key_nonempty(key_nonempty),
        .key_full(key_full), .key_overflow(key_overflow),
        .key_count(key_count),
        .key_pop(key_pop), .key_flush(key_flush),
        .out_real(out_real), .out_imag(out_imag), .out_status(out_status)
    );

    mips_calc_core u_core(
        .clk(clk), .rst_n(rst_n),
        .io_rdata(io_rdata), .io_addr(io_addr),
        .io_we(io_we), .io_load(io_load), .io_wdata(io_wdata),
        .pc_out()
    );

    assign real_int  = out_real[31:16];
    assign real_frac = out_real[15:0];
    assign imag_int  = out_imag[23:16];
    assign imag_frac = out_imag[15:8];
    assign status    = out_status;

endmodule
