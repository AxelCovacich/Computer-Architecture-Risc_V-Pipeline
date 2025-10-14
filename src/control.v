/* 
* Top supermodule, a control that orchestrates the whole HW.
* Data flow: rx -> rx_alu_interface -> ALU -> tx_alu_interface -> tx. 
*/
module control
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to operate with by default
    parameter NB_DATA = 8,
    parameter NB_OPCODE = 6
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // master clock signal for all modules
    input wire clk,
    // active by HIGH sync reset for all modules
    input wire i_rst,
    // data rx, from the external-to-the-board world
    input wire i_rx,
    // data tx, to the external-to-the-board world
    output wire o_tx 
  );
  
  /* BODY */
  /* internal wires */
  wire w_brg_tick, w_rx_data_rdy, w_tx_start, w_tx_done, w_send_alu_results, w_zero, w_carry;
  wire [NB_DATA-1:0] w_rx_data, w_tx_data, w_data_a, w_data_b, w_result;
  wire [NB_OPCODE-1:0] w_opcode;

  /* modules instantiation & wiring */
  baud_rate_generator brg (
    .clk(clk),
    .i_rst(i_rst),
    .o_brg_tick(w_brg_tick)
  );
  
  UART_rx urx (
    .clk(clk),
    .i_rst(i_rst),
    .i_rx(i_rx),
    .i_brg_tick(w_brg_tick),
    .o_rx_data(w_rx_data),
    .o_rx_data_rdy(w_rx_data_rdy)
  );
  
  UART_tx utx (
    .clk(clk),
    .i_rst(i_rst),
    .i_brg_tick(w_brg_tick),
    .i_tx_start(w_tx_start),
    .i_tx_data(w_tx_data),
    .o_tx(o_tx),
    .o_tx_done(w_tx_done)
  );
  
  UART_rx_ALU_8_op_interface urx_alu_interface (
    .clk(clk),
    .i_rst(i_rst),
    .i_rx_data(w_rx_data),
    .i_rx_data_rdy(w_rx_data_rdy),
    .o_data_a(w_data_a),
    .o_data_b(w_data_b),
    .o_opcode(w_opcode),
    .o_send_alu_results(w_send_alu_results)
  );
  
  UART_tx_ALU_8_op_interface utx_alu_interface (
    .clk(clk),
    .i_rst(i_rst),
    .i_tx_done(w_tx_done),
    .o_tx_data(w_tx_data),
    .o_tx_start(w_tx_start),
    .i_result(w_result),
    .i_zero(w_zero),
    .i_carry(w_carry),
    .i_send_alu_results(w_send_alu_results)
  );
  
  ALU_8_op alu (
    .i_data_a(w_data_a),
    .i_data_b(w_data_b),
    .i_opcode(w_opcode),
    .o_result(w_result),
    .o_zero(w_zero),
    .o_carry(w_carry)
  );
endmodule
