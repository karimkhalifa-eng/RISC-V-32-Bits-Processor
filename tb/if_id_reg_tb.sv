module if_id_reg_tb;
logic clk;
logic reset;
logic flush;
logic enable;

logic [31:0] instruction_in;
logic [31:0] pc_plus4_in;

logic [31:0] instruction_out;
logic [31:0] pc_plus4_out;
logic valid;

// DUT
if_id_reg dut (
    .clk(clk),
    .reset(reset),
    .flush(flush),
    .enable(enable),
    .instruction_in(instruction_in),
    .pc_plus4_in(pc_plus4_in),
    .instruction_out(instruction_out),
    .pc_plus4_out(pc_plus4_out),
    .valid(valid)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 
    clk = ~clk;
end

initial begin
    reset = 1;
    flush = 0;
    enable = 1;
    instruction_in = 32'h00000000;
    pc_plus4_in = 32'h00000000;
    
    // Check that the DUT captures inputs at the rising edge
@(negedge clk);
    instruction_in = 32'h12345678;
    pc_plus4_in = 32'h00000004;

@(posedge clk);
#1;

if (instruction_out !== 32'h12345678 ||
    pc_plus4_out !== 32'h00000004 ||
    valid !== 1'b1)
    $display("PRE-RESET CAPTURE FAILED");
else
    $display("PRE-RESET CAPTURE PASSED");

    //TEST 1: Reset the dut and check if the outputs are cleared
    @(negedge clk);
    reset = 0;
    #1;

    if (instruction_out !== 32'h0 ||
        pc_plus4_out !== 32'h0 || valid !== 1'b0)
        $display("TEST 1 FAILED");
    else
        $display("TEST 1 PASSED");

    @(negedge clk);
    reset = 1; // reset to 0 to start new test

    //TEST 2: Provide inputs and check if the outputs are updated correctly
    @(negedge clk);  
    //Falling edge: Testbench prepares data. 
    //Rising edge: DUT captures data 
    //1 ns later: Testbench checks results.
    //this is to avoid race conditions 
    instruction_in = 32'h12345678;
    pc_plus4_in = 32'h00000004;

    @(posedge clk);
    #1;
    if (instruction_out !== 32'h12345678 || pc_plus4_out !== 32'h00000004 || valid !== 1'b1)
    $display("TEST 2 FAILED");
    else 
    $display("TEST 2 PASSED");

    //TEST 3: Flush the dut and check on valid signal while keeping the instruction and pc_plus4 values the same
    @(negedge clk);
    flush = 1;

    @(posedge clk);
    #1;
    if (valid !== 1'b0 ||
    instruction_out !== 32'h12345678 ||
    pc_plus4_out !== 32'h00000004)
    $display("TEST 3 FAILED");
    else
    $display("TEST 3 PASSED");

    //TEST 4: Provide new inputs and check if the outputs are updated correctly after flush
    @(negedge clk);
    flush = 0;
    instruction_in = 32'h87654321;
    pc_plus4_in = 32'h00000008;

    @(posedge clk);
    #1;
    if (instruction_out !== 32'h87654321 || pc_plus4_out !== 32'h00000008 || valid !== 1'b1)
    $display("TEST 4 FAILED");
    else
    $display("TEST 4 PASSED");

    //TEST 5: Check that the DUT holds its outputs when enable is low
    @(negedge clk);
    enable = 0;
    flush = 0;
    instruction_in = 32'hFFFFFFFF;
    pc_plus4_in = 32'hFFFFFFFF;

    @(posedge clk);
    #1;
    if (instruction_out !== 32'h87654321 || pc_plus4_out !== 32'h00000008 || valid !== 1'b1)
    $display("TEST 5 FAILED");
    else
    $display("TEST 5 PASSED");

#10;
$finish;
end
endmodule