/* 
* Program Counter register that holds the adress of the current instruction.
* Width must match the width of a ROM's address.
*/
module PC
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    input wire [NB_WORD-1:0] i_d,
    output reg [NB_WORD-1:0] o_q
  );
  
  /* BODY */
  /* RTL */
  always @(posedge clk) begin
    if(i_rst)
      o_q <= {NB_WORD{1'b0}};
    else
      o_q <= i_d;  
  end
endmodule
