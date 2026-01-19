`timescale 10ps / 10ps

module ALU_4_op_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_WORD = 32;
  // I/O for UUT
  reg [NB_WORD-1:0] i_data_a, i_data_b;
  reg [3:0] i_opcode;
  wire [NB_WORD-1:0] o_result;

  // constants to use on TVG
  localparam NULL_WORD = {NB_WORD{1'b0}};
  localparam ZERO_V = NULL_WORD;
  localparam FULL_V = {NB_WORD{1'b1}};
  localparam LOW = 32'b0;
  localparam HIGH = 32'b1;
  // opcodes
  localparam AND = 4'b0000;
  localparam OR = 4'b0001;
  localparam ADD = 4'b0010;
  localparam SUB = 4'b0011;
  localparam SLL = 4'b0100;
  localparam SLT = 4'b0101;
  localparam SLTU = 4'b0110;
  localparam XOR = 4'b0111;
  localparam SRL = 4'b1000;
  localparam SRA = 4'b1001;
  localparam LUI = 4'b1010;
  // variables to use on TVG
  integer assert_n = -1;
  
  /* UNIT UNDER TEST */
  ALU_4_op uut (
    .i_data_a(i_data_a),
    .i_data_b(i_data_b),
    .i_opcode(i_opcode),
    .o_result(o_result)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] exp_r
    );
    begin
      assert_n = assert_n + 1;
      if(o_result !== exp_r)
      begin
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("Result = %b (exp: %b)", o_result, exp_r);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("ALU_4_op testbench started. On failure, attend the one with",
     "lower #n first.");
    // initialization of inputs to default values
    #1 i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    // next one is actually an invalid opcode
    #1 i_opcode = 4'b1111;
    
    /* invalid opcode */
    #1 i_data_a = 32'd42;
    #1 i_data_b = 32'd7;
    // opcode already set as invalid
    #1 assert(ZERO_V); // 0
    /* ADD */
    // normal ADD without carry
    i_opcode = ADD;
    #1 assert(32'd49); // 1

    // ADD that produces carry
    i_data_a = FULL_V;
    #1 i_data_b = 32'd3;
    #1 assert(32'd2); // 2
    
    // ADD resulting in zero
    i_data_a = FULL_V;
    #1 i_data_b = 32'h1;
    #1 assert(ZERO_V); // 3
    // zero plus zero
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    #1 assert(ZERO_V); // 4

    /* SUB */
    // normal SUB
    i_opcode = SUB;
    #1 i_data_a = 32'd10;
    #1 i_data_b = 32'd4;
    #1 assert(32'd6); // 5
    // SUB resulting in zero
    i_data_b = 32'd10;
    #1 assert(ZERO_V); // 6
    // SUB resulting in unsigned wrap-around;
    i_data_b = 32'd12;
    #1 assert(32'hFFFF_FFFE); // 7
    // zero minus zero
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    #1 assert(ZERO_V); // 8

    /* AND */
    // normal AND
    i_opcode = AND;
    i_data_a = 32'hAAAAAAAA;
    i_data_b = 32'hCCCCCCCC;
    #1 assert(32'h88888888); // 9
    // AND resulting in all zeros

    i_data_b = ZERO_V;
    #1 assert(ZERO_V); // 10
    // AND with all ones
    i_data_a = FULL_V;
    #1 i_data_b = FULL_V;
    #1 assert(FULL_V); // 11

    /* OR */
    // normal OR
    i_opcode = OR;
    i_data_a = 32'h12345678;
    i_data_b = 32'hF0F0F0F0;
    #1 assert(32'hF2F4F6F8); // 12
    // OR resulting in all ones
    i_data_b = FULL_V;
    #1 assert(FULL_V); // 13
    // OR resulting in all zeros
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    #1 assert(ZERO_V); // 14

    /* LUI */
    i_opcode = LUI;
    i_data_b = 32'hDEADBEEF;
    #1 assert(32'hDEADBEEF); // 15

    /* SLL */
    i_opcode = SLL;
    i_data_a = 32'h0000_00FF;
    i_data_b = 32'd8;
    #1 assert(32'h0000_FF00); // 16
    // shift by 0 (should be unchanged)
    i_data_b = 32'd0;
    #1 assert(32'h0000_00FF); // 17
    // shift by 32 (should result the same as shift by 0)
    i_data_b = 32'd32;
    #1 assert(32'h0000_00FF); // 18

    /* SLTU */
    i_opcode = SLTU;
    // a < b
    i_data_a = 32'd10;
    i_data_b = 32'd20;
    #1 assert(HIGH); // 18
    // a == b
    i_data_a = 32'd42;
    i_data_b = 32'd42;
    #1 assert(LOW); // 19
    // a > b
    i_data_a = 32'd100;
    i_data_b = 32'd50;
    #1 assert(LOW); // 20

    /* SLT */
    i_opcode = SLT;
    // a = -1, b = 1
    i_data_a = 32'hFFFF_FFFF;
    i_data_b = 32'd1;
    #1 assert(HIGH); // 21
    // a = -1, b = -1
    i_data_a = 32'hFFFF_FFFF;
    i_data_b = 32'hFFFF_FFFF;
    #1 assert(LOW); // 22
    // a = -5, b = -10
    i_data_a = 32'hFFFF_FFFB;
    i_data_b = 32'hFFFF_FFF6;
    #1 assert(LOW); // 23
    // a = min negative, b = max positive
    i_data_a = 32'h8000_0000;
    i_data_b = 32'h7FFF_FFFF;
    #1 assert(HIGH); // 24

    /* XOR */
    i_opcode = XOR;
    i_data_a = 32'hFFFF_0000;
    i_data_b = 32'h1234_5678;
    #1 assert(32'hEDCB_5678); // 25
    // XOR resulting in all zeros
    i_data_b = 32'hFFFF_0000;
    #1 assert(ZERO_V); // 26
    // XOR resulting in all ones
    i_data_a = FULL_V;
    #1 i_data_b = ZERO_V;
    #1 assert(FULL_V); // 27

    /* SRL */
    i_opcode = SRL;
    i_data_a = 32'hFFFF_FFFF;
    i_data_b = 32'd4;
    #1 assert(32'h0FFF_FFFF); // 28
    // shift by 32 should result in the same as shift by 0
    i_data_a = 32'h1234_5678;
    i_data_b = 32'd32;
    #1 assert(32'h1234_5678); // 29

    /* SRA */
    i_opcode = SRA;
    // normal arithmetic right shift
    i_data_a = 32'h0000_00FF;
    i_data_b = 32'd4;
    #1 assert(32'h0000_000F); // 30
    // a = -128 b =4
    i_data_a = 32'hFFFF_FF80;
    #1 assert(32'hFFFF_FFF8); // 31
    // a = 0, b = 4
    i_data_a = ZERO_V;
    #1 assert(ZERO_V); // 32
    // a = max positive, b = 31, should result in 0
    i_data_a = 32'h7FFF_FFFF;
    i_data_b = 32'd31;
    #1 assert(ZERO_V); // 33
    // a = min negative, b = 31, should result in -1
    i_data_a = 32'h8000_0000;
    #1 assert(FULL_V); // 34

    $display("ALU_4_op testbench finished.");
    $finish;
  end
endmodule
