module id_ex (
    input  logic        clk,
    input  logic        reset,
    input  logic        enable,
    input  logic        flush,
    input  logic        valid_in,

    // Data inputs
    input  logic [31:0] read_data_1,
    input  logic [31:0] read_data_2,
    input  logic [31:0] sign_extended_imm,
    input  logic [31:0] pc_plus4,

    // Register & instruction inputs
    input  logic [4:0]  rs,
    input  logic [4:0]  rt,
    input  logic [4:0]  rd,
    input  logic [5:0]  funct,

    // Control inputs
    input  logic [2:0]  aluop,
    input  logic        aluimm,
    input  logic        signext,
    input  logic        reg_dst,
    input  logic        o_wreg,
    input  logic        o_wmem,
    input  logic        mem_read,
    input  logic        mem2reg,
    input  logic        blez,
    input  logic        branch_taken,
    input  logic        jump,
    input  logic        jal,
    input  logic        jr,
    input  logic        lwinc,

    // Valid output
    output logic        valid,

    // Data outputs
    output logic [31:0] read_data_1_out,
    output logic [31:0] read_data_2_out,
    output logic [31:0] sign_extended_imm_out,
    output logic [31:0] pc_plus4_out,

    // Register & instruction outputs
    output logic [4:0]  rs_out,
    output logic [4:0]  rt_out,
    output logic [4:0]  rd_out,
    output logic [5:0]  funct_out,

    // Control outputs
    output logic [2:0]  aluop_out,
    output logic        aluimm_out,
    output logic        signext_out,
    output logic        reg_dst_out,
    output logic        o_wreg_out,
    output logic        o_wmem_out,
    output logic        mem_read_out,
    output logic        mem2reg_out,
    output logic        blez_out,
    output logic        branch_taken_out,
    output logic        jump_out,
    output logic        jal_out,
    output logic        jr_out,
    output logic        lwinc_out
);

always_ff @(posedge clk or negedge reset) begin
    if (!reset) begin
        valid                 <= 1'b0;
        read_data_1_out       <= 32'b0;
        read_data_2_out       <= 32'b0;
        sign_extended_imm_out <= 32'b0;
        pc_plus4_out          <= 32'b0;
        rs_out                <= 5'b0;
        rt_out                <= 5'b0;
        rd_out                <= 5'b0;
        funct_out             <= 6'b0;
        aluop_out             <= 3'b0;
        aluimm_out            <= 1'b0;
        signext_out           <= 1'b0;
        reg_dst_out           <= 1'b0;
        o_wreg_out            <= 1'b0;
        o_wmem_out            <= 1'b0;
        mem_read_out          <= 1'b0;
        mem2reg_out           <= 1'b0;
        blez_out              <= 1'b0;
        branch_taken_out      <= 1'b0;
        jump_out              <= 1'b0;
        jal_out               <= 1'b0;
        jr_out                <= 1'b0;
        lwinc_out             <= 1'b0;
    end
    else if (flush) begin
        valid                 <= 1'b0;
        o_wreg_out            <= 1'b0;
        o_wmem_out            <= 1'b0;
        mem_read_out          <= 1'b0;
        branch_taken_out      <= 1'b0;
        jump_out              <= 1'b0;
        jal_out               <= 1'b0;
        jr_out                <= 1'b0;
        lwinc_out             <= 1'b0;
    end
    else if (enable) begin
        valid                 <= valid_in;
        read_data_1_out       <= read_data_1;
        read_data_2_out       <= read_data_2;
        sign_extended_imm_out <= sign_extended_imm;
        pc_plus4_out          <= pc_plus4;
        rs_out                <= rs;
        rt_out                <= rt;
        rd_out                <= rd;
        funct_out             <= funct;
        aluop_out             <= aluop;
        aluimm_out            <= aluimm;
        signext_out           <= signext;
        reg_dst_out           <= reg_dst;
        o_wreg_out            <= o_wreg;
        o_wmem_out            <= o_wmem;
        mem_read_out          <= mem_read;
        mem2reg_out           <= mem2reg;
        blez_out              <= blez;
        branch_taken_out      <= branch_taken;
        jump_out              <= jump;
        jal_out               <= jal;
        jr_out                <= jr;
        lwinc_out             <= lwinc;
    end
end

endmodule