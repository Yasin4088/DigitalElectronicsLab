`timescale 1ns / 1ps

module tb_pc;

    reg clk;
    reg rst;
    reg en;

    wire [31:0] pc;
    wire [31:0] next_pc;

    assign next_pc = pc + 32'd4;

    pc_reg dut(
        .clk(clk),
        .rst(rst),
        .en(en),
        .next_pc(next_pc),
        .pc(pc)
    );

    // 时钟信号，周期10ns
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst = 1;
        en  = 0;

        #20;
        rst = 0;  // 解除复位
        en  = 1;  // 开启计数

        #80;
        $finish;
    end

endmodule
