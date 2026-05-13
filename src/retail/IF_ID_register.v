/* 
* FF D based register, that shall be placed in between stages IF and ID of the
*  RV32I pipeline.
* Persisted data:
*   - PC [32]
*   - Instruction [32]
* NOTE: The parameter NB_WORD is accessory to the code, do not overwrite it
*  on instantiation.
*/
module IF_ID_register
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    // system global write enable
    input wire i_we,
    // ctrl signal managed by hazard_detection; acts as a write enable
    input wire i_IF_ID_Write,
    // flushing control signal
    input wire i_IF_Flush,
    // PC
    input wire [NB_WORD-1:0] i_pc_d,
    output reg [NB_WORD-1:0] o_pc_q,
    // instruction
    input wire [NB_WORD-1:0] i_instr_d,
    output reg [NB_WORD-1:0] o_instr_q
  );
  
  /* CONSTANTS */
  // NOP instruction machine code
  localparam NOP = 32'h0000002b;
  // others
  localparam NULL_WORD = {NB_WORD{1'b0}};
  
  /* BODY */
  /* RTL */
  always @(posedge clk) begin
    // sync reset
    if(i_rst)
      begin
        o_pc_q <= NULL_WORD;
        o_instr_q <= NULL_WORD; 
      end
    // high priority write enable
    else if(i_we) begin
      // mid priority write enable
      if(i_IF_ID_Write)
        begin
          if(i_IF_Flush)
						// not a stall, but could be flush
            begin
              o_pc_q <= i_pc_d;
              o_instr_q <= NOP;
            end
          else 
						// normal operation
            begin         
              o_pc_q <= i_pc_d;
              o_instr_q <= i_instr_d;
            end
        end
        // if !i_IF_ID_Write: stall condition; hold values
    end
  end
endmodule
