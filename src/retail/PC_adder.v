/* 
* Combinational adder, accessory to the PC, for it to reach the address of the
*  next instruction.
* NOTE: Do not use other than the default module parameter value to
*  instantiate this module, unless you want to violate the RV32I standard.
*/
module PC_adder
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_WORD-1:0] i_pc,
    output wire [NB_WORD-1:0] o_pc_next
  );
  
  /* BODY */
  // augment 4 bytes
  assign o_pc_next = i_pc + 4;
endmodule
