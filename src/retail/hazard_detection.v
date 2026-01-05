/*
* Hazard detection unit.
* Operates on the ID stage.
* Detects and handles structural and data hazards that can't be avoided,
*  and hence introducing 1 clock cycle stall (might be up to 2 if gets
*  triggered continually).
* Some example cases where applies:
*   - Structural hazard with: `SB x5, 40(x6); LW x7, 48(x8)`. Solo stall.
*   - Data hazard with x5: `LW x5, 0(x2); ADD x1, x5, x6`. Solo stall.
*   - Data hazard with x5: `ADD x5, x2, x3; BEQ x5, x4, label`. Solo stall.
*   - Data hazard with x5: `LW x5, 0(x2); BEQ x5, x4, label`. Two stalls.
* NOTE: The parameters are accessory to the code, do not overwrite them
*  on instantiation.
*/
module hazard_detection
  /* MODULE PARAMETERS */
  #(
    // number of bits for the rs1, rs2, and rd instruction fields
    parameter NB_FIELDS = 5,
    // number of bits of the funct3 instruction field
    parameter NB_FUNCT3 = 3
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // useful for both cases
    input wire [NB_FIELDS-1:0] i_rs1_if_id, i_rs2_if_id, i_rd_id_ex,
    input wire i_uses_rs1, i_uses_rs2,
    output reg o_pc_write, o_if_id_write, o_id_ex_bubble,
    // structural hazard related (SB, SH)
    input wire i_MemRead, i_MemWrite, i_MemWrite_id_ex,
    input wire [NB_FUNCT3-1:0] i_funct3_id_ex,
    // ALU related
    input wire i_MemRead_id_ex,
    // jumping (conditional or unconditional) related
    input wire [NB_FIELDS-1:0] i_rd_ex_mem,
    input wire i_RegWrite_id_ex, i_MemRead_ex_mem, i_jump
  );
  
  /* BODY */
  /* CONSTANTS */
  // structural hazard related (i_MemWrite_id_ex HIGH implies "store")
  localparam FUNCT3_SB = 3'b000;
  localparam FUNCT3_SH = 3'b001;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_RD = {NB_FIELDS{1'b0}};
  
  /* RTL */
  always @(*) begin
    /* 
    * There are 4 main scenarios that introduces a bubble, they are separated
    *  by the outter ORs (||):
    *   1. This is the only structural hazard (the other 3 are data hazards). It
    *    deals with the problem of the "roll-back: ... -> MEM -> MEM", instead
    *    of the usual "... -> MEM -> WB" that the instructions SB and SH needs.
    *    Any instruction that reads or write the data memory, and that follows
    *    any of those 2 instructions, triggers a bubble.
    *   2. ALU related situation is treated second. This solo case happens when
    *    there's a data hazard of the kind: `LW x5, 0(x2); ADD x1, x5, x6`.
    *   - jumping (BEQ, BNE, JALR (for rs1)) related situations are treated for
    *    the rest of the global condition, embracing the 2 last outter ORs (||):
    *     3. a solo stall: happens when there's a data hazard of the kind:
    *      `ADD x5, x2, x3; BEQ x5, x4, label`. This needs a solo stall, as the
    *      needed data has to be stable on register EX/MEM, to be forwarded to
    *      ID for jumping related calculations.
    *     4. a second stall: happens when there's a data hazard of the kind:
    *      `LW x5, 0(x2); BEQ x5, x4, label`. This causes a second consecutive
    *      stall, as the needed data has to be stable on register MEM/WB, to be
    *      forwarded to ID for jumping related calculations.
    */
    if(((i_MemWrite_id_ex) &&
      ((i_funct3_id_ex == FUNCT3_SB) || (i_funct3_id_ex == FUNCT3_SH)) &&
      (i_MemRead || i_MemWrite)) ||
      // scenario #2
      ((i_MemRead_id_ex) && (i_rd_id_ex != NULL_RD) &&
      ((i_uses_rs1 && (i_rd_id_ex == i_rs1_if_id)) ||
      (i_uses_rs2 && (i_rd_id_ex == i_rs2_if_id)))) ||
      // scenario #3
      ((i_jump) && (i_RegWrite_id_ex) && (i_rd_id_ex != NULL_RD) &&
      ((i_uses_rs1 && (i_rd_id_ex == i_rs1_if_id)) ||
      (i_uses_rs2 && (i_rd_id_ex == i_rs2_if_id)))) ||
      // scenario #4
      ((i_jump) && (i_MemRead_ex_mem) && (i_rd_ex_mem != NULL_RD) &&
      ((i_uses_rs1 && (i_rd_ex_mem == i_rs1_if_id)) ||
      (i_uses_rs2 && (i_rd_ex_mem == i_rs2_if_id)))))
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
