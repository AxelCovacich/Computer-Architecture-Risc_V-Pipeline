/* Top supermodule, a control that orchestrates the whole HW */
module control
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to operate with by default
    parameter NB_DATA = 8,
    parameter NB_OPCODE = 6
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // active by HIGH reset for the 3 flip-flops
    input wire i_rst,
    // clock signal for the 3 flip-flops
    input wire clk,
    // data on flip-flops
    input wire [NB_DATA-1:0] i_data,
    // enable pins for each flip-flop
    input wire i_enable_data_a, i_enable_data_b, i_enable_opcode,
    // outputs
    output wire [NB_DATA-1:0] o_result,
    output wire o_zero, o_carry
  );
  
  /* BODY */
  // internal wires
  wire [NB_DATA-1:0] w_data_a_q, w_data_b_q;
  wire [NB_OPCODE-1:0] w_opcode_q;

  // latch "data A"
  flip_flop data_a (
    .i_rst(i_rst),
    .clk(clk),
    .i_enable(i_enable_data_a),
    .i_d(i_data),
    .o_q(w_data_a_q)
  );

  // latch "data B"
  flip_flop data_b (
    .i_rst(i_rst),
    .clk(clk),
    .i_enable(i_enable_data_b),
    .i_d(i_data),
    .o_q(w_data_b_q)
  );

  // latch "opcode" (only 6 LSB of i_data are used)
  flip_flop #(.NB_DATA(NB_OPCODE)) opcode (
    .i_rst(i_rst),
    .clk(clk),
    .i_enable(i_enable_opcode),
    .i_d(i_data[NB_OPCODE-1:0]),
    .o_q(w_opcode_q)
  );

  // ALU
  ALU_8_op alu_8_op (
    .i_data_a(w_data_a_q),
    .i_data_b(w_data_b_q),
    .i_opcode(w_opcode_q),
    .o_result(o_result),
    .o_zero(o_zero),
    .o_carry(o_carry)
  );
endmodule
