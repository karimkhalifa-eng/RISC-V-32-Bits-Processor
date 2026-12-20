module id_ex_tb;
    logic clk;
    logic reset;
    logic flush;
    logic valid;
    logic enable;
    logic valid_in;

    // Data
    logic [31:0] read_data_1;
    logic [31:0] read_data_2;
    logic [31:0] sign_extended_imm;
    logic [31:0] pc_plus4;

    logic [31:0] read_data_1_out;
    logic [31:0] read_data_2_out;
    logic [31:0] sign_extended_imm_out;
    logic [31:0] pc_plus4_out;

    // Register
    logic [4:0] rs;
    logic [4:0] rt;
    logic [4:0] rd;
    logic [5:0] funct;

    logic [4:0] rs_out;
    logic [4:0] rt_out;
    logic [4:0] rd_out;
    logic [5:0] funct_out;

    // Control
    logic [2:0] aluop;
    logic aluimm;
    logic signext;
    logic reg_dst;
    logic o_wreg;
    logic o_wmem;
    logic mem_read;
    logic mem2reg;
    logic blez;
    logic branch_taken;
    logic jump;
    logic jal;
    logic jr;
    logic lwinc;

    logic [2:0] aluop_out;
    logic aluimm_out;
    logic signext_out;
    logic reg_dst_out;
    logic o_wreg_out;
    logic o_wmem_out;
    logic mem_read_out;
    logic mem2reg_out;
    logic blez_out;
    logic branch_taken_out;
    logic jump_out;
    logic jal_out;
    logic jr_out;
    logic lwinc_out;

    id_ex dut (
        .clk(clk),
        .reset(reset),
        .flush(flush),
        .enable(enable),
        .valid_in(valid_in),
        .valid(valid),

        // Data
        .read_data_1(read_data_1),
        .read_data_2(read_data_2),
        .sign_extended_imm(sign_extended_imm),
        .pc_plus4(pc_plus4),

        .read_data_1_out(read_data_1_out),
        .read_data_2_out(read_data_2_out),
        .sign_extended_imm_out(sign_extended_imm_out),
        .pc_plus4_out(pc_plus4_out),

        // Register
        .rs(rs),
        .rt(rt),
        .rd(rd),
        .funct(funct),

        .rs_out(rs_out),
        .rt_out(rt_out),
        .rd_out(rd_out),
        .funct_out(funct_out),

        // Control
        .aluop(aluop),
        .aluimm(aluimm),
        .signext(signext),
        .reg_dst(reg_dst),
        .o_wreg(o_wreg),
        .o_wmem(o_wmem),
        .mem_read(mem_read),
        .mem2reg(mem2reg),
        .blez(blez),
        .branch_taken(branch_taken),
        .jump(jump),
        .jal(jal),
        .jr(jr),
        .lwinc(lwinc),

        .aluop_out(aluop_out),
        .aluimm_out(aluimm_out),
        .signext_out(signext_out),
        .reg_dst_out(reg_dst_out),
        .o_wreg_out(o_wreg_out),
        .o_wmem_out(o_wmem_out),
        .mem_read_out(mem_read_out),
        .mem2reg_out(mem2reg_out),
        .blez_out(blez_out),
        .branch_taken_out(branch_taken_out),
        .jump_out(jump_out),
        .jal_out(jal_out),
        .jr_out(jr_out),
        .lwinc_out(lwinc_out)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        reset = 1;
        flush = 0;
        enable = 1;
        valid_in = 1;

        // Data initialization
        read_data_1 = 32'h00000001;
        read_data_2 = 32'h00000002;
        sign_extended_imm = 32'h00000003;
        pc_plus4 = 32'h00000008;

        // Register initialization
        rs = 5'd0;
        rt = 5'd0;
        rd = 5'd0;
        funct = 6'd0;

        // Control initialization
        aluop = 3'd0;
        aluimm = 1'b0;
        signext = 1'b0;
        reg_dst = 1'b0;
        o_wreg = 1'b0;
        o_wmem = 1'b0;
        mem_read = 1'b0;
        mem2reg = 1'b0;
        blez = 1'b0;
        branch_taken = 1'b0;
        jump = 1'b0;
        jal = 1'b0;
        jr = 1'b0;
        lwinc = 1'b0;

        // TEST 1: Reset the dut and check if the outputs are cleared
        @(negedge clk);
        reset = 0;
        #1;

        if (valid !== 1'b0 || read_data_1_out !== 32'b0 || read_data_2_out !== 32'b0 ||
            sign_extended_imm_out !== 32'b0 || pc_plus4_out !== 32'b0 ||
            rs_out !== 5'b0 || rt_out !== 5'b0 || rd_out !== 5'b0 || funct_out !== 6'b0 ||
            aluop_out !== 3'b0 || aluimm_out !== 1'b0 || signext_out !== 1'b0 ||
            reg_dst_out !== 1'b0 || o_wreg_out !== 1'b0 || o_wmem_out !== 1'b0 ||
            mem_read_out !== 1'b0 || mem2reg_out !== 1'b0 || blez_out !== 1'b0 ||
            branch_taken_out !== 1'b0 || jump_out !== 1'b0 || jal_out !== 1'b0 ||
            jr_out !== 1'b0 || lwinc_out !== 1'b0) begin
            $display("TEST 1 FAILED");
        end else begin
            $display("TEST 1 PASSED");
        end

        @(negedge clk);
        reset = 1;
        enable = 1;
        valid_in = 1;

        // TEST 2: Provide inputs and check if the outputs are updated correctly
        @(negedge clk);
        rs = 5'd1;
        rt = 5'd2;
        rd = 5'd3;
        funct = 6'd32;

        aluop = 3'd1;
        aluimm = 1'b1;
        signext = 1'b1;
        reg_dst = 1'b1;
        o_wreg = 1'b1;
        o_wmem = 1'b0;
        mem_read = 1'b1;
        mem2reg = 1'b1;
        blez = 1'b1;
        branch_taken = 1'b1;
        jump = 1'b0;
        jal = 1'b1;
        jr = 1'b0;
        lwinc = 1'b1;

        read_data_1 = 32'h00000010;
        read_data_2 = 32'h00000011;
        sign_extended_imm = 32'h00000012;
        pc_plus4 = 32'h00000013;

        @(posedge clk);
        #1;
        if (rs_out !== 5'd1 || rt_out !== 5'd2 || rd_out !== 5'd3 || funct_out !== 6'd32 ||
            aluop_out !== 3'd1 || aluimm_out !== 1'b1 || signext_out !== 1'b1 ||
            reg_dst_out !== 1'b1 || o_wreg_out !== 1'b1 || o_wmem_out !== 1'b0 ||
            mem_read_out !== 1'b1 || mem2reg_out !== 1'b1 || blez_out !== 1'b1 ||
            branch_taken_out !== 1'b1 || jump_out !== 1'b0 || jal_out !== 1'b1 ||
            jr_out !== 1'b0 || lwinc_out !== 1'b1 || valid !== 1'b1 ||
            read_data_1_out !== 32'h00000010 || read_data_2_out !== 32'h00000011 ||
            sign_extended_imm_out !== 32'h00000012 || pc_plus4_out !== 32'h00000013) begin
            $display("TEST 2 FAILED");
        end else begin
            $display("TEST 2 PASSED");
        end

        // TEST 3: Flush the dut and check valid and active control signals clear to 0
        @(negedge clk);
        flush = 1;

        @(posedge clk);
        #1;
        if (valid !== 1'b0 || o_wreg_out !== 1'b0 || o_wmem_out !== 1'b0 ||
            mem_read_out !== 1'b0 || branch_taken_out !== 1'b0 || jump_out !== 1'b0 ||
            jal_out !== 1'b0 || jr_out !== 1'b0 || lwinc_out !== 1'b0 ||
            read_data_1_out !== 32'h00000010 || rs_out !== 5'd1) begin
            $display("TEST 3 FAILED");
        end else begin
            $display("TEST 3 PASSED");
        end

        // TEST 4: Provide new inputs after flush and check if outputs are updated correctly
        @(negedge clk);
        flush = 0;

        rs = 5'd4;
        rt = 5'd5;
        rd = 5'd6;
        funct = 6'd33;

        aluop = 3'd2;
        aluimm = 1'b0;
        signext = 1'b0;
        reg_dst = 1'b0;
        o_wreg = 1'b0;
        o_wmem = 1'b1;
        mem_read = 1'b0;
        mem2reg = 1'b0;
        blez = 1'b0;
        branch_taken = 1'b0;
        jump = 1'b1;
        jal = 1'b0;
        jr = 1'b1;
        lwinc = 1'b0;

        read_data_1 = 32'h00000020;
        read_data_2 = 32'h00000021;
        sign_extended_imm = 32'h00000022;
        pc_plus4 = 32'h00000023;

        @(posedge clk);
        #1;
        if (rs_out !== 5'd4 || rt_out !== 5'd5 || rd_out !== 5'd6 || funct_out !== 6'd33 ||
            aluop_out !== 3'd2 || aluimm_out !== 1'b0 || signext_out !== 1'b0 ||
            reg_dst_out !== 1'b0 || o_wreg_out !== 1'b0 || o_wmem_out !== 1'b1 ||
            mem_read_out !== 1'b0 || mem2reg_out !== 1'b0 || blez_out !== 1'b0 ||
            branch_taken_out !== 1'b0 || jump_out !== 1'b1 || jal_out !== 1'b0 ||
            jr_out !== 1'b1 || lwinc_out !== 1'b0 || valid !== 1'b1 ||
            read_data_1_out !== 32'h00000020 || read_data_2_out !== 32'h00000021 ||
            sign_extended_imm_out !== 32'h00000022 || pc_plus4_out !== 32'h00000023) begin
            $display("TEST 4 FAILED");
        end else begin
            $display("TEST 4 PASSED");
        end

        // TEST 5: Check that outputs hold when enable is low
        @(negedge clk);
        enable = 0;

        read_data_1 = 32'hFFFFFFFF;
        read_data_2 = 32'hFFFFFFFF;
        sign_extended_imm = 32'hFFFFFFFF;
        pc_plus4 = 32'hFFFFFFFF;

        @(posedge clk);
        #1;
        if (read_data_1_out !== 32'h00000020 ||
            read_data_2_out !== 32'h00000021 ||
            sign_extended_imm_out !== 32'h00000022 ||
            pc_plus4_out !== 32'h00000023 ||
            rs_out !== 5'd4 ||
            rt_out !== 5'd5 ||
            rd_out !== 5'd6 ||
            funct_out !== 6'd33 ||
            aluop_out !== 3'd2 ||
            aluimm_out !== 1'b0 ||
            signext_out !== 1'b0 ||
            reg_dst_out !== 1'b0 ||
            o_wreg_out !== 1'b0 ||
            o_wmem_out !== 1'b1 ||
            mem_read_out !== 1'b0 ||
            mem2reg_out !== 1'b0 ||
            jump_out !== 1'b1 ||
            jr_out !== 1'b1 ||
            valid !== 1'b1)
            $display("TEST 5 FAILED");
        else
            $display("TEST 5 PASSED");

        // TEST 6: Check that invalid input propagates to the output
        @(negedge clk);
        enable = 1;
        valid_in = 0;
        read_data_1 = 32'h00000030;

        @(posedge clk);
        #1;
        if (valid !== 1'b0 || read_data_1_out !== 32'h00000030)
            $display("TEST 6 FAILED");
        else
            $display("TEST 6 PASSED");

        // TEST 7: Check that flush has priority over enable
        @(negedge clk);
        enable = 1;
        flush = 1;
        valid_in = 1;

        @(posedge clk);
        #1;
        if (valid !== 1'b0)
            $display("TEST 7 FAILED");
        else
            $display("TEST 7 PASSED");

        #10;
        $finish;
    end
endmodule