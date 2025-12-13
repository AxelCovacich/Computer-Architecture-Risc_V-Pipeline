/* 
* FF D based register, that shall be placed in between stages ID and EX of the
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
*     - EX:
*       - ALUSrc [1]
*       - ALUOp [2]
*   - PC [32]
*   - Read data 1 [32]
*   - Read data 2 [32]
*   - Imm Gen [32]
*   - funct3 instruction field [3]
*   - bit index #5 of funct7 instruction field [1]
*   - rs1 instruction field [5]
*   - rs2 instruction field [5]
*   - rd instruction field [5]
* NOTE: The parameters are accessory to the code, do not overwrite it
*  on instantiation.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module ID_EX_register
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of the ALUOp signal
    parameter NB_ALUOP = 2,
    // number of bits of the funct3 instruction field
    parameter NB_FUNCT3 = 3,
    // number of bits for the rs1, rs2, and rd instruction fields
    parameter NB_FIELDS = 5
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
    // Control related signals for EX
    input wire i_ALUSrc_d,
    output reg o_ALUSrc_q,
    input wire [NB_ALUOP-1:0] i_ALUOp_d,
    output reg [NB_ALUOP-1:0] o_ALUOp_q,  
    // PC
    input wire [NB_WORD-1:0] i_pc_d,
    output reg [NB_WORD-1:0] o_pc_q,
    // Read data 1
    input wire [NB_WORD-1:0] i_read_data_1_d,
    output reg [NB_WORD-1:0] o_read_data_1_q,
    // Read data 2
    input wire [NB_WORD-1:0] i_read_data_2_d,
    output reg [NB_WORD-1:0] o_read_data_2_q,
    // Imm Gen
    input wire [NB_WORD-1:0] i_imm_d,
    output reg [NB_WORD-1:0] o_imm_q,
    // funct3 instruction field
    input wire [NB_FUNCT3-1:0] i_funct3_d,
    output reg [NB_FUNCT3-1:0] o_funct3_q,
    // bit index #5 of funct7 instruction field
    input wire i_funct7_5_d,
    output reg o_funct7_5_q,
    // rs1 instruction field
    input wire [NB_FIELDS-1:0] i_rs1_d,
    output reg [NB_FIELDS-1:0] o_rs1_q,
    // rs2 instruction field
    input wire [NB_FIELDS-1:0] i_rs2_d,
    output reg [NB_FIELDS-1:0] o_rs2_q,
    // rd instruction field
    input wire [NB_FIELDS-1:0] i_rd_d,
    output reg [NB_FIELDS-1:0] o_rd_q
  );
  
  /* BODY */
  /* CONSTANTS */
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_ALUOP = {NB_ALUOP{1'b0}};
  localparam NULL_FUNCT3 = {NB_FUNCT3{1'b0}};
  localparam NULL_FIELD = {NB_FIELDS{1'b0}}; 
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
        o_ALUSrc_q <= LOW;
        o_ALUOp_q <= NULL_ALUOP;
        o_pc_q <= NULL_WORD;
        o_read_data_1_q <= NULL_WORD;
        o_read_data_2_q <= NULL_WORD;
        o_imm_q <= NULL_WORD;
        o_funct3_q <= NULL_FUNCT3;
        o_funct7_5_q <= LOW;
        o_rs1_q <= NULL_FIELD;
        o_rs2_q <= NULL_FIELD;
        o_rd_q <= NULL_FIELD;
      end  
    else
      begin
        o_RegWrite_q <= i_RegWrite_d;
        o_MemtoReg_q <= i_MemtoReg_d;
        o_Branch_q <= i_Branch_d;
        o_MemRead_q <= i_MemRead_d;
        o_MemWrite_q <= i_MemWrite_d;
        o_ALUSrc_q <= i_ALUSrc_d;
        o_ALUOp_q <= i_ALUOp_d;
        o_pc_q <= i_pc_d;
        o_read_data_1_q <= i_read_data_1_d;
        o_read_data_2_q <= i_read_data_2_d;
        o_imm_q <= i_imm_d;
        o_funct3_q <= i_funct3_d;
        o_funct7_5_q <= i_funct7_5_d;
        o_rs1_q <= i_rs1_d;
        o_rs2_q <= i_rs2_d;
        o_rd_q <= i_rd_d;
      end    
  end
endmodule
