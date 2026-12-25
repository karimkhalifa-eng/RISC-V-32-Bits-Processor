
`timescale 1ns/100ps

module control_unit_tb;

    logic       i_resetn;
    logic [5:0] opcode;
    logic [5:0] funct;

    logic [2:0] aluop;
    logic       aluimm;
    logic       signext;
    logic       reg_dst;
    logic       o_wreg;
    logic       o_wmem;
    logic       mem_read;
    logic       mem2reg;
    logic       jump;
    logic       jal;
    logic       jr;
    logic       lwinc;
    logic       branch_taken;
    logic       inst_valid;
    logic       blez;

    int err_cnt;

    //===========================================================
    // DUT
    //===========================================================
    control_unit dut (
        .i_resetn(i_resetn),
        .opcode(opcode),
        .funct(funct),

        .aluop(aluop),
        .aluimm(aluimm),
        .signext(signext),
        .reg_dst(reg_dst),
        .o_wreg(o_wreg),
        .o_wmem(o_wmem),
        .mem_read(mem_read),
        .mem2reg(mem2reg),
        .jump(jump),
        .jal(jal),
        .jr(jr),
        .lwinc(lwinc),
        .branch_taken(branch_taken),
        .inst_valid(inst_valid),
        .blez(blez)
    );

    //===========================================================
    // CHECK TASK
    //===========================================================
    task automatic check_cond(input string name, input bit cond);
        if (!cond) begin
            $error("FAIL [%s] at t=%0t", name, $time);
            err_cnt++;
        end
        else begin
            $display("PASS [%s]", name);
        end
    endtask

    //===========================================================
    // NOP CHECK FUNCTION
    //===========================================================
    function automatic bit is_nop();
        return !o_wreg && !o_wmem && !mem_read && !mem2reg &&
               !jump && !jal && !jr && !lwinc &&
               !branch_taken && !inst_valid && !blez;
    endfunction

    //===========================================================
    // MAIN TEST SEQUENCE
    //===========================================================
    initial begin

        err_cnt = 0;

        //=======================================================
        // TEST 1: RESET
        //=======================================================
        i_resetn = 1'b0;
        opcode   = 6'h00;
        funct    = 6'h20;

        #10;

        check_cond("reset blocks all control signals",
                   is_nop());

        opcode = 6'h23;
        #10;
        check_cond("reset blocks lw", is_nop());

        opcode = 6'h2B;
        #10;
        check_cond("reset blocks sw", is_nop());

        opcode = 6'h03;
        #10;
        check_cond("reset blocks jal", is_nop());

        opcode = 6'h30;
        #10;
        check_cond("reset blocks lwinc", is_nop());

        opcode = 6'h04;
        #10;
        check_cond("reset blocks beq", is_nop());

        opcode = 6'h06;
        #10;
        check_cond("reset blocks blez", is_nop());

        // Release reset
        i_resetn = 1'b1;

        //=======================================================
        // TEST 2: R-TYPE INSTRUCTIONS
        //=======================================================

        // ADD
        opcode = 6'h00;
        funct  = 6'h20;
        #10;

        check_cond("R-type add",
                   reg_dst && !aluimm && o_wreg &&
                   !o_wmem && !mem2reg &&
                   (aluop == 3'b000) && inst_valid);

        // SUB
        funct = 6'h22;
        #10;

        check_cond("R-type sub",
                   reg_dst && !aluimm && o_wreg &&
                   (aluop == 3'b001) && inst_valid);

        // AND
        funct = 6'h24;
        #10;

        check_cond("R-type and",
                   reg_dst && !aluimm && o_wreg &&
                   (aluop == 3'b010) && inst_valid);

        // OR
        funct = 6'h25;
        #10;

        check_cond("R-type or",
                   reg_dst && !aluimm && o_wreg &&
                   (aluop == 3'b011) && inst_valid);

        // SLT
        funct = 6'h2A;
        #10;

        check_cond("R-type slt",
                   reg_dst && !aluimm && o_wreg &&
                   (aluop == 3'b100) && inst_valid);

        // Unsupported R-type
        funct = 6'h3F;
        #10;

        check_cond("unsupported R-type funct",
                   is_nop() && (aluop == 3'b000));

        // ADDU is unsupported
        funct = 6'h21;
        #10;

        check_cond("unsupported addu funct",
                   is_nop() && (aluop == 3'b000));

        // NOP: 32'h00000000
        funct = 6'h00;
        #10;

        check_cond("NOP instruction",
                   is_nop() && (aluop == 3'b000));

        //=======================================================
        // TEST 3: JR
        //=======================================================
        funct = 6'h08;
        #10;

        check_cond("jr",
                   jr && inst_valid &&
                   !o_wreg && !o_wmem &&
                   !jump && !branch_taken);

        //=======================================================
        // TEST 4: IMMEDIATE INSTRUCTIONS
        //=======================================================

        // ADDI
        opcode = 6'h08;
        #10;

        check_cond("addi",
                   !reg_dst && aluimm && signext &&
                   o_wreg && !mem2reg &&
                   (aluop == 3'b000) && inst_valid);

        // ANDI
        opcode = 6'h0C;
        #10;

        check_cond("andi",
                   !reg_dst && aluimm && !signext &&
                   o_wreg && (aluop == 3'b010) &&
                   inst_valid);

        //=======================================================
        // TEST 5: MEMORY INSTRUCTIONS
        //=======================================================

        // LW
        opcode = 6'h23;
        #10;

        check_cond("lw",
                   !reg_dst && aluimm && signext &&
                   mem_read && mem2reg && o_wreg &&
                   !o_wmem && (aluop == 3'b000) &&
                   inst_valid);

        // SW
        opcode = 6'h2B;
        #10;

        check_cond("sw",
                   aluimm && signext && o_wmem &&
                   !o_wreg && !mem_read &&
                   (aluop == 3'b000) && inst_valid);

        //=======================================================
        // TEST 6: BRANCH INSTRUCTIONS
        //=======================================================

        // BEQ decode
        opcode = 6'h04;
        #10;

        check_cond("beq decode",
                   branch_taken && !blez &&
                   !o_wreg && !o_wmem &&
                   (aluop == 3'b001) && inst_valid);

        // BLEZ decode
        opcode = 6'h06;
        #10;

        check_cond("blez decode",
                   branch_taken && blez &&
                   signext && !o_wreg && !o_wmem &&
                   (aluop == 3'b001) && inst_valid);

        //=======================================================
        // TEST 7: JUMP INSTRUCTIONS
        //=======================================================

        // J
        opcode = 6'h02;
        #10;

        check_cond("j",
                   jump && !jal && !o_wreg &&
                   !o_wmem && inst_valid);

        // JAL
        opcode = 6'h03;
        #10;

        check_cond("jal",
                   jump && jal && o_wreg &&
                   !o_wmem && inst_valid);

        //=======================================================
        // TEST 8: LWINC
        //=======================================================

        opcode = 6'h30;
        #10;

        check_cond("lwinc",
                   lwinc && !reg_dst && aluimm &&
                   signext && mem_read && mem2reg &&
                   o_wreg && !o_wmem &&
                   (aluop == 3'b000) && inst_valid);

        //=======================================================
        // TEST 9: UNSUPPORTED OPCODE
        //=======================================================

        opcode = 6'h3F;
        funct  = 6'h20;
        #10;

        check_cond("unsupported opcode",
                   is_nop() && (aluop == 3'b000));

        //=======================================================
        // FINAL RESULTS
        //=======================================================

        $display("");
        $display("=======================================");
        $display("       CONTROL UNIT TEST RESULTS");
        $display("=======================================");

        if (err_cnt == 0) begin
            $display("ALL CONTROL_UNIT TESTS PASSED!");
        end
        else begin
            $fatal(1,
                   "CONTROL_UNIT FAILED with %0d errors",
                   err_cnt);
        end

        $display("=======================================");

        $finish;

    end

endmodule
