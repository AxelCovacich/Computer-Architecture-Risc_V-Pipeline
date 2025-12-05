/* 
* Combinational common adder.
* NOTE: Do not use other than the default module parameter value to
*  instantiate this module, unless you want to violate the RV32I standard.
*/
module adder
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_WORD-1:0] i_operand1, i_operand2,
    output wire [NB_WORD-1:0] o_sum
  );
  
  /* BODY */
  assign o_sum = i_operand1 + i_operand2;
endmodule
