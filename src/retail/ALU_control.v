/* 
* This module generates the NB_ALU_OPERATION control bits for the RV32I ALU.
* Uses as input 2 control bits that comes directly from the control module; and
*  the bits [30] and [14:12] of the current instruction, which makes sense
*  for R-Type instructions, as they are the funct7 #5 bit, and funct3
*  fields respectively.
* The name of some ports don't try to fit onto Verilog convention, but follow
*  the names given for them on the reference book.
* NOTE: The parameters are accessory to the code, do not overwrite them
*  on instantiation.
*/
module ALU_control
  /* MODULE PARAMETERS */
  #(
    // number of bits of the funct3 instruction field
    parameter NB_FUNCT3 = 3,
    // number of bits of the ALUOp control signal
    parameter NB_ALUOP = 2,
    // number of bits for the ALU_operation output signal
    parameter NB_ALU_OPERATION = 4
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_FUNCT3-1:0] i_funct3,
    // bit of index 5, of the funct7 field of the current instruction
    input wire i_funct7_5,
    // comes from the control module, passing through the id_ex_register
    input wire [NB_ALUOP-1:0] i_ALUOp,
    output reg [NB_ALU_OPERATION-1:0] o_ALU_operation
  );
  
  /* BODY */
  /* CONSTANTS */
  /* 
  * o_ALUOp possible values. "DECODE" means that the o_ALUOp still doesn't
  *  define the exact ALU operation to use, and needs further decoding.
  */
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
  
  /* RTL */
  always @(*) begin
    if(i_ALUOp == ALUOP_ADD)
      o_ALU_operation = ADD;
    else if(i_ALUOp == ALUOP_LUI)
      o_ALU_operation = LUI;
    else
      case(i_funct3)
        F3_AND:
          o_ALU_operation = AND;
        F3_OR:
          o_ALU_operation = OR;
        F3_ADD_SUB:
          if(i_ALUOp == ALUOP_I_DECODE)
            o_ALU_operation = ADD;
          else
            // ALUOP_R_DECODE
            o_ALU_operation = i_funct7_5 ? SUB : ADD;  
        F3_SLL:
          o_ALU_operation = SLL;
        F3_SLT:
          o_ALU_operation = SLT;
        F3_SLTU:
          o_ALU_operation = SLTU;
        F3_XOR:
          o_ALU_operation = XOR;
        F3_SRL_SRA:
          o_ALU_operation = i_funct7_5 ? SRA : SRL;
      endcase
  end
endmodule
