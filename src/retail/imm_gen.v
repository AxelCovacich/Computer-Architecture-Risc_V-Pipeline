/*
* Sign-extends the offset field (called "immediate") of appropiate instructions
*  (LW, SW, BEQ, etc.) to a 32-bit signed value.
* These instructions has on their different formats, the immediate value split
*  among the bits. This module gathers those bits, put them in the correct
*  order, and embed its result on a signed 32-bit word. Note that "signed" means
*  that the MSB of the collected immediate marks if the number is positive or
*  negative, and part of the job of this module is to translate that to the
*  outgoing 32-bit value.
* NOTE: Do not use other than the default module parameter value to
*  instantiate this module, unless you want to violate the RV32I standard.
*/
module imm_gen
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_WORD-1:0] i_instr,
    output reg [NB_WORD-1:0] o_imm
  );
  
  /* BODY */
  /* instruction types */
  localparam I_TYPE_JUMP = 7'b1100111;
  localparam I_TYPE_LOAD = 7'b0000011;
  localparam I_TYPE_IMM = 7'b0010011;  
  localparam S_TYPE = 7'b0100011;
  localparam B_TYPE = 7'b1100011;
  localparam U_TYPE = 7'b0110111;
  localparam J_TYPE = 7'b1101111;    
  
  /* RTL */
	always @(*) begin
    case(i_instr[6:0])
      I_TYPE_JUMP, I_TYPE_LOAD, I_TYPE_IMM:
        begin
          o_imm = {{20{i_instr[31]}}, i_instr[31:20]};
        end
      S_TYPE:
        begin
          o_imm = {{20{i_instr[31]}}, i_instr[31:25], i_instr[11:7]};
        end
      // note LSB of next imm is hardcoded to 0 as required  
      B_TYPE:
        begin
          o_imm = {{19{i_instr[31]}}, i_instr[31], i_instr[7],
            i_instr[30:25], i_instr[11:8], 1'b0};
        end
      // special case, no sign-extend needed, direct data, lj on the result      
      U_TYPE:
        begin
          o_imm = {i_instr[31:12], 12'b0};
        end
      // note LSB of next imm is hardcoded to 0 as required      
      J_TYPE:
        begin
          o_imm = {{11{i_instr[31]}}, i_instr[31], i_instr[19:12],
            i_instr[20], i_instr[30:21], 1'b0};
        end
      // R-type, or undefined opcode  generates a null output     
      default:  
        begin
          o_imm = {NB_WORD{1'b0}};
        end
    endcase            
	end
endmodule
