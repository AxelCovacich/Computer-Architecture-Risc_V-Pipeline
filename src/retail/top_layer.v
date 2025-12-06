/* 
* Top supermodule, which orchestrates the whole HW.
* Currently implemented: FIGURE 4.21 (v3.3.1).
* The name of the ports doesn't try to fit onto Verilog convention, but follow
*  the names given for them on the reference book, for ease.
* NOTE: Currently this module is prepared to handle these instructions: ADD,
*  SUB, AND, OR, LW, SW, BEQ. Shall be extended in the future.
*/
module top_layer
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // master clock signal for all modules
    input wire clk,
    // active by HIGH sync reset for all modules
    input wire i_rst
  );
  
  /* BODY */
  /* internal wires */
  // pc related
  wire [NB_WORD-1:0] w_pc_d, w_pc_q, w_adder_4_o, w_adder_b_o;
  // instruction
  wire [NB_WORD-1:0] w_instr;
  // control related
  wire w_Branch, w_MemRead, w_MemtoReg, w_MemWrite, w_ALUSrc, w_RegWrite;
  wire [1:0] w_ALUOp;
  // registers related
  wire [NB_WORD-1:0] w_reg_wd, w_reg_rd2;
  // imm_gen related
  wire [NB_WORD-1:0] w_imm;
  // alu related
  wire [3:0] w_ALU_operation;
  wire [NB_WORD-1:0] w_ALU_operand_1, w_ALU_operand_2, w_ALU_res;
  // the w_carry as an extreme free on purpose, for now
  wire w_zero, w_carry;
  // data memory related
  wire [NB_WORD-1:0] w_dm_rd;
  
  /* modules instantiation & wiring; from left to right looking at the fig. */
  PC pc (
    .clk(clk),
    .i_rst(i_rst),
    .i_d(w_pc_d),
    .o_q(w_pc_q)
  );
  
  PC_adder adder_4 (
    .i_pc(w_pc_q),
    .o_pc_next(w_adder_4_o)
  );
  
  instr_RAM instr_ram (
    .clk(clk),
    // WARNING: Hardwired for now
    .i_we(1'b0),
    // RAM addresses per word (64 entries)
    .i_instr_addr(w_pc_q[7:2]),
    // WARNING: Hardwired for now
    .i_instr({NB_WORD{1'b0}}),
    .o_instr(w_instr)
  );
  
  control control (
    .i_opcode(w_instr[6:0]),
    .o_ALUSrc(w_ALUSrc),
    .o_MemtoReg(w_MemtoReg),
    .o_RegWrite(w_RegWrite),
    .o_MemRead(w_MemRead),
    .o_MemWrite(w_MemWrite),
    .o_Branch(w_Branch),
    .o_ALUOp(w_ALUOp)
  );
  
  register_file registers (
    .clk(clk),
    .i_we(w_RegWrite),
    .i_waddr(w_instr[11:7]),
    .i_raddr1(w_instr[19:15]),
    .i_raddr2(w_instr[24:20]),
    .i_wdata(w_reg_wd),
    .o_rdata1(w_ALU_operand_1),
    .o_rdata2(w_reg_rd2)
  );
  
  imm_gen imm_gen (
    .i_instr(w_instr),
    .o_imm(w_imm)
  );
  
  ALU_control alu_control (
    .i_funct3(w_instr[14:12]),
    .i_funct7(w_instr[31:25]),
    .i_ALUOp(w_ALUOp),
    .o_ALU_operation(w_ALU_operation)
  );
  
  adder adder_b (
    .i_operand1(w_pc_q),
    .i_operand2(w_imm),
    .o_sum(w_adder_b_o)
  );
  
  // mux 0
  assign w_ALU_operand_2 = w_ALUSrc ? w_imm : w_reg_rd2;
  
  ALU_4_op alu (
    .i_data_a(w_ALU_operand_1),
    .i_data_b(w_ALU_operand_2),
    .i_opcode(w_ALU_operation),
    .o_result(w_ALU_res),
    .o_zero(w_zero),
    .o_carry(w_carry)
  );
  
  // mux 1
  assign w_pc_d = (w_Branch & w_zero) ? w_adder_b_o : w_adder_4_o;
  
  data_RAM data_ram (
    .clk(clk),
    .i_we(w_MemWrite),
    // RAM addresses per word (64 entries)
    .i_data_addr(w_ALU_res[7:2]),
    .i_data(w_reg_rd2),
    .o_data(w_dm_rd)
  );
  
  // mux 2
  assign w_reg_wd = w_MemtoReg ? w_dm_rd : w_ALU_res;
endmodule
