`timescale 10ps / 10ps

module ID_EX_register_tb;
  /* PREPARATION */
  // constants for I/O for uut

  // number of bits of word to operate with by default
  localparam NB_WORD = 32;
  // number of bits of the ALU control signals ALUOp and ALUSrc
  localparam NB_ALU_CS = 2;
  // number of bits of the funct3 instruction field
  localparam NB_FUNCT3 = 3;
  // number of bits for the rs1, rs2, and rd instruction fields
  localparam NB_FIELDS = 5;

  // I/O for UUT
  reg clk, i_rst;
  // system global write enable
  reg i_we;
  // Control related signals for WB
  reg  i_RegWrite_d, i_MemtoReg_d;
  wire  o_RegWrite_q, o_MemtoReg_q;
  // Control related signals for MEM
  reg i_MemRead_d, i_MemWrite_d;
  wire o_MemRead_q, o_MemWrite_q;
  // Control related signals for EX
  reg [NB_ALU_CS-1:0] i_ALUOp_d, i_ALUSrc_d;
  wire [NB_ALU_CS-1:0] o_ALUOp_q, o_ALUSrc_q;
  // PC
  reg [NB_WORD-1:0] i_pc_d;
  wire [NB_WORD-1:0] o_pc_q;
  // Read data 1
  reg [NB_WORD-1:0] i_read_data_1_d;
  wire [NB_WORD-1:0] o_read_data_1_q;
  // Read data 2
  reg [NB_WORD-1:0] i_read_data_2_d;
  wire [NB_WORD-1:0] o_read_data_2_q;
  // Imm Gen
  reg [NB_WORD-1:0] i_imm_d;
  wire [NB_WORD-1:0] o_imm_q;
  // funct3 instruction field
  reg [NB_FUNCT3-1:0] i_funct3_d;
  wire [NB_FUNCT3-1:0] o_funct3_q;
  // bit index #5 of funct7 instruction field
  reg i_funct7_5_d;
  wire o_funct7_5_q;
  // rs1 instruction field
  reg [NB_FIELDS-1:0] i_rs1_d;
  wire [NB_FIELDS-1:0] o_rs1_q;
  // rs2 instruction field
  reg [NB_FIELDS-1:0] i_rs2_d;
  wire [NB_FIELDS-1:0] o_rs2_q;
  // rd instruction field
  reg [NB_FIELDS-1:0] i_rd_d;
  wire [NB_FIELDS-1:0] o_rd_q;

  // constants to use on TVG
  localparam NULL_ALUOP = {NB_ALU_CS{1'b0}};
  localparam NULL_FUNCT3 = {NB_FUNCT3{1'b0}};
  localparam NULL_FIELD = {NB_FIELDS{1'b0}}; 
  localparam NULL_WORD = {NB_WORD{1'b0}};
  localparam ZERO_V = 0;
  localparam ONE_V = 1;
  localparam FIELDS_FULL_V = {NB_FIELDS{1'b1}};
  localparam ALUOP_FULL_V = {NB_ALU_CS{1'b1}};
  localparam FUNCT3_FULL_V = {NB_FUNCT3{1'b1}};
  localparam NOP = 32'h00000013;
  localparam FULL_ONE_V = {NB_WORD{1'b1}};
  localparam ALUOP_DECODE = 2'b01;
  localparam ALUOP_LOAD = 2'b00;
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  ID_EX_register uut (
    .clk(clk), .i_rst(i_rst), .i_we(i_we),
    .i_RegWrite_d(i_RegWrite_d), .i_MemtoReg_d(i_MemtoReg_d),
    .o_RegWrite_q(o_RegWrite_q), .o_MemtoReg_q(o_MemtoReg_q),
    .i_MemRead_d(i_MemRead_d), .i_MemWrite_d(i_MemWrite_d),
    .o_MemRead_q(o_MemRead_q), .o_MemWrite_q(o_MemWrite_q),
    .i_ALUSrc_d(i_ALUSrc_d),
    .o_ALUSrc_q(o_ALUSrc_q),
    .i_ALUOp_d(i_ALUOp_d),
    .o_ALUOp_q(o_ALUOp_q),
    .i_pc_d(i_pc_d),
    .o_pc_q(o_pc_q),
    .i_read_data_1_d(i_read_data_1_d),
    .o_read_data_1_q(o_read_data_1_q),
    .i_read_data_2_d(i_read_data_2_d),
    .o_read_data_2_q(o_read_data_2_q),
    .i_imm_d(i_imm_d),
    .o_imm_q(o_imm_q),
    .i_funct3_d(i_funct3_d),
    .o_funct3_q(o_funct3_q),
    .i_funct7_5_d(i_funct7_5_d),
    .o_funct7_5_q(o_funct7_5_q),
    .i_rs1_d(i_rs1_d),
    .o_rs1_q(o_rs1_q),
    .i_rs2_d(i_rs2_d),
    .o_rs2_q(o_rs2_q),
    .i_rd_d(i_rd_d),
    .o_rd_q(o_rd_q)
  );

  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_RegWrite_q, exp_MemtoReg_q,
      input exp_MemRead_q, exp_MemWrite_q,
      input exp_ALUSrc_q,
      input [NB_ALU_CS-1:0] exp_ALUOp_q,
      input [NB_WORD-1:0] e_r_d_1_q,
      input [NB_WORD-1:0] e_r_d_2_q,
      input [NB_WORD-1:0] exp_imm_q,
      input [NB_FUNCT3-1:0] exp_funct3_q,
      input exp_funct7_5_q,
      input [NB_FIELDS-1:0] exp_rs1_q,
      input [NB_FIELDS-1:0] exp_rs2_q,
      input [NB_FIELDS-1:0] exp_rd_q,
      input [NB_WORD-1:0] exp_pc_q
    );
    begin
      assert_n = assert_n + 1;
      if( o_RegWrite_q !== exp_RegWrite_q || 
          o_MemtoReg_q !== exp_MemtoReg_q ||
          o_MemRead_q !== exp_MemRead_q || o_MemWrite_q !== exp_MemWrite_q ||
          o_ALUSrc_q !== exp_ALUSrc_q || o_ALUOp_q !== exp_ALUOp_q ||
          o_read_data_1_q !== e_r_d_1_q || 
          o_read_data_2_q !== e_r_d_2_q ||
          o_imm_q !== exp_imm_q || o_funct3_q !== exp_funct3_q ||
          o_funct7_5_q !== exp_funct7_5_q || o_rs1_q !== exp_rs1_q ||
          o_rs2_q !== exp_rs2_q || o_rd_q !== exp_rd_q || o_pc_q !== exp_pc_q )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("o_RegWrite_q = %b (exp: %b)", o_RegWrite_q, exp_RegWrite_q);
        $display("o_MemtoReg_q = %b (exp: %b)", o_MemtoReg_q, exp_MemtoReg_q);
        $display("o_MemRead_q = %b (exp: %b)", o_MemRead_q, exp_MemRead_q);
        $display("o_MemWrite_q = %b (exp: %b)", o_MemWrite_q, exp_MemWrite_q);
        $display("o_ALUSrc_q = %b (exp: %b)", o_ALUSrc_q, exp_ALUSrc_q);
        $display("o_ALUOp_q = %b (exp: %b)", o_ALUOp_q, exp_ALUOp_q);
        $display("o_read_data_1_q = %b (exp: %b)", o_read_data_1_q, e_r_d_1_q);
        $display("o_read_data_2_q = %b (exp: %b)", o_read_data_2_q, e_r_d_2_q);
        $display("o_imm_q = %b (exp: %b)", o_imm_q, exp_imm_q);
        $display("o_funct3_q = %b (exp: %b)", o_funct3_q, exp_funct3_q);
        $display("o_funct7_5_q = %b (exp: %b)", o_funct7_5_q, exp_funct7_5_q);
        $display("o_rs1_q = %b (exp: %b)", o_rs1_q, exp_rs1_q);
        $display("o_rs2_q = %b (exp: %b)", o_rs2_q, exp_rs2_q);
        $display("o_rd_q = %b (exp: %b)", o_rd_q, exp_rd_q);
        $display("o_pc_q = %b (exp: %b)", o_pc_q, exp_pc_q);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("ID_EX_register testbench started. On failure, attend the",
    "one with lower #n first.");
    // initialization of inputs to default values
    
    i_rst = 1;
    repeat(10) @(negedge clk);
    assert( ZERO_V, ZERO_V, ZERO_V, ZERO_V, ZERO_V, NULL_ALUOP, NULL_WORD,
    NULL_WORD, NULL_WORD, NULL_FUNCT3, ZERO_V, NULL_FIELD, NULL_FIELD,
    NULL_FIELD, NULL_WORD);// 0

    // reset is still high, no outputs change expected
    i_RegWrite_d = ONE_V;
    i_MemtoReg_d = ONE_V;
    i_MemRead_d = ONE_V;
    i_MemWrite_d = ONE_V;
    i_ALUSrc_d = ONE_V;
    i_ALUOp_d = ALUOP_FULL_V;
    i_read_data_1_d = FULL_ONE_V;
    i_read_data_2_d = FULL_ONE_V;
    i_imm_d = FULL_ONE_V;
    i_funct3_d = FUNCT3_FULL_V;
    i_funct7_5_d = 1;
    i_rs1_d = FIELDS_FULL_V;
    i_rs2_d = FIELDS_FULL_V;
    i_rd_d = FIELDS_FULL_V;
    i_pc_d = FULL_ONE_V;
    repeat(5) @(negedge clk);
    assert( ZERO_V, ZERO_V, ZERO_V, ZERO_V, ZERO_V, NULL_ALUOP, NULL_WORD,
    NULL_WORD, NULL_WORD, NULL_FUNCT3, ZERO_V, NULL_FIELD, NULL_FIELD,
    NULL_FIELD, NULL_WORD);// 1

    // reset low, write disabled, no outputs change expected
    i_we = 0;
    i_rst = 0;
    @(negedge clk);
    assert( ZERO_V, ZERO_V, ZERO_V, ZERO_V, ZERO_V, NULL_ALUOP, NULL_WORD,
    NULL_WORD, NULL_WORD, NULL_FUNCT3, ZERO_V, NULL_FIELD, NULL_FIELD,
    NULL_FIELD, NULL_WORD);// 2
   
   // write enabled, normal operation
    i_we = 1;
    @(negedge clk);
    assert( ONE_V, ONE_V, ONE_V, ONE_V, ONE_V, ALUOP_FULL_V, FULL_ONE_V,
    FULL_ONE_V, FULL_ONE_V, FUNCT3_FULL_V, 1, FIELDS_FULL_V, FIELDS_FULL_V,
    FIELDS_FULL_V, FULL_ONE_V);// 3

    // change some values, write enabled
    i_RegWrite_d = ZERO_V;
    i_MemtoReg_d = ZERO_V;
    i_MemRead_d = ZERO_V;
    i_MemWrite_d = ZERO_V;
    i_ALUSrc_d = ZERO_V;
    i_ALUOp_d = ALUOP_DECODE; // ALUOP_DECODE
    i_read_data_1_d = 32'h0000000A;
    i_read_data_2_d = 32'h0000000A;
    i_imm_d = 32'h00000004;
    i_funct3_d = NULL_FUNCT3;
    i_funct7_5_d = ZERO_V;
    i_rs1_d = 5'b00001;
    i_rs2_d = 5'b00010;
    i_rd_d = NULL_FIELD;
    i_pc_d = NULL_WORD;
    @(negedge clk);
    assert( ZERO_V, ZERO_V, ZERO_V, ZERO_V, ZERO_V, ALUOP_DECODE, 32'h0000000A,
    32'h0000000A, 32'h00000004, NULL_FUNCT3, ZERO_V, 5'b00001, 5'b00010,
    NULL_FIELD, NULL_WORD);// 4

    // change some values, lw example
    i_we = 1;
    i_RegWrite_d = ONE_V;
    i_MemtoReg_d = ONE_V;
    i_MemRead_d = ONE_V;
    i_MemWrite_d = ZERO_V;
    i_ALUSrc_d = ONE_V;
    i_ALUOp_d = ALUOP_LOAD;
    i_read_data_1_d = 32'h0A0A0A0A;
    i_read_data_2_d = 32'hEEEEEEEE;
    i_imm_d = 32'h0000BEBE;
    i_funct3_d = 3'b010;
    i_funct7_5_d = ZERO_V;
    i_rs1_d = 5'b00001;
    i_rs2_d = NULL_FIELD;
    i_rd_d = 5'b00010;
    i_pc_d = FULL_ONE_V;
    @(negedge clk);
    assert( ONE_V, ONE_V, ONE_V, ZERO_V, ONE_V, ALUOP_LOAD, 32'h0A0A0A0A,
    32'hEEEEEEEE, 32'h0000BEBE, 3'b010, ZERO_V, 5'b00001, NULL_FIELD,
    5'b00010, FULL_ONE_V);// 5

    //reset again
    i_rst = 1;
    @(negedge clk);
    assert( ZERO_V, ZERO_V, ZERO_V, ZERO_V, ZERO_V, NULL_ALUOP, NULL_WORD,
    NULL_WORD, NULL_WORD, NULL_FUNCT3, ZERO_V, NULL_FIELD, NULL_FIELD,
    NULL_FIELD, NULL_WORD);// 6
    repeat(5)
     @(negedge clk);

    @(posedge clk);
    $display("ID_EX_register testbench finished.");
    $finish;
  end
endmodule