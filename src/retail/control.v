/* 
* Main control component of the system.
* Controls most of the control signals of the system, basing his judgment only
*  on the opcode of the instr passing the stage in which this module is
*  inserted into: ID.
* The name of some ports don't try to fit onto Verilog convention, but follow
*  the names given for them on the reference book.
* NOTE: The parameters are accessory to the code, do not overwrite them
*  on instantiation.
*/
module control
  /* MODULE PARAMETERS */
  #(
    // number of bits of the instr opcode
    parameter NB_OPCODE = 7,
    // number of bits of the PCSrc, ALUSrc, and ALUOp control signal
    parameter NB_SRC_ALUOP = 2
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_OPCODE-1:0] i_opcode,
    input wire i_take_branch,
    output reg o_MemtoReg, o_RegWrite, o_MemRead, o_MemWrite, o_Halt,
      o_uses_rs1, o_uses_rs2, o_jump,
    output reg [NB_SRC_ALUOP-1:0] o_pc_src, o_ALUSrc, o_ALUOp
  );
  
  /* BODY */
  /* CONSTANTS */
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
  /* 
  * o_ALUOp possible values. "DECODE" means that the o_ALUOp still doesn't
  * defined the exact ALU operation to use, and needs further decoding.
  */
  localparam ALUOP_ADD = 2'b00;
  localparam ALUOP_R_DECODE = 2'b01;
  localparam ALUOP_I_DECODE = 2'b10;
  localparam ALUOP_LIU = 2'b11;
  /* o_pc_src possible values */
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
  
  /* RTL */
  always @(*) begin
    case(i_opcode)
      LW:
        begin
          o_ALUSrc = ALUSRC_IMM; 
          o_MemtoReg = HIGH;
          o_RegWrite = HIGH;
          o_MemRead = HIGH;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_NORMAL;
          o_ALUOp = ALUOP_ADD;
          o_Halt = LOW;
          o_uses_rs1 = HIGH;
          o_uses_rs2 = LOW;
          o_jump = LOW;
        end
      SW:
        begin
          o_ALUSrc = ALUSRC_IMM;
          // hack for minimalism purposes
          o_MemtoReg = HIGH;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = HIGH;
          o_pc_src = PCSRC_NORMAL;
          o_ALUOp = ALUOP_ADD;
          o_Halt = LOW;
          o_uses_rs1 = HIGH;
          o_uses_rs2 = HIGH;
          o_jump = LOW;
        end
      B_TYPE:
        begin
          // a "don't care" case
          o_ALUSrc = ALUSRC_REG;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = i_take_branch ? PCSRC_RELATIVE : PCSRC_NORMAL;
          // a "don't care" case
          o_ALUOp = ALUOP_ADD;
          o_Halt = LOW;
          o_uses_rs1 = HIGH;
          o_uses_rs2 = HIGH;
          o_jump = HIGH;
        end
      JALR:
        begin
          o_ALUSrc = ALUSRC_PC;
          o_MemtoReg = LOW;
          o_RegWrite = HIGH;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_UJUMP;
          o_ALUOp = ALUOP_ADD;
          o_Halt = LOW;
          o_uses_rs1 = HIGH;
          o_uses_rs2 = LOW;
          o_jump = HIGH;
        end
      JAL:
        begin
          o_ALUSrc = ALUSRC_PC;
          o_MemtoReg = LOW;
          o_RegWrite = HIGH;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_RELATIVE;
          o_ALUOp = ALUOP_ADD;
          o_Halt = LOW;
          o_uses_rs1 = LOW;
          o_uses_rs2 = LOW;
          o_jump = HIGH;
        end  
      R_TYPE:
        begin
          o_ALUSrc = ALUSRC_REG;
          o_MemtoReg = LOW;
          o_RegWrite = HIGH;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_NORMAL;
          // needs further decoding in the ALU_control module
          o_ALUOp = ALUOP_R_DECODE;
          o_Halt = LOW; 
          o_uses_rs1 = HIGH;
          o_uses_rs2 = HIGH;
          o_jump = LOW;
        end
      AL_IMM:
        begin
          o_ALUSrc = ALUSRC_IMM;
          o_MemtoReg = LOW;
          o_RegWrite = HIGH;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_NORMAL;
          // needs further decoding in the ALU_control module
          o_ALUOp = ALUOP_I_DECODE;
          o_Halt = LOW; 
          o_uses_rs1 = HIGH;
          o_uses_rs2 = LOW;
          o_jump = LOW;
        end
      LUI:
        begin
          o_ALUSrc = ALUSRC_IMM;
          o_MemtoReg = LOW;
          o_RegWrite = HIGH;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_NORMAL;
          o_ALUOp = ALUOP_LIU;
          o_Halt = LOW; 
          o_uses_rs1 = LOW;
          o_uses_rs2 = LOW;
          o_jump = LOW;
        end
      HALT:
        begin
          // a "don't care" case
          o_ALUSrc = ALUSRC_REG;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_NORMAL;
          // a "don't care" case
          o_ALUOp = ALUOP_ADD;
          o_Halt = HIGH;
          o_uses_rs1 = LOW;
          o_uses_rs2 = LOW;
          o_jump = LOW;
        end
      NOP:
        begin
          // a "don't care" case
          o_ALUSrc = ALUSRC_REG;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_NORMAL;
          // a "don't care" case
          o_ALUOp = ALUOP_ADD;
          o_Halt = LOW; 
          o_uses_rs1 = LOW;
          o_uses_rs2 = LOW;
          o_jump = LOW;
        end
      // any unknown or non supported instruction falls here
      default:
        begin
          // a "don't care" case
          o_ALUSrc = ALUSRC_REG;
          o_MemtoReg = LOW;
          o_RegWrite = LOW;
          o_MemRead = LOW;
          o_MemWrite = LOW;
          o_pc_src = PCSRC_NORMAL;
          // a "don't care" case
          o_ALUOp = ALUOP_ADD;
          o_Halt = LOW; 
          o_uses_rs1 = LOW;
          o_uses_rs2 = LOW;
          o_jump = LOW;
        end
    endcase
  end
endmodule
