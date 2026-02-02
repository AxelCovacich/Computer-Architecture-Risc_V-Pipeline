/* 
* Top supermodule, which orchestrates the whole HW.
* Currently implemented: v3.12.
* Not all the names of the ports try to fit onto Verilog convention, but follow
*  the names given for them on the reference book, for ease.
*   - Data hazard with x5: `LW x5, 0(x2); BEQ x5, x4, label`. Two stalls.
* NOTE: The parameters are accessory to the code, do not overwrite them
*  on possible instantiation.
*/
module top_layer
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of the persisted control signals, bundled
    parameter NB_PERSISTED_CTRL_SIGNALS = 8,
    // number of bits of the address inputs on registers
    parameter NB_REG_ADDR = 5,
    // number of bits of the ALU control signals ALUOp and ALUSrc
    parameter NB_ALU_CS = 2,
    // number of bits of the PCSrc control signal
    parameter NB_PCSRC = 2,
    // number of bits of the rs1, rs2, and rd instruction fields
    parameter NB_FIELDS = 5,
    // number of bits of the funct3 instruction field
    parameter NB_FUNCT3 = 3,
    // number of bits of the ALU operation code
    parameter NB_ALU_OPCODE = 4,
    // number of bits of the forwarding control signals on muxes
    parameter NB_FW = 2,
    // number of bits of the address inputs on RAM 
    parameter NB_RAM_ADDR = 6,
    // number of bits of data received per rx, and sent per tx
    parameter NB_DATA = 8,
    // number of bits of the debug module general counter
    parameter NB_D_CNT = 9,
    // number of bits of a halfword to operate with by default
    parameter NB_HW = 16
  )
  /* MODULE I/O PORT DECLARATION */
  (
    // master clock signal for all modules
    input wire clk,
    // active by HIGH sync reset for all modules
    input wire i_rst,
    // data rx, from the external-to-the-board world
    input wire i_rx,
    // data tx, to the external-from-the-board world
    output wire o_tx
  );
  
  /* BODY */
  /* CONSTANTS */
  /* fw related muxes control possible values (works for stages ID and EX) */
  localparam FW_NULL = 2'b00;
  localparam FW_EX_MEM = 2'b10;
  localparam FW_MEM_WB = 2'b01;
  /* PCSrc possible values */
  localparam PCSRC_NORMAL = 2'b00;
  // relative to PC "current value" (BEQ, BNE, and JAL)
  localparam PCSRC_RELATIVE = 2'b10;
  // from the unconditional jump JALR
  localparam PCSRC_UJUMP = 2'b11;
  /* ALUSrc control signal possible values */
  localparam ALUSRC_REG = 2'b00;
  localparam ALUSRC_IMM = 2'b01;
  localparam ALUSRC_PC = 2'b10;
  /* others */
  localparam NULL_CTRL = {NB_PERSISTED_CTRL_SIGNALS{1'b0}};
  
  /* internal wires */
  // system as a whole related
  wire w_we;
  /* IF related */
  // pc related
  reg [NB_WORD-1:0] r_pc_d;
  wire [NB_WORD-1:0] w_pc_q, w_adder_4_o, w_adder_r_o;
  wire w_pc_rst;
  // instr_ram related
  wire w_we_im, w_instr_load;
  wire [NB_RAM_ADDR-1:0] w_im_addr_cnt, w_im_addr;
  wire [NB_WORD-1:0] w_wd_im, w_instr;
  /* ID related */
  wire [NB_WORD-1:0] w_pc_if_id, w_instr_if_id;
  wire w_Flush;
  // hazard_detection related
  wire w_PCWrite, w_if_id_write, w_id_ex_bubble;
  // halt related
  wire w_halt_rst, w_if_id_flush_halt, w_halt_left;
  // control related
  wire w_MemRead, w_MemtoReg, w_MemWrite, w_RegWrite, w_Halt, w_MemRead_id,
    w_MemtoReg_id, w_MemWrite_id, w_RegWrite_id, w_uses_rs1, w_uses_rs2, w_jump;
  wire [NB_ALU_CS-1:0] w_ALUSrc, w_ALUSrc_id, w_ALUOp, w_ALUOp_id;
  wire [NB_PCSRC-1:0] w_PCSrc;
  wire [NB_PERSISTED_CTRL_SIGNALS-1:0] w_mux1_i, w_mux1_o;
  // registers related
  wire [NB_WORD-1:0] w_reg_wd, w_rdata_1, w_rdata_2, w_rdata_d;
  wire w_we_r;
  // branching related
  wire w_take_branch;
  reg [NB_WORD-1:0] r_mux2_o, r_mux3_o;
  // jumping related
  wire [NB_WORD-1:0] w_adder_j_o_aux, w_adder_j_o;
  // imm_gen related
  wire [NB_WORD-1:0] w_imm;
  /* EX related */
  wire [NB_WORD-1:0] w_pc_id_ex;
  wire w_MemRead_id_ex, w_MemtoReg_id_ex, w_MemWrite_id_ex,
    w_RegWrite_id_ex, w_funct7_5_id_ex;
  wire [NB_ALU_CS-1:0] w_ALUOp_id_ex, w_ALUSrc_id_ex;
  wire [NB_WORD-1:0] w_rdata_1_id_ex, w_rdata_2_id_ex, w_imm_id_ex;
  wire [NB_FUNCT3-1:0] w_funct3_id_ex;
  wire [NB_FIELDS-1:0] w_rs1_id_ex, w_rs2_id_ex, w_rd_id_ex;
  // alu related
  wire [NB_ALU_OPCODE-1:0] w_ALU_operation;
  reg [NB_WORD-1:0] r_mux4_o, r_wd_dm, r_ALU_operand_2;
  wire [NB_WORD-1:0] w_ALU_operand_1, w_ARes;
  // forwarding related
  wire [NB_FW-1:0] w_fw_0, w_fw_1, w_fw_2, w_fw_3;
  /* MEM related */
  wire w_MemRead_ex_mem, w_MemtoReg_ex_mem, w_MemWrite_ex_mem,
    w_RegWrite_ex_mem;
  wire [NB_FUNCT3-1:0] w_funct3_ex_mem;
  wire [NB_WORD-1:0] w_ARes_ex_mem, w_wd_dm_ex_mem;
  wire [NB_FIELDS-1:0] w_rd_ex_mem;
  // data_ram related
  wire w_we_dm;
  wire [NB_WORD-1:0] w_dm_rd, w_dm_debug_rd;
  wire [NB_RAM_ADDR-1:0] w_mux12_o;
  wire [NB_WORD-1:0] w_mux11_o;
  /* WB related */
  wire w_MemtoReg_mem_wb, w_RegWrite_mem_wb, w_MemWrite_mem_wb;
  wire [NB_HW-1:0] w_wd_dm_lh_mem_wb;
  wire [NB_FUNCT3-1:0] w_funct3_mem_wb;
  wire [NB_FIELDS-1:0] w_rd_mem_wb;
  wire [NB_WORD-1:0] w_dm_rd_mem_wb, w_ARes_mem_wb;
  // mux 7
  wire [NB_WORD-1:0] w_mux7_o;
  // ldst_aligner related
  wire w_loop_back_store;
  wire [NB_WORD-1:0] w_reg_wd;
  /* not part of the pipeline related */
  // global_fsm related
  wire w_rw_im_req, w_rw_im_done, w_dbg_req, w_dbg_done;
  // im_rewriter related
  wire w_rst_rw_im;
  // debug related
  wire [NB_D_CNT-1:0] w_d_cnt;
  // uart related
  wire w_rx_data_rdy, w_tx_start, w_tx_done, w_brg_tick;
  wire [NB_DATA-1:0] w_rx_data, w_tx_data;
  
  /* modules instantiation & wiring; L-to-R and U-to-B looking at the fig. */
  /* INNATE TO THE PIPELINE MODULES AND LOGIC */
  // mux 0
  always @(*) begin
    case(w_PCSrc)
      PCSRC_NORMAL:
        r_pc_d = w_adder_4_o;
      PCSRC_RELATIVE:
        r_pc_d = w_adder_r_o;
      PCSRC_UJUMP:
        r_pc_d = w_adder_j_o;
      // currently, shall never reach next state
      default:
        r_pc_d = w_adder_4_o;
    endcase
  end
  
  // pc reset logic
  assign w_pc_rst = w_rst_rw_im | i_rst;
  
  PC pc (
    .clk(clk),
    .i_rst(w_pc_rst),
    .i_we(w_we),
    .i_PCWrite(w_PCWrite),
    .i_d(r_pc_d),
    .o_q(w_pc_q)
  );
  
  PC_adder adder_4 (
    .i_pc(w_pc_q),
    .o_pc_next(w_adder_4_o)
  );
  
  // mux 8
  assign w_im_addr = w_instr_load ? w_im_addr_cnt : w_pc_q[7:2];
  
  instr_RAM instr_ram (
    .clk(clk),
    // WARNING: Hardwired for now
    .i_we(w_we_im),
    // RAM addresses per word (64 entries)
    .i_instr_addr(w_im_addr),
    // WARNING: Hardwired for now
    .i_instr(w_wd_im),
    .o_instr(w_instr)
  );
  
  // flushing (NOP introduction) logic
  assign w_Flush = w_if_id_flush_halt | w_PCSrc[1];
  
  IF_ID_register if_id_register (
    .clk(clk),
    .i_rst(i_rst),
    .i_we(w_we),
    .i_IF_ID_Write(w_if_id_write),
    .i_IF_Flush(w_Flush),
    .i_pc_d(w_pc_q),
    .o_pc_q(w_pc_if_id),
    .i_instr_d(w_instr),
    .o_instr_q(w_instr_if_id)
  );
  
  hazard_detection hazard_detection (
    .i_rs1_if_id(w_instr_if_id[19:15]),
    .i_rs2_if_id(w_instr_if_id[24:20]),
    .i_rd_id_ex(w_rd_id_ex),
    .i_uses_rs1(w_uses_rs1),
    .i_uses_rs2(w_uses_rs2),
    .o_pc_write(w_PCWrite),
    .o_if_id_write(w_if_id_write),
    .o_id_ex_bubble(w_id_ex_bubble),
    .i_MemRead_id_ex(w_MemRead_id_ex),
    .i_rd_ex_mem(w_rd_ex_mem),
    .i_RegWrite_id_ex(w_RegWrite_id_ex),
    .i_MemRead_ex_mem(w_MemRead_ex_mem),
    .i_MemRead(w_MemRead),
    .i_MemWrite(w_MemWrite),
    .i_MemWrite_id_ex(w_MemWrite_id_ex),
    .i_funct3_id_ex(w_funct3_id_ex),
    .i_jump(w_jump)
  );
  
  // halt reset logic
  assign w_halt_rst = w_rst_rw_im | i_rst;
  
  halt halt (
    .clk(clk),
    .i_rst(w_halt_rst),
    .i_Halt(w_Halt),
    .o_if_id_flush_halt(w_if_id_flush_halt),
    .o_halt_left(w_halt_left)
  );
  
  control control (
    .i_opcode(w_instr_if_id[6:0]),
    .i_take_branch(w_take_branch),
    .o_MemtoReg(w_MemtoReg),
    .o_RegWrite(w_RegWrite),
    .o_MemRead(w_MemRead),
    .o_MemWrite(w_MemWrite),
    .o_Halt(w_Halt),
    .o_uses_rs1(w_uses_rs1),
    .o_uses_rs2(w_uses_rs2),
    .o_PCSrc(w_PCSrc),
    .o_ALUSrc(w_ALUSrc),
    .o_ALUOp(w_ALUOp),
    .o_jump(w_jump)
  );
  
  // mux 1; pack
  assign w_mux1_i = {w_MemRead, w_MemtoReg, w_ALUOp, w_MemWrite, w_ALUSrc,
    w_RegWrite};
  // apply mux logic
  assign w_mux1_o = w_id_ex_bubble ? NULL_CTRL : w_mux1_i;
  // unpack for id_ex_register
  assign {w_MemRead_id, w_MemtoReg_id, w_ALUOp_id, w_MemWrite_id, w_ALUSrc_id,
    w_RegWrite_id} = w_mux1_o;
  
  // write enable logic on registers
  assign w_we_r = w_we & w_RegWrite_mem_wb;
  
  register_file registers (
    .clk(clk),
    .i_we(w_we_r),
    .i_waddr(w_rd_mem_wb),
    .i_raddr1(w_instr_if_id[19:15]),
    .i_raddr2(w_instr_if_id[24:20]),
    .i_wdata(w_reg_wd),
    .o_rdata1(w_rdata_1),
    .o_rdata2(w_rdata_2),
    .i_raddrd(w_d_cnt[6:2]),
    .o_rdatad(w_rdata_d)
  );
  
  // mux 2
  always @(*) begin
    case(w_fw_0)
      FW_NULL:
        r_mux2_o = w_rdata_1;
      FW_MEM_WB:
        r_mux2_o = w_reg_wd;
      FW_EX_MEM:
        r_mux2_o = w_ARes_ex_mem;
      // currently, shall never reach next state
      default:
        r_mux2_o = w_rdata_1;
    endcase
  end
  
  // mux 3
  always @(*) begin
    case(w_fw_1)
      FW_NULL:
        r_mux3_o = w_rdata_2;
      FW_MEM_WB:
        r_mux3_o = w_reg_wd;
      FW_EX_MEM:
        r_mux3_o = w_ARes_ex_mem;
      // currently, shall never reach next state
      default:
        r_mux3_o = w_rdata_2;
    endcase
  end
  
  // branching logic
  assign w_take_branch = w_instr_if_id[12] ?
    |(r_mux2_o ^ r_mux3_o) : ~(|(r_mux2_o ^ r_mux3_o));
  
  adder adder_r (
    .i_operand1(w_pc_if_id),
    .i_operand2(w_imm),
    .o_sum(w_adder_r_o)
  );
  
  // jumping logic
  adder adder_j (
    .i_operand1(r_mux2_o),
    .i_operand2(w_imm),
    .o_sum(w_adder_j_o_aux)
  );
  
  // to commit to RV32 standards, addressing is per halfword guaranteed
  assign w_adder_j_o = w_adder_j_o_aux & 32'hFFFFFFFE; 
  
  imm_gen imm_gen (
    .i_instr(w_instr_if_id),
    .o_imm(w_imm)
  );
  
  ID_EX_register id_ex_register (
    .clk(clk),
    .i_rst(i_rst),
    .i_we(w_we),
    .i_RegWrite_d(w_RegWrite_id),
    .i_MemtoReg_d(w_MemtoReg_id),
    .o_RegWrite_q(w_RegWrite_id_ex),
    .o_MemtoReg_q(w_MemtoReg_id_ex),
    .i_MemRead_d(w_MemRead_id),
    .i_MemWrite_d(w_MemWrite_id),
    .o_MemRead_q(w_MemRead_id_ex),
    .o_MemWrite_q(w_MemWrite_id_ex),
    .i_ALUSrc_d(w_ALUSrc_id),
    .o_ALUSrc_q(w_ALUSrc_id_ex),
    .i_ALUOp_d(w_ALUOp_id),
    .o_ALUOp_q(w_ALUOp_id_ex),
    .i_pc_d(w_pc_if_id),
    .o_pc_q(w_pc_id_ex),
    .i_read_data_1_d(w_rdata_1),
    .o_read_data_1_q(w_rdata_1_id_ex),
    .i_read_data_2_d(w_rdata_2),
    .o_read_data_2_q(w_rdata_2_id_ex),
    .i_imm_d(w_imm),
    .o_imm_q(w_imm_id_ex),
    .i_funct3_d(w_instr_if_id[14:12]),
    .o_funct3_q(w_funct3_id_ex),
    .i_funct7_5_d(w_instr_if_id[30]),
    .o_funct7_5_q(w_funct7_5_id_ex),
    .i_rs1_d(w_instr_if_id[19:15]),
    .o_rs1_q(w_rs1_id_ex),
    .i_rs2_d(w_instr_if_id[24:20]),
    .o_rs2_q(w_rs2_id_ex),
    .i_rd_d(w_instr_if_id[11:7]),
    .o_rd_q(w_rd_id_ex)
  );
  
  // mux 4
  always @(*) begin
    case(w_fw_2)
      FW_NULL:
        r_mux4_o = w_rdata_1_id_ex;
      FW_MEM_WB:
        r_mux4_o = w_reg_wd;
      FW_EX_MEM:
        r_mux4_o = w_ARes_ex_mem;
      // currently, shall never reach next state
      default:
        r_mux4_o = w_rdata_1_id_ex;
    endcase
  end
  
  // mux 10
  assign w_ALU_operand_1 = w_ALUSrc_id_ex[1] ? w_pc_id_ex : r_mux4_o; 
  
  // mux 5
  always @(*) begin
    case(w_fw_3)
      FW_NULL:
        r_wd_dm = w_rdata_2_id_ex;
      FW_MEM_WB:
        r_wd_dm = w_reg_wd;
      FW_EX_MEM:
        r_wd_dm = w_ARes_ex_mem;
      // currently, shall never reach next state
      default:
        r_wd_dm = w_rdata_2_id_ex;
    endcase
  end
  
  // mux 6
  always @(*) begin
    case(w_ALUSrc_id_ex)
      ALUSRC_REG:
        r_ALU_operand_2 = r_wd_dm;
      ALUSRC_IMM:
        r_ALU_operand_2 = w_imm_id_ex;
      ALUSRC_PC:
        // for next instr addr calculus
        r_ALU_operand_2 = 32'd4;
      // currently, shall never reach next state
      default:
        r_ALU_operand_2 = r_wd_dm;
    endcase
  end
  
  ALU_4_op alu (
    .i_data_a(w_ALU_operand_1),
    .i_data_b(r_ALU_operand_2),
    .i_opcode(w_ALU_operation),
    .o_result(w_ARes)
  );
  
  forwarding forwarding (
    .i_rd_ex_mem(w_rd_ex_mem),
    .i_rd_mem_wb(w_rd_mem_wb),
    .i_RegWrite_ex_mem(w_RegWrite_ex_mem),
    .i_RegWrite_mem_wb(w_RegWrite_mem_wb),
    .i_rs1_if_id(w_instr_if_id[19:15]),
    .i_rs2_if_id(w_instr_if_id[24:20]),
    .o_fw_0(w_fw_0),
    .o_fw_1(w_fw_1),
    .i_rs1_id_ex(w_rs1_id_ex),
    .i_rs2_id_ex(w_rs2_id_ex),
    .o_fw_2(w_fw_2),
    .o_fw_3(w_fw_3)
  );
  
  ALU_control alu_control (
    .i_funct3(w_funct3_id_ex),
    .i_funct7_5(w_funct7_5_id_ex),
    .i_ALUOp(w_ALUOp_id_ex),
    .o_ALU_operation(w_ALU_operation)
  );
  
  EX_MEM_register ex_mem_register (
    .clk(clk),
    .i_rst(i_rst),
    .i_we(w_we),
    .i_RegWrite_d(w_RegWrite_id_ex),
    .i_MemtoReg_d(w_MemtoReg_id_ex),
    .o_RegWrite_q(w_RegWrite_ex_mem),
    .o_MemtoReg_q(w_MemtoReg_ex_mem),
    .i_MemRead_d(w_MemRead_id_ex),
    .i_MemWrite_d(w_MemWrite_id_ex),
    .o_MemRead_q(w_MemRead_ex_mem),
    .o_MemWrite_q(w_MemWrite_ex_mem),
    .i_ALU_res_d(w_ARes),
    .o_ALU_res_q(w_ARes_ex_mem),
    .i_wd_dm_d(r_wd_dm),
    .o_wd_dm_q(w_wd_dm_ex_mem),
    .i_funct3_d(w_funct3_id_ex),
    .o_funct3_q(w_funct3_ex_mem),
    .i_rd_d(w_rd_id_ex),
    .o_rd_q(w_rd_ex_mem)
  );

  // mux 11
  assign w_mux11_o = w_loop_back_store ? w_reg_wd : w_wd_dm_ex_mem;

  // mux 12 
  assign w_mux12_o = w_loop_back_store ? w_ARes_mem_wb[7:2] : w_ARes_ex_mem[7:2];

  // and MemWrite Funct3[1]
  assign w_and1_o = w_MemWrite_ex_mem & w_funct3_ex_mem[1];
  
  // OR and1 loopback store
  assign w_or_and1_lbs_o = w_and1_o | w_loop_back_store;

  // enable and
  assign w_we_dm = w_we & w_or_and1_lbs_o;
  
  data_RAM data_ram (
    .clk(clk),
    .i_we(w_we_dm),
    // RAM addresses per word (64 entries)
    .i_data_addr_a(w_mux12_o),
    .i_data_addr_b(w_d_cnt[7:2]),
    .i_data_a(w_mux11_o),
    .o_data_a(w_dm_rd),
    .o_data_b(w_dm_debug_rd)
  );
  
  MEM_WB_register mem_wb_register (
    .clk(clk),
    .i_rst(i_rst),
    .i_we(w_we),
    .i_RegWrite_d(w_RegWrite_ex_mem),
    .i_MemtoReg_d(w_MemtoReg_ex_mem),
    .i_MemWrite_d(w_MemWrite_ex_mem),
    .o_MemWrite_q(w_MemWrite_mem_wb),
    .o_RegWrite_q(w_RegWrite_mem_wb),
    .o_MemtoReg_q(w_MemtoReg_mem_wb),
    .i_dm_rd_d(w_dm_rd),
    .o_dm_rd_q(w_dm_rd_mem_wb),
    .i_ALU_res_d(w_ARes_ex_mem),
    .o_ALU_res_q(w_ARes_mem_wb),
    .i_wd_dm_lh_d(w_wd_dm_ex_mem[15:0]),
    .o_wd_dm_lh_q(w_wd_dm_lh_mem_wb),
    .i_funct3_d(w_funct3_ex_mem),
    .o_funct3_q(w_funct3_mem_wb),
    .i_rd_d(w_rd_ex_mem),
    .o_rd_q(w_rd_mem_wb)
  );
  
  // mux 7
  assign w_mux7_o = w_MemtoReg_mem_wb ? w_dm_rd_mem_wb : w_ARes_mem_wb;

  // ldst_aligner
  ldst_aligner ldst_aligner (
    .i_reg_wd(w_mux7_o),
    .i_MemtoReg(w_MemtoReg_mem_wb),
    .i_MemWrite(w_MemWrite_mem_wb),
    .i_funct3(w_funct3_mem_wb),
    .i_wd_dm_lh(w_wd_dm_lh_mem_wb),
    .i_byte_n(w_ARes_mem_wb[1:0]),
    .o_loop_back_store(w_loop_back_store),
    .o_reg_wd(w_reg_wd)
  );
  
  /* MODULES THAT CONTROL AND READ THE PIPELINE */
  global_FSM global_fsm (
    .clk(clk),
    .i_rst(i_rst),
    .i_rx_data(w_rx_data),
    .i_rx_data_rdy(w_rx_data_rdy),
    .i_halt_left(w_halt_left),
    .o_we(w_we),
    .o_rw_im_req(w_rw_im_req),
    .i_rw_im_done(w_rw_im_done),
    .o_dbg_req(w_dbg_req),
    .i_dbg_done(w_dbg_done)
  );
  
  IM_rewriter im_rewriter (
    .clk(clk),
    .i_rst(i_rst),
    .i_rx_data(w_rx_data),
    .i_rx_data_rdy(w_rx_data_rdy),
    .i_rw_im_req(w_rw_im_req),
    .o_rw_im_done(w_rw_im_done),
    .o_rst_rw_im(w_rst_rw_im),
    .o_im_addr_cnt(w_im_addr_cnt),
    .o_wd_im(w_wd_im),
    .o_instr_load(w_instr_load),
    .o_we_im(w_we_im)
  );
  
  debug debug (
    .clk(clk),
    .i_rst(i_rst),
    // uart
    .i_tx_done(w_tx_done),
    .o_tx_start(w_tx_start),
    .o_tx_data(w_tx_data),
    // global_fsm
    .i_dbg_req(w_dbg_req),
    .o_dbg_done(w_dbg_done),
    // IF
    .i_pc_q(w_pc_q),
    // ID
    .i_pc_if_id(w_pc_if_id),
    .i_instr_if_id(w_instr_if_id),
    .i_rdata_d(w_rdata_d),
    // EX
    .i_RegWrite_id_ex(w_RegWrite_id_ex),
    .i_MemtoReg_id_ex(w_MemtoReg_id_ex),
    .i_MemRead_id_ex(w_MemRead_id_ex),
    .i_MemWrite_id_ex(w_MemWrite_id_ex),
    .i_ALUSrc_id_ex(w_ALUSrc_id_ex),
    .i_ALUOp_id_ex(w_ALUOp_id_ex),
    .i_pc_id_ex(w_pc_id_ex),
    .i_rdata_1_id_ex(w_rdata_1_id_ex),
    .i_rdata_2_id_ex(w_rdata_2_id_ex),
    .i_imm_id_ex(w_imm_id_ex),
    .i_funct3_id_ex(w_funct3_id_ex),
    .i_funct7_5_id_ex(w_funct7_5_id_ex),
    .i_rs1_id_ex(w_rs1_id_ex),
    .i_rs2_id_ex(w_rs2_id_ex),
    .i_rd_id_ex(w_rd_id_ex),
    // MEM
    .i_RegWrite_ex_mem(w_RegWrite_ex_mem),
    .i_MemtoReg_ex_mem(w_MemtoReg_ex_mem),
    .i_MemRead_ex_mem(w_MemRead_ex_mem),
    .i_MemWrite_ex_mem(w_MemWrite_ex_mem),
    .i_ARes_ex_mem(w_ARes_ex_mem),
    .i_wd_dm_ex_mem(w_wd_dm_ex_mem),
    .i_funct3_ex_mem(w_funct3_ex_mem),
    .i_rd_ex_mem(w_rd_ex_mem),
    .i_dm_debug_rd(w_dm_debug_rd),
    // WB
    .i_RegWrite_mem_wb(w_RegWrite_mem_wb),
    .i_MemtoReg_mem_wb(w_MemtoReg_mem_wb),
    .i_MemWrite_mem_wb(w_MemWrite_mem_wb),
    .i_rd_mem_wb(w_rd_mem_wb),
    .i_funct3_mem_wb(w_funct3_mem_wb),
    .i_dm_rd_mem_wb(w_dm_rd_mem_wb),
    .i_ARes_mem_wb(w_ARes_mem_wb),
    .i_wd_dm_lh_mem_wb(w_wd_dm_lh_mem_wb),
    // owned
    .o_d_cnt(w_d_cnt)
  );
  
  baud_rate_generator brg (
    .clk(clk),
    .i_rst(i_rst),
    .o_brg_tick(w_brg_tick)
  );
  
  UART uart (
    .clk(clk),
    .i_rst(i_rst),
    .i_brg_tick(w_brg_tick),
    .i_rx(i_rx),
    .o_rx_data(w_rx_data),
    .o_rx_data_rdy(w_rx_data_rdy),
    .i_tx_start(w_tx_start),
    .i_tx_data(w_tx_data),
    .o_tx(o_tx),
    .o_tx_done(w_tx_done)
  );
endmodule