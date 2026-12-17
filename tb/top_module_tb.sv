module cpu_top_tb;

logic clk;
logic reset;

// CPU
cpu_top dut (
    .clk(clk),
    .reset(reset)
);


// Generate clock
initial begin
    clk = 0;
    forever begin
        #5;
        clk = ~clk;
    end
end


// Main test sequence
initial begin

    // Initialize
    reset = 1;

    #10;
    reset = 0;

    // Allow CPU to execute the program
    // Program reaches the HALT loop at address 0x88
    wait (dut.pc == 32'h00000088);

    // Allow the final instruction to settle
    #1;


    //=======================================================
    // TEST 1: Arithmetic and logic instructions
    //=======================================================

    if (dut.rf_inst.regs[1] == 5 &&
        dut.rf_inst.regs[2] == 10 &&
        dut.rf_inst.regs[3] == 15 &&
        dut.rf_inst.regs[4] == 5 &&
        dut.rf_inst.regs[5] == 0 &&
        dut.rf_inst.regs[6] == 15 &&
        dut.rf_inst.regs[7] == 2 &&
        dut.rf_inst.regs[8] == 1)

        $display("TEST 1: PASS - Arithmetic and logic");

    else
        $error("TEST 1: FAIL - Arithmetic and logic");


    //==================================================
    // TEST 2: Memory instructions
    //==================================================

    if (dut.rf_inst.regs[9] == 15 &&
        dut.rf_inst.regs[18] == 15 &&
        dut.dmem_inst.mem[0] == 15 &&
        dut.dmem_inst.mem[1] == 15 &&
        dut.dmem_inst.mem[2] == 15)

        $display("TEST 2: PASS - LW and SW");

    else
        $error("TEST 2: FAIL - Memory instructions");


    //=======================================================
    // TEST 3: Branch instructions
    //=======================================================

    if (dut.rf_inst.regs[10] == 7 &&
        dut.rf_inst.regs[20] == 0 &&
        dut.rf_inst.regs[21] == 1)

        $display("TEST 3: PASS - BEQ and BLEZ");

    else
        $error("TEST 3: FAIL - Branch instructions");


    //=======================================================
    // TEST 4: SLT and negative values
    //=======================================================

    if (dut.rf_inst.regs[11] == 0 &&
        dut.rf_inst.regs[12] == 32'hFFFFFFFB &&
        dut.rf_inst.regs[13] == 1 &&
        dut.rf_inst.regs[14] == 32'hFFFFFFFF &&
        dut.rf_inst.regs[15] == 32'h00008000)

        $display("TEST 4: PASS - SLT and negative values");

    else
        $error("TEST 4: FAIL - SLT and negative values");


    //==============================================
    // TEST 5: LWINC
    //==============================================

    if (dut.rf_inst.regs[22] == 12 &&
        dut.rf_inst.regs[23] == 15 &&
        dut.rf_inst.regs[24] == 15)

        $display("TEST 5: PASS - LWINC");

    else
        $error("TEST 5: FAIL - LWINC");


    //=======================================================
    // TEST 6: JAL and JR
    //=======================================================

    if (dut.rf_inst.regs[31] == 32'h00000084 &&
        dut.rf_inst.regs[25] == 1)

        $display("TEST 6: PASS - JAL and JR");

    else
        $error("TEST 6: FAIL - JAL and JR");
  
    $display("CPU TESTING FINISHED");
  
    $finish;

end

endmodule
