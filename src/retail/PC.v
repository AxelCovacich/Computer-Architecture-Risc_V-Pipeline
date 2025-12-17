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
    // system global write enable
    input wire i_we,
    // ctrl signal managed by hazard_detection, acts as a write enable
    input wire i_PCWrite,
    input wire [NB_WORD-1:0] i_d,
    output reg [NB_WORD-1:0] o_q
  );
  
  /* BODY */
  /* CONSTANTS */
  localparam NULL_WORD = {NB_WORD{1'b0}};
  
  /* RTL */
  always @(posedge clk) begin
    if(i_rst)
      o_q <= NULL_WORD;
    // high priority write enable
    else if(i_we) begin
      // lower priority write enable
      if(i_PCWrite)
        o_q <= i_d;
    end
  end
endmodule
