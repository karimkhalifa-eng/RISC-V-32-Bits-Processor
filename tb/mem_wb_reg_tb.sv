`timescale 1ns/1ps

module mem_wb_reg_tb;

    // Clock and reset
    logic clk_tb;
    logic rst_tb;
    logic enable_tb;
    logic flush_tb;
    logic valid_in_tb;
    logic valid_tb;

    // Inputs from MEM stage
    logic reg_write_in_tb;
    logic mem_to_reg_in_tb;
    logic [31:0] read_data_in_tb;
    logic [31:0] alu_result_in_tb;
    logic [4:0] write_reg_in_tb;

    // Outputs to WB stage
    logic reg_write_out_tb;
    logic mem_to_reg_out_tb;
    logic [31:0] read_data_out_tb;
    logic [31:0] alu_result_out_tb;
    logic [4:0] write_reg_out_tb;

    // DUT
    mem_wb_reg dut (
        .clk(clk_tb),
        .rst(rst_tb),
        .enable(enable_tb),
        .flush(flush_tb),
        .valid_in(valid_in_tb),
        .valid(valid_tb),

        .reg_write_in(reg_write_in_tb),
        .mem_to_reg_in(mem_to_reg_in_tb),

        .read_data_in(read_data_in_tb),
        .alu_result_in(alu_result_in_tb),
        .write_reg_in(write_reg_in_tb),

        .reg_write_out(reg_write_out_tb),
        .mem_to_reg_out(mem_to_reg_out_tb),

        .read_data_out(read_data_out_tb),
        .alu_result_out(alu_result_out_tb),
        .write_reg_out(write_reg_out_tb)
    );

    // Clock generation
    initial clk_tb = 0;
    always #5 clk_tb = ~clk_tb;

    // Main stimulus
    initial begin

        // Initialize inputs
        rst_tb = 0;
        enable_tb = 1;
        flush_tb = 0;
        valid_in_tb = 1;

        reg_write_in_tb = 0;
        mem_to_reg_in_tb = 0;
        read_data_in_tb = 0;
        alu_result_in_tb = 0;
        write_reg_in_tb = 0;

        // TEST 1: Asynchronous reset
        #1;
        assert (valid_tb == 0 &&
                reg_write_out_tb == 0 &&
                mem_to_reg_out_tb == 0 &&
                read_data_out_tb == 0 &&
                alu_result_out_tb == 0 &&
                write_reg_out_tb == 0)
            else $error("TEST 1 FAILED: Reset!");

        // Release reset
        @(negedge clk_tb);
        rst_tb = 1;

        // TEST 2: R-type instruction (ADD)
        reg_write_in_tb = 1;
        mem_to_reg_in_tb = 0;
        read_data_in_tb = 32'h9999_9999;
        alu_result_in_tb = 32'd42;
        write_reg_in_tb = 5'd10;

        @(posedge clk_tb);
        #1;
        assert (valid_tb == 1 &&
                reg_write_out_tb == 1 &&
                mem_to_reg_out_tb == 0 &&
                alu_result_out_tb == 32'd42 &&
                write_reg_out_tb == 5'd10)
            else $error("TEST 2 FAILED: R-type latch!");

        // TEST 3: Load Word
        @(negedge clk_tb);
        reg_write_in_tb = 1;
        mem_to_reg_in_tb = 1;
        read_data_in_tb = 32'h00AB_CDEF;
        alu_result_in_tb = 32'h1001_0004;
        write_reg_in_tb = 5'd16;

        @(posedge clk_tb);
        #1;
        assert (valid_tb == 1 &&
                reg_write_out_tb == 1 &&
                mem_to_reg_out_tb == 1 &&
                read_data_out_tb == 32'h00AB_CDEF &&
                write_reg_out_tb == 5'd16)
            else $error("TEST 3 FAILED: LW latch!");

        // TEST 4: Store Word
        @(negedge clk_tb);
        reg_write_in_tb = 0;
        mem_to_reg_in_tb = 0;
        read_data_in_tb = 32'd0;
        alu_result_in_tb = 32'h1001_0008;
        write_reg_in_tb = 5'd0;

        @(posedge clk_tb);
        #1;
        assert (valid_tb == 1 &&
                reg_write_out_tb == 0 &&
                alu_result_out_tb == 32'h1001_0008 &&
                write_reg_out_tb == 5'd0)
            else $error("TEST 4 FAILED: SW latch!");

        // TEST 5: Enable = 0 (hold previous values)
        @(negedge clk_tb);
        enable_tb = 0;
        reg_write_in_tb = 1;
        mem_to_reg_in_tb = 1;
        read_data_in_tb = 32'hFFFFFFFF;
        alu_result_in_tb = 32'hFFFFFFFF;
        write_reg_in_tb = 5'd20;

        @(posedge clk_tb);
        #1;
        assert (valid_tb == 1 &&
                reg_write_out_tb == 0 &&
                mem_to_reg_out_tb == 0 &&
                read_data_out_tb == 32'd0 &&
                alu_result_out_tb == 32'h1001_0008 &&
                write_reg_out_tb == 5'd0)
            else $error("TEST 5 FAILED: Enable hold!");

        // TEST 6: Flush clears valid but holds data
        @(negedge clk_tb);
        enable_tb = 1;
        flush_tb = 1;

        @(posedge clk_tb);
        #1;
        assert (valid_tb == 0 &&
                reg_write_out_tb == 0 &&
                alu_result_out_tb == 32'h1001_0008)
            else $error("TEST 6 FAILED: Flush!");

        // TEST 7: valid_in = 0
        @(negedge clk_tb);
        flush_tb = 0;
        valid_in_tb = 0;
        reg_write_in_tb = 1;
        read_data_in_tb = 32'd100;

        @(posedge clk_tb);
        #1;
        assert (valid_tb == 0 &&
                reg_write_out_tb == 1 &&
                read_data_out_tb == 32'd100)
            else $error("TEST 7 FAILED: Valid propagation!");

        // TEST 8: Flush priority over enable
        @(negedge clk_tb);
        valid_in_tb = 1;
        enable_tb = 1;
        flush_tb = 1;
        read_data_in_tb = 32'd200;

        @(posedge clk_tb);
        #1;
        assert (valid_tb == 0 &&
                read_data_out_tb == 32'd100)
            else $error("TEST 8 FAILED: Flush priority!");

        // TEST 9: Mid-cycle asynchronous reset
        @(negedge clk_tb);
        flush_tb = 0;
        #2;
        rst_tb = 0;
        #1;

        assert (valid_tb == 0 &&
                reg_write_out_tb == 0 &&
                mem_to_reg_out_tb == 0 &&
                read_data_out_tb == 0 &&
                alu_result_out_tb == 0 &&
                write_reg_out_tb == 0)
            else $error("TEST 9 FAILED: Async reset!");

        $display("All MEM/WB tests completed!");
        $finish;

    end

endmodule
