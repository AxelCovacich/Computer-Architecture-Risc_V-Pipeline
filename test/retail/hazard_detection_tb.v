`timescale 10ps / 10ps

module hazard_detection_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_FIELDS = 5;
  // number of bits of the funct3 instruction field
  localparam NB_FUNCT3 = 3;
  
  // I/O for UUT
  // useful for both cases
  reg [NB_FIELDS-1:0] i_rs1_if_id, i_rs2_if_id, i_rd_id_ex;
  reg i_uses_rs1, i_uses_rs2;
  // outputs to check
  wire o_pc_write, o_if_id_write, o_id_ex_bubble;
  // structural hazard related (SB, SH)
  reg i_MemRead, i_MemWrite, i_MemWrite_id_ex;
  reg [NB_FUNCT3-1:0] i_funct3_id_ex;
  // ALU related
  reg i_MemRead_id_ex;
  // jumping (conditional or unconditional) related
  reg [NB_FIELDS-1:0] i_rd_ex_mem;
  reg i_RegWrite_id_ex, i_MemRead_ex_mem, i_jump;
  // constants to use on TVG
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_RD = {NB_FIELDS{1'b0}};
  localparam FULL_RD = {NB_FIELDS{1'b1}};
  localparam ONE_RS = 5'b00001;
  localparam ONE_RD = 5'b00001;
  localparam TWO_RS = 5'b00010;
  localparam TWO_RD = 5'b00010;
  localparam FUNCT3_SB = 3'b000;
  localparam FUNCT3_SH = 3'b001;
  // variables to use on TVG
  integer assert_n = -1;
  
  
  /* UNIT UNDER TEST */
  hazard_detection uut(
    .i_rs1_if_id(i_rs1_if_id),
    .i_rs2_if_id(i_rs2_if_id),
    .i_rd_id_ex(i_rd_id_ex),
    .i_uses_rs1(i_uses_rs1),
    .i_uses_rs2(i_uses_rs2),
    .o_pc_write(o_pc_write),
    .o_if_id_write(o_if_id_write),
    .o_id_ex_bubble(o_id_ex_bubble),
    .i_MemRead(i_MemRead),
    .i_MemWrite(i_MemWrite),
    .i_MemWrite_id_ex(i_MemWrite_id_ex),
    .i_funct3_id_ex(i_funct3_id_ex),
    .i_MemRead_id_ex(i_MemRead_id_ex),
    .i_rd_ex_mem(i_rd_ex_mem),
    .i_jump(i_jump),
    .i_RegWrite_id_ex(i_RegWrite_id_ex),
    .i_MemRead_ex_mem(i_MemRead_ex_mem)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_pc_write, exp_if_id_write, e_id_ex_bub
    );
    begin
      assert_n = assert_n + 1;
      if( o_pc_write !== exp_pc_write ||
          o_if_id_write !== exp_if_id_write ||
          o_id_ex_bubble !== e_id_ex_bub )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("PC_write = %b (exp: %b)", o_pc_write, exp_pc_write);
        $display("IF_ID_write = %b (exp: %b)", o_if_id_write, exp_if_id_write);
        $display("ID_EX_bubble = %b (exp: %b)", o_id_ex_bubble, e_id_ex_bub);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("hazard_detection testbench started. On failure, attend the one",
    " with lower #n first.");
    // initialization of inputs to default values
    #10;
    i_rs1_if_id = NULL_RD;
    i_rs2_if_id = NULL_RD;
    i_uses_rs1 = LOW;
    i_uses_rs2 = LOW;
    i_rd_id_ex = NULL_RD;
    i_MemRead_id_ex = LOW;
    i_rd_ex_mem = NULL_RD;
    i_jump = LOW;
    i_RegWrite_id_ex = LOW;
    i_MemRead_ex_mem = LOW;
    #10;
    assert( HIGH, HIGH, LOW);// 0 no hazard

    // all posible hazards
    // 1. ALU hazard: rs1 match
    i_rs1_if_id = ONE_RS;
    i_uses_rs1 = HIGH;
    i_rs2_if_id = NULL_RD;
    i_MemRead_id_ex = HIGH;
    i_rd_id_ex = ONE_RD;
    #10;
    assert( LOW, LOW, HIGH);// 1 hazard

    // reset to no hazard
    i_rs1_if_id = NULL_RD;
    i_uses_rs1 = LOW;
    i_MemRead_id_ex = LOW;
    i_rd_id_ex = NULL_RD;
    #10;
    assert( HIGH, HIGH, LOW);// 2 no hazard

    // 2. ALU hazard: rs2 match
    i_rs2_if_id = TWO_RS;
    i_uses_rs2 = HIGH;
    i_MemRead_id_ex = HIGH;
    i_rd_id_ex = TWO_RD;    
    #10;
    assert( LOW, LOW, HIGH);// 3 hazard

    // reset to no hazard
    i_rs2_if_id = NULL_RD;
    i_uses_rs2 = LOW;
    i_MemRead_id_ex = LOW;
    i_rd_id_ex = NULL_RD;
    #10;
    assert( HIGH, HIGH, LOW);// 4 no hazard

    // 3. Branch hazard (EX): rs1 match
    i_rs1_if_id = ONE_RS;
    i_uses_rs1 = HIGH;
    i_jump = HIGH;
    i_RegWrite_id_ex = HIGH;
    i_rd_id_ex = ONE_RD;
    #10;
    assert( LOW, LOW, HIGH);// 5 hazard

    // reset to no hazard
    i_rs1_if_id = NULL_RD;
    i_uses_rs1 = LOW;
    i_jump = LOW;
    i_RegWrite_id_ex = LOW;
    i_rd_id_ex = NULL_RD;
    #10;
    assert( HIGH, HIGH, LOW);// 6 no hazard

    // 4. Branch hazard (EX): rs2 match
    i_rs2_if_id = TWO_RS;
    i_uses_rs2 = HIGH;
    i_jump = HIGH;
    i_RegWrite_id_ex = HIGH;
    i_rd_id_ex = TWO_RD;    
    #10;
    assert( LOW, LOW, HIGH);// 7 hazard

    // reset to no hazard
    i_rs2_if_id = NULL_RD;
    i_uses_rs2 = LOW;
    i_jump = LOW;
    i_RegWrite_id_ex = LOW;
    i_rd_id_ex = NULL_RD;
    #10;
    assert( HIGH, HIGH, LOW);// 8 no hazard
	
    // 5. Branch hazard (MEM): rs1 match
    i_rs1_if_id = ONE_RS;
    i_uses_rs1 = HIGH;
    i_jump = HIGH;
    i_MemRead_ex_mem = HIGH;
    i_rd_ex_mem = ONE_RD;
    #10;
    assert( LOW, LOW, HIGH);// 9 hazard

    // reset to no hazard
    i_rs1_if_id = NULL_RD;
    i_uses_rs1 = LOW;
    i_jump = LOW;
    i_MemRead_ex_mem = LOW;
    i_rd_ex_mem = NULL_RD;
    #10;
    assert( HIGH, HIGH, LOW);// 10 no hazard

    // 6. Branch hazard (MEM): rs2 match
    i_rs2_if_id = TWO_RS;
    i_uses_rs2 = HIGH;
    i_jump = HIGH;
    i_MemRead_ex_mem = HIGH;
    i_rd_ex_mem = TWO_RD;    
    #10;
    assert( LOW, LOW, HIGH);// 11 hazard

    // reset to no hazard
    i_rs2_if_id = NULL_RD;
    i_uses_rs2 = LOW;
    i_jump = LOW;
    i_MemRead_ex_mem = LOW;
    i_rd_ex_mem = NULL_RD;
    #10;
    assert( HIGH, HIGH, LOW);// 12 no hazard

    //scneario 1 SB or SH followed by another MemRead or MemWrite
    // SB case with a MemRead following
    i_MemWrite_id_ex = HIGH;
    i_funct3_id_ex = FUNCT3_SB;
    i_MemRead = HIGH;
    #10;
    assert( LOW, LOW, HIGH);// 13 hazard

    //reset
    i_MemWrite_id_ex = LOW;
    i_funct3_id_ex = 3'b010; // not SB or SH
    i_MemRead = LOW;
    #10;
    assert( HIGH, HIGH, LOW);// 14 no hazard

    // SH case with a MemWrite following
    i_MemWrite_id_ex = HIGH;
    i_funct3_id_ex = FUNCT3_SH;
    i_MemWrite = HIGH;
    #10;
    assert( LOW, LOW, HIGH);// 15 hazard

    //reset
    i_MemWrite_id_ex = LOW;
    i_funct3_id_ex = 3'b010; // not SB or SH
    i_MemWrite = LOW;
    #10;
    assert( HIGH, HIGH, LOW);// 16 no hazard

    //No hazard combinations
    i_uses_rs1 = HIGH;
    i_uses_rs2 = HIGH;
    i_rs1_if_id = ONE_RS;
    i_rs2_if_id = TWO_RS;
    i_rd_id_ex = TWO_RD;
    i_MemRead_id_ex = LOW;
    i_rd_ex_mem = ONE_RD;
    i_jump = LOW;
    i_RegWrite_id_ex = LOW;
    i_MemRead_ex_mem = LOW;
    #10;
    assert( HIGH, HIGH, LOW);// 17 no hazard

    //No hazard combinations
    i_uses_rs1 = HIGH;
    i_uses_rs2 = HIGH;
    i_rd_id_ex = ONE_RD;
    i_rd_ex_mem = TWO_RD;
    i_MemRead_id_ex = HIGH;
    i_jump = HIGH;
    i_RegWrite_id_ex = HIGH;
    i_MemRead_ex_mem = HIGH;
    i_rs1_if_id = 5'b00011;
    i_rs2_if_id = NULL_RD;
    #10;
    assert( HIGH, HIGH, LOW);// 18 no hazard

    //No hazard combinations
    i_uses_rs1 = HIGH;
    i_uses_rs2 = HIGH;
    i_rd_id_ex = ONE_RD;
    i_rd_ex_mem = TWO_RD;
    i_MemRead_id_ex = HIGH;
    i_jump = LOW;
    i_RegWrite_id_ex = HIGH;
    i_MemRead_ex_mem = HIGH;
    i_rs1_if_id = 5'b00011;
    i_rs2_if_id = NULL_RD;
    #10;

    assert( HIGH, HIGH, LOW);// 19 no hazard

    // no hazard by uses_rs1 and uses_rs2 low
    i_uses_rs1 = LOW;
    i_uses_rs2 = LOW;
    i_rs1_if_id = ONE_RS;
    i_rs2_if_id = ONE_RS;
    i_rd_id_ex = ONE_RD;
    i_MemRead_id_ex = HIGH;
    i_rd_ex_mem = ONE_RD;
    i_jump = HIGH;
    i_RegWrite_id_ex = HIGH;
    i_MemRead_ex_mem = HIGH;
    #10;
    assert( HIGH, HIGH, LOW);// 20 no hazard

    // Two conditions that would cause hazard at the same time
    i_uses_rs1 = HIGH;
    i_uses_rs2 = HIGH;
    i_rs1_if_id = ONE_RS;
    i_rs2_if_id = NULL_RD;
    i_rd_id_ex = ONE_RD;
    i_MemRead_id_ex = HIGH;
    i_rd_ex_mem = ONE_RD;
    i_jump = HIGH;
    i_RegWrite_id_ex = HIGH;
    i_MemRead_ex_mem = HIGH;
    #10;
    assert( LOW, LOW, HIGH);// 21 hazard

    //

    $display("hazard_detection testbench finished.");
    $finish;
  end
endmodule