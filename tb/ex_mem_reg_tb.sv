
`timescale 1ns/1ps

module ex_mem_reg_tb;

  // Clock and reset
  logic clk_tb;
  logic rst_tb;
  logic enable_tb;
  logic flush_tb;
  logic valid_in_tb;
  logic valid_tb;

  // Inputs coming from EX stage
  logic reg_write_in_tb;
  logic mem_to_reg_in_tb;
  logic branch_in_tb;
  logic mem_read_in_tb;
  logic mem_write_in_tb;
  logic [31:0] branch_target_in_tb;
  logic zero_in_tb;
  logic [31:0] alu_result_in_tb;
  logic [31:0] write_data_in_tb;
  logic [4:0] write_reg_in_tb;

  // Outputs going to MEM stage
  logic reg_write_out_tb;
  logic mem_to_reg_out_tb;
  logic branch_out_tb;
  logic mem_read_out_tb;
  logic mem_write_out_tb;
  logic [31:0] branch_target_out_tb;
  logic zero_out_tb;
  logic [31:0] alu_result_out_tb;
  logic [31:0] write_data_out_tb;
  logic [4:0] write_reg_out_tb;

  // DUT
  ex_mem_reg dut (
    .clk(clk_tb),
    .rst(rst_tb),
    .enable(enable_tb),
    .flush(flush_tb),
    .valid_in(valid_in_tb),
    .valid(valid_tb),

    .reg_write_in(reg_write_in_tb),
    .mem_to_reg_in(mem_to_reg_in_tb),
    .branch_in(branch_in_tb),
    .mem_read_in(mem_read_in_tb),
    .mem_write_in(mem_write_in_tb),
    .branch_target_in(branch_target_in_tb),
    .zero_in(zero_in_tb),
    .alu_result_in(alu_result_in_tb),
    .write_data_in(write_data_in_tb),
    .write_reg_in(write_reg_in_tb),

    .reg_write_out(reg_write_out_tb),
    .mem_to_reg_out(mem_to_reg_out_tb),
    .branch_out(branch_out_tb),
    .mem_read_out(mem_read_out_tb),
    .mem_write_out(mem_write_out_tb),
    .branch_target_out(branch_target_out_tb),
    .zero_out(zero_out_tb),
    .alu_result_out(alu_result_out_tb),
    .write_data_out(write_data_out_tb),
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
    branch_in_tb = 0;
    mem_read_in_tb = 0;
    mem_write_in_tb = 0;
    branch_target_in_tb = 0;
    zero_in_tb = 0;
    alu_result_in_tb = 0;
    write_data_in_tb = 0;
    write_reg_in_tb = 0;

    // TEST 1: Asynchronous reset
    #1;
    assert (valid_tb == 0 &&
            reg_write_out_tb == 0 &&
            alu_result_out_tb == 0)
      else $error("TEST 1 FAILED: Reset!");

    // Release reset
    repeat(2) @(posedge clk_tb);
    @(negedge clk_tb);
    rst_tb = 1;

    // TEST 2: R-type instruction
    reg_write_in_tb = 1;
    alu_result_in_tb = 32'd42;
    write_reg_in_tb = 5'd10;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 1 &&
            reg_write_out_tb == 1 &&
            alu_result_out_tb == 32'd42 &&
            write_reg_out_tb == 5'd10)
      else $error("TEST 2 FAILED: R-type latch!");

    // TEST 3: Load Word
    @(negedge clk_tb);
    reg_write_in_tb = 1;
    mem_to_reg_in_tb = 1;
    mem_read_in_tb = 1;
    mem_write_in_tb = 0;
    alu_result_in_tb = 32'h1001_0004;
    write_reg_in_tb = 5'd16;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 1 &&
            mem_read_out_tb == 1 &&
            mem_to_reg_out_tb == 1 &&
            alu_result_out_tb == 32'h1001_0004)
      else $error("TEST 3 FAILED: LW latch!");

    // TEST 4: Store Word
    @(negedge clk_tb);
    reg_write_in_tb = 0;
    mem_to_reg_in_tb = 0;
    mem_read_in_tb = 0;
    mem_write_in_tb = 1;
    alu_result_in_tb = 32'h1001_0008;
    write_data_in_tb = 32'hABCDEF;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 1 &&
            mem_write_out_tb == 1 &&
            write_data_out_tb == 32'hABCDEF &&
            alu_result_out_tb == 32'h1001_0008)
      else $error("TEST 4 FAILED: SW latch!");

    // TEST 5: Branch signals
    @(negedge clk_tb);
    mem_write_in_tb = 0;
    branch_in_tb = 1;
    zero_in_tb = 1;
    branch_target_in_tb = 32'h0040_0080;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 1 &&
            branch_out_tb == 1 &&
            zero_out_tb == 1 &&
            branch_target_out_tb == 32'h0040_0080)
      else $error("TEST 5 FAILED: Branch latch!");

    // TEST 6: Enable = 0 (hold previous values)
    @(negedge clk_tb);
    enable_tb = 0;
    branch_in_tb = 0;
    zero_in_tb = 0;
    branch_target_in_tb = 32'h12345678;
    alu_result_in_tb = 32'hFFFFFFFF;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 1 &&
            branch_out_tb == 1 &&
            zero_out_tb == 1 &&
            branch_target_out_tb == 32'h0040_0080 &&
            alu_result_out_tb == 32'h1001_0008)
      else $error("TEST 6 FAILED: Enable hold!");

    // TEST 7: Flush clears valid but holds data
    @(negedge clk_tb);
    enable_tb = 1;
    flush_tb = 1;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 0 &&
            branch_out_tb == 1 &&
            branch_target_out_tb == 32'h0040_0080)
      else $error("TEST 7 FAILED: Flush!");

    // TEST 8: Valid input = 0
    @(negedge clk_tb);
    flush_tb = 0;
    valid_in_tb = 0;
    branch_in_tb = 0;
    alu_result_in_tb = 32'd100;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 0 &&
            alu_result_out_tb == 32'd100)
      else $error("TEST 8 FAILED: Valid propagation!");

    // TEST 9: Flush has priority over enable
    @(negedge clk_tb);
    valid_in_tb = 1;
    enable_tb = 1;
    flush_tb = 1;
    alu_result_in_tb = 32'd200;

    @(posedge clk_tb);
    #1;
    assert (valid_tb == 0 &&
            alu_result_out_tb == 32'd100)
      else $error("TEST 9 FAILED: Flush priority!");

    // TEST 10: Mid-cycle asynchronous reset
    @(negedge clk_tb);
    flush_tb = 0;
    #2;
    rst_tb = 0;
    #1;

    assert (valid_tb == 0 &&
            reg_write_out_tb == 0 &&
            branch_out_tb == 0 &&
            alu_result_out_tb == 0 &&
            branch_target_out_tb == 0)
      else $error("TEST 10 FAILED: Asynchronous reset!");

    $display("All EX/MEM tests completed!");
    $finish;

  end

endmodule
