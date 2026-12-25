`timescale 1ns/1ps

module top_module_tb;

    logic        clk;
    logic        reset;

    // Debug outputs
    logic [31:0] debug_pc;
    logic [31:0] debug_instruction;
    logic [31:0] debug_alu_result;

    int errors = 0;

    // Pipeline event counters
    int stall_count = 0;
    int redirect_count = 0;

    //===========================================================
    // DUT
    //===========================================================
    top_module dut (
        .clk               (clk),
        .reset             (reset),
        .debug_pc          (debug_pc),
        .debug_instruction (debug_instruction),
        .debug_alu_result  (debug_alu_result)
    );

    //===========================================================
    // Clock Generation: 10 ns period
    //===========================================================
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    //===========================================================
    // Monitor Pipeline Events
    //===========================================================
    always @(posedge clk) begin
        if (reset) begin
            if (dut.stall)
                stall_count++;

            if (dut.ex_redirect)
                redirect_count++;
        end
    end

    //===========================================================
    // Timeout Protection
    //===========================================================
    initial begin 
        #5000;

        $display("---------------------------------------");
        $display("SIMULATION TIMEOUT");
        $display("PC              = %h", debug_pc);
        $display("Instruction     = %h", debug_instruction);
        $display("ALU Result      = %h", debug_alu_result);
        $display("Valid EX        = %b", dut.valid_ex);
        $display("Valid MEM       = %b", dut.valid_mem);
        $display("Valid WB        = %b", dut.valid_wb);
        $display("Stall           = %b", dut.stall);
        $display("EX Redirect     = %b", dut.ex_redirect);
        $display("JAL Register 31 = %h", dut.rf_inst.regs[31]);
        $display("---------------------------------------");

        $fatal(1, "Simulation timed out.");
    end

    //===========================================================
    // Main Test Sequence
    //===========================================================
    initial begin

        // Active-low reset
        reset = 1'b0;

        repeat (2) @(negedge clk);

        reset = 1'b1;

        // Wait for JAL/JR execution to complete.
        // Keep the original program completion condition.
        wait (
            dut.rf_inst.regs[31] === 32'h00000084 &&
            debug_pc === 32'h00000088
        );

        // Allow the pipeline to drain.
        repeat (8) @(posedge clk);
        #1;

        $display("");
        $display("=======================================");
        $display("       PIPELINED CPU TESTING");
        $display("=======================================");

        //=======================================================
        // TEST 1: Arithmetic and Logic Instructions
        //=======================================================
        if (
            dut.rf_inst.regs[1] === 32'd5  &&
            dut.rf_inst.regs[2] === 32'd10 &&
            dut.rf_inst.regs[3] === 32'd15 &&
            dut.rf_inst.regs[4] === 32'd5  &&
            dut.rf_inst.regs[5] === 32'd0  &&
            dut.rf_inst.regs[6] === 32'd15 &&
            dut.rf_inst.regs[7] === 32'd2  &&
            dut.rf_inst.regs[8] === 32'd1
        ) begin
            $display("TEST 1: PASS - Arithmetic and Logic");
        end
        else begin
            $error("TEST 1: FAIL - Arithmetic and Logic");
            $display("r1=%h r2=%h r3=%h r4=%h",
                dut.rf_inst.regs[1], dut.rf_inst.regs[2],
                dut.rf_inst.regs[3], dut.rf_inst.regs[4]);
            $display("r5=%h r6=%h r7=%h r8=%h",
                dut.rf_inst.regs[5], dut.rf_inst.regs[6],
                dut.rf_inst.regs[7], dut.rf_inst.regs[8]);
            errors++;
        end

        //=======================================================
        // TEST 2: Memory Instructions (LW and SW)
        //=======================================================
        if (
            dut.rf_inst.regs[9] === 32'd15 &&
            dut.rf_inst.regs[18] === 32'd15 &&
            dut.dmem_inst.mem[0] === 32'd15 &&
            dut.dmem_inst.mem[1] === 32'd15 &&
            dut.dmem_inst.mem[2] === 32'd15
        ) begin
            $display("TEST 2: PASS - LW and SW");
        end
        else begin
            $error("TEST 2: FAIL - LW and SW");
            $display("r9=%h r18=%h",
                dut.rf_inst.regs[9], dut.rf_inst.regs[18]);
            $display("mem0=%h mem1=%h mem2=%h",
                dut.dmem_inst.mem[0], dut.dmem_inst.mem[1],
                dut.dmem_inst.mem[2]);
            errors++;
        end

        //=======================================================
        // TEST 3: Branch Instructions (BEQ and BLEZ) 
        //=======================================================
        if (
            dut.rf_inst.regs[10] === 32'd7 &&
            dut.rf_inst.regs[20] === 32'd0 &&
            dut.rf_inst.regs[21] === 32'd1
        ) begin
            $display("TEST 3: PASS - BEQ and BLEZ");
        end
        else begin
            $error("TEST 3: FAIL - BEQ and BLEZ");
            $display("r10=%h r20=%h r21=%h",
                dut.rf_inst.regs[10], dut.rf_inst.regs[20],
                dut.rf_inst.regs[21]);
            errors++;
        end

        //=======================================================
        // TEST 4: SLT and Negative Values
        //=======================================================
        if (
            dut.rf_inst.regs[11] === 32'd0 &&
            dut.rf_inst.regs[12] === 32'hFFFFFFFB &&
            dut.rf_inst.regs[13] === 32'd1 &&
            dut.rf_inst.regs[14] === 32'hFFFFFFFF &&
            dut.rf_inst.regs[15] === 32'h00008000
        ) begin
            $display("TEST 4: PASS - SLT and Negative Values");
        end
        else begin
            $error("TEST 4: FAIL - SLT and Negative Values");
            $display("r11=%h r12=%h r13=%h r14=%h r15=%h",
                dut.rf_inst.regs[11], dut.rf_inst.regs[12],
                dut.rf_inst.regs[13], dut.rf_inst.regs[14],
                dut.rf_inst.regs[15]);
            errors++;
        end

        //=======================================================
        // TEST 5: LWINC
        //=======================================================
        if (
            dut.rf_inst.regs[22] === 32'd12 &&
            dut.rf_inst.regs[23] === 32'd15 &&
            dut.rf_inst.regs[24] === 32'd15
        ) begin
            $display("TEST 5: PASS - LWINC");
        end
        else begin
            $error("TEST 5: FAIL - LWINC");
            $display("r22=%h r23=%h r24=%h",
                dut.rf_inst.regs[22], dut.rf_inst.regs[23],
                dut.rf_inst.regs[24]);
            errors++;
        end

        //=======================================================
        // TEST 6: JAL and JR
        //=======================================================
        if (
            dut.rf_inst.regs[31] === 32'h00000084 &&
            dut.rf_inst.regs[25] === 32'd1
        ) begin
            $display("TEST 6: PASS - JAL and JR");
        end
        else begin
            $error("TEST 6: FAIL - JAL and JR");
            $display("r31=%h r25=%h",
                dut.rf_inst.regs[31], dut.rf_inst.regs[25]);
            errors++;
        end

        //=======================================================
        // TEST 7: Pipeline Hazard Handling
        //=======================================================
        if (stall_count > 0) begin
            $display("TEST 7: PASS - Load-use stall detected");
        end
        else begin
            $error("TEST 7: FAIL - No load-use stall detected");
            errors++;
        end

        //=======================================================
        // TEST 8: Pipeline Redirect Handling
        //=======================================================
        if (redirect_count > 0) begin
            $display("TEST 8: PASS - Branch/Jump redirect detected");
        end
        else begin
            $error("TEST 8: FAIL - No redirect detected");
            errors++;
        end

        //=======================================================
        // FINAL RESULTS
        //=======================================================
        $display("");
        $display("---------------------------------------");
        $display("Pipeline Stall Count    = %0d", stall_count);
        $display("Pipeline Redirect Count = %0d", redirect_count);
        $display("---------------------------------------");

        if (errors == 0) begin
            $display("CPU TESTING FINISHED: ALL 8 TESTS PASSED.");
            $display("=======================================");
        end
        else begin
            $fatal(1,
                "CPU TESTING FINISHED WITH %0d FAILED TEST GROUP(S).",
                errors);
        end

        $finish;
    end

endmodule
