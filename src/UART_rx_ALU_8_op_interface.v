/* 
* Interface between an #UART_rx and an #ALU_8_op.
* A wire goes to an #UART_tx too, for syncing.
*/
module UART_rx_ALU_8_op_interface
  /* MODULE PARAMETERS */
  #(
		// number of bits of data to operate with by default
    parameter NB_DATA = 8,
    // number of bits of opcode to operate with by default
    parameter NB_OPCODE = 6
	)
	/* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    /* I/O related to the UART_rx instance */
    input wire [NB_DATA-1:0] i_rx_data,
    input wire i_rx_data_rdy,
    /* I/O related to the ALU_8_op instance */
    output reg [NB_DATA-1:0] o_data_a, o_data_b,
    output reg [NB_OPCODE-1:0] o_opcode,
    // next flag shall trigger the UART tx
    output reg o_send_alu_results
  );

  /* BODY */
  /* CONSTANTS */
  // possible cyclic states of this FSM
  localparam GET_A_S = 2'b00;
  localparam GET_B_S = 2'b01;
  localparam GET_OPCODE_S = 2'b10;
  localparam WAIT_ALU_RESULT_S = 2'b11;
  // flag states
  localparam LOW_S = 0;
  localparam HIGH_S = 1;
  
  /* INTERNAL AUX REGISTERS */ 
  reg aux;
  // FSM state
  reg [1:0] state;

  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      // reset every single internal and output registers
      o_data_a <= {NB_DATA{1'b0}};
      o_data_b <= {NB_DATA{1'b0}};
      o_opcode <= {NB_OPCODE{1'b0}};
      o_send_alu_results <= LOW_S;
      aux <= LOW_S;
      state <= GET_A_S;
    end else begin
      case(state)
        GET_A_S: begin
          o_send_alu_results <= LOW_S;    
          if(i_rx_data_rdy) begin
            if(!aux) begin
              aux <= HIGH_S;
              o_data_a <= i_rx_data;
              state <= GET_B_S;   
            end
          end else begin
            aux <= LOW_S;
          end
        end
        GET_B_S: begin
          if(i_rx_data_rdy) begin
            if(!aux) begin
              aux <= HIGH_S;
              o_data_b <= i_rx_data;
              state <= GET_OPCODE_S;   
            end
          end else begin
            aux <= LOW_S;
          end
        end
        GET_OPCODE_S: begin
          if(i_rx_data_rdy) begin
            if(!aux) begin
              // some MSB might be discarded for o_opcode
              o_opcode <= i_rx_data[NB_OPCODE-1:0];
              state <= WAIT_ALU_RESULT_S;   
            end
          end else begin
            aux <= LOW_S;
          end
        end
        WAIT_ALU_RESULT_S: begin
          if(!aux) begin
            // delay 1 clk cycle so inputs on the ALU propagate
            aux <= HIGH_S;
          end else begin
            // pulse/flag the #UART_tx to send the ALU results
            o_send_alu_results <= HIGH_S;
            state <= GET_A_S;
          end
        end
      endcase
    end
  end
endmodule
