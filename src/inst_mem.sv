module inst_mem (
input  logic [31:0] address,
output logic [31:0] instruction
);

logic [31:0] insts [0:63];

assign instruction = insts[address[31:2]];

initial begin
  for (int i = 0; i < 64; i++) begin
    insts[i] = 32'd0;
  end
    $readmemh("instruction.mem", insts);
end

endmodule
