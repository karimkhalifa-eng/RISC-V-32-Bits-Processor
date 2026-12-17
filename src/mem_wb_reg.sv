module mem_wb_reg (
    input logic clk,
    input logic rst,
    input logic enable,
    input logic flush,
    input logic valid_in,

    // Control signals
    input logic reg_write_in,
    input logic mem_to_reg_in,

    // Data from MEM stage
    input logic [31:0] read_data_in,
    input logic [31:0] alu_result_in,
    input logic [4:0] write_reg_in,

    // Outputs
    output logic valid,
    output logic reg_write_out,
    output logic mem_to_reg_out,
    output logic [31:0] read_data_out,
    output logic [31:0] alu_result_out,
    output logic [4:0] write_reg_out
);

always_ff @(posedge clk or negedge rst) begin
    if (!rst) begin
        valid <= 1'b0;

        reg_write_out <= 1'b0;
        mem_to_reg_out <= 1'b0;

        read_data_out <= 32'd0;
        alu_result_out <= 32'd0;
        write_reg_out <= 5'd0;
    end

    else if (flush) begin
        valid <= 1'b0;
    end

    else if (enable) begin
        valid <= valid_in;

        reg_write_out <= reg_write_in;
        mem_to_reg_out <= mem_to_reg_in;

        read_data_out <= read_data_in;
        alu_result_out <= alu_result_in;
        write_reg_out <= write_reg_in;
    end
end

endmodule
