`timescale 10ps / 10ps

module ALU_control_tb;
  /* PREPARATION */
  // constants for I/O for uut
  // number of bits of the funct3 instruction field
  localparam NB_FUNCT3 = 3;
  // number of bits of the ALUOp control signal
  localparam NB_ALUOP = 2;
  // number of bits for the ALU_operation output signal
  localparam NB_ALU_OPERATION = 4;
  // I/O for UUT
  reg [NB_FUNCT3-1:0] i_funct3;
  reg i_funct7_5;
  reg [NB_ALUOP-1:0]i_ALUOp;
  wire [NB_ALU_OPERATION-1:0] o_ALU_operation;
  // constants to use on TVG
  localparam ZERO_V = 0;
  localparam ONE_V = 1;
  // besides stating that ADD must be used in the ALU, this is also the def val
  localparam ALUOP_ADD = 2'b00;
  // decode an R-type instruction
  localparam ALUOP_R_DECODE = 2'b01;
  // decode an I-type instruction, but the load ones (just AL with immediate)
  localparam ALUOP_I_DECODE = 2'b10;
  // states that LUI must be used in the ALU
  localparam ALUOP_LUI = 2'b11;
  // i_funct3 field values for the R-Type instrs
  localparam F3_AND = 3'b111;
  localparam F3_OR = 3'b110;
  localparam F3_ADD_SUB = 3'b000;
  localparam F3_SLL = 3'b001;
  localparam F3_SLT = 3'b010;
  localparam F3_SLTU = 3'b011;
  localparam F3_XOR = 3'b100;
  localparam F3_SRL_SRA = 3'b101;
  localparam F3_NULL = 3'b000;
  // o_ALU_operation possible values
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
  ALU_control uut (
    .i_funct3(i_funct3),
    .i_funct7_5(i_funct7_5),
    .i_ALUOp(i_ALUOp),
    .o_ALU_operation(o_ALU_operation)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_ALU_OPERATION-1:0]ALU_op_exp
    );
    begin
      assert_n = assert_n + 1;
      if(o_ALU_operation !== ALU_op_exp)
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("ALU_operation = %b (exp: %b)", o_ALU_operation, ALU_op_exp);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("ALU_control testbench started. On failure, attend the one",
    "with lower #n first.");
    // initialization of inputs to default values

    #1 i_funct3 = F3_NULL;
    i_funct7_5 = 0;
    i_ALUOp = ALUOP_ADD;
    // Decode ALUop should default to ADD
    #1 assert(ADD); //0

    // LW/SW instruction
    i_ALUOp = ALUOP_ADD;
    #1 assert(ADD); //1

    // R-Type instruction: AND
    i_ALUOp = ALUOP_R_DECODE;
    i_funct3 = F3_AND;
    i_funct7_5 = 0;
    #1 assert(AND); //2

    // R-Type instruction: OR
    i_funct3 = F3_OR;
    #1 assert(OR); //3

    // R-Type instruction: ADD  
    i_ALUOp = ALUOP_R_DECODE;
    i_funct3 = F3_ADD_SUB;
    #1 assert(ADD); //4

    // R-Type instruction: SUB
    i_funct7_5 = 1;
    #1 assert(SUB); //5

    //SLL
    i_funct3 = F3_SLL;
    i_ALUOp = ALUOP_R_DECODE;
    #1 assert(SLL); //8

    //SLT
    i_funct3 = F3_SLT;
    #1 assert(SLT); //9

    //SLTU
    i_funct3 = F3_SLTU;
    #1 assert(SLTU); //10

    //XOR
    i_funct3 = F3_XOR;
    #1 assert(XOR); //11

    //SRL
    i_funct3 = F3_SRL_SRA;
    i_funct7_5 = 0;
    #1 assert(SRL); //12

    //SRA
    i_funct7_5 = 1;
    #1 assert(SRA); //13

    // I-Type ALU instruction: ADD
    i_ALUOp = ALUOP_I_DECODE;
    i_funct3 = F3_ADD_SUB;
    #1 assert(ADD); //14

    // I-type ALU instruction: SUB
    i_funct3 = F3_ADD_SUB;
    #1 assert(ADD); //15

    //LUI instruction
    i_ALUOp = ALUOP_LUI;
    #1 assert(LUI); //16

    //AluOP priority over func3
    i_ALUOp = ALUOP_ADD;
    i_funct3 = F3_AND;
    #1 assert(ADD); //17

    // Lui priority over func3
    i_ALUOp = ALUOP_LUI;
    i_funct3 = F3_OR;
    #1 assert(LUI); //18


    $display("ALU_control testbench finished.");
    $finish;
  end
endmodule