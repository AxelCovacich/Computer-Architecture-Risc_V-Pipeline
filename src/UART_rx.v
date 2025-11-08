/* UART Receiver */
module UART_rx
  /* MODULE PARAMETERS */
  #(
    // number of bits (must be a power of 2), bulk of data to hold by default
    parameter NB_DATA = 8
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst, i_brg_tick, i_rx,
    output reg [NB_DATA-1:0] o_rx_data,
    output reg o_rx_data_rdy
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
  // current bit index (of the data being captured) counter
  reg [NB_CBI_COUNTER-1:0] cbi_counter;
  
  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      // reset every single internal and output registers
      o_rx_data <= {NB_DATA{1'b0}};
      o_rx_data_rdy <= LOW_S;
      state <= IDLE_S;
      os_counter <= {NB_OS_COUNTER{1'b0}};
      cbi_counter <= {NB_CBI_COUNTER{1'b0}};
    end else if(i_brg_tick) begin
      // i_brg_tick acts as the enable bit of the module
      case(state)
        IDLE_S: begin
          // enough time given to consume the output
          o_rx_data_rdy <= LOW_S;
          // if UART start bit received
          if(!i_rx) begin
            if(os_counter == ((OVERSAMPLING_FACTOR / 2) - 1)) begin
              // consider the start bit, well received
              os_counter <= {NB_OS_COUNTER{1'b0}};
              state <= START_S;   
            end else begin
              os_counter <= os_counter + 1;
            end 
          end else begin
            // might receive noise (false start bit) in-between counts
            os_counter <= {NB_OS_COUNTER{1'b0}};
          end
        end
        START_S: begin
          if(os_counter == (OVERSAMPLING_FACTOR - 2)) begin
            // time to switch to grab the data
            os_counter <= {NB_OS_COUNTER{1'b0}};
            state <= DATA_S;
          end else begin
            os_counter <= os_counter + 1;
          end
        end
        DATA_S: begin
          if(os_counter == {NB_OS_COUNTER{1'b0}}) begin
            // time to sample (we are in the middle of the bit data here)
            o_rx_data[cbi_counter] <= i_rx;
            // treatment differs depending on if this is the last data bit to collect
            if(cbi_counter < {NB_CBI_COUNTER{1'b1}}) begin
              // not the last bit
              cbi_counter <= cbi_counter + 1;
              os_counter <= os_counter + 1;
            end else begin
              // it's the last bit
              cbi_counter <= {NB_CBI_COUNTER{1'b0}};
              os_counter <= {NB_OS_COUNTER{1'b0}};
              state <= STOP_S;
            end
          end else if(os_counter == (OVERSAMPLING_FACTOR - 1)) begin
            os_counter <= {NB_OS_COUNTER{1'b0}};
          end else begin
            os_counter <= os_counter + 1;
          end
        end
        STOP_S: begin
          // o_rx_data ready to be consumed
          o_rx_data_rdy <= HIGH_S;
          // we don't really care if this is a high bit (testbenching it), just count
          if(os_counter == (OVERSAMPLING_FACTOR - 1)) begin
            // consider the stop bit, well received
            os_counter <= {NB_OS_COUNTER{1'b0}};
            state <= IDLE_S;
          end else begin
            os_counter <= os_counter + 1;
          end
        end
      endcase
    end  
  end
endmodule
