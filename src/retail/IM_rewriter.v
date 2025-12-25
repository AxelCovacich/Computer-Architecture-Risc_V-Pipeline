/* 
* Commanded by the global_fsm, gathers bytes to form the instructions to
*  (re)write on the instruction memory (instr_ram).
* The "stop" is defined by finding the HALT instruction. It's the responsibility
*  of the ext app to ensure that a HALT instruction is sent as the program
*  terminator, even if that instruction is unreacheable given the code, i.e. it
*  remains looping forever somewhere else.
* At the end of the (re)writing process, the pc and halt modules get reset.
*/
module IM_rewriter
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
    // input data incoming
    input wire [NB_DATA-1:0] i_rx_data,
    // rdy-to-consume flag
    input wire i_rx_data_rdy,
    /* global_fsm related */
    // expected high when receiving newer instructions is required
    input wire i_rw_im_req,
    // alerts when the rewriting of the instr_ram was completed 
    output reg o_rw_im_done,
    /* pipeline related */
    // pc & halt resetter (ctrl); needed after the rewrite of the instr_ram
    output reg o_rst_rw_im,
    // shall contain the instr_ram address to rewrite
    output reg [NB_ADDR-1:0] o_im_addr_cnt,
    // data word to (re)write on certain instr_ram address
    output reg [NB_WORD-1:0] o_wd_im,
    // ctrl for mux that switches between pc and rw addresses
    output reg o_instr_load,
    // write enable for the instr_ram
    output reg o_we_im
  );
  
  /* BODY */
  /* CONSTANTS */
  // states of the FSM
  localparam IDLE_S = 3'b000;
  localparam LET_GO_BYTE_S = 3'b001;
  localparam CONSUME_BYTE_S = 3'b010;
  localparam WRITE_WORD_S = 3'b011;
  localparam WAIT_RX_IDLE_S = 3'b100;
  localparam DONE_S = 3'b101;
  // stop receiving instructions instruction (its opcode) & aux constants
  localparam HALT = 7'b0001011;
  localparam HALT_LSB = 0;
  localparam HALT_MSB = 6;
  // bytes among a word
  localparam BYTE_ZERO = 2'b00;
  localparam BYTE_ONE = 2'b01;
  localparam BYTE_TWO = 2'b10;
  localparam BYTE_THREE = 2'b11;
  // bit locations among a word
  localparam BYTE0_LSB = 0;
  localparam BYTE0_MSB = 7;
  localparam BYTE1_LSB = 8;
  localparam BYTE1_MSB = 15;
  localparam BYTE2_LSB = 16;
  localparam BYTE2_MSB = 23;
  localparam BYTE3_LSB = 24;
  localparam BYTE3_MSB = 31;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam IM_ADDR_CNT_RST_V = {NB_ADDR{1'b1}};
  localparam BYTE_CNT_RST_V = 2'b00;

  /* INTERNAL AUX REGISTERS */
  // FSM state
  reg [2:0] state;
  // counts the bytes that will form a word
  reg [1:0] byte_cnt;

  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      // reset all internal registers
      state <= IDLE_S;
      byte_cnt <= BYTE_CNT_RST_V; 
      // reset all output registers
      o_rw_im_done <= LOW;
      o_rst_rw_im <= LOW;
      o_im_addr_cnt <= IM_ADDR_CNT_RST_V;
      o_instr_load <= LOW;
      o_we_im <= LOW;
    end else begin
      case(state)
        IDLE_S: begin
          o_rw_im_done <= LOW;
          o_rst_rw_im <= LOW;
          if(i_rw_im_req) begin
            o_instr_load <= HIGH;
            state <= LET_GO_BYTE_S;
          end
        end
        LET_GO_BYTE_S: begin
          o_we_im <= LOW;
          // while on this state, this byte was already consumed, so let go
          if(!i_rx_data_rdy)
            state <= CONSUME_BYTE_S;
        end
        CONSUME_BYTE_S: begin
          if(i_rx_data_rdy) begin
            // consume byte
            case(byte_cnt)
              BYTE_ZERO: begin
                o_wd_im[BYTE0_MSB:BYTE0_LSB] <= i_rx_data;
                byte_cnt <= byte_cnt + 1;
                state <= LET_GO_BYTE_S;
              end
              BYTE_ONE: begin
                o_wd_im[BYTE1_MSB:BYTE1_LSB] <= i_rx_data;
                byte_cnt <= byte_cnt + 1;
                state <= LET_GO_BYTE_S;
              end
              BYTE_TWO: begin
                o_wd_im[BYTE2_MSB:BYTE2_LSB] <= i_rx_data;
                byte_cnt <= byte_cnt + 1;
                state <= LET_GO_BYTE_S;
              end
              BYTE_THREE: begin
                o_wd_im[BYTE3_MSB:BYTE3_LSB] <= i_rx_data;
                byte_cnt <= BYTE_CNT_RST_V;
                state <= WRITE_WORD_S;
              end
            endcase
          end
        end
        WRITE_WORD_S: begin
          // if has IM_ADDR_CNT_RST_V, overflows on purpose, so it gets 0
          o_im_addr_cnt <= o_im_addr_cnt + 1;  
          o_we_im <= HIGH;
          // move forward condition
          if(o_wd_im[HALT_MSB:HALT_LSB] == HALT) begin
            state <= WAIT_RX_IDLE_S;
          end else begin
            state <= LET_GO_BYTE_S;
          end
        end
        // wait, so it doesn't get confused by an inc cmd on the global_fsm
        WAIT_RX_IDLE_S: begin
          o_we_im <= LOW;
          if(!i_rx_data_rdy)
            state <= DONE_S;
        end
        DONE_S: begin
          o_rst_rw_im <= HIGH;
          o_instr_load <= LOW;
          o_im_addr_cnt <= IM_ADDR_CNT_RST_V;
          o_rw_im_done <= HIGH;  
          state <= IDLE_S;
        end
      endcase
    end
  end
endmodule
