/* 
* This module generates the 4 control bits for the RV32I ALU.
* Uses as input 1 control bit that comes directly from the control module; and
*  the bits [31:25] and [14:12] of the current instruction, which makes sense
*  for R-Type instructions, as they are the funct7 and funct3
*  fields respectively.
* The name of some ports don't try to fit onto Verilog convention, but follow
*  the names given for them on the reference book.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ, NOP, HALT.
*/
module ALU_control
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [2:0] i_funct3,
    // bit of index 5, of the funct7 field of the current instruction
    input wire i_funct7_5,
    // comes from the control module, passing through the id_ex_register
    input wire i_ALUOp,
    output reg [3:0] o_ALU_operation
  );
  
  /* BODY */
  /* CONSTANTS */
  /* 
  * i_ALUOp possible values (aka kind of instr being processed).
  * "DECODE" means that the i_ALUOp still doesn't defined the exact
  *  o_ALU_operation to use, and needs further decoding. It falls under that
  *  treatment too, those instructions that don't care about the ALU processing,
  *  such as HALT, NOP, BEQ, and related instructions.
  */
  localparam ALUOP_DECODE = 1'b0;
  localparam ALUOP_LW_SW = 1'b1;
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
  
  /* RTL */
  // will be refactored on next versions
  always @(*) begin
    if(i_ALUOp)
      // ALUOP_LW_SW
      o_ALU_operation = ADD;
    else
      // ALUOP_DECODE ("don't care" instructions fall here too)
      if(i_funct7_5)
        // could be either SUB or SRA
        if(i_funct3 == F3_ADD_SUB)
          o_ALU_operation = SUB;
        else
          o_ALU_operation = SRA;
      else
        case(i_funct3)
          F3_AND:
            o_ALU_operation = AND;
          F3_OR:
            o_ALU_operation = OR;
          F3_ADD_SUB:
            // ADD
            o_ALU_operation = ADD;
          F3_SLL:
            o_ALU_operation = SLL;
          F3_SLT:
            o_ALU_operation = SLT;
          F3_SLTU:
            o_ALU_operation = SLTU;
          F3_XOR:
            o_ALU_operation = XOR;
          default:  
            // F3_SRL_SRA; SRL
            o_ALU_operation = SRL;  
        endcase
  end
endmodule
