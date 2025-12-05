/* 
* Main control component of the system.
* Controls most of the control signals of the system, basing his judgment only
*  on the opcode of the instr being run (this true for a monocycle system).
* The name of the ports doesn't try to fit onto Verilog convention, but follow
*  the names given for them on the reference book, this time.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module control
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [6:0] i_opcode,
    output reg o_ALUSrc, o_MemtoReg, o_RegWrite, o_MemRead, o_MemWrite, o_Branch,
    output reg [1:0] o_ALUOp
  );
  
  /* BODY */
  /* CONSTANTS */
  // i_opcode possible values
  localparam LW = 7'b0000011;
  localparam SW = 7'b0100011;
  localparam BEQ = 7'b1100011;
  localparam R_TYPE = 7'b0110011;
  // o_ALUOp possible values (aka kind of instr being processed)
  localparam ALUOP_LW_SW = 2'b00;
  localparam ALUOP_BEQ = 2'b01;
  localparam ALUOP_R_TYPE = 2'b10;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  
  /* RTL */
  // will be refactored on next versions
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
        end
      BEQ:
        begin
          o_ALUSrc = LOW;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_Branch = HIGH;
          o_ALUOp = ALUOP_BEQ;
        end
      // R-Type instr being processed
      default:
        begin
          o_ALUSrc = LOW;
          o_MemtoReg = LOW;
          o_RegWrite = HIGH;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_Branch = LOW;
          o_ALUOp = ALUOP_R_TYPE; 
        end
    endcase
  end
endmodule
