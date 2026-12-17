`timescale 1ns/100ps

module data_mem_tb;

    logic        clk;
    logic [31:0] address;
    logic [31:0] write_data;
    logic        enable_write;
    logic [31:0] data;

    int errors = 0;
    

    data_mem dut (
        .clk(clk),
        .address(address),
        .write_data(write_data),
        .enable_write(enable_write),
        .data(data)
    );

    // Clock: flips every 5 ns (10 ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    // Write one word: set inputs at negedge, the write happens at the next
    // posedge, then turn write off.
    task write_word(input [31:0] addr, input [31:0] value);
       
        @(negedge clk);
        address      = addr;
        write_data   = value;
        enable_write = 1;
        @(posedge clk);
        @(negedge clk);
        enable_write = 0;
    endtask

    // Check that 'data' equals the expected value (1 ns after the last change).
    // A mismatch is reported with $error and counted.
    task check(input [31:0] expected, input string name);
        #1;
        if (data !== expected) begin
            $error("%s FAIL: addr 0x%08h expected %h, got %h", name, address, expected, data);
            errors++;
        end else begin
            $display("%s PASS: addr 0x%08h = %h", name, address, data);
        end
    endtask

    initial begin
        enable_write = 0;
        address      = 0;
        write_data   = 0;
        

        // TEST 1: memory starts at 0 (no X values)
        address = 32'd0;    check(32'd0, "TEST 1a (starts at 0)");
        address = 32'd124;  check(32'd0, "TEST 1b (last word starts at 0)");

        // TEST 2: write and read address 0
        write_word(32'd0, 32'd100);
        check(32'd100, "TEST 2 (write/read addr 0)");

        // TEST 3: write address 4, address 0 must not change
        write_word(32'd4, 32'd200);
        check(32'd200, "TEST 3a (write/read addr 4)");
        address = 32'd0;
        check(32'd100, "TEST 3b (addr 0 unchanged)");

        // TEST 4: overwrite an existing word
        write_word(32'd0, 32'd300);
        check(32'd300, "TEST 4 (overwrite)");
        address = 32'd4;
        check(32'd200, "TEST 4b (addr 4 unchanged)");

        // TEST 5: no write when enable_write = 0
        @(negedge clk);
        address      = 32'd8;
        write_data   = 32'd999;
        enable_write = 0;
        @(posedge clk);
        check(32'd0, "TEST 5 (no write when disabled)");

        // TEST 6: the write only happens on the clock edge, not before it
        @(negedge clk);
        address      = 32'd12;
        write_data   = 32'd555;
        enable_write = 1;
        check(32'd0, "TEST 6a (not written before clock edge)");
        @(posedge clk);
        check(32'd555, "TEST 6b (written after clock edge)");
        @(negedge clk);
        enable_write = 0;

        // TEST 7: asynchronous read - data follows the address, no clock needed
        address = 32'd0;   check(32'd300, "TEST 7a (async read addr 0)");
        address = 32'd4;   check(32'd200, "TEST 7b (async read addr 4)");
        address = 32'd12;  check(32'd555, "TEST 7c (async read addr 12)");

        // TEST 8: byte offset bits are ignored (address 5 is inside word 1)
        address = 32'd5;
        check(32'd200, "TEST 8 (byte offset ignored)");

        // TEST 9: last valid word (byte address 124 = word 31)
        write_word(32'd124, 32'hABCD1234);
        check(32'hABCD1234, "TEST 9 (last word)");

        // TEST 10: out-of-range read returns 0 (must not wrap to word 0)
        address = 32'd128;        check(32'd0, "TEST 10a (addr 128 reads 0)");
        address = 32'd132;        check(32'd0, "TEST 10b (addr 132 reads 0)");
        address = 32'hFFFFFFFC;   check(32'd0, "TEST 10c (negative addr reads 0)");

        // TEST 11: out-of-range write is ignored (must not overwrite word 0 or 1)
        write_word(32'd128, 32'hBAD0BAD0);
        write_word(32'd132, 32'hBAD1BAD1);
        write_word(32'hFFFFFFFC, 32'hBAD2BAD2);
        address = 32'd0;   check(32'd300, "TEST 11a (word 0 not overwritten)");
        address = 32'd4;   check(32'd200, "TEST 11b (word 1 not overwritten)");
        address = 32'd128; check(32'd0,   "TEST 11c (out of range still reads 0)");

        // TEST 12: the values the CPU test program expects (Mem[0..2] = 15)
        write_word(32'd0, 32'd15);
        write_word(32'd4, 32'd15);
        write_word(32'd8, 32'd15);
        address = 32'd0;   check(32'd15, "TEST 12a (Mem[0] = 15)");
        address = 32'd4;   check(32'd15, "TEST 12b (Mem[1] = 15)");
        address = 32'd8;   check(32'd15, "TEST 12c (Mem[2] = 15)");

        // Final result: a failing run ends with a fatal error
        if (errors == 0)
            $display("ALL DATA_MEM TESTS PASSED!");
        else
            $fatal(1, "DATA_MEM FAILED with %0d errors", errors);

        $finish;
    end

endmodule
