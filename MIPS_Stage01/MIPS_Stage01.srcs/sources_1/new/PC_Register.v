`timescale 1ns / 1ps

module pc_reg(
    input clk,
    input rst,
    input en,
    input [31:0] next_pc,
    output reg [31:0] pc
);

    always @(posedge clk or posedge rst) begin
        if(rst)
            pc <= 32'd0;
        else if(en)
            pc <= next_pc;
    end

endmodule