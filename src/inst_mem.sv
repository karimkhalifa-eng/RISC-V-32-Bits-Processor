module inst_mem (
    input  logic [31:0] address,
    output logic [31:0] instruction
);

    logic [31:0] insts [0:63];

    // Read instruction using word address
    assign instruction = insts[address[7:2]];

    initial begin
        for (int i = 0; i < 64; i++)
            insts[i] = 32'd0;

       $readmemh("D:/KARIM/coa_project_ph2/mem/instruction.mem", insts);
    end

endmodule