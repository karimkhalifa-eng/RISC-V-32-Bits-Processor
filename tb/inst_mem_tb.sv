module inst_mem_tb;

logic [31:0] address;
logic [31:0] instruction;

inst_mem dut (
.address(address),
.instruction(instruction)
);

initial begin

    // TEST 1
    address = 0;
    #10;

    if (instruction === 32'h20010005)
        $display("TEST 1: PASS");
    else
        $error("TEST 1: FAIL - Expected 20010005, Got %h", instruction);


    // TEST 2
    address = 4;
    #10;

    if (instruction === 32'h2002000A)
        $display("TEST 2: PASS");
    else
        $error("TEST 2: FAIL - Expected 2002000A, Got %h", instruction);


    // TEST 3
    address = 8;
    #10;

    if (instruction === 32'h00221820)
        $display("TEST 3: PASS");
    else
        $error("TEST 3: FAIL - Expected 00221820, Got %h", instruction);


    // TEST 4
    address = 12;
    #10;

    if (instruction === 32'h00412022)
        $display("TEST 4: PASS");
    else
        $error("TEST 4: FAIL - Expected 00412022, Got %h", instruction);


    // TEST 5
    address = 16;
    #10;

    if (instruction === 32'h00222824)
        $display("TEST 5: PASS");
    else
        $error("TEST 5: FAIL - Expected 00222824, Got %h", instruction);


    // TEST 6
    address = 20;
    #10;

    if (instruction === 32'h00223025)
        $display("TEST 6: PASS");
    else
        $error("TEST 6: FAIL - Expected 00223025, Got %h", instruction);


    // TEST 7
    address = 24;
    #10;

    if (instruction === 32'h30470006)
        $display("TEST 7: PASS");
    else
        $error("TEST 7: FAIL - Expected 30470006, Got %h", instruction);


    // TEST 8
    address = 28;
    #10;

    if (instruction === 32'h0022402A)
        $display("TEST 8: PASS");
    else
        $error("TEST 8: FAIL - Expected 0022402A, Got %h", instruction);


    // TEST 9
    address = 32;
    #10;

    if (instruction === 32'hAC030000)
        $display("TEST 9: PASS");
    else
        $error("TEST 9: FAIL - Expected AC030000, Got %h", instruction);


    // TEST 10
    address = 36;
    #10;

    if (instruction === 32'h8C090000)
        $display("TEST 10: PASS");
    else
        $error("TEST 10: FAIL - Expected 8C090000, Got %h", instruction);


    // TEST 11
    address = 40;
    #10;

    if (instruction === 32'h11230001)
        $display("TEST 11: PASS");
    else
        $error("TEST 11: FAIL - Expected 11230001, Got %h", instruction);


    // TEST 12
    address = 44;
    #10;

    if (instruction === 32'h200A0063)
        $display("TEST 12: PASS");
    else
        $error("TEST 12: FAIL - Expected 200A0063, Got %h", instruction);


    // TEST 13
    address = 48;
    #10;

    if (instruction === 32'h200A0007)
        $display("TEST 13: PASS");
    else
        $error("TEST 13: FAIL - Expected 200A0007, Got %h", instruction);


    // TEST 14
    address = 52;
    #10;

    if (instruction === 32'h0041582A)
        $display("TEST 14: PASS");
    else
        $error("TEST 14: FAIL - Expected 0041582A, Got %h", instruction);


    // TEST 15
    address = 56;
    #10;

    if (instruction === 32'h00226022)
        $display("TEST 15: PASS");
    else
        $error("TEST 15: FAIL - Expected 00226022, Got %h", instruction);


    // TEST 16
    address = 60;
    #10;

    if (instruction === 32'h0181682A)
        $display("TEST 16: PASS");
    else
        $error("TEST 16: FAIL - Expected 0181682A, Got %h", instruction);


    // TEST 17
    address = 64;
    #10;

    if (instruction === 32'h200EFFFF)
        $display("TEST 17: PASS");
    else
        $error("TEST 17: FAIL - Expected 200EFFFF, Got %h", instruction);


    // TEST 18
    address = 68;
    #10;

    if (instruction === 32'h31CF8000)
        $display("TEST 18: PASS");
    else
        $error("TEST 18: FAIL - Expected 31CF8000, Got %h", instruction);


    // TEST 19
    address = 72;
    #10;

    if (instruction === 32'h10220001)
        $display("TEST 19: PASS");
    else
        $error("TEST 19: FAIL - Expected 10220001, Got %h", instruction);


    // TEST 20
    address = 76;
    #10;

    if (instruction === 32'h20100001)
        $display("TEST 20: PASS");
    else
        $error("TEST 20: FAIL - Expected 20100001, Got %h", instruction);


    // TEST 21
    address = 80;
    #10;

    if (instruction === 32'hAC030008)
        $display("TEST 21: PASS");
    else
        $error("TEST 21: FAIL - Expected AC030008, Got %h", instruction);


    // TEST 22
    address = 84;
    #10;

    if (instruction === 32'h2011000C)
        $display("TEST 22: PASS");
    else
        $error("TEST 22: FAIL - Expected 2011000C, Got %h", instruction);


    // TEST 23
    address = 88;
    #10;

    if (instruction === 32'h8E32FFFC)
        $display("TEST 23: PASS");
    else
        $error("TEST 23: FAIL - Expected 8E32FFFC, Got %h", instruction);


    // TEST 24
    address = 92;
    #10;

    if (instruction === 32'h20000037)
        $display("TEST 24: PASS");
    else
        $error("TEST 24: FAIL - Expected 20000037, Got %h", instruction);


    // TEST 25
    address = 96;
    #10;

    if (instruction === 32'h18000001)
        $display("TEST 25: PASS");
    else
        $error("TEST 25: FAIL - Expected 18000001, Got %h", instruction);


    // TEST 26
    address = 100;
    #10;

    if (instruction === 32'h20140063)
        $display("TEST 26: PASS");
    else
        $error("TEST 26: FAIL - Expected 20140063, Got %h", instruction);


    // TEST 27
    address = 104;
    #10;

    if (instruction === 32'h18200001)
        $display("TEST 27: PASS");
    else
        $error("TEST 27: FAIL - Expected 18200001, Got %h", instruction);


    // TEST 28
    address = 108;
    #10;

    if (instruction === 32'h20150001)
        $display("TEST 28: PASS");
    else
        $error("TEST 28: FAIL - Expected 20150001, Got %h", instruction);


    // TEST 29
    address = 112;
    #10;

    if (instruction === 32'h20160004)
        $display("TEST 29: PASS");
    else
        $error("TEST 29: FAIL - Expected 20160004, Got %h", instruction);


    // TEST 30
    address = 116;
    #10;

    if (instruction === 32'hAC030004)
        $display("TEST 30: PASS");
    else
        $error("TEST 30: FAIL - Expected AC030004, Got %h", instruction);


    // TEST 31
    address = 120;
    #10;

    if (instruction === 32'hC2D70000)
        $display("TEST 31: PASS");
    else
        $error("TEST 31: FAIL - Expected C2D70000, Got %h", instruction);


    // TEST 32
    address = 124;
    #10;

    if (instruction === 32'hC2D8FFFC)
        $display("TEST 32: PASS");
    else
        $error("TEST 32: FAIL - Expected C2D8FFFC, Got %h", instruction);


    // TEST 33
    address = 128;
    #10;

    if (instruction === 32'h0C000023)
        $display("TEST 33: PASS");
    else
        $error("TEST 33: FAIL - Expected 0C000023, Got %h", instruction);


    // TEST 34
    address = 132;
    #10;

    if (instruction === 32'h20190001)
        $display("TEST 34: PASS");
    else
        $error("TEST 34: FAIL - Expected 20190001, Got %h", instruction);


    // TEST 35
    address = 136;
    #10;

    if (instruction === 32'h08000022)
        $display("TEST 35: PASS");
    else
        $error("TEST 35: FAIL - Expected 08000022, Got %h", instruction);


    // TEST 36
    address = 140;
    #10;

    if (instruction === 32'h03E00008)
        $display("TEST 36: PASS");
    else
        $error("TEST 36: FAIL - Expected 03E00008, Got %h", instruction);


    // TEST 37: Output stability
    #10;

    if (instruction === 32'h03E00008)
        $display("TEST 37: PASS");
    else
        $error("TEST 37: FAIL - Output changed unexpectedly");


    $finish;

end

endmodule
