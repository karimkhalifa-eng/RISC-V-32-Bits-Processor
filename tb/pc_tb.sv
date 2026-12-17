module pc_tb ;

logic clk;
logic reset;
logic [31:0] pc;
logic [31:0] next_pc;

pc dut(

.clk(clk),
.reset(reset),
.pc(pc),
.next_pc(next_pc)

);

initial begin
clk = 0;

forever begin
#5;
clk = ~clk;
end

end

initial begin
reset = 1;
next_pc = 4;
@(posedge clk);
@(negedge clk);
reset = 0;

@(posedge clk);
@(negedge clk);
$display(pc);

next_pc = 8;
@(posedge clk);
@(negedge clk);
$display("PC = %0d", pc);

#10;
$finish;
end

endmodule
