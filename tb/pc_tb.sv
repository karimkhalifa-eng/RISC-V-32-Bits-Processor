module pc_tb;

    logic clk;
    logic reset;
    logic enable;
    logic [31:0] pc;
    logic [31:0] next_pc;

    pc dut (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .enable(enable),
        .pc(pc)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        // Initial values
        reset = 0;
        enable = 0;
        next_pc = 0;

        // Test 1: Asynchronous reset
        #2;
        if (pc === 32'd0)
            $display("TEST 1: PASS - Reset");
        else
            $error("TEST 1: FAIL - Reset");

        // Release reset
        @(negedge clk);
        reset = 1;

        // Test 2: Normal PC update
        enable = 1;
        next_pc = 32'd4;

        @(posedge clk);
        #1;

        if (pc === 32'd4)
            $display("TEST 2: PASS - PC Update");
        else
            $error("TEST 2: FAIL - PC Update");

        // Test 3: Enable disabled, PC should hold
        @(negedge clk);
        enable = 0;
        next_pc = 32'd8;

        @(posedge clk);
        #1;

        if (pc === 32'd4)
            $display("TEST 3: PASS - PC Hold");
        else
            $error("TEST 3: FAIL - PC Hold");

        // Test 4: Enable active again
        @(negedge clk);
        enable = 1;

        @(posedge clk);
        #1;

        if (pc === 32'd8)
            $display("TEST 4: PASS - PC Update After Hold");
        else
            $error("TEST 4: FAIL - PC Update After Hold");

        $display("PC TESTING FINISHED");
        $finish;

    end

endmodule

