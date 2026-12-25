module top_module (
    input  logic        clk,
    input  logic        reset,

    output logic [31:0] debug_pc,
    output logic [31:0] debug_instruction,
    output logic [31:0] debug_alu_result
);

    //===========================================================
    // Pipeline Control (EX flush on taken branch/jump)
    //===========================================================
    logic if_id_enable;
    logic id_ex_enable;
    logic ex_mem_enable;
    logic mem_wb_enable;

    logic if_id_flush;
    logic id_ex_flush;
    logic ex_mem_flush;
    logic mem_wb_flush;

    logic ex_redirect;
    logic stall;

    assign if_id_enable  = !stall;
    assign id_ex_enable  = 1'b1;
    assign ex_mem_enable = 1'b1;
    assign mem_wb_enable = 1'b1;

    assign if_id_flush   = ex_redirect;
    assign id_ex_flush   = ex_redirect || stall;
    assign ex_mem_flush  = 1'b0;
    assign mem_wb_flush  = 1'b0;

    //===========================================================
    // IF Stage Signals
    //===========================================================
    logic [31:0] pc;
    logic [31:0] next_pc;
    logic [31:0] pc_plus4_if;
    logic [31:0] inst_if;

    logic [31:0] ex_target_pc;

    assign pc_plus4_if = pc + 32'd4;
    assign next_pc     = ex_redirect ? ex_target_pc : pc_plus4_if; //ex_redirect = 1: next_pc = ex_target_pc

    assign debug_pc          = pc;      // Debug output: current PC
    assign debug_instruction = inst_if; // Debug output: instruction at current PC

    pc pc_inst (
        .clk     (clk),
        .reset   (reset),
        .enable  (!stall),
        .next_pc (next_pc),
        .pc      (pc)
    );

    inst_mem imem_inst (
        .address     (pc),
        .instruction (inst_if) // Debug output: instruction at current PC
    );

    //===========================================================
    // IF/ID Pipeline Register
    //===========================================================
    logic [31:0] inst_id; // Instruction in ID stage
    logic [31:0] pc_plus4_id; // PC+4 in ID stage
    logic        valid_if_id; 

    if_id_reg if_id_inst (
        .clk             (clk),
        .reset           (reset),
        .enable          (if_id_enable),
        .instruction_in  (inst_if),
        .pc_plus4_in     (pc_plus4_if),
        .flush           (if_id_flush),
        .instruction_out (inst_id),
        .pc_plus4_out    (pc_plus4_id),
        .valid           (valid_if_id)
    );

    //===========================================================
    // ID Stage Signals
    //===========================================================
    logic [5:0]  opcode_id;
    logic [4:0]  rs_id; 
    logic [4:0]  rt_id;
    logic [4:0]  rd_id;
    logic [5:0]  funct_id;
    logic [15:0] imm16_id;
    logic [25:0] jump_addr26_id;

    logic [31:0] rf_rdata1_id; // Register file read data 1
    logic [31:0] rf_rdata2_id;
    logic [31:0] id_rs_val; // ID stage rs value 1
    logic [31:0] id_rt_val;
    logic [31:0] imm32_id; // Sign-extended immediate value

    logic [2:0]  aluop_id;
    logic        aluimm_id;
    logic        signext_id;
    logic        reg_dst_id;
    logic        o_wreg_id;
    logic        o_wmem_id;
    logic        mem_read_id;
    logic        mem2reg_id;
    logic        jump_id;
    logic        jal_id;
    logic        jr_id;
    logic        lwinc_id;
    logic        branch_taken_id;
    logic        inst_valid_id;
    logic        blez_id;

    logic        valid_id_ex_in;

    // WB-to-ID write-back wires
    logic        wb_we1;
    logic [4:0]  wb_waddr1;
    logic [31:0] wb_wdata1;

    logic        wb_we2;
    logic [4:0]  wb_waddr2;
    logic [31:0] wb_wdata2;

    //Instruction decoding
    assign opcode_id      = inst_id[31:26]; 
    assign rs_id          = inst_id[25:21]; 
    assign rt_id          = inst_id[20:16]; 
    assign rd_id          = inst_id[15:11];
    assign funct_id       = inst_id[5:0]; 
    assign imm16_id       = inst_id[15:0]; 
    assign jump_addr26_id = inst_id[25:0]; 

    assign imm32_id       = signext_id ? {{16{imm16_id[15]}}, imm16_id} : {16'b0, imm16_id}; // Sign-extend or zero-extend immediate value based on signext_id
    assign valid_id_ex_in = valid_if_id && inst_valid_id;

    control_unit cu_inst (
        .i_resetn     (reset),
        .opcode       (opcode_id),
        .funct        (funct_id),
        .aluop        (aluop_id),
        .aluimm       (aluimm_id),
        .signext      (signext_id),
        .reg_dst      (reg_dst_id),
        .o_wreg       (o_wreg_id),
        .o_wmem       (o_wmem_id),
        .mem_read     (mem_read_id),
        .mem2reg      (mem2reg_id),
        .jump         (jump_id),
        .jal          (jal_id),
        .jr           (jr_id),
        .lwinc        (lwinc_id),
        .branch_taken (branch_taken_id),
        .inst_valid   (inst_valid_id),
        .blez         (blez_id)
    );

    register_file rf_inst (
        .clk            (clk),
        .reset          (reset),
        .write_enable   (wb_we1),
        .write_address  (wb_waddr1),
        .write_data     (wb_wdata1),
        .write_enable_2 (wb_we2),
        .write_address_2(wb_waddr2),
        .write_data_2   (wb_wdata2),
        .read_address_1 (rs_id),
        .read_address_2 (rt_id),
        .read_data_1    (rf_rdata1_id),
        .read_data_2    (rf_rdata2_id)
    );

    // WB-to-ID write-through bypass so same-cycle WB writes are visible in ID
    always_comb begin
        id_rs_val = rf_rdata1_id;
        if (wb_we2 && (wb_waddr2 != 5'd0) && (wb_waddr2 == rs_id)) //reject writes to $zero register 
            id_rs_val = wb_wdata2;
        else if (wb_we1 && (wb_waddr1 != 5'd0) && (wb_waddr1 == rs_id))
            id_rs_val = wb_wdata1;

        id_rt_val = rf_rdata2_id;
        if (wb_we2 && (wb_waddr2 != 5'd0) && (wb_waddr2 == rt_id))
            id_rt_val = wb_wdata2;
        else if (wb_we1 && (wb_waddr1 != 5'd0) && (wb_waddr1 == rt_id))
            id_rt_val = wb_wdata1;
    end

    //===========================================================
    // ID/EX Pipeline Register
    //===========================================================
    logic        valid_ex;
    logic [31:0] rdata1_ex;
    logic [31:0] rdata2_ex;
    logic [31:0] imm32_ex;
    logic [31:0] pc_plus4_ex;
    logic [25:0] jump_addr26_ex;

    logic [4:0]  rs_ex;
    logic [4:0]  rt_ex;
    logic [4:0]  rd_ex;
    logic [5:0]  funct_ex;

    logic [2:0]  aluop_ex;
    logic        aluimm_ex;
    logic        signext_ex;
    logic        reg_dst_ex;
    logic        o_wreg_ex;
    logic        o_wmem_ex;
    logic        mem_read_ex;
    logic        mem2reg_ex;
    logic        blez_ex;
    logic        branch_taken_ex;
    logic        jump_ex;
    logic        jal_ex;
    logic        jr_ex;
    logic        lwinc_ex;

    id_ex id_ex_inst (
        .clk                  (clk),
        .reset                (reset),
        .enable               (id_ex_enable),
        .flush                (id_ex_flush),
        .valid_in             (valid_id_ex_in),
        .read_data_1          (id_rs_val),
        .read_data_2          (id_rt_val),
        .sign_extended_imm    (imm32_id),
        .pc_plus4             (pc_plus4_id),
        .rs                   (rs_id),
        .rt                   (rt_id),
        .rd                   (rd_id),
        .funct                (funct_id),
        .aluop                (aluop_id),
        .aluimm               (aluimm_id),
        .signext              (signext_id),
        .reg_dst              (reg_dst_id),
        .o_wreg               (o_wreg_id),
        .o_wmem               (o_wmem_id),
        .mem_read             (mem_read_id),
        .mem2reg              (mem2reg_id),
        .blez                 (blez_id),
        .branch_taken         (branch_taken_id),
        .jump                 (jump_id),
        .jal                  (jal_id),
        .jr                   (jr_id),
        .lwinc                (lwinc_id),
        .valid                (valid_ex),
        .read_data_1_out      (rdata1_ex),
        .read_data_2_out      (rdata2_ex),
        .sign_extended_imm_out(imm32_ex),
        .pc_plus4_out         (pc_plus4_ex),
        .rs_out               (rs_ex),
        .rt_out               (rt_ex),
        .rd_out               (rd_ex),
        .funct_out            (funct_ex),
        .aluop_out            (aluop_ex),
        .aluimm_out           (aluimm_ex),
        .signext_out          (signext_ex),
        .reg_dst_out          (reg_dst_ex),
        .o_wreg_out           (o_wreg_ex),
        .o_wmem_out           (o_wmem_ex),
        .mem_read_out         (mem_read_ex),
        .mem2reg_out          (mem2reg_ex),
        .blez_out             (blez_ex),
        .branch_taken_out     (branch_taken_ex),
        .jump_out             (jump_ex),
        .jal_out              (jal_ex),
        .jr_out               (jr_ex),
        .lwinc_out            (lwinc_ex)
    );

    always_ff @(posedge clk or negedge reset) begin
        if (!reset)
            jump_addr26_ex <= 26'b0;
        else if (id_ex_enable && !id_ex_flush)
            jump_addr26_ex <= jump_addr26_id;
    end

    //===========================================================
    // Hazard Detection (load-use stall)
    //===========================================================
    logic uses_rs, uses_rt;

    assign uses_rs = (opcode_id != 6'h02) && (opcode_id != 6'h03);          // not j, jal
    assign uses_rt = (opcode_id == 6'h00 && funct_id != 6'h08) ||           // R-type, not jr
                     (opcode_id == 6'h04) || (opcode_id == 6'h2B);          // beq, sw
    assign stall   = valid_ex && mem_read_ex && valid_id_ex_in && (rt_ex != 5'd0) &&
                     ((uses_rs && rs_id == rt_ex) || (uses_rt && rt_id == rt_ex));

    //===========================================================
    // EX/MEM & MEM/WB Pipeline Declarations (needed for forwarding)
    //===========================================================
    logic        valid_mem;
    logic        o_wreg_mem;
    logic        mem2reg_mem;
    logic        branch_mem;
    logic        blez_mem;
    logic        mem_read_mem;
    logic        o_wmem_mem;
    logic        jump_mem;
    logic        jal_mem;
    logic        jr_mem;
    logic        lwinc_mem;

    logic [31:0] branch_target_mem;
    logic [31:0] pc_plus4_mem;
    logic        zero_mem;
    logic [31:0] alu_res_mem;
    logic [31:0] wdata_mem;
    logic [4:0]  write_reg_mem;
    logic [4:0]  write_reg_2_mem;
    logic [31:0] write_data_2_mem;

    logic        valid_wb;
    logic        o_wreg_wb;
    logic        mem2reg_wb;
    logic        jal_wb;
    logic        lwinc_wb;
    logic [31:0] rdata_wb;
    logic [31:0] alu_res_wb;
    logic [31:0] pc_plus4_wb;
    logic [4:0]  write_reg_wb;
    logic [4:0]  write_reg_2_wb;
    logic [31:0] write_data_2_wb;

    //===========================================================
    // Hazard Forwarding (EX/MEM and MEM/WB -> EX)
    //===========================================================
    logic        mem_fwd1_we;
    logic [4:0]  mem_fwd1_addr;
    logic [31:0] mem_fwd1_data;

    logic        mem_fwd2_we;
    logic [4:0]  mem_fwd2_addr;
    logic [31:0] mem_fwd2_data;

    logic        wb_fwd1_we;
    logic [4:0]  wb_fwd1_addr;
    logic [31:0] wb_fwd1_data;

    logic        wb_fwd2_we;
    logic [4:0]  wb_fwd2_addr;
    logic [31:0] wb_fwd2_data;

    logic [1:0]  fwd_a_sel; // 2'd0: ID/EX, 2'd1: EX/MEM, 2'd2: MEM/WB
    logic [1:0]  fwd_b_sel; // 2'd0: ID/EX, 2'd1: EX/MEM, 2'd2: MEM/WB

    logic [31:0] alu_num1_ex;
    logic [31:0] alu_num2_ex;

    always_comb begin
        mem_fwd1_we   = valid_mem && o_wreg_mem && !mem_read_mem && (write_reg_mem != 5'd0); 
        mem_fwd1_addr = write_reg_mem; 
        mem_fwd1_data = jal_mem ? pc_plus4_mem : alu_res_mem;

        mem_fwd2_we   = valid_mem && o_wreg_mem && lwinc_mem && (write_reg_2_mem != 5'd0);
        mem_fwd2_addr = write_reg_2_mem;
        mem_fwd2_data = write_data_2_mem;

        wb_fwd1_we    = wb_we1 && (wb_waddr1 != 5'd0);
        wb_fwd1_addr  = wb_waddr1;
        wb_fwd1_data  = wb_wdata1;

        wb_fwd2_we    = wb_we2 && (wb_waddr2 != 5'd0);
        wb_fwd2_addr  = wb_waddr2;
        wb_fwd2_data  = wb_wdata2;
    end

    forwarding_unit fwd_unit_inst (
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

    always_comb begin
        unique case (fwd_a_sel)
            2'd1:    alu_num1_ex = (mem_fwd2_we && (mem_fwd2_addr == rs_ex)) ? mem_fwd2_data : mem_fwd1_data;
            2'd2:    alu_num1_ex = (wb_fwd2_we  && (wb_fwd2_addr  == rs_ex)) ? wb_fwd2_data  : wb_fwd1_data;
            default: alu_num1_ex = rdata1_ex;
        endcase

        unique case (fwd_b_sel)
            2'd1:    alu_num2_ex = (mem_fwd2_we && (mem_fwd2_addr == rt_ex)) ? mem_fwd2_data : mem_fwd1_data;
            2'd2:    alu_num2_ex = (wb_fwd2_we  && (wb_fwd2_addr  == rt_ex)) ? wb_fwd2_data  : wb_fwd1_data;
            default: alu_num2_ex = rdata2_ex;
        endcase
    end

    //===========================================================
    // EX Stage: ALU & Branch/Jump Resolution
    //===========================================================
    logic [31:0] alu_res_ex;
    logic        alu_zero_ex;
    logic [4:0]  write_reg_ex;
    logic [31:0] write_data_2_ex;

    logic        is_beq_ex;
    logic        is_blez_ex;
    logic        blez_cond_ex;
    logic        branch_cond_met_ex;
    logic [31:0] branch_target_ex;
    logic [31:0] jump_target_ex;

    assign debug_alu_result = alu_res_ex;
    assign write_data_2_ex  = alu_num1_ex + 32'd4;

    alu alu_inst (
        .aluop      (aluop_ex),
        .alusrc     (aluimm_ex),
        .blez       (blez_ex),
        .signextend (signext_ex),
        .num_1      (alu_num1_ex),
        .num_2      (alu_num2_ex),
        .imm16      (imm32_ex[15:0]),
        .res        (alu_res_ex),
        .zero       (alu_zero_ex)
    );

    always_comb begin
        write_reg_ex = rt_ex;
        if (reg_dst_ex)
            write_reg_ex = rd_ex;
        if (jal_ex)
            write_reg_ex = 5'd31;
    end

    assign is_beq_ex          = (aluop_ex == 3'b001) && !blez_ex && branch_taken_ex;
    assign is_blez_ex         = blez_ex && branch_taken_ex;
    assign blez_cond_ex       = alu_zero_ex || alu_res_ex[31];
    assign branch_cond_met_ex = (is_beq_ex && alu_zero_ex) || (is_blez_ex && blez_cond_ex);

    assign branch_target_ex   = pc_plus4_ex + {imm32_ex[29:0], 2'b00};
    assign jump_target_ex     = {pc_plus4_ex[31:28], jump_addr26_ex, 2'b00};

    always_comb begin
        ex_redirect  = 1'b0;
        ex_target_pc = 32'b0;

        if (valid_ex) begin
            if (branch_cond_met_ex) begin
                ex_redirect  = 1'b1;
                ex_target_pc = branch_target_ex;
            end
            if (jump_ex) begin
                ex_redirect  = 1'b1;
                ex_target_pc = jump_target_ex;
            end
            if (jr_ex) begin
                ex_redirect  = 1'b1;
                ex_target_pc = alu_num1_ex;
            end
        end
    end

    //===========================================================
    // EX/MEM Pipeline Register
    //===========================================================
    ex_mem_reg ex_mem_inst (
        .clk               (clk),
        .rst               (reset),
        .enable            (ex_mem_enable),
        .flush             (ex_mem_flush),
        .valid_in          (valid_ex),
        .reg_write_in      (o_wreg_ex),
        .mem_to_reg_in     (mem2reg_ex),
        .branch_in         (branch_taken_ex),
        .blez_in           (blez_ex),
        .mem_read_in       (mem_read_ex),
        .mem_write_in      (o_wmem_ex),
        .jump_in           (jump_ex),
        .jal_in            (jal_ex),
        .jr_in             (jr_ex),
        .lwinc_in          (lwinc_ex),
        .branch_target_in  (branch_target_ex),
        .pc_plus4_in       (pc_plus4_ex),
        .zero_in           (alu_zero_ex),
        .alu_result_in     (alu_res_ex),
        .write_data_in     (alu_num2_ex),
        .write_reg_in      (write_reg_ex),
        .write_reg_2_in    (rs_ex),
        .write_data_2_in   (write_data_2_ex),
        .valid             (valid_mem),
        .reg_write_out     (o_wreg_mem),
        .mem_to_reg_out    (mem2reg_mem),
        .branch_out        (branch_mem),
        .blez_out          (blez_mem),
        .mem_read_out      (mem_read_mem),
        .mem_write_out     (o_wmem_mem),
        .jump_out          (jump_mem),
        .jal_out           (jal_mem),
        .jr_out            (jr_mem),
        .lwinc_out         (lwinc_mem),
        .branch_target_out (branch_target_mem),
        .pc_plus4_out      (pc_plus4_mem),
        .zero_out          (zero_mem),
        .alu_result_out    (alu_res_mem),
        .write_data_out    (wdata_mem),
        .write_reg_out     (write_reg_mem),
        .write_reg_2_out   (write_reg_2_mem),
        .write_data_2_out  (write_data_2_mem)
    );

    //===========================================================
    // MEM Stage: Data Memory
    //===========================================================
    logic [31:0] rdata_mem;
    logic        dmem_we;

    assign dmem_we = valid_mem && o_wmem_mem;

    data_mem dmem_inst (
        .clk          (clk),
        .address      (alu_res_mem),
        .write_data   (wdata_mem),
        .enable_write (dmem_we),
        .data         (rdata_mem)
    );

    //===========================================================
    // MEM/WB Pipeline Register
    //===========================================================
    mem_wb_reg mem_wb_inst (
        .clk            (clk),
        .rst            (reset),
        .enable         (mem_wb_enable),
        .flush          (mem_wb_flush),
        .valid_in       (valid_mem),
        .reg_write_in   (o_wreg_mem),
        .mem_to_reg_in  (mem2reg_mem),
        .jal_in         (jal_mem),
        .lwinc_in       (lwinc_mem),
        .read_data_in   (rdata_mem),
        .alu_result_in  (alu_res_mem),
        .pc_plus4_in    (pc_plus4_mem),
        .write_reg_in   (write_reg_mem),
        .rs_reg_in      (write_reg_2_mem),
        .valid          (valid_wb),
        .reg_write_out  (o_wreg_wb),
        .mem_to_reg_out (mem2reg_wb),
        .jal_out        (jal_wb),
        .lwinc_out      (lwinc_wb),
        .read_data_out  (rdata_wb),
        .alu_result_out (alu_res_wb),
        .pc_plus4_out   (pc_plus4_wb),
        .write_reg_out  (write_reg_wb),
        .rs_reg_out     (write_reg_2_wb)
    );

    always_ff @(posedge clk or negedge reset) begin
        if (!reset)
            write_data_2_wb <= 32'b0;
        else if (mem_wb_enable && !mem_wb_flush)
            write_data_2_wb <= write_data_2_mem;
    end

    //===========================================================
    // WB Stage: Register File Write-Back (Port 1 & LWINC Port 2)
    //===========================================================
    always_comb begin
        wb_waddr1 = write_reg_wb;
        wb_wdata1 = mem2reg_wb ? rdata_wb : alu_res_wb;

        if (jal_wb) begin
            wb_waddr1 = 5'd31;
            wb_wdata1 = pc_plus4_wb;
        end
    end

    assign wb_we1    = valid_wb && o_wreg_wb;

    assign wb_we2    = valid_wb && o_wreg_wb && lwinc_wb;
    assign wb_waddr2 = write_reg_2_wb;
    assign wb_wdata2 = write_data_2_wb;

endmodule