module cpu_top (
    input logic clk,
    input logic reset
);

//===========================================================
// Internal Signals
//===========================================================

// PC signals
logic [31:0] pc;
logic [31:0] next_pc;
logic [31:0] pc_plus4;

// Instruction signals
logic [31:0] instruction;
logic [5:0]  opcode;
logic [5:0]  funct;
logic [15:0] imm16;

// Register file signals - Read ports
logic [4:0]  read_reg_1;
logic [4:0]  read_reg_2;
logic [31:0] read_data_1;
logic [31:0] read_data_2;

// Register file signals - First write port
logic [4:0]  write_reg;
logic [31:0] write_data;
logic        write_enable;

// Register file signals - Second write port (LWINC)
logic [4:0]  write_reg_2;
logic [31:0] write_data_2;
logic        write_enable_2;

// ALU signals
logic [31:0] num_1;
logic [31:0] num_2;
logic [31:0] res;
logic [2:0]  aluop;
logic        zero;

// Data memory signals
logic [31:0] data;

// Control signals
logic        aluimm;
logic        signext;
logic        reg_dst;
logic        o_wreg;
logic        o_wmem;
logic        mem_read;
logic        mem2reg;
logic        jump;
logic        jal;
logic        jr;
logic        lwinc;
logic        branch_taken;

// Branch & jump decode / target signals
logic        is_beq;
logic        is_blez;
logic        blez_cond;
logic        branch_cond_met;
logic [31:0] branch_target;
logic [31:0] jump_target;
logic [31:0] rs_incremented;


//===========================================================
// Instruction Field Extraction
//===========================================================

assign opcode     = instruction[31:26];
assign funct      = instruction[5:0];
assign read_reg_1 = instruction[25:21];
assign read_reg_2 = instruction[20:16];
assign imm16      = instruction[15:0];


//===========================================================
// Program Counter
//===========================================================

pc pc_inst (
    .clk     (clk),
    .reset   (reset),
    .next_pc (next_pc),
    .pc      (pc)
);


//===========================================================
// Instruction Memory
//===========================================================

inst_mem imem_inst (
    .address     (pc),
    .instruction (instruction)
);


//===========================================================
// Control Unit
//===========================================================

control_unit cu_inst (
    .i_resetn     (reset),
    .opcode       (opcode),
    .funct        (funct),
    .aluop        (aluop),
    .aluimm       (aluimm),
    .signext      (signext),
    .reg_dst      (reg_dst),
    .o_wreg       (o_wreg),
    .o_wmem       (o_wmem),
    .mem_read     (mem_read),
    .mem2reg      (mem2reg),
    .jump         (jump),
    .jal          (jal),
    .jr           (jr),
    .lwinc        (lwinc),
    .branch_taken (branch_taken)
);


//===========================================================
// Register File
//===========================================================

register_file rf_inst (
    .clk            (clk),
    .reset          (reset),

    // First write port
    .write_enable   (write_enable),
    .write_address  (write_reg),
    .write_data     (write_data),

    // Second write port
    .write_enable_2 (write_enable_2),
    .write_address_2(write_reg_2),
    .write_data_2   (write_data_2),

    // Read ports
    .read_address_1 (read_reg_1),
    .read_address_2 (read_reg_2),
    .read_data_1    (read_data_1),
    .read_data_2    (read_data_2)
);


//===========================================================
// Branch Comparison Logic (BEQ & BLEZ)
//===========================================================

assign is_beq          = (opcode == 6'h04);
assign is_blez         = (opcode == 6'h06);
assign blez_cond       = zero || res[31]; // <= 0 when zero or negative (MSB == 1)
assign branch_cond_met = (is_beq  && branch_taken && zero) ||
                         (is_blez && branch_taken && blez_cond);


//===========================================================
// ALU
//===========================================================

assign num_1 = read_data_1;
assign num_2 = read_data_2;

alu alu_inst (
    .aluop      (aluop),
    .alusrc     (aluimm),
    .signextend (signext),
    .blez       (is_blez),
    .num_1      (num_1),
    .num_2      (num_2),
    .imm16      (imm16),
    .res        (res),
    .zero       (zero)
);


//===========================================================
// Data Memory
//===========================================================

data_mem dmem_inst (
    .clk          (clk),
    .address      (res),
    .write_data   (read_data_2),
    .enable_write (o_wmem),
    .data         (data)
);


//===========================================================
// Next PC Logic (JR -> J/JAL -> Branch)
//===========================================================

assign pc_plus4      = pc + 32'd4;
assign branch_target = pc_plus4 + {{14{instruction[15]}}, instruction[15:0], 2'b00};
assign jump_target   = {pc_plus4[31:28], instruction[25:0], 2'b00};

always_comb begin
    // Default: sequential next instruction
    next_pc = pc_plus4;

    // 1st MUX: JR selects Rs (read_data_1)
    if (jr)
        next_pc = read_data_1;

    // 2nd MUX: Jump selects jump_target
    if (jump)
        next_pc = jump_target;

    // 3rd MUX: Taken conditional branch selects branch_target
    if (branch_cond_met)
        next_pc = branch_target;
end


//===========================================================
// Write Back Logic
//===========================================================

// LWINC: increment rs by 4
assign rs_incremented = read_data_1 + 32'd4;

// First write port
always_comb begin
    // Default destination: rt
    write_reg = instruction[20:16];

    // R-type destination: rd
    if (reg_dst)
        write_reg = instruction[15:11];

    // JAL destination: $ra ($31)
    if (jal)
        write_reg = 5'd31;

    // Default write data: ALU result
    write_data = res;

    // Load instructions: memory data
    if (mem2reg)
        write_data = data;

    // JAL return address: PC + 4
    if (jal)
        write_data = pc_plus4;
end

// Second write port: LWINC
assign write_reg_2    = read_reg_1;
assign write_data_2   = rs_incremented;
assign write_enable_2 = o_wreg && lwinc;

// Register file first write enable
assign write_enable   = o_wreg;

endmodule
