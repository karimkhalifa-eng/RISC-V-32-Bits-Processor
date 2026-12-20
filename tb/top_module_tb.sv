`timescale 1ns/1ps

module top_module_tb;

    logic        clk;
    logic        reset;

    // Debug outputs
    logic [31:0] debug_pc;
    logic [31:0] debug_instruction;
    logic [31:0] debug_alu_result;

    int errors = 0;

    // DUT
    top_module dut (
        .clk               (clk),
        .reset             (reset),
        .debug_pc          (debug_pc),
        .debug_instruction (debug_instruction),
        .debug_alu_result  (debug_alu_result)
    );

    // 10 ns clock period (5 ns half-period)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Guard against infinite wait
    initial begin
        #5000;
        $error("TIMEOUT at t=%0t: PC=%h INST=%h ALU=%h (valid_ex=%b fwd_a=%0d fwd_b=%0d ex_redirect=%b ex_target=%h r31=%h r25=%h)",
               $time, debug_pc, debug_instruction, debug_alu_result,
               dut.valid_ex, dut.fwd_a_sel, dut.fwd_b_sel,
               dut.ex_redirect, dut.ex_target_pc,
               dut.rf_inst.regs[31], dut.rf_inst.regs[25]);
        $fatal(1, "Simulation timed out waiting for JAL/JR completion");
    end

    // Main test sequence
    initial begin
        // Assert active-low reset cleanly
        reset = 1'b0;
        repeat (2) @(negedge clk);
        reset = 1'b1;

        // Wait until jal has written $31 = 0x84 and PC reaches 0x88 after jr return
        wait (dut.rf_inst.regs[31] === 32'h00000084 && debug_pc === 32'h00000088);

        // Drain instructions still in ID / EX / MEM / WB
        repeat (8) @(posedge clk);
        #1;

        //=======================================================
        // TEST 1: Arithmetic and logic instructions
        //=======================================================
        if (dut.rf_inst.regs[1] === 32'd5 &&
            dut.rf_inst.regs[2] === 32'd10 &&
            dut.rf_inst.regs[3] === 32'd15 &&
            dut.rf_inst.regs[4] === 32'd5 &&
            dut.rf_inst.regs[5] === 32'd0 &&
            dut.rf_inst.regs[6] === 32'd15 &&
            dut.rf_inst.regs[7] === 32'd2 &&
            dut.rf_inst.regs[8] === 32'd1) begin
            $display("TEST 1: PASS - Arithmetic and logic");
        end else begin
            $error("TEST 1: FAIL - Arithmetic and logic | r1=%h r2=%h r3=%h r4=%h r5=%h r6=%h r7=%h r8=%h",
                   dut.rf_inst.regs[1], dut.rf_inst.regs[2], dut.rf_inst.regs[3], dut.rf_inst.regs[4],
                   dut.rf_inst.regs[5], dut.rf_inst.regs[6], dut.rf_inst.regs[7], dut.rf_inst.regs[8]);
            errors++;
        end

        //=======================================================
        // TEST 2: Memory instructions (LW and SW)
        //=======================================================
        if (dut.rf_inst.regs[9]  === 32'd15 &&
            dut.rf_inst.regs[18] === 32'd15 &&
            dut.dmem_inst.mem[0] === 32'd15 &&
            dut.dmem_inst.mem[1] === 32'd15 &&
            dut.dmem_inst.mem[2] === 32'd15) begin
            $display("TEST 2: PASS - LW and SW");
        end else begin
            $error("TEST 2: FAIL - LW and SW | r9=%h r18=%h mem0=%h mem1=%h mem2=%h",
                   dut.rf_inst.regs[9], dut.rf_inst.regs[18],
                   dut.dmem_inst.mem[0], dut.dmem_inst.mem[1], dut.dmem_inst.mem[2]);
            errors++;
        end

        //=======================================================
        // TEST 3: Branch instructions (BEQ and BLEZ)
        //=======================================================
        if (dut.rf_inst.regs[10] === 32'd7 &&
            dut.rf_inst.regs[20] === 32'd0 &&
            dut.rf_inst.regs[21] === 32'd1) begin
            $display("TEST 3: PASS - BEQ and BLEZ");
        end else begin
            $error("TEST 3: FAIL - BEQ and BLEZ | r10=%h r20=%h r21=%h",
                   dut.rf_inst.regs[10], dut.rf_inst.regs[20], dut.rf_inst.regs[21]);
            errors++;
        end

        //=======================================================
        // TEST 4: SLT and negative values
        //=======================================================
        if (dut.rf_inst.regs[11] === 32'd0 &&
            dut.rf_inst.regs[12] === 32'hFFFFFFFB &&
            dut.rf_inst.regs[13] === 32'd1 &&
            dut.rf_inst.regs[14] === 32'hFFFFFFFF &&
            dut.rf_inst.regs[15] === 32'h00008000) begin
            $display("TEST 4: PASS - SLT and negative values");
        end else begin
            $error("TEST 4: FAIL - SLT and negative values | r11=%h r12=%h r13=%h r14=%h r15=%h",
                   dut.rf_inst.regs[11], dut.rf_inst.regs[12], dut.rf_inst.regs[13],
                   dut.rf_inst.regs[14], dut.rf_inst.regs[15]);
            errors++;
        end

        //=======================================================
        // TEST 5: LWINC
        //=======================================================
        if (dut.rf_inst.regs[22] === 32'd12 &&
            dut.rf_inst.regs[23] === 32'd15 &&
            dut.rf_inst.regs[24] === 32'd15) begin
            $display("TEST 5: PASS - LWINC");
        end else begin
            $error("TEST 5: FAIL - LWINC | r22=%h r23=%h r24=%h",
                   dut.rf_inst.regs[22], dut.rf_inst.regs[23], dut.rf_inst.regs[24]);
            errors++;
        end

        //=======================================================
        // TEST 6: JAL and JR
        //=======================================================
        if (dut.rf_inst.regs[31] === 32'h00000084 &&
            dut.rf_inst.regs[25] === 32'd1) begin
            $display("TEST 6: PASS - JAL and JR");
        end else begin
            $error("TEST 6: FAIL - JAL and JR | r31=%h r25=%h",
                   dut.rf_inst.regs[31], dut.rf_inst.regs[25]);
            errors++;
        end

        if (errors == 0)
            $display("CPU TESTING FINISHED: ALL 6 TESTS PASSED.");
        else
            $fatal(1, "CPU TESTING FINISHED WITH %0d FAILED TEST GROUP(S).", errors);

        $finish;
    end

endmodule