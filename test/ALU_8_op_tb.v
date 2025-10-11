`timescale 10ns / 1ns

module ALU_8_op_testbench;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_DATA = 8;
  localparam NB_OPCODE = 6;
  // I/O for uut
  reg [NB_DATA-1:0] i_data_a, i_data_b;
  reg [NB_OPCODE-1:0] i_opcode;
  wire [NB_DATA-1:0] o_result;
  wire o_zero, o_carry;
  // constants to use on TVG
  localparam ZERO_V = 0;
  localparam ONE_V = 1;
  localparam FULL_V = 255;
  // opcodes
  localparam ADD = 6'b100000;
  localparam SUB = 6'b100010;
  localparam AND = 6'b100100;
  localparam OR = 6'b100101;
  localparam XOR = 6'b100110;
  // Shift-Right Arithmetical
  localparam SRA = 6'b000011;
  // Shift-Right Logical
  localparam SRL = 6'b000010;
  localparam NOR = 6'b100111;
  // variables to use on TVG
  integer assert_n = -1;
  
  /* UNIT UNDER TEST */
  ALU_8_op uut (
    .i_data_a(i_data_a),
    .i_data_b(i_data_b),
    .i_opcode(i_opcode),
    .o_result(o_result),
    .o_zero(o_zero),
    .o_carry(o_carry)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_DATA-1:0] exp_result,
      input exp_zero, exp_carry
    );
    begin
      assert_n = assert_n + 1;
      if((o_result !== exp_result) || (o_zero !== exp_zero) || (o_carry !== exp_carry))
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("ALU_8_op testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    // next one is actually an invalid opcode
    #1 i_opcode = ZERO_V;
    
    /* invalid opcode */
    #1 i_data_a = 8'd42;
    #1 i_data_b = 8'd7;
    // opcode already set as invalid
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 0
    
    /* ADD */
    // normal ADD without carry
    i_opcode = ADD;
    #1 assert(8'd49, ZERO_V, ZERO_V); // 1
    // ADD that produces carry
    i_data_a = 8'd255;
    #1 i_data_b = 8'd3;
    #1 assert(8'd2, ZERO_V, ONE_V); // 2
    // ADD resulting in zero
    i_data_a = 8'd250;
    #1 i_data_b = 8'd6;
    #1 assert(ZERO_V, ONE_V, ONE_V); // 3
    // zero plus zero
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 4
    
    /* SUB */
    // normal SUB
    i_opcode = SUB;
    #1 i_data_a = 8'd10;
    #1 i_data_b = 8'd4;
    #1 assert(8'd6, ZERO_V, ZERO_V); // 5
    // SUB resulting in zero
    i_data_b = 8'd10;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 6
    // SUB resulting in unsigned wrap-around; carry bit signals that
    i_data_b = 8'd12;
    #1 assert(8'b11111110, ZERO_V, ONE_V); // 7
    // zero minus zero
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 8
    
    /* AND */
    // normal AND
    i_opcode = AND;
    #1 i_data_a = 8'b10101010;
    #1 i_data_b = 8'b11001100;
    #1 assert(8'b10001000, ZERO_V, ZERO_V); // 9
    // AND resulting in all zeros
    i_data_b = ZERO_V;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 10
    // AND with all ones
    i_data_a = FULL_V;
    #1 i_data_b = FULL_V;
    #1 assert(FULL_V, ZERO_V, ZERO_V); // 11
    
    /* OR */
    // normal OR
    i_opcode = OR;
    #1 i_data_a = 8'b10101010;
    #1 i_data_b = 8'b11001100;
    #1 assert(8'b11101110, ZERO_V, ZERO_V); // 12
    // OR resulting in all ones
    i_data_b = FULL_V;
    #1 assert(FULL_V, ZERO_V, ZERO_V); // 13
    // OR resulting in all zeros
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 14
    
    /* XOR */
    // normal XOR
    i_opcode = XOR;
    #1 i_data_a = 8'b10101010;
    #1 i_data_b = 8'b11001100;
    #1 assert(8'b01100110, ZERO_V, ZERO_V); // 15
    // XOR resulting in all zeros
    i_data_b = 8'b10101010;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 16
    // XOR resulting in all ones
    i_data_b = 8'b01010101;
    #1 assert(FULL_V, ZERO_V, ZERO_V); // 17
    
    /* NOR */ 
    // normal NOR
    i_opcode = NOR;
    #1 i_data_a = 8'b10101010;
    #1 i_data_b = 8'b11001100;
    #1 assert(8'b00010001, ZERO_V, ZERO_V); // 18
    // NOR resulting in all zeros
    i_data_b = 8'b11011101;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 19
    // NOR resulting in all ones
    i_data_a = ZERO_V;
    #1 i_data_b = ZERO_V;
    #1 assert(FULL_V, ZERO_V, ZERO_V); // 20
    
    /* SRL */
    // normal SRL
    i_opcode = SRL;
    #1 i_data_a = FULL_V;
    #1 i_data_b = 8'd2;
    #1 assert(8'b00111111, ZERO_V, ZERO_V); // 21
    // SRL by 0, hence o_result shall be equal to i_data_a
    i_data_b = ZERO_V;
    #1 assert(i_data_a, ZERO_V, ZERO_V); // 22
    // SRL 7 times, only MSB shall appear on LSB position
    i_data_b = 8'd7;
    #1 assert(8'b00000001, ZERO_V, ZERO_V); // 23
    // SRL with a larger second operand than NB_DATA-1
    i_data_b = 8'd42;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 24
    
    /* SRA (only op treating first operand as signed) */
    // SRA with negative number as first operand 
    i_opcode = SRA;
    #1 i_data_a = 8'b10011111;
    #1 i_data_b = 8'd2;
    // sign shall be conserved
    #1 assert(8'b11100111, ZERO_V, ZERO_V); // 25
    // SRA with positive number as first operand (shall behave equal to SRL)
    i_data_a = 8'b01010101;
    #1 assert(8'b00010101, ZERO_V, ZERO_V); // 26
    // SRA by 0, hence o_result shall be equal to i_data_a
    i_data_b = ZERO_V;
    #1 assert(i_data_a, ZERO_V, ZERO_V); // 27
    // SRA 7 times with negative number, sign bit shall be propagated
    i_data_a = 8'b10101010;
    #1 i_data_b = 8'd7;
    #1 assert(FULL_V, ZERO_V, ZERO_V); // 28
    // SRA 7 times with positive number, sign bit shall be propagated
    i_data_a = 8'b01010101;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 29
    // When i_data_a === 0, no non-zero i_data_b shall make o_result !== i_data_a
    i_data_a = ZERO_V;
    #1 i_data_b = 8'd3;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 30
    i_data_b = 8'd42;
    #1 assert(ZERO_V, ONE_V, ZERO_V); // 31
    
    $display("ALU_8_op testbench finished.");     
    $finish;
  end
endmodule
