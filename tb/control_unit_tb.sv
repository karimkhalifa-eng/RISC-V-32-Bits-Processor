`timescale 1ns/100ps

module control_unit_tb;

    logic       i_resetn;
    logic [5:0] opcode;
    logic [5:0] funct;
    logic       i_compare_eq;
    logic       i_compare_lez;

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

    int err_cnt;

    control_unit dut (
        .i_resetn(i_resetn),
        .opcode(opcode),
        .funct(funct),
        .i_compare_eq(i_compare_eq),
        .i_compare_lez(i_compare_lez),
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
        .branch_taken(branch_taken)
    );

    task automatic check_cond(input string name, input bit cond);
        if (!cond) begin
            $error("FAIL [%s] at t=%0t", name, $time);
            err_cnt++;
        end else begin
            $display("PASS [%s]", name);
        end
    endtask

    // True when the instruction has no architectural side effects
    // (no register write, no memory access, no jump/branch).
    function automatic bit is_nop();
        return !o_wreg && !o_wmem && !mem_read && !mem2reg &&
               !jump && !jal && !jr && !lwinc && !branch_taken;
    endfunction

    initial begin

        err_cnt = 0;

        // Reset active (low)
        i_resetn      = 1'b0;
        opcode        = 6'h00;
        funct         = 6'h20;
        i_compare_eq  = 1'b0;
        i_compare_lez = 1'b0;
        #10;
        check_cond("reset deasserts writes/jumps/branches",
                   !o_wreg && !o_wmem && !mem_read && !jump && !jal && !jr && !lwinc && !branch_taken);

        // Reset must block every instruction type, even with compare flags set
        opcode = 6'h23; #10;
        check_cond("reset blocks lw", is_nop());
        opcode = 6'h2B; #10;
        check_cond("reset blocks sw", is_nop());
        opcode = 6'h03; #10;
        check_cond("reset blocks jal", is_nop());
        opcode = 6'h30; #10;
        check_cond("reset blocks lwinc", is_nop());
        opcode = 6'h04; i_compare_eq = 1'b1; #10;
        check_cond("reset blocks beq", is_nop());
        opcode = 6'h06; i_compare_lez = 1'b1; #10;
        check_cond("reset blocks blez", is_nop());
        i_compare_eq = 1'b0; i_compare_lez = 1'b0;

        // Release reset
        i_resetn = 1'b1;

        // R-type: add (op=0x00, funct=0x20)
        opcode = 6'h00; funct = 6'h20; #10;
        check_cond("R-type add", reg_dst && !aluimm && o_wreg && !o_wmem && !mem2reg && (aluop == 3'b000));

        // R-type: sub (op=0x00, funct=0x22)
        opcode = 6'h00; funct = 6'h22; #10;
        check_cond("R-type sub", reg_dst && !aluimm && o_wreg && (aluop == 3'b001));

        // R-type: and (op=0x00, funct=0x24)
        opcode = 6'h00; funct = 6'h24; #10;
        check_cond("R-type and", reg_dst && !aluimm && o_wreg && (aluop == 3'b010));

        // R-type: or (op=0x00, funct=0x25)
        opcode = 6'h00; funct = 6'h25; #10;
        check_cond("R-type or", reg_dst && !aluimm && o_wreg && (aluop == 3'b011));

        // R-type: slt (op=0x00, funct=0x2A)
        opcode = 6'h00; funct = 6'h2A; #10;
        check_cond("R-type slt", reg_dst && !aluimm && o_wreg && (aluop == 3'b100));

        // R-type with unsupported funct: must NOT write a register (acts as NOP)
        opcode = 6'h00; funct = 6'h3F; #10;
        check_cond("R-type unsupported funct (0x3F) -> no reg write",
                   !o_wreg && !o_wmem && !mem_read && !jump && !jal && !jr && !lwinc &&
                   !branch_taken && (aluop == 3'b000));

        // Another unsupported funct (e.g., 0x21 = addu, not in our ISA)
        opcode = 6'h00; funct = 6'h21; #10;
        check_cond("R-type unsupported funct (0x21) -> no reg write", is_nop());

        // All-zero instruction (sll $0,$0,0 / NOP): must not change any state
        opcode = 6'h00; funct = 6'h00; #10;
        check_cond("NOP (32'h00000000) -> no side effects", is_nop() && (aluop == 3'b000));

        // jr (op=0x00, funct=0x08)
        opcode = 6'h00; funct = 6'h08; #10;
        check_cond("jr", jr && !o_wreg && !o_wmem && !jump && !branch_taken);

        // addi (op=0x08)
        opcode = 6'h08; funct = 6'h00; #10;
        check_cond("addi", !reg_dst && aluimm && signext && o_wreg && !mem2reg && (aluop == 3'b000));

        // andi (op=0x0C) -> zero-extend (signext=0)
        opcode = 6'h0C; #10;
        check_cond("andi", !reg_dst && aluimm && !signext && o_wreg && (aluop == 3'b010));

        // lw (op=0x23)
        opcode = 6'h23; #10;
        check_cond("lw", !reg_dst && aluimm && signext && mem_read && mem2reg && o_wreg && !o_wmem && (aluop == 3'b000));

        // sw (op=0x2B)
        opcode = 6'h2B; #10;
        check_cond("sw", aluimm && signext && o_wmem && !o_wreg && !mem_read && (aluop == 3'b000));

        // beq taken vs not taken (op=0x04)
        opcode = 6'h04; i_compare_eq = 1'b1; #10;
        check_cond("beq taken", branch_taken && !o_wreg && !o_wmem && (aluop == 3'b001));
        i_compare_eq = 1'b0; #10;
        check_cond("beq not taken", !branch_taken);

        // beq must ignore the blez flag
        i_compare_lez = 1'b1; #10;
        check_cond("beq ignores lez flag", !branch_taken);
        i_compare_lez = 1'b0;

        // blez taken vs not taken (op=0x06)
        opcode = 6'h06; i_compare_lez = 1'b1; #10;
        check_cond("blez taken", branch_taken && signext && !o_wreg && !o_wmem);
        i_compare_lez = 1'b0; #10;
        check_cond("blez not taken", !branch_taken);

        // blez must ignore the beq flag
        i_compare_eq = 1'b1; #10;
        check_cond("blez ignores eq flag", !branch_taken);
        i_compare_eq = 1'b0;

        // j (op=0x02)
        opcode = 6'h02; #10;
        check_cond("j", jump && !jal && !o_wreg && !o_wmem);

        // jal (op=0x03)
        opcode = 6'h03; #10;
        check_cond("jal", jump && jal && o_wreg && !o_wmem);

        // lwinc (op=0x30)
        opcode = 6'h30; #10;
        check_cond("lwinc", lwinc && !reg_dst && aluimm && signext && mem_read && mem2reg && o_wreg && !o_wmem && (aluop == 3'b000));

        // Unsupported opcode: must act as a NOP, even with compare flags set
        opcode = 6'h3F; funct = 6'h20; i_compare_eq = 1'b1; i_compare_lez = 1'b1; #10;
        check_cond("unsupported opcode (0x3F) -> NOP", is_nop());
        i_compare_eq = 1'b0; i_compare_lez = 1'b0;

        if (err_cnt == 0)
            $display("ALL CONTROL_UNIT TESTS PASSED!");
        else
            $fatal(1, "CONTROL_UNIT FAILED with %0d errors", err_cnt);

        $finish;
    end

endmodule
