/* 
* Top supermodule, which orchestrates the whole HW.
* Currently implemented: FIGURE 4.6 (v3.3.0).
*/
module top_layer
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // master clock signal for all modules
    input wire clk,
    // active by HIGH sync reset for all modules
    input wire i_rst,
    // instruction fetched
    output wire [NB_WORD-1:0] o_instr
  );
  
  /* BODY */
  /* internal wires */
  wire [NB_WORD-1:0] w_pc_d, w_pc_q;
  
  /* modules instantiation & wiring */
  PC pc (
    .clk(clk),
    .i_rst(i_rst),
    .i_d(w_pc_d),
    .o_q(w_pc_q)
  );
  
  PC_adder pc_adder (
    .i_pc(w_pc_q),
    .o_pc_next(w_pc_d)
  );
  
  instr_RAM instr_ram (
    .clk(clk),
    // WARNING: Hardwired for now
    .i_we(1'b0),
    // RAM addresses per word
    .i_instr_addr(w_pc_q[7:2]),
    // WARNING: Hardwired for now
    .i_instr({NB_WORD{1'b0}}),
    .o_instr(o_instr)
  );
endmodule
