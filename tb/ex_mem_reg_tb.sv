`timescale 1ns/1ps

module ex_mem_reg_tb;
    logic        clk_tb;
    logic        rst_tb;
    logic        enable_tb;
    logic        flush_tb;
    logic        valid_in_tb;

    // Control inputs
    logic        reg_write_in_tb;
    logic        mem_to_reg_in_tb;
    logic        branch_in_tb;
    logic        blez_in_tb;
    logic        mem_read_in_tb;
    logic        mem_write_in_tb;
    logic        jump_in_tb;
    logic        jal_in_tb;
    logic        jr_in_tb;
    logic        lwinc_in_tb;

    // Data, addresses & write-back inputs
    logic [31:0] branch_target_in_tb;
    logic [31:0] pc_plus4_in_tb;
    logic        zero_in_tb;
    logic [31:0] alu_result_in_tb;
    logic [31:0] write_data_in_tb;
    logic [4:0]  write_reg_in_tb;
    logic [4:0]  write_reg_2_in_tb;
    logic [31:0] write_data_2_in_tb;

    // Outputs
    logic        valid_out_tb;
    logic        reg_write_out_tb;
    logic        mem_to_reg_out_tb;
    logic        branch_out_tb;
    logic        blez_out_tb;
    logic        mem_read_out_tb;
    logic        mem_write_out_tb;
    logic        jump_out_tb;
    logic        jal_out_tb;
    logic        jr_out_tb;
    logic        lwinc_out_tb;
    logic [31:0] branch_target_out_tb;
    logic [31:0] pc_plus4_out_tb;
    logic        zero_out_tb;
    logic [31:0] alu_result_out_tb;
    logic [31:0] write_data_out_tb;
    logic [4:0]  write_reg_out_tb;
    logic [4:0]  write_reg_2_out_tb;
    logic [31:0] write_data_2_out_tb;

    ex_mem_reg dut (
        .clk              (clk_tb),
        .rst              (rst_tb),
        .enable           (enable_tb),
        .flush            (flush_tb),
        .valid_in         (valid_in_tb),
        .reg_write_in     (reg_write_in_tb),
        .mem_to_reg_in    (mem_to_reg_in_tb),
        .branch_in        (branch_in_tb),
        .blez_in          (blez_in_tb),
        .mem_read_in      (mem_read_in_tb),
        .mem_write_in     (mem_write_in_tb),
        .jump_in          (jump_in_tb),
        .jal_in           (jal_in_tb),
        .jr_in            (jr_in_tb),
        .lwinc_in         (lwinc_in_tb),
        .branch_target_in (branch_target_in_tb),
        .pc_plus4_in      (pc_plus4_in_tb),
        .zero_in          (zero_in_tb),
        .alu_result_in    (alu_result_in_tb),
        .write_data_in    (write_data_in_tb),
        .write_reg_in     (write_reg_in_tb),
        .write_reg_2_in   (write_reg_2_in_tb),
        .write_data_2_in  (write_data_2_in_tb),
        .valid            (valid_out_tb),
        .reg_write_out    (reg_write_out_tb),
        .mem_to_reg_out   (mem_to_reg_out_tb),
        .branch_out       (branch_out_tb),
        .blez_out         (blez_out_tb),
        .mem_read_out     (mem_read_out_tb),
        .mem_write_out    (mem_write_out_tb),
        .jump_out         (jump_out_tb),
        .jal_out          (jal_out_tb),
        .jr_out           (jr_out_tb),
        .lwinc_out        (lwinc_out_tb),
        .branch_target_out(branch_target_out_tb),
        .pc_plus4_out     (pc_plus4_out_tb),
        .zero_out         (zero_out_tb),
        .alu_result_out   (alu_result_out_tb),
        .write_data_out   (write_data_out_tb),
        .write_reg_out    (write_reg_out_tb),
        .write_reg_2_out  (write_reg_2_out_tb),
        .write_data_2_out (write_data_2_out_tb)
    );

    // 10 ns clock period (5 ns half-period)
    initial begin
        clk_tb = 1'b0;
        forever #5 clk_tb = ~clk_tb;
    end

    initial begin
        rst_tb              = 1'b1;
        enable_tb           = 1'b1;
        flush_tb            = 1'b0;
        valid_in_tb         = 1'b0;
        reg_write_in_tb     = 1'b0;
        mem_to_reg_in_tb    = 1'b0;
        branch_in_tb        = 1'b0;
        blez_in_tb          = 1'b0;
        mem_read_in_tb      = 1'b0;
        mem_write_in_tb     = 1'b0;
        jump_in_tb          = 1'b0;
        jal_in_tb           = 1'b0;
        jr_in_tb            = 1'b0;
        lwinc_in_tb         = 1'b0;
        branch_target_in_tb = 32'd0;
        pc_plus4_in_tb      = 32'd0;
        zero_in_tb          = 1'b0;
        alu_result_in_tb    = 32'd0;
        write_data_in_tb    = 32'd0;
        write_reg_in_tb     = 5'd0;
        write_reg_2_in_tb   = 5'd0;
        write_data_2_in_tb  = 32'd0;

        // Case 1: Active-low reset clears all outputs
        @(negedge clk_tb);
        rst_tb = 1'b0;
        #1;
        assert (valid_out_tb === 1'b0 && reg_write_out_tb === 1'b0 &&
                mem_to_reg_out_tb === 1'b0 && branch_out_tb === 1'b0 &&
                blez_out_tb === 1'b0 && mem_read_out_tb === 1'b0 &&
                mem_write_out_tb === 1'b0 && jump_out_tb === 1'b0 &&
                jal_out_tb === 1'b0 && jr_out_tb === 1'b0 &&
                lwinc_out_tb === 1'b0 && branch_target_out_tb === 32'd0 &&
                pc_plus4_out_tb === 32'd0 && zero_out_tb === 1'b0 &&
                alu_result_out_tb === 32'd0 && write_data_out_tb === 32'd0 &&
                write_reg_out_tb === 5'd0 && write_reg_2_out_tb === 5'd0 &&
                write_data_2_out_tb === 32'd0)
            else $display("failed at case number 1 - active-low reset clears outputs");

        // Case 2: Latch LWINC / JAL / control / data inputs on posedge clk
        @(negedge clk_tb);
        rst_tb              = 1'b1;
        enable_tb           = 1'b1;
        flush_tb            = 1'b0;
        valid_in_tb         = 1'b1;
        reg_write_in_tb     = 1'b1;
        mem_to_reg_in_tb    = 1'b1;
        branch_in_tb        = 1'b0;
        blez_in_tb          = 1'b1;
        mem_read_in_tb      = 1'b1;
        mem_write_in_tb     = 1'b0;
        jump_in_tb          = 1'b1;
        jal_in_tb           = 1'b1;
        jr_in_tb            = 1'b0;
        lwinc_in_tb         = 1'b1;
        branch_target_in_tb = 32'h0000_0040;
        pc_plus4_in_tb      = 32'h0000_0084;
        zero_in_tb          = 1'b1;
        alu_result_in_tb    = 32'h0000_0004;
        write_data_in_tb    = 32'h0000_000F;
        write_reg_in_tb     = 5'd23;
        write_reg_2_in_tb   = 5'd22;
        write_data_2_in_tb  = 32'h0000_0008;

        @(posedge clk_tb);
        #1;
        assert (valid_out_tb === 1'b1 && reg_write_out_tb === 1'b1 &&
                mem_to_reg_out_tb === 1'b1 && branch_out_tb === 1'b0 &&
                blez_out_tb === 1'b1 && mem_read_out_tb === 1'b1 &&
                mem_write_out_tb === 1'b0 && jump_out_tb === 1'b1 &&
                jal_out_tb === 1'b1 && jr_out_tb === 1'b0 &&
                lwinc_out_tb === 1'b1 && branch_target_out_tb === 32'h0000_0040 &&
                pc_plus4_out_tb === 32'h0000_0084 && zero_out_tb === 1'b1 &&
                alu_result_out_tb === 32'h0000_0004 && write_data_out_tb === 32'h0000_000F &&
                write_reg_out_tb === 5'd23 && write_reg_2_out_tb === 5'd22 &&
                write_data_2_out_tb === 32'h0000_0008)
            else $display("failed at case number 2 - inputs latch to outputs");

        // Case 3: Flush clears valid and active control signals
        @(negedge clk_tb);
        flush_tb = 1'b1;

        @(posedge clk_tb);
        #1;
        assert (valid_out_tb === 1'b0 && reg_write_out_tb === 1'b0 &&
                mem_to_reg_out_tb === 1'b0 && branch_out_tb === 1'b0 &&
                blez_out_tb === 1'b0 && mem_read_out_tb === 1'b0 &&
                mem_write_out_tb === 1'b0 && jump_out_tb === 1'b0 &&
                jal_out_tb === 1'b0 && jr_out_tb === 1'b0 &&
                lwinc_out_tb === 1'b0)
            else $display("failed at case number 3 - flush clears valid and control outputs");

        // Case 4: Load new values after flush is released
        @(negedge clk_tb);
        flush_tb            = 1'b0;
        valid_in_tb         = 1'b1;
        reg_write_in_tb     = 1'b0;
        mem_to_reg_in_tb    = 1'b0;
        branch_in_tb        = 1'b1;
        blez_in_tb          = 1'b0;
        mem_read_in_tb      = 1'b0;
        mem_write_in_tb     = 1'b1;
        jump_in_tb          = 1'b0;
        jal_in_tb           = 1'b0;
        jr_in_tb            = 1'b1;
        lwinc_in_tb         = 1'b0;
        branch_target_in_tb = 32'h0000_0050;
        pc_plus4_in_tb      = 32'h0000_008C;
        zero_in_tb          = 1'b0;
        alu_result_in_tb    = 32'h0000_0008;
        write_data_in_tb    = 32'h0000_001F;
        write_reg_in_tb     = 5'd31;
        write_reg_2_in_tb   = 5'd0;
        write_data_2_in_tb  = 32'h0000_0000;

        @(posedge clk_tb);
        #1;
        assert (valid_out_tb === 1'b1 && mem_write_out_tb === 1'b1 &&
                branch_out_tb === 1'b1 && jr_out_tb === 1'b1 &&
                alu_result_out_tb === 32'h0000_0008 && write_data_out_tb === 32'h0000_001F &&
                pc_plus4_out_tb === 32'h0000_008C && write_reg_out_tb === 5'd31)
            else $display("failed at case number 4 - update outputs after flush");

        // Case 5: Hold outputs when enable is low
        @(negedge clk_tb);
        enable_tb           = 1'b0;
        valid_in_tb         = 1'b0;
        reg_write_in_tb     = 1'b1;
        mem_write_in_tb     = 1'b0;
        alu_result_in_tb    = 32'hABD_CEF;
        write_reg_2_in_tb   = 5'd10;
        write_data_2_in_tb  = 32'h0000_0099;

        @(posedge clk_tb);
        #1;
        assert (valid_out_tb === 1'b1 && reg_write_out_tb === 1'b0 &&
                mem_write_out_tb === 1'b1 && jr_out_tb === 1'b1 &&
                alu_result_out_tb === 32'h0000_0008 && write_reg_2_out_tb === 5'd0 &&
                write_data_2_out_tb === 32'h0000_0000)
            else $display("failed at case number 5 - hold outputs when enable is low");

        // Case 6: Invalid valid_in propagates to valid output when enabled
        @(negedge clk_tb);
        enable_tb   = 1'b1;
        valid_in_tb = 1'b0;

        @(posedge clk_tb);
        #1;
        assert (valid_out_tb === 1'b0)
            else $display("failed at case number 6 - invalid input propagates");

        // Case 7: Flush has priority over enable
        @(negedge clk_tb);
        enable_tb   = 1'b0;
        flush_tb    = 1'b1;
        valid_in_tb = 1'b1;

        @(posedge clk_tb);
        #1;
        assert (valid_out_tb === 1'b0 && jr_out_tb === 1'b0 && mem_write_out_tb === 1'b0)
            else $display("failed at case number 7 - flush has priority over enable");

        #10;
        $finish;
    end
endmodule