/* Interface between an #UART_rx and an #ALU_8_op. */
module UART_rx_ALU_8_op_interface
  /* MODULE PARAMETERS */
  #(
		// number of bits of data to operate with by default
    parameter NB_DATA = 8
	)
	/* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    /* I/O related to the UART_rx instance */
    input wire [NB_DATA-1:0] i_rx_data,
    input wire i_rx_data_rdy,
    /* I/O related to the ALU_8_op instance */
    output reg [NB_DATA-1:0] o_data_a, o_data_b,
    output reg [5:0] o_opcode
  );

  /* BODY */
  /* AUX FUNCTIONS */
  
  
  /* CONSTANTS */
  // possible cyclic states of this FSM
  
  
  /* INTERNAL AUX REGISTERS */


  /* RTL */
  
endmodule
