/* UART. */
module UART
	/* MODULE PARAMETERS */
  #(
    // n° of bits (must be a power of 2), data bulk to hold-on-rx/tx-per-tx
    parameter NB_DATA = 8
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // shared across submodules wires/regs
    input wire clk, i_rst, i_brg_tick,
    // UART_rx wires/regs
    input wire i_rx,
    output wire [NB_DATA-1:0] o_rx_data,
    output wire o_rx_data_rdy,
    // UART_tx wires/regs
    input wire i_tx_start,
    input wire [NB_DATA-1:0] i_tx_data,
    output wire o_tx, o_tx_done
  );
  
  /* BODY */
  /* modules instantiation */
  UART_rx urx (
    .clk(clk),
    .i_rst(i_rst),
    .i_brg_tick(i_brg_tick),
    .i_rx(i_rx),
    .o_rx_data(o_rx_data),
    .o_rx_data_rdy(o_rx_data_rdy)
  );
  
  UART_tx utx (
    .clk(clk),
    .i_rst(i_rst),
    .i_brg_tick(i_brg_tick),
    .i_tx_start(i_tx_start),
    .i_tx_data(i_tx_data),
    .o_tx(o_tx),
    .o_tx_done(o_tx_done)
  );
endmodule
