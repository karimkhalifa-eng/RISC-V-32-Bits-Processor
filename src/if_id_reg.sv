module if_id_reg(
    input logic clk,
    input logic reset,
    input logic enable,
    input logic [31:0] instruction_in,
    input logic [31:0] pc_plus4_in,
    input logic flush,

    output logic [31:0] instruction_out,
    output logic [31:0] pc_plus4_out,
    output logic valid   //when valid = 0 : bubble, when valid = 1 : there is an instruction to process
);

always_ff @(posedge clk or negedge reset) begin

    //Reset: Clears the instruction and pc_plus4 registers
    if (!reset) begin
        instruction_out <= 32'b0;
        pc_plus4_out <= 32'b0;
        valid <= 1'b0;
    end 

    //Flush: Removes an instruction that should no longer be executed
    else if (flush) begin
        valid <= 1'b0;
    end
    else if (enable) begin
        instruction_out <= instruction_in;
        pc_plus4_out <= pc_plus4_in;
        valid <= 1'b1;
    end
    else begin
        instruction_out <= instruction_out;
        pc_plus4_out <= pc_plus4_out;
        valid <= valid;
    end
end

endmodule
