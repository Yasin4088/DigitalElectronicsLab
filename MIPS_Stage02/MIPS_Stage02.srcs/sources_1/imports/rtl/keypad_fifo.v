`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: keypad_fifo
// Description: two 4x4 keypads -> 128-entry FIFO of 5-bit key IDs.
//              Rows/columns are active-high one-hot direct pulses.
//              One key event is queued per press; the FIFO is read through
//              the MIPS memory-mapped I/O window.
//////////////////////////////////////////////////////////////////////////////////

module keypad_fifo(
    input  clk,
    input  rst_n,
    input  [3:0] kp1_r,
    input  [3:0] kp1_c,
    input  [3:0] kp2_r,
    input  [3:0] kp2_c,
    input  pop,
    input  flush,
    output [4:0] head_key,
    output       nonempty,
    output       full,
    output       overflow,
    output [7:0] count
    );

    function is_onehot4;
        input [3:0] v;
        begin
            is_onehot4 = (v == 4'b0001) || (v == 4'b0010) ||
                         (v == 4'b0100) || (v == 4'b1000);
        end
    endfunction

    function [1:0] idx4;
        input [3:0] v;
        begin
            case (v)
                4'b0001: idx4 = 2'd0;
                4'b0010: idx4 = 2'd1;
                4'b0100: idx4 = 2'd2;
                4'b1000: idx4 = 2'd3;
                default: idx4 = 2'd0;
            endcase
        end
    endfunction

    // two-stage input synchronizers
    reg [3:0] r1_s1, r1_s2, c1_s1, c1_s2;
    reg [3:0] r2_s1, r2_s2, c2_s1, c2_s2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r1_s1 <= 4'd0; r1_s2 <= 4'd0;
            c1_s1 <= 4'd0; c1_s2 <= 4'd0;
            r2_s1 <= 4'd0; r2_s2 <= 4'd0;
            c2_s1 <= 4'd0; c2_s2 <= 4'd0;
        end else begin
            r1_s1 <= kp1_r; r1_s2 <= r1_s1;
            c1_s1 <= kp1_c; c1_s2 <= c1_s1;
            r2_s1 <= kp2_r; r2_s2 <= r2_s1;
            c2_s1 <= kp2_c; c2_s2 <= c2_s1;
        end
    end

    wire k1_ok, k2_ok;
    wire [4:0] cur_id;
    wire       cur_valid;

    assign k1_ok = is_onehot4(r1_s2) && is_onehot4(c1_s2);
    assign k2_ok = is_onehot4(r2_s2) && is_onehot4(c2_s2);

    assign cur_valid = k1_ok || k2_ok;
    assign cur_id = k1_ok ? {1'b0, idx4(r1_s2), idx4(c1_s2)} :
                            {1'b1, idx4(r2_s2), idx4(c2_s2)};

    reg       prev_valid;
    reg [4:0] prev_id;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            prev_valid <= 1'b0;
            prev_id    <= 5'd0;
        end else begin
            prev_valid <= cur_valid;
            prev_id    <= cur_id;
        end
    end

    wire key_valid;
    wire [4:0] key_id;
    assign key_valid = cur_valid && (!prev_valid || (cur_id != prev_id));
    assign key_id = cur_id;

    // 128-entry FIFO
    localparam DEPTH = 128;
    reg [4:0] fifo [0:DEPTH-1];
    reg [6:0] wptr, rptr;
    reg [7:0] fcount;
    reg       foverflow;

    assign head_key = fifo[rptr];
    assign nonempty = (fcount != 8'd0);
    assign full     = (fcount == 8'd128);
    assign overflow = foverflow;
    assign count    = fcount;

    wire pop_ok;
    wire push_ok;
    assign pop_ok  = pop && (fcount != 8'd0);
    assign push_ok = key_valid && ((!full) || pop_ok);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wptr      <= 7'd0;
            rptr      <= 7'd0;
            fcount    <= 8'd0;
            foverflow <= 1'b0;
        end else if (flush) begin
            wptr      <= 7'd0;
            rptr      <= 7'd0;
            fcount    <= 8'd0;
            foverflow <= 1'b0;
        end else begin
            if (push_ok) begin
                fifo[wptr] <= key_id;
                wptr <= wptr + 7'd1;
            end else if (key_valid) begin
                foverflow <= 1'b1;
            end
            if (pop_ok)
                rptr <= rptr + 7'd1;

            case ({push_ok, pop_ok})
                2'b10: fcount <= fcount + 8'd1;
                2'b01: fcount <= fcount - 8'd1;
                default: fcount <= fcount;
            endcase
        end
    end

endmodule
