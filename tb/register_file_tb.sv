module register_file_tb;

logic clk;

// First write port
logic write_enable;
logic [4:0] write_address;
logic [31:0] write_data;

// Second write port
logic write_enable_2;
logic [4:0] write_address_2;
logic [31:0] write_data_2;

// Read ports
logic [4:0] read_address_1;
logic [4:0] read_address_2;
logic [31:0] read_data_1;
logic [31:0] read_data_2;

register_file dut(

.clk(clk),
.write_enable(write_enable),
.write_address(write_address),
.write_data(write_data),
.write_enable_2(write_enable_2),
.write_address_2(write_address_2),
.write_data_2(write_data_2),
.read_address_1(read_address_1),
.read_address_2(read_address_2),
.read_data_1(read_data_1),
.read_data_2(read_data_2)

);

// Generate the clock
initial begin
clk = 0;
  forever begin
    #5;
    clk = ~clk;
  end
end

// Initialize all inputs
initial begin
write_enable = 0;
write_address = 0;
write_data = 0;
write_enable_2 = 0;
write_address_2 = 0;
write_data_2 = 0;
read_address_1 = 0;
read_address_2 = 0;
end

// Main test sequence
initial begin

  // TEST 1: Write 100 into register 5 and read it
    #10;
    write_enable = 1;
    write_address = 5;
    write_data = 100;

    @(posedge clk);
    @(negedge clk);

    write_enable = 0;
    read_address_1 = 5;

    #1;

    if (read_data_1 == 100)
      $display("TEST 1: PASS");
    else
      $error("TEST 1: FAIL - Expected 100, got %d", read_data_1);

  // TEST 2: Attempt to write 200 into register 0
    write_enable = 1;
    write_address = 0;
    write_data = 200;

    @(posedge clk);
    @(negedge clk);

    write_enable = 0;
    read_address_1 = 0;

    #1;

    if (read_data_1 == 0)
      $display("TEST 2: PASS");
    else
      $error("TEST 2: FAIL - Expected 0, got %d", read_data_1);

    // TEST 3: Write to two different registers using the first port
    write_enable = 1;
    write_address = 7;
    write_data = 300;

    @(posedge clk);
    @(negedge clk);

    write_enable = 0;
    write_enable = 1;
    write_address = 10;
    write_data = 400;

    @(posedge clk);
    @(negedge clk);

    write_enable = 0;
    read_address_1 = 7;
    read_address_2 = 10;

    #1;

    if (read_data_1 == 300 && read_data_2 == 400)
        $display("TEST 3: PASS");
    else
        $error("TEST 3: FAIL - Port 1 = %d, Port 2 = %d", read_data_1, read_data_2);

    // TEST 4: Simultaneous writes using both write ports
    write_enable = 1;
    write_address = 12;
    write_data = 500;
    write_enable_2 = 1;
    write_address_2 = 13;
    write_data_2 = 600;

    @(posedge clk);
    @(negedge clk);

    write_enable = 0;
    write_enable_2 = 0;
    read_address_1 = 12;
    read_address_2 = 13;

    #1;

    if (read_data_1 == 500 && read_data_2 == 600)
     $display("TEST 4: PASS");
    else
       $error("TEST 4: FAIL - Port 1 = %d, Port 2 = %d", read_data_1, read_data_2);

    #10;
    $finish;

end

endmodule
