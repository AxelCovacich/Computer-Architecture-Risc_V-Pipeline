/* 
* Interface between uart_rx and the pipeline. It also communicates with the
*  debug, and im_rewriter modules.
* It's meant to be the orchestrator of the system.
* 3 commands are understood: STEP_CMD, RUN_CMD, and RW_IM_CMD.
* Given default configuration of the UART-related modules, a new command can
*  arrive every 6240 clk cycles. Checks on cmd received must happen at much
*  every 6240 clk cycles, otherwise, a command could get lost, and that might
*  be on purpose. The module isn't supposed to receive commands while for
*  example, sending debugging data through uart_tx.
* NOTE: The external app takes responsibility in not allowing to send cmds
*  while receiving debugging data, to be more precise: when a cmd might
*  get lost.
* NOTE: There's awareness in which the PC is left one clk ahead when RUN_CMD
*  gets commited and the HALT instruction leaves the pipeline, versus when a
*  STEP_CMD by STEP_CMD makes the HALT instruction leave the pipeline. This
*  is harmless.
*/
module global_FSM
  /* MODULE PARAMETERS */
  #(
    // number of bits of data received per rx
    parameter NB_DATA = 8,
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of instr_ram address to operate with by default
    parameter NB_ADDR = 6
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    /* uart_rx related */
    // incoming input data
    input wire [NB_DATA-1:0] i_rx_data,
    // data-ready-to-consume flag
    input wire i_rx_data_rdy,
    /* pipeline related */
    // stays high when a HALT instruction leaves the pipeline
    input wire i_halt_left,
    // global write enable
    output reg o_we,
    /* im_rewriter related */
    // goes high when receiving newer instructions is required
    output reg o_rw_im_req,
    // alerts when the rewriting of the instr_ram was completed 
    input wire i_rw_im_done,
    /* debug related */
    // goes high when sending debug data is required
    output reg o_dbg_req,
    // alerts when the debugging data was already sent
    input wire i_dbg_done
  );
  
  /* BODY */
  /* CONSTANTS */
  // cmd codes (received through uart_rx)
  localparam STEP_CMD = 8'b10100101;
  localparam RUN_CMD = 8'b01011010;
  localparam RW_IM_CMD = 8'b00111100;
  // states of the FSM
  localparam IDLE_S = 3'b000;
  localparam STEP_S = 3'b001;
  localparam RUN_S = 3'b010;
  localparam DEBUG_S = 3'b011;
  localparam RW_IM_S = 3'b100;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;

  /* INTERNAL AUX REGISTERS */
  // FSM state
  reg [2:0] state;
  // doesn't matter what state you are in, a dbg ran must have happened
  reg dbg_ran;
  // true if the pc got a rst (if this module got a rst, then the pc too)
  reg pristine;

  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      // reset all internal registers
      state <= IDLE_S;
      dbg_ran <= LOW;
      pristine <= HIGH;
      // reset all output registers
      o_we <= LOW;
      o_rw_im_req <= LOW; 
      o_dbg_req <= LOW;
    end else begin
      case(state)
        IDLE_S: begin
          // if debug data was never sent, require it
          if(!dbg_ran) begin
            o_dbg_req <= HIGH;
            state <= DEBUG_S;
          // otherwise check a possible inc cmd
          end else if(i_rx_data_rdy) begin
            case(i_rx_data)
              STEP_CMD: begin
                if(!i_halt_left) begin
                  state <= STEP_S;
                  o_we <= HIGH;
                end
              end
              RUN_CMD: begin
                if(!i_halt_left) begin
                  state <= RUN_S;
                  o_we <= HIGH;
                end
              end
              RW_IM_CMD: begin
                if(pristine || i_halt_left) begin
                  o_rw_im_req <= HIGH;
                  state <= RW_IM_S;
                end
              end
            endcase
          end
        end
        STEP_S: begin
          pristine <= LOW;
          // one clk of advance is enough
          o_we <= LOW;
          // trigger the debug burst
          o_dbg_req <= HIGH;
          state <= DEBUG_S;
        end
        RUN_S: begin
          pristine <= LOW;
          if(i_halt_left) begin
            // program execution done, pipeline cleaned
            o_we <= LOW;
            // trigger the debug burst
            o_dbg_req <= HIGH;
            state <= DEBUG_S;
          end
        end
        DEBUG_S: begin
          // next flag shall have been detected by the debug module
          o_dbg_req <= LOW;
          if(i_dbg_done) begin
            dbg_ran <= HIGH;
            state <= IDLE_S;
          end
        end
        RW_IM_S: begin
          // next flag shall have been detected by the im_rewriter module
          o_rw_im_req <= LOW;
          if(i_rw_im_done) begin
            // as the pc was reset, and the pipeline is clean, we consider ...
            pristine <= HIGH;
            state <= IDLE_S;
          end          
        end
      endcase
    end
  end
endmodule
