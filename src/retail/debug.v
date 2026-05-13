/* 
* Commanded by the global_fam, sends debugging information collected through
*  tapping some registers/wires, traversing the registers, and traversing
*  the instr_ram.
* Given the default configuration of the many modules, 435 bytes total are sent.
*/
module debug
  /* MODULE PARAMETERS */
  #(
    // number of bits of data (burst) sent per tx
    parameter NB_DATA = 8,
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of a halfword to operate with by default
    parameter NB_HW = 16,
    // number of bits of the register file address to operate with by default
    parameter NB_REGS_ADDR = 5,
    // number of bits of the ALU control signals ALUOp and ALUSrc
    parameter NB_ALU_CS = 2,
    // number of bits of the funct3 instruction field
    parameter NB_FUNCT3 = 3,
    // number of bits for the rs1, rs2, and rd instruction fields
    parameter NB_FIELDS = 5,
    // number of bits of data_ram address to operate with by default
    parameter NB_DMEM_ADDR = 6,
    // number of bits of the general debug counter to operate with by default
    parameter NB_D_CNT = 9
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    /* uart_tx related */
    // alerts when a tx burst was sent
    input wire i_tx_done,
    // flags when the data to send is totally set on o_tx_data, to send it
    output reg o_tx_start,
    // register where data gets accomodated before being sent 
    output reg [NB_DATA-1:0] o_tx_data,
    /* global_fsm related */
    // expected high when sending bursts of debugging data is required
    input wire i_dbg_req,
    // alerts when the bursts of debugging data was completely sent 
    output reg o_dbg_done,
    /* pipeline related */
    /* IF */
    // pc output
    input wire [NB_WORD-1:0] i_pc_q,
    /* ID */
    /* if_id_register */
    input wire [NB_WORD-1:0] i_pc_if_id, i_instr_if_id,
    /* halt */
    input wire i_halt_left,
    /* registers */
    // debugging read data
    input wire [NB_WORD-1:0] i_rdata_d,
    /* EX */
    /* id_ex_register */
    // control signals
    input wire i_RegWrite_id_ex, i_MemtoReg_id_ex, i_MemRead_id_ex,
      i_MemWrite_id_ex,
    input wire [NB_ALU_CS-1:0] i_ALUSrc_id_ex, i_ALUOp_id_ex,
    input wire [NB_WORD-1:0] i_pc_id_ex,
    // from register file
    input wire [NB_WORD-1:0] i_rdata_1_id_ex, i_rdata_2_id_ex,
    // from immediate generator
    input wire [NB_WORD-1:0] i_imm_id_ex,
    // instruction fields
    input wire [NB_FUNCT3-1:0] i_funct3_id_ex,
    input wire i_funct7_5_id_ex,
    input wire [NB_FIELDS-1:0] i_rs1_id_ex, i_rs2_id_ex, i_rd_id_ex,
    /* MEM */
    /* ex_mem_register */
    // control signals
    input wire i_RegWrite_ex_mem, i_MemtoReg_ex_mem, i_MemRead_ex_mem,
      i_MemWrite_ex_mem,
    // ALU result
    input wire [NB_WORD-1:0] i_ARes_ex_mem,
    // write data, data memory
    input wire [NB_WORD-1:0] i_wd_dm_ex_mem,
    // instruction fields
    input wire [NB_FUNCT3-1:0] i_funct3_ex_mem,
    input wire [NB_FIELDS-1:0] i_rd_ex_mem,
    /* data_ram */
    // data memory debugging read data
    input wire [NB_WORD-1:0] i_dm_debug_rd,
    /* WB */
    /* mem_wb_register */
    // control signals
    input wire i_RegWrite_mem_wb, i_MemtoReg_mem_wb, i_MemWrite_mem_wb,
    // data memory read data
    input wire [NB_WORD-1:0] i_dm_rd_mem_wb,
    // ALU result
    input wire [NB_WORD-1:0] i_ARes_mem_wb,
    // instruction fields
    input wire [NB_FUNCT3-1:0] i_funct3_mem_wb,
    input wire [NB_FIELDS-1:0] i_rd_mem_wb,
    // write data, data memory, lower halfword (former rdata_2 in EX)
    input wire [NB_HW-1:0] i_wd_dm_lh_mem_wb,
    /* debug general counter */
    output reg [NB_D_CNT-1:0] o_d_cnt
  );
  
  /* BODY */
  /* CONSTANTS */
  // states of the FSM
  localparam IDLE_S = 3'b000;
  localparam TAPPING_S = 3'b001;
  localparam REGISTERS_S = 3'b010;
  localparam DMEM_S = 3'b011;
  localparam DONE_S = 3'b100;
  // bit locations among a word
  localparam BYTE0_LSB = 0;
  localparam BYTE0_MSB = 7;
  localparam BYTE1_LSB = 8;
  localparam BYTE1_MSB = 15;
  localparam BYTE2_LSB = 16;
  localparam BYTE2_MSB = 23;
  localparam BYTE3_LSB = 24;
  localparam BYTE3_MSB = 31;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // tx_data related
  localparam TX_DATA_RST_V = {NB_DATA{1'b0}};
  // d_cnt related
  localparam D_CNT_RST_V = {NB_D_CNT{1'b0}};
  // non inclusive upper d_cnt bound for TAPPING_S
  localparam NIU_D_CNT_BND_TAPPING = 9'd55;
  // non inclusive upper d_cnt bound for REGISTERS_S
  localparam NIU_D_CNT_BND_REGISTERS = 9'd128;
  // non inclusive upper d_cnt bound for DMEM_S
  localparam NIU_D_CNT_BND_DMEM = 9'd256;
  
  /* INTERNAL AUX REGISTERS */
  // FSM state
  reg [2:0] state;
  // next flag shall be HIGH when the uart_tx didn't start yet to send o_tx_data
  reg awaiting_tx_triggered;
  
  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      // reset all internal registers
      state <= IDLE_S;
      awaiting_tx_triggered <= LOW;
      // reset all output registers
      o_tx_data <= TX_DATA_RST_V;
      o_tx_start <= LOW; 
      o_dbg_done <= LOW;
      o_d_cnt <= D_CNT_RST_V;
    end else begin
      case(state)
        IDLE_S: begin
          o_dbg_done <= LOW;
          if(i_dbg_req) begin
            state <= TAPPING_S;
          end
        end
        TAPPING_S: begin
          if(i_tx_done) begin
            if(!awaiting_tx_triggered) begin
              // prepare data to send
              case(o_d_cnt)
                // IF
                0: o_tx_data <= i_pc_q[BYTE0_MSB:BYTE0_LSB];
                1: o_tx_data <= i_pc_q[BYTE1_MSB:BYTE1_LSB];
                2: o_tx_data <= i_pc_q[BYTE2_MSB:BYTE2_LSB];
                3: o_tx_data <= i_pc_q[BYTE3_MSB:BYTE3_LSB];
                // ID
                4: o_tx_data <= i_pc_if_id[BYTE0_MSB:BYTE0_LSB];
                5: o_tx_data <= i_pc_if_id[BYTE1_MSB:BYTE1_LSB];
                6: o_tx_data <= i_pc_if_id[BYTE2_MSB:BYTE2_LSB];
                7: o_tx_data <= i_pc_if_id[BYTE3_MSB:BYTE3_LSB];
                8: o_tx_data <= i_instr_if_id[BYTE0_MSB:BYTE0_LSB];
                9: o_tx_data <= i_instr_if_id[BYTE1_MSB:BYTE1_LSB];
                10: o_tx_data <= i_instr_if_id[BYTE2_MSB:BYTE2_LSB];
                11: o_tx_data <= i_instr_if_id[BYTE3_MSB:BYTE3_LSB];
                // EX
                12: o_tx_data <= {i_ALUOp_id_ex, i_ALUSrc_id_ex,
                  i_MemWrite_id_ex, i_MemRead_id_ex, i_MemtoReg_id_ex,
                  i_RegWrite_id_ex};
                13: o_tx_data <= i_pc_id_ex[BYTE0_MSB:BYTE0_LSB];
                14: o_tx_data <= i_pc_id_ex[BYTE1_MSB:BYTE1_LSB];
                15: o_tx_data <= i_pc_id_ex[BYTE2_MSB:BYTE2_LSB];
                16: o_tx_data <= i_pc_id_ex[BYTE3_MSB:BYTE3_LSB];
                17: o_tx_data <= i_rdata_1_id_ex[BYTE0_MSB:BYTE0_LSB];
                18: o_tx_data <= i_rdata_1_id_ex[BYTE1_MSB:BYTE1_LSB];
                19: o_tx_data <= i_rdata_1_id_ex[BYTE2_MSB:BYTE2_LSB];
                20: o_tx_data <= i_rdata_1_id_ex[BYTE3_MSB:BYTE3_LSB];
                21: o_tx_data <= i_rdata_2_id_ex[BYTE0_MSB:BYTE0_LSB];
                22: o_tx_data <= i_rdata_2_id_ex[BYTE1_MSB:BYTE1_LSB];
                23: o_tx_data <= i_rdata_2_id_ex[BYTE2_MSB:BYTE2_LSB];
                24: o_tx_data <= i_rdata_2_id_ex[BYTE3_MSB:BYTE3_LSB];
                25: o_tx_data <= i_imm_id_ex[BYTE0_MSB:BYTE0_LSB];
                26: o_tx_data <= i_imm_id_ex[BYTE1_MSB:BYTE1_LSB];
                27: o_tx_data <= i_imm_id_ex[BYTE2_MSB:BYTE2_LSB];
                28: o_tx_data <= i_imm_id_ex[BYTE3_MSB:BYTE3_LSB];
                29: o_tx_data <= {3'b000, i_halt_left, i_funct7_5_id_ex,
                  i_funct3_id_ex};
                30: o_tx_data <= i_rs1_id_ex;
                31: o_tx_data <= i_rs2_id_ex;
                32: o_tx_data <= i_rd_id_ex;
                // MEM
                33: o_tx_data <= {4'b0000, i_MemWrite_ex_mem, i_MemRead_ex_mem,
                  i_MemtoReg_ex_mem, i_RegWrite_ex_mem};
                34: o_tx_data <= i_ARes_ex_mem[BYTE0_MSB:BYTE0_LSB];
                35: o_tx_data <= i_ARes_ex_mem[BYTE1_MSB:BYTE1_LSB];
                36: o_tx_data <= i_ARes_ex_mem[BYTE2_MSB:BYTE2_LSB];
                37: o_tx_data <= i_ARes_ex_mem[BYTE3_MSB:BYTE3_LSB];
                38: o_tx_data <= i_wd_dm_ex_mem[BYTE0_MSB:BYTE0_LSB];
                39: o_tx_data <= i_wd_dm_ex_mem[BYTE1_MSB:BYTE1_LSB];
                40: o_tx_data <= i_wd_dm_ex_mem[BYTE2_MSB:BYTE2_LSB];
                41: o_tx_data <= i_wd_dm_ex_mem[BYTE3_MSB:BYTE3_LSB];
                42: o_tx_data <= {i_rd_ex_mem, i_funct3_ex_mem};
                // WB
                43: o_tx_data <= {5'b0, i_MemWrite_mem_wb, i_MemtoReg_mem_wb,
                  i_RegWrite_mem_wb};
                44: o_tx_data <= i_dm_rd_mem_wb[BYTE0_MSB:BYTE0_LSB];
                45: o_tx_data <= i_dm_rd_mem_wb[BYTE1_MSB:BYTE1_LSB];
                46: o_tx_data <= i_dm_rd_mem_wb[BYTE2_MSB:BYTE2_LSB];
                47: o_tx_data <= i_dm_rd_mem_wb[BYTE3_MSB:BYTE3_LSB];
                48: o_tx_data <= i_ARes_mem_wb[BYTE0_MSB:BYTE0_LSB];
                49: o_tx_data <= i_ARes_mem_wb[BYTE1_MSB:BYTE1_LSB];
                50: o_tx_data <= i_ARes_mem_wb[BYTE2_MSB:BYTE2_LSB];
                51: o_tx_data <= i_ARes_mem_wb[BYTE3_MSB:BYTE3_LSB];
                52: o_tx_data <= {i_rd_mem_wb, i_funct3_mem_wb};
                53: o_tx_data <= i_wd_dm_lh_mem_wb[BYTE0_MSB:BYTE0_LSB];
                54: o_tx_data <= i_wd_dm_lh_mem_wb[BYTE1_MSB:BYTE1_LSB];
              endcase
              // possible state switching
              if(o_d_cnt == NIU_D_CNT_BND_TAPPING) begin
                state <= REGISTERS_S;
                // register x0 mustn't be sent as it's hardcoded to 0, skip it
                o_d_cnt <= 9'd4;
              end else begin
                o_tx_start <= HIGH;
                awaiting_tx_triggered <= HIGH;
                o_d_cnt <= o_d_cnt + 1;
              end
            end  
          end else begin
            o_tx_start <= LOW;
            awaiting_tx_triggered <= LOW;
          end
        end
        REGISTERS_S: begin
          if(i_tx_done) begin
            if(!awaiting_tx_triggered) begin
              // prepare data to send
              case(o_d_cnt[1:0])
                0: o_tx_data <= i_rdata_d[BYTE0_MSB:BYTE0_LSB];
                1: o_tx_data <= i_rdata_d[BYTE1_MSB:BYTE1_LSB];
                2: o_tx_data <= i_rdata_d[BYTE2_MSB:BYTE2_LSB];
                3: o_tx_data <= i_rdata_d[BYTE3_MSB:BYTE3_LSB];
              endcase
              // possible state switching
              if(o_d_cnt == NIU_D_CNT_BND_REGISTERS) begin
                state <= DMEM_S;
                o_d_cnt <= D_CNT_RST_V;
              end else begin
                o_tx_start <= HIGH;
                awaiting_tx_triggered <= HIGH;
                o_d_cnt <= o_d_cnt + 1;
              end
            end  
          end else begin
            o_tx_start <= LOW;
            awaiting_tx_triggered <= LOW;
          end
        end
        DMEM_S: begin
          if(i_tx_done) begin
            if(!awaiting_tx_triggered) begin
              // prepare data to send
              case(o_d_cnt[1:0])
                0: o_tx_data <= i_dm_debug_rd[BYTE0_MSB:BYTE0_LSB];
                1: o_tx_data <= i_dm_debug_rd[BYTE1_MSB:BYTE1_LSB];
                2: o_tx_data <= i_dm_debug_rd[BYTE2_MSB:BYTE2_LSB];
                3: o_tx_data <= i_dm_debug_rd[BYTE3_MSB:BYTE3_LSB];
              endcase
              // possible state switching
              if(o_d_cnt == NIU_D_CNT_BND_DMEM) begin
                state <= DONE_S;
                o_d_cnt <= D_CNT_RST_V;
              end else begin
                o_tx_start <= HIGH;
                awaiting_tx_triggered <= HIGH;
                o_d_cnt <= o_d_cnt + 1;
              end
            end  
          end else begin
            o_tx_start <= LOW;
            awaiting_tx_triggered <= LOW;
          end
        end
        DONE_S: begin
          o_dbg_done <= HIGH;
          state <= IDLE_S;  
        end
      endcase
    end
  end
endmodule
