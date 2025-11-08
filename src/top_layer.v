/* 
* Top supermodule, which orchestrates the whole HW.
*/
module top_layer
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to operate with by default
    parameter NB_DATA = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // master clock signal for all modules
    input wire clk,
    // active by HIGH sync reset for all modules
    input wire i_rst,
    // related to ALU
    input wire [NB_DATA-1:0] i_data_a, i_data_b,
    input wire [3:0] i_opcode,
    output wire [NB_DATA-1:0] o_result,
    output wire o_zero, o_carry
  );
  
  /* BODY */
  ALU_4_op alu (
    .i_data_a(i_data_a),
    .i_data_b(i_data_b),
    .i_opcode(i_opcode),
    .o_result(o_result),
    .o_zero(o_zero),
    .o_carry(o_carry)
  );
endmodule
