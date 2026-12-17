module control_unit (
input logic i_resetn,
input logic [5:0] opcode,
input logic [5:0] funct,
input logic i_compare_eq,    // rs == rt (for beq)
input logic i_compare_lez,   // signed rs <= 0 (for blez)

output logic [2:0] aluop,    // 000:add, 001:sub, 010:and, 011:or, 100:slt
output logic aluimm,         // 0: reg rt, 1: immediate
output logic signext,        // 1: sign-extend imm16, 0: zero-extend imm16
output logic reg_dst,        // 1: rd, 0: rt
output logic o_wreg,         // Register file write enable
output logic o_wmem,         // Data memory write enable
output logic mem_read,       // Data memory read enable
output logic mem2reg,        // 1: memory data, 0: ALU result
output logic jump,           // 1 for j / jal
output logic jal,            // 1 for jal (write PC+4 to R[31])
output logic jr,             // 1 for jr (PC = R[rs])
output logic lwinc,          // 1 for lwinc (load R[rt], increment R[rs] by 4)
output logic branch_taken,   // 1 when beq or blez condition is met
output logic inst_valid
);

always_comb begin
// Safe defaults
aluop = 3'b000;
aluimm = 1'b0;
signext = 1'b1;
reg_dst = 1'b0;
o_wreg = 1'b0;
o_wmem = 1'b0;
mem_read = 1'b0;
mem2reg = 1'b0;
jump = 1'b0;
jal = 1'b0;
jr = 1'b0;
lwinc = 1'b0;
branch_taken = 1'b0;
inst_valid = 1'b0;

if (i_resetn) begin
  case (opcode)
    6'h00: begin // R-type and jr
            if (funct == 6'h08) begin // jr rs
               jr = 1'b1;
            end 
            
            else begin
               reg_dst = 1'b1;
               aluimm  = 1'b0;
               o_wreg  = 1'b1;          // assume valid; cleared below for unsupported funct
            case (funct)
              6'h20: aluop = 3'b000; // add
              6'h22: aluop = 3'b001; // sub
              6'h24: aluop = 3'b010; // and
              6'h25: aluop = 3'b011; // or
              6'h2A: aluop = 3'b100; // slt
              default: begin         // unsupported funct (including NOP): do nothing
                 aluop  = 3'b000;
                 o_wreg = 1'b0;
             end
            
            endcase
end

    end

               6'h08: begin // addi
                    aluop   = 3'b000;
                    aluimm  = 1'b1;
                    signext = 1'b1;
                    o_wreg  = 1'b1;
                end

                6'h0C: begin // andi (zero-extended immediate)
                    aluop   = 3'b010;
                    aluimm  = 1'b1;
                    signext = 1'b0;
                    o_wreg  = 1'b1;
                end

                6'h23: begin // lw
                    aluop    = 3'b000;
                    aluimm   = 1'b1;
                    signext  = 1'b1;
                    mem_read = 1'b1;
                    mem2reg  = 1'b1;
                    o_wreg   = 1'b1;
                end

                6'h2B: begin // sw
                    aluop   = 3'b000;
                    aluimm  = 1'b1;
                    signext = 1'b1;
                    o_wmem  = 1'b1;
                end

                6'h04: begin // beq
                    aluop        = 3'b001;
                    aluimm       = 1'b0;
                    branch_taken = i_compare_eq;
                end

                6'h06: begin // blez
                    signext      = 1'b1;
                    branch_taken = i_compare_lez;
                end

                6'h02: begin // j
                    jump = 1'b1;
                end

                6'h03: begin // jal
                    jump   = 1'b1;
                    jal    = 1'b1;
                    o_wreg = 1'b1;
                end

                6'h30: begin // lwinc
                    aluop    = 3'b000;
                    aluimm   = 1'b1;
                    signext  = 1'b1;
                    mem_read = 1'b1;
                    mem2reg  = 1'b1;
                    o_wreg   = 1'b1;
                    lwinc    = 1'b1;
                end

                default: begin
                    // Keep defaults (unsupported opcode acts as a NOP)
                end
            endcase
        end
    end

endmodule
