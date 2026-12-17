module data_mem (
    input  logic        clk,
    input  logic [31:0] address,        // byte address
    input  logic [31:0] write_data,
    input  logic        enable_write,
    output logic [31:0] data
);

    logic [31:0] mem [0:31];            // 32 words of 32 bits
    logic        in_range;              // 1 when the address is inside the memory

    // Valid byte addresses are 0 to 127 (0x7F), so bits [31:7] must all be 0.
    assign in_range = (address[31:7] == 0);

    // Read: out-of-range reads give 0.
    
    // Read
    always_comb begin
        if (in_range)
            data = mem[address[6:2]];
        else
            data = 32'd0;
    end

    // Write: only when enabled AND the address is in range.
    always @(posedge clk) begin
        if (enable_write && in_range)
            mem[address[6:2]] <= write_data;
    end

    // Start with every word set to 0.
    initial begin
        for (int i = 0; i < 32; i++)
            mem[i] = 32'd0;
    end

endmodule
