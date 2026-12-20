module forwarding_unit (
    input  logic       valid_ex,
    input  logic [4:0] rs_ex,
    input  logic [4:0] rt_ex,

    // EX/MEM stage forwarding sources (priority 1)
    input  logic       mem_fwd1_we,
    input  logic [4:0] mem_fwd1_addr,
    input  logic       mem_fwd2_we,
    input  logic [4:0] mem_fwd2_addr,

    // MEM/WB stage forwarding sources (priority 2)
    input  logic       wb_fwd1_we,
    input  logic [4:0] wb_fwd1_addr,
    input  logic       wb_fwd2_we,
    input  logic [4:0] wb_fwd2_addr,

    // 2'd0: ID/EX (no forward), 2'd1: EX/MEM, 2'd2: MEM/WB
    output logic [1:0] fwd_a_sel,
    output logic [1:0] fwd_b_sel
);

    always_comb begin
        fwd_a_sel = 2'd0;
        if (valid_ex && (rs_ex != 5'd0)) begin
            if ((mem_fwd1_we && (mem_fwd1_addr == rs_ex)) ||
                (mem_fwd2_we && (mem_fwd2_addr == rs_ex)))
                fwd_a_sel = 2'd1;
            else if ((wb_fwd1_we && (wb_fwd1_addr == rs_ex)) ||
                     (wb_fwd2_we && (wb_fwd2_addr == rs_ex)))
                fwd_a_sel = 2'd2;
        end

        fwd_b_sel = 2'd0;
        if (valid_ex && (rt_ex != 5'd0)) begin
            if ((mem_fwd1_we && (mem_fwd1_addr == rt_ex)) ||
                (mem_fwd2_we && (mem_fwd2_addr == rt_ex)))
                fwd_b_sel = 2'd1;
            else if ((wb_fwd1_we && (wb_fwd1_addr == rt_ex)) ||
                     (wb_fwd2_we && (wb_fwd2_addr == rt_ex)))
                fwd_b_sel = 2'd2;
        end
    end

endmodule