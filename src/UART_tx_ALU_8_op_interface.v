/* Interface between an #UART_tx and an #ALU_8_op. */
module UART_tx_ALU_8_op_interface
  /* MODULE PARAMETERS */
  #(
		// number of bits of data to operate with by default
    parameter NB_DATA = 8
	)
	/* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    /* I/O related to the UART_tx instance */
    input wire i_tx_done,
    output reg [NB_DATA-1:0] o_tx_data,
    output reg o_tx_start,
    /* I/O related to the ALU_8_op instance */
    input wire [NB_DATA-1:0] i_result, 
    input wire i_zero, i_carry
  );

  /* BODY */
  /* AUX FUNCTIONS */
  
  
  /* CONSTANTS */
  // possible cyclic states of this FSM
  
  
  /* INTERNAL AUX REGISTERS */


  /* RTL */
  
endmodule
