module ex_mem_reg (
  input  logic clk,
  input  logic rst,
  input logic enable,
  input logic flush,
  input logic valid_in,
// control signals
  input  logic reg_write_in,
  input  logic mem_to_reg_in,
  input  logic branch_in,
  input  logic mem_read_in,
  input  logic mem_write_in,

  //Data & Addresses from EX Stage
  input  logic [31:0] branch_target_in, // (PC+4) + (SignExtImm << 2)
  input  logic        zero_in,          // ALU Zero flag
  input  logic [31:0] alu_result_in,    // ALU output / memory address
  input  logic [31:0] write_data_in,    // Forwarded Rt value for sw
  input  logic [4:0]  write_reg_in,     // Selected Rd or Rt from RegDst mux
  
// outputs
  output logic valid,
  output logic reg_write_out,
  output logic mem_to_reg_out,
  output logic branch_out,
  output logic mem_read_out,
  output logic mem_write_out,
  output logic [31:0] branch_target_out,
  output logic zero_out,
  output logic [31:0] alu_result_out,
  output logic [31:0] write_data_out,
  output logic [4:0]  write_reg_out
);
  always_ff @(posedge clk or negedge rst) begin
    if (!rst) begin
      valid <= 1'b0;
      reg_write_out <= 1'b0;
      mem_to_reg_out<= 1'b0;
      branch_out <= 1'b0;
      mem_read_out <= 1'b0;
      mem_write_out <= 1'b0;
      branch_target_out <= 32'd0;
      zero_out <= 1'b0;
      alu_result_out<= 32'd0;
      write_data_out<= 32'd0;
      write_reg_out<= 5'd0;
    end
    else if (flush) begin
        valid <= 1'b0;
    end
    else if (enable) begin
      valid <= valid_in;
      reg_write_out<= reg_write_in;
      mem_to_reg_out<= mem_to_reg_in;
      branch_out<= branch_in;
      mem_read_out<= mem_read_in;
      mem_write_out<= mem_write_in;
      branch_target_out<= branch_target_in;
      zero_out<= zero_in;
      alu_result_out<= alu_result_in;
      write_data_out <= write_data_in;
      write_reg_out<= write_reg_in;
    end
  end
endmodule