`timescale 10ps / 10ps

module EX_MEM_register_tb;
  /* PREPARATION */
  // constants for I/O for uut

  // number of bits of word to operate with by default
  localparam NB_WORD = 32;
  // number of bits of the rd instruction field
  localparam NB_RD = 5;
  // number of bits of the funct3 instruction field
  localparam NB_FUNCT3 = 3;

  // I/O for UUT
  reg clk, i_rst;
  // system global write enable
  reg i_we;
  // Control related signals for WB
  reg  i_RegWrite_d, i_MemtoReg_d, i_MemWrite_d;
  wire  o_RegWrite_q, o_MemtoReg_q, o_MemWrite_q;
  // Control related signals for MEM
  reg i_MemRead_d;
  wire o_MemRead_q;
  // ALU related output values
  reg [NB_WORD-1:0] i_ALU_res_d;
  wire [NB_WORD-1:0] o_ALU_res_q;
  // write data, data memory
  reg [NB_WORD-1:0] i_wd_dm_d;
  wire [NB_WORD-1:0] o_wd_dm_q;
  // funct3 instruction field
  reg [NB_FUNCT3-1:0] i_funct3_d;
  wire [NB_FUNCT3-1:0] o_funct3_q;
  // rd instruction field
  reg [NB_RD-1:0] i_rd_d;
  wire [NB_RD-1:0] o_rd_q;

  // constants to use on TVG
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_WORD = {NB_WORD{1'b0}};
  localparam NULL_RD = {NB_RD{1'b0}};
  localparam FULL_WORD = {NB_WORD{1'b1}};
  localparam FULL_RD = {NB_RD{1'b1}};
  localparam NULL_FUNCT3 = {NB_FUNCT3{1'b0}};
  localparam FULL_FUNCT3 = {NB_FUNCT3{1'b1}};

  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  EX_MEM_register uut (
    .clk(clk), .i_rst(i_rst), .i_we(i_we),
    .i_RegWrite_d(i_RegWrite_d), .i_MemtoReg_d(i_MemtoReg_d),
    .o_RegWrite_q(o_RegWrite_q), .o_MemtoReg_q(o_MemtoReg_q),
    .i_MemRead_d(i_MemRead_d), .i_MemWrite_d(i_MemWrite_d),
    .o_MemRead_q(o_MemRead_q), .o_MemWrite_q(o_MemWrite_q),   
    .i_ALU_res_d(i_ALU_res_d), .o_ALU_res_q(o_ALU_res_q),
    .i_funct3_d(i_funct3_d), .o_funct3_q(o_funct3_q),
    .i_wd_dm_d(i_wd_dm_d), .o_wd_dm_q(o_wd_dm_q),
    .i_rd_d(i_rd_d), .o_rd_q(o_rd_q)
  );

  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_RegWrite_q, exp_MemtoReg_q,
      input exp_MemRead_q, exp_MemWrite_q,
      input [NB_WORD-1:0] exp_ALU_res_q,
      input [NB_WORD-1:0] exp_wd_dm_q,
      input [NB_FUNCT3-1:0] exp_funct3_q,
      input [NB_RD-1:0] exp_rd_q
    );
    begin
      assert_n = assert_n + 1;
      if( o_RegWrite_q !== exp_RegWrite_q || 
          o_MemtoReg_q !== exp_MemtoReg_q ||
          o_MemRead_q !== exp_MemRead_q || o_MemWrite_q !== exp_MemWrite_q ||
          o_ALU_res_q !== exp_ALU_res_q ||
          o_wd_dm_q !== exp_wd_dm_q ||
          o_rd_q !== exp_rd_q || o_funct3_q !== exp_funct3_q)
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("o_RegWrite_q = %b (exp: %b)", o_RegWrite_q, exp_RegWrite_q);
        $display("o_MemtoReg_q = %b (exp: %b)", o_MemtoReg_q, exp_MemtoReg_q);
        $display("o_MemRead_q = %b (exp: %b)", o_MemRead_q, exp_MemRead_q);
        $display("o_MemWrite_q = %b (exp: %b)", o_MemWrite_q, exp_MemWrite_q);
        $display("o_ALU_res_q = %h (exp: %h)", o_ALU_res_q, exp_ALU_res_q);
        $display("o_wd_dm_q = %h (exp: %h)", o_wd_dm_q, exp_wd_dm_q);
        $display("o_funct3_q = %b (exp: %b)", o_funct3_q, exp_funct3_q);
        $display("o_rd_q = %b (exp: %b)", o_rd_q, exp_rd_q);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("EX_MEM_register testbench started. On failure, attend the",
    "one with lower #n first.");
    // initialization of inputs to default values
    
    i_rst = 1;
    repeat(10) @(negedge clk);
    assert( LOW, LOW, LOW, LOW, NULL_WORD, NULL_WORD, NULL_FUNCT3, NULL_RD);// 0

    // reset is still high, no outputs change expected
    i_we = HIGH;
    i_RegWrite_d = HIGH;
    i_MemtoReg_d = HIGH;
    i_MemRead_d = HIGH;
    i_MemWrite_d = HIGH;
    i_ALU_res_d = FULL_WORD;
    i_wd_dm_d = FULL_WORD;
    i_funct3_d = FULL_FUNCT3;
    i_rd_d = FULL_RD;

    repeat(5) @(negedge clk);
    assert( LOW, LOW, LOW, LOW, NULL_WORD, NULL_WORD, NULL_FUNCT3, NULL_RD);// 1
    // reset low, normal operation
    i_rst = 0;
    @(negedge clk);
    assert( HIGH, HIGH, HIGH, HIGH, FULL_WORD, FULL_WORD, FULL_FUNCT3, FULL_RD);// 2

   // change some values, BEQ example
    i_RegWrite_d = LOW;
    i_MemtoReg_d = LOW;
    i_MemRead_d = LOW;
    i_MemWrite_d = LOW;
    i_ALU_res_d = 32'h00000004; 
    i_wd_dm_d = 32'h0000000A;
    i_funct3_d = 3'b101;
    i_rd_d = 5'b00010;
    @(negedge clk);
    assert( LOW, LOW, LOW, LOW, 32'h00000004, 32'h0000000A, 3'b101, 5'b00010);// 3

    // change some values, lw example
    i_RegWrite_d = HIGH;
    i_MemtoReg_d = HIGH;
    i_MemRead_d = HIGH;
    i_MemWrite_d = LOW;
    i_ALU_res_d = 32'h0000000A; 
    i_wd_dm_d = 32'hEEEEEEEE;
    i_funct3_d = 3'b010;
    i_rd_d = 5'b00001;
    @(negedge clk);
    assert( HIGH, HIGH, HIGH, LOW, 32'h0000000A, 32'hEEEEEEEE, 3'b010, 5'b00001);// 4

    // write disable, no changes expected
    i_we = LOW;
    i_RegWrite_d = LOW;
    i_MemtoReg_d = LOW;
    i_MemRead_d = LOW;
    i_MemWrite_d = HIGH;
    i_ALU_res_d = 32'hFFFFFFFF; 
    i_wd_dm_d = 32'h12345678;
    i_funct3_d = 3'b111;
    i_rd_d = 5'b11111;
    @(negedge clk);
    assert( HIGH, HIGH, HIGH, LOW, 32'h0000000A, 32'hEEEEEEEE, 3'b010, 5'b00001);// 5

    // write enable again, changes expected
    i_we = HIGH;
    @(negedge clk);
    assert( LOW, LOW, LOW, HIGH, 32'hFFFFFFFF, 32'h12345678, 3'b111, 5'b11111);// 6

    // reset again, outputs to default values
    i_rst = 1;
    @(negedge clk);
    assert( LOW, LOW, LOW, LOW, NULL_WORD, NULL_WORD, NULL_FUNCT3, NULL_RD);// 7


    @(posedge clk);
    $display("EX_MEM_register testbench finished.");
    $finish;
  end
endmodule