/* Top supermodule, a control that orchestrates the whole HW */
module Control
  #(
    // number of bits of data to operate with by default
    parameter NB_DATA = 8,
    parameter NB_OPCODE = 6
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // active by HIGH reset for the 3 latches
    input wire i_rst,
    // data on latches
    input wire [NB_DATA-1:0] i_data_a,
    input wire [NB_DATA-1:0] i_data_b,
    input wire [NB_OPCODE-1:0] i_opcode,
    // enable pins for each latch
    input wire i_enable_data_a,
    input wire i_enable_data_b,  
    input wire i_enable_opcode,
    // outputs
    output wire [NB_DATA-1:0] o_result,
    output wire o_zero,
    output wire o_carry
  );
  
  /* BODY */
  // internal wires
  wire [NB_DATA-1:0] w_data_a_q;
  wire [NB_DATA-1:0] w_data_b_q;
  wire [NB_OPCODE-1:0] w_opcode_q;

  // latch "data A"
  Latch data_a (
    .i_rst(i_rst),
    .i_enable(i_enable_data_a),
    .i_d(i_data_a),
    .o_q(w_data_a_q)
  );

  // latch "data B"
  Latch data_b (
    .i_rst(i_rst),
    .i_enable(i_enable_data_b),
    .i_d(i_data_b),
    .o_q(w_data_b_q)
  );

  // latch "opcode"
  Latch #(.NB_DATA(NB_OPCODE)) opcode (
    .i_rst(i_rst),
    .i_enable(i_enable_opcode),
    .i_d(i_opcode),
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
