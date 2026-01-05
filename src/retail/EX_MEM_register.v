/* 
* FF D based register, that shall be placed in between stages EX and MEM of the
*  RV32I pipeline.
* Persisted data:
*   - Control related signals:
*     - WB:
*       - RegWrite [1]
*       - MemtoReg [1]
*       - MemWrite [1]
*     - MEM:
*       - MemRead [1]
*   - ALU result [32]
*   - Read data 2 (wd_dm) [32]
*   - funct3 instruction field [3]
*   - rd instruction field [5]
* NOTE: The parameters are accessory to the code, do not overwrite them
*  on instantiation.
*/
module EX_MEM_register
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of the funct3 instruction field
    parameter NB_FUNCT3 = 3,
    // number of bits of the rd instruction field
    parameter NB_RD = 5
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    // system global write enable
    input wire i_we,
    // Control related signals for WB
    input wire i_RegWrite_d, i_MemtoReg_d, i_MemWrite_d,
    output reg o_RegWrite_q, o_MemtoReg_q, o_MemWrite_q,
    // Control related signals for MEM
    input wire i_MemRead_d,
    output reg o_MemRead_q,
    // ALU related output values
    input wire [NB_WORD-1:0] i_ALU_res_d,
    output reg [NB_WORD-1:0] o_ALU_res_q,
    // write data, data memory
    input wire [NB_WORD-1:0] i_wd_dm_d,
    output reg [NB_WORD-1:0] o_wd_dm_q,
    // funct3 instruction field
    input wire [NB_FUNCT3-1:0] i_funct3_d,
    output reg [NB_FUNCT3-1:0] o_funct3_q,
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
        o_MemRead_q <= LOW;
        o_MemWrite_q <= LOW;        
        o_ALU_res_q <= NULL_WORD;
        o_wd_dm_q <= NULL_WORD;
        o_funct3_q <= {NB_FUNCT3{1'b0}};
        o_rd_q <= {NB_RD{1'b0}};
      end  
    // act, only if the write is enabled  
    else if(i_we)
      begin
        o_RegWrite_q <= i_RegWrite_d;
        o_MemtoReg_q <= i_MemtoReg_d;
        o_MemRead_q <= i_MemRead_d;
        o_MemWrite_q <= i_MemWrite_d;
        o_ALU_res_q <= i_ALU_res_d;
        o_wd_dm_q <= i_wd_dm_d;
        o_funct3_q <= i_funct3_d;
        o_rd_q <= i_rd_d;
      end    
  end
endmodule
