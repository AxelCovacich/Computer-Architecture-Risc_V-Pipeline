/* N-bits flip-flop register */
module Flip_Flop
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to hold by default
    parameter NB_DATA = 8
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire i_rst, clk, i_enable,
    input wire [NB_DATA-1:0] i_d,
    output reg [NB_DATA-1:0] o_q
  );
  
  /* BODY */
  always @(posedge clk) begin
    if(i_rst)
      o_q <= {NB_DATA{1'b0}};
    else if(i_enable)
      o_q <= i_d;
  end
endmodule
