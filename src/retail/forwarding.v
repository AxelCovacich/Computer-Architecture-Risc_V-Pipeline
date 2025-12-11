/*
* Forwarding unit.
* Operates in the EX stage.
* Helps to avoid stalls due to data hazards.
* NOTE: The parameters are accessory to the code, do not overwrite it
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
    input wire [NB_FIELDS-1:0] i_rs1_id_ex, i_rs2_id_ex, i_rd_ex_mem, i_rd_mem_wb,
    input wire i_RegWrite_ex_mem, i_RegWrite_mem_wb,
    output reg [NB_FW-1:0] o_fw_1, o_fw_2 
  );
  
  /* BODY */
  /* CONSTANTS */
  // fw muxes control possible values (controls the src of the ALU operands)
  localparam FW_ID_EX = 2'b00;
  localparam FW_EX_MEM = 2'b10;
  localparam FW_MEM_WB = 2'b01;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_RD = {NB_FIELDS{1'b0}};
  
  /* RTL */
  always @(*) begin
    // rs1 related; EX hazard
    if((i_RegWrite_ex_mem == HIGH) && (i_rd_ex_mem != NULL_RD) &&
      (i_rd_ex_mem == i_rs1_id_ex))
      begin
        o_fw_1 = FW_EX_MEM;  
      end
    // MEM hazard
    else if((i_RegWrite_mem_wb == HIGH) && (i_rd_mem_wb != NULL_RD) &&
      (i_rd_mem_wb == i_rs1_id_ex))
      begin
        o_fw_1 = FW_MEM_WB;
      end  
    // no hazard
    else
      o_fw_1 = FW_ID_EX;
    // rs2 related; EX hazard
    if((i_RegWrite_ex_mem == HIGH) && (i_rd_ex_mem != NULL_RD) &&
      (i_rd_ex_mem == i_rs2_id_ex))
      begin
        o_fw_2 = FW_EX_MEM;  
      end
    // MEM hazard
    else if((i_RegWrite_mem_wb == HIGH) && (i_rd_mem_wb != NULL_RD) &&
      (i_rd_mem_wb == i_rs2_id_ex))
      begin
        o_fw_2 = FW_MEM_WB;
      end
    // no hazard
    else
      o_fw_2 = FW_ID_EX;    
  end
endmodule
