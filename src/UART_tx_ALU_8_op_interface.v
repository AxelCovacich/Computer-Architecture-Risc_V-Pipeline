/* 
* Interface between an #UART_tx and an #ALU_8_op.
* A wire comes from an #UART_rx too, for syncing.
*/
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
    input wire i_zero, i_carry,
    /* I/O related to the UART_rx_ALU_8_op_interface instance */
    input wire i_send_alu_results
  );

  /* BODY */
  /* CONSTANTS */
  // possible cyclic states of this FSM
  localparam IDLE_S = 2'b00;
  localparam SEND_RESULT_S = 2'b01;
  localparam SEND_FLAGS_S = 2'b10;
  // flag states
  localparam LOW_S = 0;
  localparam HIGH_S = 1;
  
  /* INTERNAL AUX REGISTERS */
  reg aux;
  // FSM state
  reg [1:0] state;
  // output flags on #ALU_8_op might change during FSM cycle (ZC)
  reg [1:0] flags_cache;

  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      // reset every single internal and output registers
      o_tx_data <= {NB_DATA{1'b0}};
      o_tx_start <= LOW_S;
      aux <= LOW_S;
      state <= IDLE_S;
      // less-likely flags cache state, for debugging purposes
      flags_cache <= 2'b11;
    end else begin
      case(state)
        IDLE_S: begin
          // ensure no command is given to #UART_tx to send data
          o_tx_start <= LOW_S;
          aux <= LOW_S;
          if(i_send_alu_results) begin
            state <= SEND_RESULT_S; 
          end
        end
        SEND_RESULT_S: begin
          // check if #UART_tx is on its IDLE_S
          if(i_tx_done) begin
            // copy the #ALU_8_op result to the #UART_tx data
            o_tx_data <= i_result;
            // next flag shall be just a pulse
            o_tx_start <= HIGH_S;
            // cache flags
            flags_cache <= {i_zero, i_carry};
            state <= SEND_FLAGS_S;
          end   
        end
        SEND_FLAGS_S: begin
          if(!aux) begin
            // this is just to introduce 1 clk cycle delay, needed
            aux <= HIGH_S;
            o_tx_start <= LOW_S;
          end else begin
            // check if #UART_tx is on its IDLE_S
            if(i_tx_done) begin
              // copy the cached #ALU_8_op flags to the #UART_tx data 
              o_tx_data <= {6'b000000, flags_cache};
              // next flag shall be just a pulse
              o_tx_start <= HIGH_S;
              state <= IDLE_S;
            end
          end
        end
      endcase
    end
  end  
endmodule
