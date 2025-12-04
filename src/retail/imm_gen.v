/*
* Sign-extends the 12-bit offset field (called "immediate") of appropiate
*  instructions (LW, SW, BEQ, etc.) to a 32-bit signed value.
* These instructions has on their different formats, the immediate value split
*  among the bits. This module gathers those bits, put them in the correct
*  order, and embed its result on a signed 32-bit word. Note that "signed" means
*  that the MSB of the collected immediate marks if the number is positive or
*  negative, and part of the job of this module is to translate that to the
*  outgoing 32-bit value.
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
	// WIP...
endmodule
