/*
* Hazard detection unit.
* Operates on the ID stage.
* Detects and handles data hazards that can't be avoided, and hence introducing
*  1 clock cycle stall.
* NOTE: The parameters are accessory to the code, do not overwrite it
*  on instantiation.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module hazard_detection
  /* MODULE PARAMETERS */
  #(
    // number of bits for the rs1, rs2, and rd instruction fields
    parameter NB_FIELDS = 5
  )
  /* MODULE I/O PORT DECLARATION */
  (
     input wire i_MemRead_id_ex,
     input wire [NB_FIELDS-1:0] i_rs1_if_id, i_rs2_if_id, i_rd_id_ex,
     output reg o_pc_write, o_if_id_write, o_id_ex_bubble
  );
  
  /* BODY */
  /* CONSTANTS */
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_RD = {NB_FIELDS{1'b0}};
  
  /* RTL */
  always @(*) begin
    if((i_MemRead_id_ex == HIGH) && (i_rd_id_ex != NULL_RD) &&
      ((i_rd_id_ex == i_rs1_if_id) || (i_rd_id_ex == i_rs2_if_id)))
      // introduce bubble
      begin
        o_pc_write = LOW;
        o_if_id_write = LOW;
        // signaling HIGH to the mux means "zero out the whole control signals"
        o_id_ex_bubble = HIGH;
      end
    else
      // normal operation
      begin
        o_pc_write = HIGH;
        o_if_id_write = HIGH;
        // signaling LOW to the mux means "let the Control output pass"
        o_id_ex_bubble = LOW;
      end  
  end
endmodule
