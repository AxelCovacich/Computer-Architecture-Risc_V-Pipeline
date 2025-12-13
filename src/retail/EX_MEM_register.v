/* 
* FF D based register, that shall be placed in between stages EX and MEM of the
*  RV32I pipeline.
* Persisted data:
*   - Control related signals:
*     - WB:
*       - RegWrite [1]
*       - MemtoReg [1]
*     - MEM:
*       - Branch [1]
*       - MemRead [1]
*       - MemWrite [1]
*   - Branching adder [32]
*   - ALU related output values:
*     - zero [1]
*     - carry [1]
*     - result [32]
*   - Read data 2 [32]
*   - rd instruction field [5]
* NOTE: The parameters are accessory to the code, do not overwrite it
*  on instantiation.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module EX_MEM_register
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of the rd instruction field
    parameter NB_RD = 5
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    // Control related signals for WB
    input wire i_RegWrite_d, i_MemtoReg_d,
    output reg o_RegWrite_q, o_MemtoReg_q,
    // Control related signals for MEM
    input wire i_Branch_d, i_MemRead_d, i_MemWrite_d,
    output reg o_Branch_q, o_MemRead_q, o_MemWrite_q,
    // Branching adder
    input wire [NB_WORD-1:0] i_adder_b_d,
    output reg [NB_WORD-1:0] o_adder_b_q,
    // ALU related output values
    input wire i_zero_d, i_carry_d,
    output reg o_zero_q, o_carry_q,
    input wire [NB_WORD-1:0] i_ALU_res_d,
    output reg [NB_WORD-1:0] o_ALU_res_q,
    // Read data 2
    input wire [NB_WORD-1:0] i_read_data_2_d,
    output reg [NB_WORD-1:0] o_read_data_2_q,
    // rd instruction field
    input wire [NB_RD-1:0] i_rd_d,
    output reg [NB_RD-1:0] o_rd_q
  );
  
  /* BODY */
  /* CONSTANTS */
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_WORD = {NB_WORD{1'b0}};
  
  /* RTL */
  always @(posedge clk) begin
    if(i_rst)
      begin
        o_RegWrite_q <= LOW;
        o_MemtoReg_q <= LOW;
        o_Branch_q <= LOW;
        o_MemRead_q <= LOW;
        o_MemWrite_q <= LOW;        
        o_adder_b_q <= NULL_WORD;
        o_zero_q <= LOW;
        o_carry_q <= LOW;
        o_ALU_res_q <= NULL_WORD;
        o_read_data_2_q <= NULL_WORD;
        o_rd_q <= {NB_RD{1'b0}};
      end  
    else
      begin
        o_RegWrite_q <= i_RegWrite_d;
        o_MemtoReg_q <= i_MemtoReg_d;
        o_Branch_q <= i_Branch_d;
        o_MemRead_q <= i_MemRead_d;
        o_MemWrite_q <= i_MemWrite_d;
        o_adder_b_q <= i_adder_b_d;
        o_zero_q <= i_zero_d;
        o_carry_q <= i_carry_d;
        o_ALU_res_q <= i_ALU_res_d;
        o_read_data_2_q <= i_read_data_2_d;
        o_rd_q <= i_rd_d;
      end    
  end
endmodule
