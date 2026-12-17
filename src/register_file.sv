module register_file (
input logic clk,
input logic reset,

// First write port
input logic write_enable,
input logic [4:0] write_address,
input logic [31:0] write_data,

// Second write port (for LWINC)
input logic write_enable_2,
input logic [4:0] write_address_2,
input logic [31:0] write_data_2,

// Read ports
input logic [4:0] read_address_1,
input logic [4:0] read_address_2,
output logic [31:0] read_data_1,
output logic [31:0] read_data_2
);

logic [31:0] regs [0:31];

always_ff @(posedge clk or negedge reset) begin
    if (!reset) begin
        for (int i = 0; i < 32; i++) begin
            regs[i] <= 32'd0;
        end
    end
    else begin
        // First write port
        if (write_enable && (write_address != 5'd0))
            regs[write_address] <= write_data;

        // Second write port (wins if both ports write the same non-zero register)
        if (write_enable_2 && (write_address_2 != 5'd0))
            regs[write_address_2] <= write_data_2;
    end
end

// Read ports
    assign read_data_1 = (read_address_1 == 5'd0) ? 32'd0 : regs[read_address_1];
    assign read_data_2 = (read_address_2 == 5'd0) ? 32'd0 : regs[read_address_2];

endmodule
