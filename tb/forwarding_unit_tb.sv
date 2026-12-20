`timescale 1ns/1ps

module forwarding_unit_tb;

    logic       valid_ex;
    logic [4:0] rs_ex;
    logic [4:0] rt_ex;

    logic       mem_fwd1_we;
    logic [4:0] mem_fwd1_addr;
    logic       mem_fwd2_we;
    logic [4:0] mem_fwd2_addr;

    logic       wb_fwd1_we;
    logic [4:0] wb_fwd1_addr;
    logic       wb_fwd2_we;
    logic [4:0] wb_fwd2_addr;

    logic [1:0] fwd_a_sel;
    logic [1:0] fwd_b_sel;

    int errors = 0;

    forwarding_unit dut (
        .valid_ex      (valid_ex),
        .rs_ex         (rs_ex),
        .rt_ex         (rt_ex),
        .mem_fwd1_we   (mem_fwd1_we),
        .mem_fwd1_addr (mem_fwd1_addr),
        .mem_fwd2_we   (mem_fwd2_we),
        .mem_fwd2_addr (mem_fwd2_addr),
        .wb_fwd1_we    (wb_fwd1_we),
        .wb_fwd1_addr  (wb_fwd1_addr),
        .wb_fwd2_we    (wb_fwd2_we),
        .wb_fwd2_addr  (wb_fwd2_addr),
        .fwd_a_sel     (fwd_a_sel),
        .fwd_b_sel     (fwd_b_sel)
    );

    task automatic clear_inputs;
        begin
            valid_ex      = 1'b0;
            rs_ex         = 5'd0;
            rt_ex         = 5'd0;
            mem_fwd1_we   = 1'b0;
            mem_fwd1_addr = 5'd0;
            mem_fwd2_we   = 1'b0;
            mem_fwd2_addr = 5'd0;
            wb_fwd1_we    = 1'b0;
            wb_fwd1_addr  = 5'd0;
            wb_fwd2_we    = 1'b0;
            wb_fwd2_addr  = 5'd0;
            #1;
        end
    endtask

    task automatic check_sel(
        input string       test_name,
        input logic [1:0]  exp_a,
        input logic [1:0]  exp_b
    );
        begin
            #1;
            if ((fwd_a_sel !== exp_a) || (fwd_b_sel !== exp_b)) begin
                $error("[FAIL] %s: got fwd_a_sel=%0d (exp %0d), fwd_b_sel=%0d (exp %0d)",
                       test_name, fwd_a_sel, exp_a, fwd_b_sel, exp_b);
                errors++;
            end else begin
                $display("[PASS] %s: fwd_a_sel=%0d, fwd_b_sel=%0d",
                         test_name, fwd_a_sel, fwd_b_sel);
            end
        end
    endtask

    initial begin
        // 1. No hazards -> 0, 0
        clear_inputs();
        valid_ex = 1'b1;
        rs_ex    = 5'd3;
        rt_ex    = 5'd4;
        check_sel("No hazards", 2'd0, 2'd0);

        // 2. EX/MEM port 1 matches rs_ex -> fwd_a_sel = 1
        clear_inputs();
        valid_ex      = 1'b1;
        rs_ex         = 5'd5;
        rt_ex         = 5'd6;
        mem_fwd1_we   = 1'b1;
        mem_fwd1_addr = 5'd5;
        check_sel("EX/MEM port1 -> rs_ex", 2'd1, 2'd0);

        // 3. EX/MEM port 1 matches rt_ex -> fwd_b_sel = 1
        clear_inputs();
        valid_ex      = 1'b1;
        rs_ex         = 5'd5;
        rt_ex         = 5'd6;
        mem_fwd1_we   = 1'b1;
        mem_fwd1_addr = 5'd6;
        check_sel("EX/MEM port1 -> rt_ex", 2'd0, 2'd1);

        // 4. MEM/WB port 1 matches rs_ex and rt_ex -> 2, 2
        clear_inputs();
        valid_ex     = 1'b1;
        rs_ex        = 5'd7;
        rt_ex        = 5'd8;
        wb_fwd1_we   = 1'b1;
        wb_fwd1_addr = 5'd7;
        wb_fwd2_we   = 1'b1;
        wb_fwd2_addr = 5'd8;
        check_sel("MEM/WB port1->rs, port2->rt", 2'd2, 2'd2);

        // 5. EX/MEM has priority over MEM/WB for same register -> 1
        clear_inputs();
        valid_ex      = 1'b1;
        rs_ex         = 5'd9;
        mem_fwd1_we   = 1'b1;
        mem_fwd1_addr = 5'd9;
        wb_fwd1_we    = 1'b1;
        wb_fwd1_addr  = 5'd9;
        check_sel("EX/MEM priority over MEM/WB", 2'd1, 2'd0);

        // 6. lwinc port 2 (mem_fwd2) matches rs_ex -> 1
        clear_inputs();
        valid_ex      = 1'b1;
        rs_ex         = 5'd10;
        mem_fwd2_we   = 1'b1;
        mem_fwd2_addr = 5'd10;
        check_sel("EX/MEM lwinc port2 -> rs_ex", 2'd1, 2'd0);

        // 7. Register 0 is never forwarded -> 0, 0
        clear_inputs();
        valid_ex      = 1'b1;
        rs_ex         = 5'd0;
        rt_ex         = 5'd0;
        mem_fwd1_we   = 1'b1;
        mem_fwd1_addr = 5'd0;
        wb_fwd1_we    = 1'b1;
        wb_fwd1_addr  = 5'd0;
        check_sel("Ignore r0 forwarding", 2'd0, 2'd0);

        // 8. valid_ex = 0 suppresses forwarding -> 0, 0
        clear_inputs();
        valid_ex      = 1'b0;
        rs_ex         = 5'd11;
        rt_ex         = 5'd12;
        mem_fwd1_we   = 1'b1;
        mem_fwd1_addr = 5'd11;
        wb_fwd1_we    = 1'b1;
        wb_fwd1_addr  = 5'd12;
        check_sel("valid_ex=0 suppresses forward", 2'd0, 2'd0);

        if (errors == 0)
            $display("ALL FORWARDING UNIT TESTS PASSED.");
        else
            $fatal(1, "FORWARDING UNIT TESTBENCH FAILED WITH %0d ERRORS.", errors);

        $finish;
    end

endmodule