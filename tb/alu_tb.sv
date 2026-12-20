// aluop: 0 = add, 1 = sub, 2 = and, 3 = or, 4 = slt

module alu_tb;
timeunit 1ns;
timeprecision 100ps;

logic [2:0]  aluop_t;
logic        alusrc_t;
logic        signextend_t;
logic [31:0] num_1_t;
logic [31:0] num_2_t;
logic [15:0] imm16_t;
logic [31:0] res_t;
logic        zero_t;

int errors = 0;
int total  = 0;

alu dut(
    .aluop(aluop_t),
    .alusrc(alusrc_t),
    .blez(1'b0),
    .signextend(signextend_t),
    .num_1(num_1_t),
    .num_2(num_2_t),
    .imm16(imm16_t),
    .res(res_t),
    .zero(zero_t)
);

//Reference model
function automatic logic [31:0] expected_res(
  input logic [2:0]  op,
  input logic        src,
  input logic        sign_extd,
  input logic [31:0] a,
  input logic [31:0] b,
  input logic [15:0] im
);
  logic [31:0] ext, opb;
  begin
    ext = sign_extd ? {{16{im[15]}}, im} : {16'b0, im};
    opb =  (src== 1'b1) ? ext : b;
    case (op)
      3'd0:    expected_res = a + opb;
      3'd1:    expected_res = a - opb;
      3'd2:    expected_res = a & opb;
      3'd3:    expected_res = a | opb;
      3'd4:    expected_res = ($signed(a) < $signed(opb)) ? 32'd1 : 32'd0;
      default: expected_res = 32'd0;
    endcase
  end
endfunction

//Apply one case and check it 
task automatic test(
  input string       name,
  input logic [2:0]  op,
  input logic        src,
  input logic        sign_extd,
  input logic [31:0] a,
  input logic [31:0] b,
  input logic [15:0] im
);
  logic [31:0] exp_res;
  logic        exp_zero;
  begin
    aluop_t = op;  alusrc_t = src;  signextend_t = sign_extd;
    num_1_t = a;   num_2_t  = b;    imm16_t      = im;
    #10;                                   // let the outputs settle
    exp_res  = expected_res(op, src, sign_extd, a, b, im);
    exp_zero = (exp_res == 32'd0);
    total++;
    if (res_t !== exp_res || zero_t !== exp_zero) begin
      errors++;
      $display("FAIL [%s] aluop=%0d alusrc=%b sign_extd=%b num_1=%0d num_2=%0d imm16=%0d | res=%0d (exp %0d) zero=%b (exp %b)",
               name, op, src, sign_extd, $signed(a), $signed(b), $signed(im),
               $signed(res_t), $signed(exp_res), zero_t, exp_zero);
    end
  end
endtask

initial begin
  // 1) alusrc=0, num_1 > num_2, imm positive
  for (int op = 0; op < 5; op++) test("alusrc0 n1>n2", op[2:0], 0, 1, 54, 16, 10);

  // 2) alusrc=1, same values
  for (int op = 0; op < 5; op++) test("alusrc1 n1>imm", op[2:0], 1, 1, 54, 16, 10);

  // 3) alusrc=1, num_1 < num_2 and num_1 < imm
  for (int op = 0; op < 5; op++) test("alusrc1 n1<imm", op[2:0], 1, 1, 16, 54, 50);

  // 4) alusrc=0, num_1 < num_2
  for (int op = 0; op < 5; op++) test("alusrc0 n1<n2", op[2:0], 0, 1, 16, 54, 50);

  // 5) negative immediate, sign-extended
  for (int op = 0; op < 5; op++) test("imm neg sext", op[2:0], 1, 1, 16, 54, -50);

  // 6) negative immediate, zero-extended (andi / ori style)
  for (int op = 0; op < 5; op++) test("imm neg zext", op[2:0], 1, 0, 16, 54, -50);

  // 7) beq (sub gives zero)
  test("beq by num_2",     3'd1, 0, 1, 54, 54, -50);
  test("beq by immediate", 3'd1, 1, 1, 16, 54, 16);

  // 8) slt with two negatives
  test("slt neg,neg num_2", 3'd4, 0, 1, -16, -54, -50);
  test("slt neg,neg imm",   3'd4, 1, 1, -54, -16, -50);

  // 9) extra cases that were missing
  test("slt -1 < 1",        3'd4, 0, 1, -1, 1, 0);   // catches unsigned compare
  test("slt 1 < -1",        3'd4, 0, 1, 1, -1, 0);
  test("slt equal",         3'd4, 0, 1, 5, 5, 0);
  test("add gives zero",    3'd0, 0, 1, 5, -5, 0);   // zero flag from add
  test("add overflow",      3'd0, 0, 1, 32'h7FFFFFFF, 1, 0);
  test("and gives zero",    3'd2, 0, 1, 32'hF0F0F0F0, 32'h0F0F0F0F, 0);

  //Summary
  $display("--------------------------------------------");
  if (errors == 0) $display("ALL TESTS PASSED (%0d checks)", total);
  else             $display("TESTS FAILED: %0d of %0d checks", errors, total);
  $display("--------------------------------------------");
  $finish;
end

endmodule