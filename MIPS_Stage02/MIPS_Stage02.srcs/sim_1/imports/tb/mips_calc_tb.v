`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: mips_calc_tb
// Description: Functional testbench for the MIPS-software scientific calculator.
//              Active-high one-hot 4x4 keypad pulses drive mips_calc_top.
//              Status transitions are observed, so the testbench can wait for
//              the slow software to finish instead of relying on fixed delays.
//////////////////////////////////////////////////////////////////////////////////

module mips_calc_tb();

    reg clk;
    reg rst_n;
    reg [3:0] kp1_r, kp1_c, kp2_r, kp2_c;
    wire [15:0] real_int, real_frac;
    wire [7:0]  imag_int, imag_frac;
    wire [1:0]  status;
    integer errors;

    mips_calc_top dut(
        .clk(clk), .rst_n(rst_n),
        .kp1_r(kp1_r), .kp1_c(kp1_c),
        .kp2_r(kp2_r), .kp2_c(kp2_c),
        .real_int(real_int), .real_frac(real_frac),
        .imag_int(imag_int), .imag_frac(imag_frac),
        .status(status)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    reg status1_seen;
    reg busy_seen;
    reg solve_seen;
    reg [31:0] min_sp;
    reg        sp_monitor;

    always @(posedge clk) begin
        if (!rst_n) begin
            status1_seen <= 1'b0;
            busy_seen    <= 1'b0;
            solve_seen   <= 1'b0;
        end else begin
            if (status == 2'b01)
                status1_seen <= 1'b1;
            if ((status == 2'b01) || (status == 2'b11))
                busy_seen <= 1'b1;
            if (status == 2'b10)
                solve_seen <= 1'b1;
            if (sp_monitor && (dut.u_core.rf.rf[29] < min_sp))
                min_sp <= dut.u_core.rf.rf[29];
        end
    end

    task clear_flags;
        begin
            @(negedge clk);
            status1_seen = 1'b0;
            busy_seen    = 1'b0;
            solve_seen   = 1'b0;
        end
    endtask

    task press_key;
        input [4:0] id;
        input integer gap;
        begin
            @(negedge clk);
            if (id[4] == 1'b0) begin
                kp1_r = 4'b0001 << id[3:2];
                kp1_c = 4'b0001 << id[1:0];
                kp2_r = 4'b0000;
                kp2_c = 4'b0000;
            end else begin
                kp2_r = 4'b0001 << id[3:2];
                kp2_c = 4'b0001 << id[1:0];
                kp1_r = 4'b0000;
                kp1_c = 4'b0000;
            end
            repeat (4) @(negedge clk);
            kp1_r = 4'b0000; kp1_c = 4'b0000;
            kp2_r = 4'b0000; kp2_c = 4'b0000;
            repeat (4) @(negedge clk);
            repeat (gap) @(posedge clk);
        end
    endtask

    task press_calc_expr;
        integer n;
        begin
            clear_flags;
            press_key(5'd12, 0);
            n = 0;
            while ((!busy_seen) && (n < 200000)) begin
                @(posedge clk);
                n = n + 1;
            end
            if (!busy_seen) begin
                errors = errors + 1;
                $display("TIMEOUT waiting for expression busy (status=%b)", status);
            end
            n = 0;
            while (((status !== 2'b00) && (status !== 2'b11)) && (n < 5000000)) begin
                @(posedge clk);
                n = n + 1;
            end
            if ((status !== 2'b00) && (status !== 2'b11)) begin
                errors = errors + 1;
                $display("TIMEOUT waiting for expression done (status=%b)", status);
            end
        end
    endtask

    task press_calc_eq_first;
        integer n;
        begin
            clear_flags;
            press_key(5'd12, 0);
            n = 0;
            while ((status !== 2'b01) && (status !== 2'b11) && (n < 200000)) begin
                @(posedge clk);
                n = n + 1;
            end
            if ((status !== 2'b01) && (status !== 2'b11)) begin
                errors = errors + 1;
                $display("TIMEOUT waiting for equation form (status=%b)", status);
            end
        end
    endtask

    task press_calc_eq_second;
        integer n;
        begin
            @(negedge clk);
            solve_seen = 1'b0;
            press_key(5'd12, 0);
            n = 0;
            while ((!solve_seen) && (status !== 2'b11) && (n < 3000000)) begin
                @(posedge clk);
                n = n + 1;
            end
            if ((!solve_seen) && (status !== 2'b11)) begin
                errors = errors + 1;
                $display("TIMEOUT waiting for equation status 10 (status=%b)", status);
            end
            n = 0;
            while (((status !== 2'b00) && (status !== 2'b11)) && (n < 10000000)) begin
                @(posedge clk);
                n = n + 1;
            end
            if ((status !== 2'b00) && (status !== 2'b11)) begin
                errors = errors + 1;
                $display("TIMEOUT waiting for equation done (status=%b)", status);
            end
        end
    endtask

    task check_result;
        input [31:0] expected_real;
        input [15:0] expected_imag;
        input [1:0]  expected_status;
        input [8*24-1:0] name;
        begin
            if ({real_int, real_frac} !== expected_real) begin
                errors = errors + 1;
                $display("FAIL %s real=%h expected=%h",
                         name, {real_int, real_frac}, expected_real);
            end else
                $display("PASS %s real=%h", name, {real_int, real_frac});

            if ({imag_int, imag_frac} !== expected_imag) begin
                errors = errors + 1;
                $display("FAIL %s imag=%h expected=%h",
                         name, {imag_int, imag_frac}, expected_imag);
            end else
                $display("PASS %s imag=%h", name, {imag_int, imag_frac});

            if (status !== expected_status) begin
                errors = errors + 1;
                $display("FAIL %s status=%b expected=%b",
                         name, status, expected_status);
            end else
                $display("PASS %s status=%b", name, status);
        end
    endtask

    task check_error;
        input [8*24-1:0] name;
        begin
            if (status !== 2'b11) begin
                errors = errors + 1;
                $display("FAIL %s status=%b expected=11", name, status);
            end else
                $display("PASS %s status=11", name);
        end
    endtask

    task press_esc;
        begin
            press_key(5'd28, 500);
        end
    endtask

    initial begin
        errors = 0;
        min_sp = 32'h80001F00;
        sp_monitor = 1'b0;
        kp1_r = 4'b0000; kp1_c = 4'b0000;
        kp2_r = 4'b0000; kp2_c = 4'b0000;
        rst_n = 1'b0;
        #20;
        rst_n = 1'b1;

        // Boot: clear .bss (4336 bytes), initialize tables and enter poll loop.
        repeat (20000) @(posedge clk);
        sp_monitor = 1'b1;

        // 1+2
        press_key(5'd0, 200);   // 1
        press_key(5'd3, 200);   // +
        press_key(5'd1, 200);   // 2
        press_calc_expr;
        check_result(32'h00030000, 16'h0000, 2'b00, "1+2");
        if (!status1_seen) begin
            errors = errors + 1;
            $display("FAIL 1+2 did not show status 01 while busy");
        end else
            $display("PASS 1+2 status 01 observed");

        // 1+2*3
        press_key(5'd0, 200);   // 1
        press_key(5'd3, 200);   // +
        press_key(5'd1, 200);   // 2
        press_key(5'd11, 200);  // *
        press_key(5'd2, 200);   // 3
        press_calc_expr;
        check_result(32'h00070000, 16'h0000, 2'b00, "1+2*3");

        // sin(1) -- uses keypad 2 function key
        press_key(5'd16, 200);  // sin
        press_key(5'd21, 200);  // (
        press_key(5'd0, 200);   // 1
        press_key(5'd22, 200);  // )
        press_calc_expr;
        check_result(32'h0000d76b, 16'h0000, 2'b00, "sin(1)");

        // 2i
        press_key(5'd1, 200);   // 2
        press_key(5'd29, 200);  // i
        press_calc_expr;
        check_result(32'h00000000, 16'h0200, 2'b00, "2i");

        // (1+i)*(1-i)
        press_key(5'd21, 200); press_key(5'd0, 200); press_key(5'd3, 200);
        press_key(5'd29, 200); press_key(5'd22, 200); press_key(5'd11, 200);
        press_key(5'd21, 200); press_key(5'd0, 200); press_key(5'd7, 200);
        press_key(5'd29, 200); press_key(5'd22, 200);
        press_calc_expr;
        check_result(32'h00020000, 16'h0000, 2'b00, "(1+i)*(1-i)");

        // divide by zero -> status 11, then ESC -> status 00
        press_key(5'd0, 200);   // 1
        press_key(5'd15, 200);  // /
        press_key(5'd13, 200);  // 0
        press_calc_expr;
        check_error("1/0");
        press_esc;
        if (status !== 2'b00) begin
            errors = errors + 1;
            $display("FAIL ESC did not clear status 11 (status=%b)", status);
        end else
            $display("PASS ESC cleared status 11");

        // equation x*x - 2 = 0 with initial 1.5
        press_key(5'd30, 200);  // x
        press_key(5'd11, 200);  // *
        press_key(5'd30, 200);  // x
        press_key(5'd7, 200);   // -
        press_key(5'd1, 200);   // 2
        press_key(5'd31, 200);  // =
        press_key(5'd13, 200);  // 0
        press_calc_eq_first;
        if (status !== 2'b01) begin
            errors = errors + 1;
            $display("FAIL equation form status=%b expected=01", status);
        end else
            $display("PASS equation form status=01");

        press_key(5'd0, 200);   // 1
        press_key(5'd14, 200);  // .
        press_key(5'd5, 200);   // 5
        press_calc_eq_second;
        if (!solve_seen) begin
            errors = errors + 1;
            $display("FAIL equation did not show status 10");
        end else
            $display("PASS equation status 10 observed");
        check_result(32'h00016a0a, 16'h0000, 2'b00, "x*x-2=0");

        $display("Minimum stack pointer = %h", min_sp);
        if (min_sp <= 32'h800010f0) begin
            errors = errors + 1;
            $display("FAIL stack collided with .bss");
        end

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule
