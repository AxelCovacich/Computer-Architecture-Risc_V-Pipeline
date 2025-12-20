/* 
* This module deals with the mechanics that are triggered when a HALT
*  instruction is detected in the ID stage. These mechanics are:
*   - introduce NOPs instructions on the IF/ID register for 4 clk cycles, which
*    is enough to make the HALT instruction leave the pipeline, leaving all the
*    in-between stages filled with NOP instructions. This is known as a
*    "clean pipeline".
*   - when the 4th clk cycle of NOPs introductions gets reached, this module
*    raises the `o_halt_left` signal, that is "constantly" inspected by the
*    global FSM.
* This module works sequentially on the falling (negedge) clk edge.
*/
module halt
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst, i_Halt,
    output reg o_if_id_flush_halt, o_halt_left
  );
  
  /* BODY */
  /* CONSTANTS */
  // number of bits of the NOPs counter; and its reset value
  localparam NB_NOP_CNT = 2;
  localparam CNT_RST_VAL = {NB_NOP_CNT{1'b0}};
  // counts until 2, but due to the switching of states, 4 clk cycles pass
  localparam CNT_TOP_VAL = 2'b10;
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
  reg [NB_STATE-1:0] state;
  reg [NB_NOP_CNT-1:0] nop_cnt;
  
  /* RTL */
  always @(negedge clk) begin
    if(i_rst) begin
      // reset every single internal and output registers
      state <= IDLE_S;
      nop_cnt <= CNT_RST_VAL;
      o_if_id_flush_halt <= LOW;
      o_halt_left <= LOW;
    end else begin
      case(state)
        IDLE_S:
          begin
            // a rst, if coming from DONE_S
            o_halt_left <= LOW;
            // the control on ID can trigger the next state
            if(i_Halt) begin
              o_if_id_flush_halt <= HIGH;
              state <= COUNTING_S;         
            end
          end
        COUNTING_S:
          begin
            // allow HALT to leave the pipeline, while leaving NOPs filling
            if(nop_cnt == CNT_TOP_VAL) begin
              state <= DONE_S;
            end else begin
              nop_cnt <= nop_cnt + 1;  
            end
          end
        DONE_S:
          begin
            // WARNING: next flag lasts 1 clk cycle
            o_halt_left <= HIGH;
            // reset what can be reset
            nop_cnt <= CNT_RST_VAL;
            state <= IDLE_S;
            o_if_id_flush_halt <= LOW;
          end  
      endcase
    end
  end
endmodule
