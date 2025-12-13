/*
* Hazard detection unit.
* Operates on the ID stage.
* Detects and handles data hazards that can't be avoided, and hence introducing
*  1 clock cycle stall (might be up to 2 if gets triggered continually).
* Some example cases where applies:
*   - Data hazard with x5: `LW x5, 0(x2); ADD x1, x5, x6`. Solo stall.
*   - Data hazard with x5: `ADD x5, x2, x3; BEQ x5, x4, label`. Solo stall.
*   - Data hazard with x5: `LW x5, 0(x2); BEQ x5, x4, label`. Two stalls.
* NOTE: The parameter is accessory to the code, do not overwrite it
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
     // useful for both cases
     input wire [NB_FIELDS-1:0] i_rs1_if_id, i_rs2_if_id, i_rd_id_ex,
     output reg o_pc_write, o_if_id_write, o_id_ex_bubble,
     // ALU related
     input wire i_MemRead_id_ex,
     // branching related
     input wire [NB_FIELDS-1:0] i_rd_ex_mem,
     input wire i_Branch_id, i_RegWrite_id_ex, i_MemRead_ex_mem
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
    /* 
    * There are 3 main conditions that introduces a bubble, they are separated
    *  by the outter ORs (||):
    *   - ALU related situation is treated first. This solo case happens when
    *  there's a data hazard of the kind: `LW x5, 0(x2); ADD x1, x5, x6`.
    *   - branching related situation is treated for the rest of the global
    *  condition, embracing the 2 last outter ORs (||):
    *     - a solo stall: happens when there's a data hazard of the kind:
    *    `ADD x5, x2, x3; BEQ x5, x4, label`. This needs a solo stall, as the
    *    needed data has to be stable on register EX/MEM, to be forwarded to ID
    *    for branching related calculations.
    *     - a second stall: happens when there's a data hazard of the kind:
    *    `LW x5, 0(x2); BEQ x5, x4, label`. This causes a second consecutive
    *    stall, as the needed data has to be stable on register MEM/WB, to be
    *    forwarded to ID for branching related calculations.
    */
    if(((i_MemRead_id_ex) && (i_rd_id_ex != NULL_RD) &&
      ((i_rd_id_ex == i_rs1_if_id) || (i_rd_id_ex == i_rs2_if_id))) ||
      ((i_Branch_id) && (i_RegWrite_id_ex) && (i_rd_id_ex != NULL_RD) &&
      ((i_rd_id_ex == i_rs1_if_id) || (i_rd_id_ex == i_rs2_if_id))) ||
      ((i_Branch_id) && (i_MemRead_ex_mem) && (i_rd_ex_mem != NULL_RD) &&
      ((i_rd_ex_mem == i_rs1_if_id) || (i_rd_ex_mem == i_rs2_if_id))))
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
