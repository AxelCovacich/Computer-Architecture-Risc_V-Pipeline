/* UART Transmitter */
module UART_tx
  /* MODULE PARAMETERS */
  #(
    // number of bits (must be a power of 2), bulk of data to transmit per transmission by default
    parameter NB_DATA = 8
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst, i_brg_tick, i_tx_start,
    input wire [NB_DATA-1:0] i_tx_data,
    output reg o_tx, o_tx_done
  );
  
  /* BODY */
  /* AUX FUNCTIONS */
  function integer clog2
  (
    input integer v
  );
    integer i;
    begin
      clog2 = 0;
      for(i = (v - 1); i > 0; i = (i >> 1))
        clog2 = clog2 + 1;
    end
  endfunction

  /* CONSTANTS */
  // don't use an odd number for next constant (must make sense with the BRG)
  localparam OVERSAMPLING_FACTOR = 16;
  // number of bits, for the oversampling counter
  localparam NB_OS_COUNTER = clog2(OVERSAMPLING_FACTOR);
  // number of bits, for the current bit index counter 
  localparam NB_CBI_COUNTER = clog2(NB_DATA);
  // possible states of the FSM (IDLE_S -> START_S -> DATA_S -> STOP_S -> IDLE_S -> ...)
  localparam IDLE_S = 2'b00;
  localparam START_S = 2'b01;
  localparam DATA_S = 2'b10;
  localparam STOP_S = 2'b11;
  // flag states
  localparam LOW_S = 0;
  localparam HIGH_S = 1;
  
  /* INTERNAL AUX REGISTERS */
  // FSM state
  reg [1:0] state;
  // oversampling ticks counter
  reg [NB_OS_COUNTER-1:0] os_counter;
  // current bit index (of the data being sent) counter
  reg [NB_CBI_COUNTER-1:0] cbi_counter;

  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      // reset every single internal and output registers
      o_tx <= HIGH_S;
      o_tx_done <= HIGH_S;
      state <= IDLE_S;
      os_counter <= {NB_OS_COUNTER{1'b0}};
      cbi_counter <= {NB_CBI_COUNTER{1'b0}};
    end else if(i_brg_tick) begin
      // i_brg_tick acts as the enable bit of the module
      case(state)
        IDLE_S: begin
          // idle UART output
          o_tx <= HIGH_S;
          if(i_tx_start & o_tx_done) begin
            // tx has been triggered
            state <= START_S;
            // i_tx_data shall not be modified from now on
            o_tx_done <= LOW_S;
          end else begin
            // at any moment, data can be sent
            o_tx_done <= HIGH_S;
          end
        end
        START_S: begin
          // start bit
          o_tx <= LOW_S;
          if(os_counter == (OVERSAMPLING_FACTOR - 1)) begin
            // time to send the data
            state <= DATA_S;
            os_counter <= {NB_OS_COUNTER{1'b0}};
          end else begin
            os_counter <= os_counter + 1;       
          end    
        end
        DATA_S: begin
          // be sending the correct bit
          o_tx <= i_tx_data[cbi_counter];
          if(os_counter == (OVERSAMPLING_FACTOR - 1)) begin
            // treatment differs depending on if this was the last data bit to send
            if(cbi_counter < {NB_CBI_COUNTER{1'b1}}) begin
              // not the last bit
              cbi_counter <= cbi_counter + 1;
            end else begin
              // it was the last bit
              cbi_counter <= {NB_CBI_COUNTER{1'b0}};
              state <= STOP_S;
            end
            // either case, cbi_counter must be reset
            os_counter <= {NB_OS_COUNTER{1'b0}};
          end else begin
            os_counter <= os_counter + 1;
          end
        end
        STOP_S: begin
          // stop bit
          o_tx <= HIGH_S;
          if(os_counter == (OVERSAMPLING_FACTOR - 1)) begin
            state <= IDLE_S;
            os_counter <= {NB_OS_COUNTER{1'b0}};
          end else begin
            os_counter <= os_counter + 1;       
          end
        end
      endcase
    end
  end
endmodule
