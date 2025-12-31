/* 
* Main control component of the system.
* Controls most of the control signals of the system, basing his judgment only
*  on the opcode of the instr passing the stage in which this module is
*  inserted into: ID.
* The name of the ports doesn't try to fit onto Verilog convention, but follow
*  the names given for them on the reference book, this time.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ, NOP, HALT. Shall be extended in the future.
*/
module control
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [6:0] i_opcode,
    output reg o_ALUSrc, o_MemtoReg, o_RegWrite, o_MemRead, o_MemWrite,
      o_Branch, o_ALUOp, o_Halt
  );
  
  /* BODY */
  /* CONSTANTS */
  /* i_opcode possible values */
  // base instructions + the rest of the R types
  localparam LW = 7'b0000011;
  localparam SW = 7'b0100011;
  localparam BEQ = 7'b1100011;
  localparam R_TYPE = 7'b0110011;
  // custom-0; shall drain pipeline
  localparam HALT = 7'b0001011;
  // custom-1; not the `ADDI x0, x0, 0`, for ease
  localparam NOP = 7'b0101011;
  /* 
  * o_ALUOp possible values (aka kind of instr being processed).
  * "DECODE" means that the o_ALUOp still doesn't defined the exact
  *  ALU operation to use, and needs further decoding. It falls under that
  *  treatment too, those instructions that don't care about the ALU processing,
  *  such as HALT, NOP, BEQ, and related instructions.
  */
  localparam ALUOP_DECODE = 1'b0;
  localparam ALUOP_LW_SW = 1'b1;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  
  /* RTL */
  always @(*) begin
    case(i_opcode)
      LW:
        begin
          o_ALUSrc = HIGH; 
          o_MemtoReg = HIGH;
          o_RegWrite = HIGH;
          o_MemRead = HIGH;
          o_MemWrite = LOW;
          o_Branch = LOW;
          o_ALUOp = ALUOP_LW_SW;
          o_Halt = LOW;
        end
      SW:
        begin
          o_ALUSrc = HIGH;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = HIGH;
          o_Branch = LOW;
          o_ALUOp = ALUOP_LW_SW;
          o_Halt = LOW;
        end
      BEQ:
        begin
          o_ALUSrc = LOW;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_Branch = HIGH;
          // a "don't care" case, as branching is resolved in ID (not at EX)
          o_ALUOp = ALUOP_DECODE;
          o_Halt = LOW;
        end
      HALT:
        begin
          o_ALUSrc = LOW;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_Branch = LOW;
          // a "don't care" case
          o_ALUOp = ALUOP_DECODE;
          o_Halt = HIGH;
        end
      R_TYPE:
        begin
          o_ALUSrc = LOW;
          o_MemtoReg = LOW;
          o_RegWrite = HIGH;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_Branch = LOW;
          // needs further decoding in the ALU_control module
          o_ALUOp = ALUOP_DECODE;
          o_Halt = LOW; 
        end
      NOP:
        begin
          o_ALUSrc = LOW;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_Branch = LOW;
          // a "don't care" case
          o_ALUOp = ALUOP_DECODE;
          o_Halt = LOW; 
        end
      // any unknown or non supported instruction falls here (as a NOP)
      default:
        begin
          o_ALUSrc = LOW;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_Branch = LOW;
          // a "don't care" case
          o_ALUOp = ALUOP_DECODE;
          o_Halt = LOW; 
        end
    endcase
  end
endmodule
