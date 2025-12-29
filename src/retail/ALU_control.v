/* 
* This module generates the 4 control bits for the RV32I ALU.
* Uses as input 1 control bit that comes directly from the control module; and
*  the bits [31:25] and [14:12] of the current instruction, which makes sense
*  for R-Type instructions, as they are the funct7 and funct3
*  fields respectively.
* The name of the ports doesn't try to fit onto Verilog convention, but follow
*  the names given for them on the reference book, this time.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module ALU_control
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [2:0] i_funct3,
    // bit of index 5, of the funct7 field of the current instruction
    input wire i_funct7_5,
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
  *  such as BEQ, NOP, etc.
  */
  localparam ALUOP_DECODE = 1'b0;
  localparam ALUOP_LW_SW = 1'b1;
  // i_funct3 field values for some R-Type instrs
  localparam F3_AND = 3'b111;
  localparam F3_OR = 3'b110;
  localparam F3_ADD = 3'b000;
  // o_ALU_operation possible values
  localparam AND = 4'b0000;
  localparam OR = 4'b0001;
  localparam ADD = 4'b0010;
  localparam SUB = 4'b0110;
  
  /* RTL */
  // will be refactored on next versions
  always @(*) begin
    if(i_ALUOp)
      // ALUOP_LW_SW
      o_ALU_operation = ADD;
    else
      // ALUOP_DECODE ("don't care" instructions fall here too)
      if(i_funct7_5)
        o_ALU_operation = SUB;
      else
        case(i_funct3)
          F3_AND:
            // NOP and HALT instrs fall here too
            o_ALU_operation = AND;
          F3_OR:
            o_ALU_operation = OR;
          // F3_ADD
          default:
            o_ALU_operation = ADD;
        endcase
  end  
endmodule
