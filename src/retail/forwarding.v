/*
* Forwarding unit.
* Operates in the EX stage, but provides control signals for the ID stage too.
* Helps to avoid/reduce stalls due to data hazards.
* NOTE: The parameters are accessory to the code, do not overwrite them
*  on instantiation.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module forwarding
  /* MODULE PARAMETERS */
  #(
    // number of bits for the rs1, rs2, and rd instruction fields
    parameter NB_FIELDS = 5,
    // number of bits for the forwarding control signals
    parameter NB_FW = 2
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // useful for both parts
    input wire [NB_FIELDS-1:0] i_rd_ex_mem, i_rd_mem_wb,
    input wire i_RegWrite_ex_mem, i_RegWrite_mem_wb,
    // to-ID fw related (for branching matters)
    input wire [NB_FIELDS-1:0] i_rs1_if_id, i_rs2_if_id,
    output reg [NB_FW-1:0] o_fw_0, o_fw_1,
    // to-ALU (EX) fw related
    input wire [NB_FIELDS-1:0] i_rs1_id_ex, i_rs2_id_ex,
    output reg [NB_FW-1:0] o_fw_2, o_fw_3
  );
  
  /* BODY */
  /* CONSTANTS */
  // fw related muxes control possible values (works for both stages)
  localparam FW_NULL = 2'b00;
  localparam FW_EX_MEM = 2'b10;
  localparam FW_MEM_WB = 2'b01;
  // others
  localparam NULL_RD = {NB_FIELDS{1'b0}};
  
  /* RTL */
  // to-ID fw related (for branching matters)
  always @(*) begin
    // rs1 related; EX hazard
    if((i_RegWrite_ex_mem) && (i_rd_ex_mem != NULL_RD) &&
      (i_rd_ex_mem == i_rs1_if_id))
      begin
        o_fw_0 = FW_EX_MEM;  
      end
    // MEM hazard
    else if((i_RegWrite_mem_wb) && (i_rd_mem_wb != NULL_RD) &&
      (i_rd_mem_wb == i_rs1_if_id))
      begin
        o_fw_0 = FW_MEM_WB;
      end  
    // no hazard
    else
      o_fw_0 = FW_NULL;
    // rs2 related; EX hazard
    if((i_RegWrite_ex_mem) && (i_rd_ex_mem != NULL_RD) &&
      (i_rd_ex_mem == i_rs2_if_id))
      begin
        o_fw_1 = FW_EX_MEM;  
      end
    // MEM hazard
    else if((i_RegWrite_mem_wb) && (i_rd_mem_wb != NULL_RD) &&
      (i_rd_mem_wb == i_rs2_if_id))
      begin
        o_fw_1 = FW_MEM_WB;
      end
    // no hazard
    else
      o_fw_1 = FW_NULL;  
  end
  
  // to-ALU (EX) fw related
  always @(*) begin
    // rs1 related; EX hazard
    if((i_RegWrite_ex_mem) && (i_rd_ex_mem != NULL_RD) &&
      (i_rd_ex_mem == i_rs1_id_ex))
      begin
        o_fw_2 = FW_EX_MEM;  
      end
    // MEM hazard
    else if((i_RegWrite_mem_wb) && (i_rd_mem_wb != NULL_RD) &&
      (i_rd_mem_wb == i_rs1_id_ex))
      begin
        o_fw_2 = FW_MEM_WB;
      end  
    // no hazard
    else
      o_fw_2 = FW_NULL;
    // rs2 related; EX hazard
    if((i_RegWrite_ex_mem) && (i_rd_ex_mem != NULL_RD) &&
      (i_rd_ex_mem == i_rs2_id_ex))
      begin
        o_fw_3 = FW_EX_MEM;  
      end
    // MEM hazard
    else if((i_RegWrite_mem_wb) && (i_rd_mem_wb != NULL_RD) &&
      (i_rd_mem_wb == i_rs2_id_ex))
      begin
        o_fw_3 = FW_MEM_WB;
      end
    // no hazard
    else
      o_fw_3 = FW_NULL;
  end
endmodule
