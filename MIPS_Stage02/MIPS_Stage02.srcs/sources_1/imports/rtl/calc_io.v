`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: calc_io
// Description: memory-mapped I/O for the MIPS C calculator.
//              0xFFFF0000 KEY_STATUS   {16'b0, count[7:0], 5'b0, overflow, full, nonempty}
//              0xFFFF0004 KEY_DATA     [4:0] FIFO head, read pops the FIFO
//              0xFFFF000C KEY_CTRL     writing bit0 flushes the key FIFO
//              0xFFFF0010 OUT_REAL     Q16.16 real result
//              0xFFFF0014 OUT_IMAG     Q16.16 imaginary result
//              0xFFFF0018 OUT_STATUS   status[1:0]
//////////////////////////////////////////////////////////////////////////////////

module calc_io(
    input  clk,
    input  rst_n,
    input  [31:0] io_addr,
    input         io_we,
    input         io_load,
    input  [31:0] io_wdata,
    output reg [31:0] io_rdata,
    input  [4:0]  key_head,
    input         key_nonempty,
    input         key_full,
    input         key_overflow,
    input  [7:0]  key_count,
    output        key_pop,
    output        key_flush,
    output reg [31:0] out_real,
    output reg [31:0] out_imag,
    output reg [1:0]  out_status
    );

    localparam [31:0] ADDR_KEY_STATUS = 32'hFFFF0000;
    localparam [31:0] ADDR_KEY_DATA   = 32'hFFFF0004;
    localparam [31:0] ADDR_KEY_CTRL   = 32'hFFFF000C;
    localparam [31:0] ADDR_OUT_REAL   = 32'hFFFF0010;
    localparam [31:0] ADDR_OUT_IMAG   = 32'hFFFF0014;
    localparam [31:0] ADDR_OUT_STATUS = 32'hFFFF0018;

    assign key_pop = io_load && (io_addr == ADDR_KEY_DATA);
    assign key_flush = io_we && (io_addr == ADDR_KEY_CTRL) && io_wdata[0];

    always @(*) begin
        io_rdata = 32'd0;
        case (io_addr)
            ADDR_KEY_STATUS: io_rdata = {16'd0, key_count, 5'd0,
                                          key_overflow, key_full, key_nonempty};
            ADDR_KEY_DATA:   io_rdata = {27'd0, key_head};
            ADDR_OUT_REAL:   io_rdata = out_real;
            ADDR_OUT_IMAG:   io_rdata = out_imag;
            ADDR_OUT_STATUS: io_rdata = {30'd0, out_status};
            default:         io_rdata = 32'd0;
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_real   <= 32'd0;
            out_imag   <= 32'd0;
            out_status <= 2'b00;
        end else if (io_we) begin
            case (io_addr)
                ADDR_OUT_REAL:   out_real   <= io_wdata;
                ADDR_OUT_IMAG:   out_imag   <= io_wdata;
                ADDR_OUT_STATUS: out_status <= io_wdata[1:0];
                default: ;
            endcase
        end
    end

endmodule
