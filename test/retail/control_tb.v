`timescale 10ps / 10ps

module control_tb;
  /* PREPARATION */
  // constants for I/O for uut
  // number of bits of the instr opcode
  localparam NB_OPCODE = 7;
  // number of bits of the PCSrc, ALUSrc, and ALUOp control signal
  localparam NB_SRC_ALUOP = 2;
  // I/O for UUT
  reg [NB_OPCODE-1:0] i_opcode;
  reg i_take_branch;
  wire o_MemtoReg, o_RegWrite, o_MemRead, o_MemWrite, o_Halt,
       o_uses_rs1, o_uses_rs2;
  wire [NB_SRC_ALUOP-1:0] o_PCSrc, o_ALUSrc, o_ALUOp;
  // constants to use on TVG

  /* i_opcode possible values */
  // base instrs + the rest of the R & B types
  localparam LW = 7'b0000011;
  localparam SW = 7'b0100011;
  localparam B_TYPE = 7'b1100011;
  localparam R_TYPE = 7'b0110011;
  // custom-0; shall drain pipeline
  localparam HALT = 7'b0001011;
  // custom-1; not the `ADDI x0, x0, 0`, for ease
  localparam NOP = 7'b0101011;
  // arithmetic-logic instrs with immediate
  localparam AL_IMM = 7'b0010011;
  // unconditional jumping instructions
  localparam JALR = 7'b1100111;
  localparam JAL = 7'b1101111;
  // lone U-type instruction
  localparam LUI = 7'b0110111;
  // o_ALUOp possible values (aka kind of instr being processed)
  localparam ALUOP_LW_SW = 1'b0;
  localparam ALUOP_DECODE = 1'b1;

  /* 
  * o_ALUOp possible values. "DECODE" means that the o_ALUOp still doesn't
  * defined the exact ALU operation to use, and needs further decoding.
  */
  localparam ALUOP_ADD = 2'b00;
  localparam ALUOP_R_DECODE = 2'b01;
  localparam ALUOP_I_DECODE = 2'b10;
  localparam ALUOP_LIU = 2'b11;
  /* o_PCSrc possible values */
  localparam PCSRC_NORMAL = 2'b00;
  // relative to PC "current value" (BEQ, BNE, and JAL)
  localparam PCSRC_RELATIVE = 2'b10;
  // from the unconditional jump JALR
  localparam PCSRC_UJUMP = 2'b11;
  /* o_ALUSrc possible values */
  localparam ALUSRC_REG = 2'b00;
  localparam ALUSRC_IMM = 2'b01;
  localparam ALUSRC_PC = 2'b10;
  /* aux single bit flags */
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // variables to use on TVG
  integer assert_n = -1;
  
  /* UNIT UNDER TEST */
  control uut (
    .i_opcode(i_opcode),
    .i_take_branch(i_take_branch),
    .o_ALUSrc(o_ALUSrc),
    .o_PCSrc(o_PCSrc),
    .o_Halt(o_Halt),
    .o_uses_rs1(o_uses_rs1),
    .o_uses_rs2(o_uses_rs2),
    .o_MemtoReg(o_MemtoReg),
    .o_RegWrite(o_RegWrite),
    .o_MemRead(o_MemRead),
    .o_MemWrite(o_MemWrite),
    .o_ALUOp(o_ALUOp)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_MemtoReg, exp_RegWrite,
      exp_MemRead, exp_MemWrite, exp_halt,
      exp_uses_rs1, exp_uses_rs2,
      input [NB_SRC_ALUOP-1:0] exp_PCSrc, exp_ALUOp, exp_ALUSrc
    );
    begin
      assert_n = assert_n + 1;
      if( o_ALUSrc !== exp_ALUSrc || o_MemtoReg !== exp_MemtoReg ||
          o_RegWrite !== exp_RegWrite || o_Halt !== exp_halt ||
          o_uses_rs1 !== exp_uses_rs1 || o_uses_rs2 !== exp_uses_rs2 ||
          o_MemRead !== exp_MemRead || o_MemWrite !== exp_MemWrite ||
          o_PCSrc !== exp_PCSrc || o_ALUOp !== exp_ALUOp )
      begin
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("AluSrc  = %b (exp: %b)", o_ALUSrc, exp_ALUSrc);
        $display("MemtoReg = %b (exp: %b)", o_MemtoReg, exp_MemtoReg);
        $display("RegWrite = %b (exp: %b)", o_RegWrite, exp_RegWrite);
        $display("MemRead  = %b (exp: %b)", o_MemRead, exp_MemRead);
        $display("MemWrite = %b (exp: %b)", o_MemWrite, exp_MemWrite);
        $display("Halt     = %b (exp: %b)", o_Halt, exp_halt);
        $display("uses_rs1= %b (exp: %b)", o_uses_rs1, exp_uses_rs1);
        $display("uses_rs2= %b (exp: %b)", o_uses_rs2, exp_uses_rs2);
        $display("PCSrc    = %b (exp: %b)", o_PCSrc, exp_PCSrc);
        $display("ALUOp    = %b (exp: %b)", o_ALUOp, exp_ALUOp);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("control testbench started. On failure, attend the one",
    " with lower #n first.");
    // initialization of inputs to default values

    // invalid opcodes, should be treated as DECODE / R-Type
    #1 i_opcode = 7'b0000000;
    // MemtoReg, RegWrite, MemRead, MemWrite, Halt, uses_rs1, uses_rs2,
    // PCSrc, ALUOp, ALUSrc
    #10 assert(LOW, LOW, LOW, LOW, LOW, LOW, LOW, PCSRC_NORMAL, ALUOP_ADD,
     ALUSRC_REG ); // 0

    #1 i_opcode = 7'b0000001;
    #10 assert(LOW, LOW, LOW, LOW, LOW, LOW, LOW, PCSRC_NORMAL, ALUOP_ADD,
     ALUSRC_REG ); // 1

    #1 i_opcode = 7'b1111111;
    #10 assert(LOW, LOW, LOW, LOW, LOW, LOW, LOW, PCSRC_NORMAL, ALUOP_ADD,
     ALUSRC_REG ); // 2

    // Test LW
    #1 i_opcode = LW;
    #10 assert(HIGH, HIGH, HIGH, LOW, LOW, HIGH, LOW, PCSRC_NORMAL, ALUOP_ADD,
     ALUSRC_IMM ); // 3

    // Test SW
    #1 i_opcode = SW;
    #10 assert(LOW, LOW, LOW, HIGH, LOW, HIGH, HIGH, PCSRC_NORMAL, ALUOP_ADD, ALUSRC_IMM ); // 4

    // Test B-Type not taking branch
    #1 i_take_branch = LOW;
    #1 i_opcode = B_TYPE;
    #10 assert(LOW, LOW, LOW, LOW, LOW, HIGH, HIGH, PCSRC_NORMAL, ALUOP_ADD, ALUSRC_REG ); // 5
    
    // Test B-Type taking branch
    #1 i_take_branch = HIGH;
    #1 i_opcode = B_TYPE;
    #10 assert(LOW, LOW, LOW, LOW, LOW, HIGH, HIGH, PCSRC_RELATIVE, ALUOP_ADD, ALUSRC_REG ); // 6

    // Test JALR
    #1 i_opcode = JALR;
    #10 assert(LOW, HIGH, LOW, LOW, LOW, HIGH, LOW, PCSRC_UJUMP, ALUOP_ADD, ALUSRC_PC ); // 7

    // Test JAL
    #1 i_opcode = JAL;
    #10 assert(LOW, HIGH, LOW, LOW, LOW, LOW, LOW, PCSRC_RELATIVE, ALUOP_ADD, ALUSRC_PC ); // 8

    // Test R-Type
    #1 i_opcode = R_TYPE;
    #10 assert(LOW, HIGH, LOW, LOW, LOW, HIGH, HIGH, PCSRC_NORMAL, ALUOP_R_DECODE, ALUSRC_REG ); // 9

    // Test AL_IMM
    #1 i_opcode = AL_IMM;
    #10 assert(LOW, HIGH, LOW, LOW, LOW, HIGH, LOW, PCSRC_NORMAL, ALUOP_I_DECODE, ALUSRC_IMM ); // 10

    // Test LUI
    #1 i_opcode = LUI;
    #10 assert(LOW, HIGH, LOW, LOW, LOW, LOW, LOW, PCSRC_NORMAL, ALUOP_LIU, ALUSRC_IMM ); // 11

    // Test HALT
    #1 i_opcode = HALT;
    #10 assert(LOW, LOW, LOW, LOW, HIGH, LOW, LOW, PCSRC_NORMAL, ALUOP_ADD, ALUSRC_REG ); // 12
    
    // Test NOP
    #1 i_opcode = NOP;
    #10 assert(LOW, LOW, LOW, LOW, LOW, LOW, LOW, PCSRC_NORMAL, ALUOP_ADD, ALUSRC_REG ); // 13

		

    $display("control testbench finished.");
    $finish;
  end
endmodule