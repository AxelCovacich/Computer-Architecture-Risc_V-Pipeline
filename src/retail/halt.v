/* 
* This module deals with the mechanics that are triggered when a HALT
*  instruction is detected in the ID stage. Introduces NOPs instructions on the
*  IF/ID at least up to the HALT instruction leaves the pipeline.
* This module works sequentially on the falling (negedge) clk edge.
* Internal and output registers are left latched on purpose, because once a HALT
*  instruction leaves the pipeline you have only 2 options: manually reset the
*  system; or auto-reset of the system through rewriting the instr_ram.
*/
module halt
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst, i_Halt, i_we,
    output reg o_if_id_flush_halt, o_halt_left
  );
  
  /* BODY */
  /* CONSTANTS */
  // number of bits of the state of the FSM
  localparam NB_STATE = 2;
  // possible states of the FSM
  localparam IDLE_S = 2'b00;
  localparam COUNTING_S = 2'b01;
  localparam DONE_S = 2'b10;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  
  /* INTERNAL AUX REGISTERS */
  // FSM state
  reg [NB_STATE-1:0] state;
  // aux counter
  reg cnt;
  
  /* RTL */
  always @(negedge clk) begin
    if(i_rst) begin
      // reset all internal registers
      state <= IDLE_S;
      cnt <= LOW;
      // reset all output registers
      o_if_id_flush_halt <= LOW;
      o_halt_left <= LOW;
    end else if(i_we) begin
      case(state)
        IDLE_S:
          begin
            // the control on ID can trigger the next state
            if(i_Halt) begin
              // start filling the pipeline with NOPs
              o_if_id_flush_halt <= HIGH;
              state <= COUNTING_S;         
            end
          end
        COUNTING_S:
          begin
            // two cycles hold, pipeline still being filled with NOPs
            if(cnt)
              state <= DONE_S;
            else
              cnt <= HIGH;
          end
        DONE_S:
          begin
            // next flag (and others prev set) remains HIGH up to a sync reset
            o_halt_left <= HIGH;
          end  
      endcase
    end
  end
endmodule
