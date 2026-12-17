module alu (
    input  logic [2:0]  aluop,
    input  logic        alusrc,
    input  logic        signextend,
    input  logic [31:0] num_1,
    input  logic [31:0] num_2,
    input  logic [15:0] imm16,
    output logic [31:0] res,
    output logic        zero
);

    logic [31:0] imm32;
    logic [31:0] op_b;

    always_comb begin
        imm32 = signextend ? {{16{imm16[15]}}, imm16} : {16'b0, imm16};
        op_b  = alusrc ? imm32 : num_2;

        case (aluop)
            3'b000:  res = num_1 + op_b;
            3'b001:  res = num_1 - op_b;
            3'b010:  res = num_1 & op_b;
            3'b011:  res = num_1 | op_b;
            3'b100:  res = ($signed(num_1) < $signed(op_b)) ? 32'd1 : 32'd0;
            default: res = 32'd0;
        endcase

        zero = (res == 32'd0) ? 1'b1 : 1'b0;
    end

endmodule