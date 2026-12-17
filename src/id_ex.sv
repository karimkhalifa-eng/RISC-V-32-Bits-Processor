module id_ex(
    input logic clk,
    input logic reset,
    input logic enable,
    input logic flush,
    input logic valid_in,

    // Data inputs
    input logic [31:0] read_data_1,
    input logic [31:0] read_data_2,
    input logic [31:0] sign_extended_imm,
    input logic [31:0] pc_plus4,

    // Register inputs
    input logic [4:0] rs,
    input logic [4:0] rt,
    input logic [4:0] rd,
    input logic [5:0] funct,

    // Control inputs
    input logic [2:0] aluop,
    input logic aluimm,
    input logic reg_dst,
    input logic o_wreg,
    input logic o_wmem,
    input logic mem_read,
    input logic mem2reg,

    // Valid output
    output logic valid,

    // Data outputs
    output logic [31:0] read_data_1_out,
    output logic [31:0] read_data_2_out,
    output logic [31:0] sign_extended_imm_out,
    output logic [31:0] pc_plus4_out,

    // Register outputs
    output logic [4:0] rs_out,
    output logic [4:0] rt_out,
    output logic [4:0] rd_out,
    output logic [5:0] funct_out,

    // Control outputs
    output logic [2:0] aluop_out,
    output logic aluimm_out,
    output logic reg_dst_out,
    output logic o_wreg_out,
    output logic o_wmem_out,
    output logic mem_read_out,
    output logic mem2reg_out
);

always_ff @(posedge clk or negedge reset) begin
    if (!reset) begin
        valid <= 1'b0;
        read_data_1_out <= 32'b0;
        read_data_2_out <= 32'b0;
        sign_extended_imm_out <= 32'b0;
        pc_plus4_out <= 32'b0;
        rs_out <= 5'b0;
        rt_out <= 5'b0;
        rd_out <= 5'b0;
        funct_out <= 6'b0;
        aluop_out <= 3'b0;
        aluimm_out <= 1'b0;
        reg_dst_out <= 1'b0;
        o_wreg_out <= 1'b0;
        o_wmem_out <= 1'b0;
        mem_read_out <= 1'b0;
        mem2reg_out <= 1'b0;
    end

    else if (flush) begin
        valid <= 1'b0;
    end

    else if (enable) begin
        valid <= valid_in;
        read_data_1_out <= read_data_1;
        read_data_2_out <= read_data_2;
        sign_extended_imm_out <= sign_extended_imm;
        pc_plus4_out <= pc_plus4;
        rs_out <= rs;
        rt_out <= rt;
        rd_out <= rd;
        funct_out <= funct;
        aluop_out <= aluop;
        aluimm_out <= aluimm;
        reg_dst_out <= reg_dst;
        o_wreg_out <= o_wreg;
        o_wmem_out <= o_wmem;
        mem_read_out <= mem_read;
        mem2reg_out <= mem2reg;
    end
end

endmodule
