/* 
* FF D based register, that shall be placed in between stages IF and ID of the
*  RV32I pipeline.
* Persisted data:
*   - PC [32]
*   - Instruction [32]
* NOTE: The parameter NB_WORD is accessory to the code, do not overwrite it
*  on instantiation.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module IF_ID_register
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // i_IF_ID_Write is a control signal, and acts as an enable
    input wire clk, i_rst, i_IF_ID_Write,
    // PC
    input wire [NB_WORD-1:0] i_pc_d,
    output reg [NB_WORD-1:0] o_pc_q,
    // Instruction
    input wire [NB_WORD-1:0] i_instr_d,
    output reg [NB_WORD-1:0] o_instr_q
  );
  
  /* BODY */
  /* RTL */
  always @(posedge clk) begin
    if(i_rst)
      begin
        o_pc_q <= {NB_WORD{1'b0}};
        o_instr_q <= {NB_WORD{1'b0}}; 
      end  
    else if(i_IF_ID_Write)
      begin
        o_pc_q <= i_pc_d;
        o_instr_q <= i_instr_d;
      end    
  end
endmodule
