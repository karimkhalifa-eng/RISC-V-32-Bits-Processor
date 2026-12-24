module pc (
input logic clk,
input logic reset,
input logic [31:0] next_pc,
input logic enable,
output logic [31:0] pc
);

always_ff @(posedge clk or negedge reset) begin
    if (!reset)
        pc <= 32'd0;
    else if (enable)
        pc <= next_pc;
end

endmodule