  `timescale 10ps/10ps

  module debug_tb;
  /* PREPARATION */
  // constants for I/O for uut
  // number of bits of data (burst) sent per tx
  localparam NB_DATA = 8;
  // number of bits of word to operate with by default
  localparam NB_WORD = 32;
  // number of bits of a halfword to operate with by default
  localparam NB_HW = 16;
  // number of bits of the register file address to operate with by default
  localparam NB_REGS_ADDR = 5;
  // number of bits of the ALU control signals ALUOp and ALUSrc
  localparam NB_ALU_CS = 2;
  // number of bits of the funct3 instruction field
  localparam NB_FUNCT3 = 3;
  // number of bits for the rs1, rs2, and rd instruction fields
  localparam NB_FIELDS = 5;
  // number of bits of data_ram address to operate with by default
  localparam NB_DMEM_ADDR = 6;
  // number of bits of the general debug counter to operate with by default
  localparam NB_D_CNT = 9;
  // I/O for UUT
    reg clk, i_rst;
    /* uart_tx related */
    // alerts when a tx burst was sent
    reg i_tx_done;
    // flags when the data to send is totally set on o_tx_data, to send it
    wire o_tx_start;
    // register where data gets accomodated before being sent 
    wire [NB_DATA-1:0] o_tx_data;
    /* global_fsm related */
    // expected high when sending bursts of debugging data is required
    reg i_dbg_req;
    // alerts when the bursts of debugging data was completely sent 
    wire o_dbg_done;
    /* pipeline related */
    /* IF */
    // pc output
    reg [NB_WORD-1:0] i_pc_q;
    /* ID */
    /* if_id_register */
    reg [NB_WORD-1:0] i_pc_if_id, i_instr_if_id;
    /* registers */
    // debugging read data
    reg [NB_WORD-1:0] i_rdata_d;
    /* EX */
    /* id_ex_register */
    // control signals
    reg i_RegWrite_id_ex, i_MemtoReg_id_ex, i_MemRead_id_ex,
      i_MemWrite_id_ex;
    reg [NB_ALU_CS-1:0] i_ALUSrc_id_ex, i_ALUOp_id_ex;
    reg [NB_WORD-1:0] i_pc_id_ex;
    // from register file
    reg [NB_WORD-1:0] i_rdata_1_id_ex, i_rdata_2_id_ex;
    // from immediate generator
    reg [NB_WORD-1:0] i_imm_id_ex;
    // instruction fields
    reg [NB_FUNCT3-1:0] i_funct3_id_ex;
    reg i_funct7_5_id_ex;
    reg [NB_FIELDS-1:0] i_rs1_id_ex, i_rs2_id_ex, i_rd_id_ex;
    /* MEM */
    /* ex_mem_register */
    // control signals
    reg i_RegWrite_ex_mem, i_MemtoReg_ex_mem, i_MemRead_ex_mem,
      i_MemWrite_ex_mem;
    // ALU result
    reg [NB_WORD-1:0] i_ARes_ex_mem;
    // write data, data memory
    reg [NB_WORD-1:0] i_wd_dm_ex_mem;
    // instruction fields
    reg [NB_FUNCT3-1:0] i_funct3_ex_mem;
    reg [NB_FIELDS-1:0] i_rd_ex_mem;
    /* data_ram */
    // data memory debugging read data
    reg [NB_WORD-1:0] i_dm_debug_rd;
    /* WB */
    /* mem_wb_register */
    // control signals
    reg i_RegWrite_mem_wb, i_MemtoReg_mem_wb, i_MemWrite_mem_wb;
    // data memory read data
    reg [NB_WORD-1:0] i_dm_rd_mem_wb;
    // ALU result
    reg [NB_WORD-1:0] i_ARes_mem_wb;
    // instruction fields
    reg [NB_FUNCT3-1:0] i_funct3_mem_wb;
    reg [NB_FIELDS-1:0] i_rd_mem_wb;
    // write data, data memory, lower halfword (former rdata_2 in EX)
    reg [NB_HW-1:0] i_wd_dm_lh_mem_wb;
    /* debug general counter */
    wire [NB_D_CNT-1:0] o_d_cnt;
  // constants to use on TVG
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  localparam TX_DATA_NULL = {NB_DATA{1'b0}};
  // d_cnt related
  localparam D_CNT_RST_V = {NB_D_CNT{1'b0}};
  // non inclusive upper d_cnt bound for TAPPING_S
  localparam NIU_D_CNT_BND_TAPPING = 9'd55;
  // non inclusive upper d_cnt bound for REGISTERS_S
  localparam NIU_D_CNT_BND_REGISTERS = 9'd128;
  // non inclusive upper d_cnt bound for DMEM_S
  localparam NIU_D_CNT_BND_DMEM = 9'd256;
  // variables to use on TVG
  integer assert_n = -1;
  integer i ;
  integer aux_cnt;
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  debug uut (
    .clk(clk), .i_rst(i_rst),
    /* uart_tx related */
    .i_tx_done(i_tx_done),
    .o_tx_start(o_tx_start),
    .o_tx_data(o_tx_data),
    /* global_fsm related */
    .i_dbg_req(i_dbg_req),
    .o_dbg_done(o_dbg_done),
    /* pipeline related */
    /* IF */
    .i_pc_q(i_pc_q),
    /* ID */
    /* if_id_register */
    .i_pc_if_id(i_pc_if_id),
    .i_instr_if_id(i_instr_if_id),
    /* registers */
    .i_rdata_d(i_rdata_d),
    /* EX */
    /* id_ex_register */
    .i_RegWrite_id_ex(i_RegWrite_id_ex),
    .i_MemtoReg_id_ex(i_MemtoReg_id_ex),
    .i_MemRead_id_ex(i_MemRead_id_ex),
    .i_MemWrite_id_ex(i_MemWrite_id_ex),
    .i_ALUSrc_id_ex(i_ALUSrc_id_ex),
    .i_ALUOp_id_ex(i_ALUOp_id_ex),
    .i_pc_id_ex(i_pc_id_ex),
    .i_rdata_1_id_ex(i_rdata_1_id_ex),
    .i_rdata_2_id_ex(i_rdata_2_id_ex),
    .i_imm_id_ex(i_imm_id_ex),
    .i_funct3_id_ex(i_funct3_id_ex),
    .i_funct7_5_id_ex(i_funct7_5_id_ex),
    .i_rs1_id_ex(i_rs1_id_ex),
    .i_rs2_id_ex(i_rs2_id_ex),
    .i_rd_id_ex(i_rd_id_ex),
    /* MEM */
    /* ex_mem_register */
    .i_RegWrite_ex_mem(i_RegWrite_ex_mem),
    .i_MemtoReg_ex_mem(i_MemtoReg_ex_mem),
    .i_MemRead_ex_mem(i_MemRead_ex_mem),
    .i_MemWrite_ex_mem(i_MemWrite_ex_mem),
    .i_ARes_ex_mem(i_ARes_ex_mem),
    .i_wd_dm_ex_mem(i_wd_dm_ex_mem),
    .i_funct3_ex_mem(i_funct3_ex_mem),
    .i_rd_ex_mem(i_rd_ex_mem),
    /* data_ram */
    .i_dm_debug_rd(i_dm_debug_rd),
    /* WB */
    /* mem_wb_register */
    .i_RegWrite_mem_wb(i_RegWrite_mem_wb),
    .i_MemtoReg_mem_wb(i_MemtoReg_mem_wb),
    .i_MemWrite_mem_wb(i_MemWrite_mem_wb),
    .i_dm_rd_mem_wb(i_dm_rd_mem_wb),
    .i_ARes_mem_wb(i_ARes_mem_wb),
    .i_funct3_mem_wb(i_funct3_mem_wb),
    .i_rd_mem_wb(i_rd_mem_wb),
    .i_wd_dm_lh_mem_wb(i_wd_dm_lh_mem_wb),
    /* debug general counter */
    .o_d_cnt(o_d_cnt)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_tx_start,
      input [NB_DATA-1:0] exp_tx_data,
      input exp_dbg_done,
      input [NB_D_CNT-1:0] exp_d_cnt
    );
    begin
      assert_n = assert_n + 1;
      if( o_tx_start !== exp_tx_start ||
          o_tx_data !== exp_tx_data ||
         o_dbg_done !== exp_dbg_done ||
         o_d_cnt !== exp_d_cnt
        )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("tx_start  = %b (exp: %b)", o_tx_start, exp_tx_start);
        $display("tx_data   = %b (exp: %b)", o_tx_data, exp_tx_data);
        $display("dbg_done  = %b (exp: %b)", o_dbg_done, exp_dbg_done);
        $display("d_cnt     = %d (exp: %d)", o_d_cnt, exp_d_cnt);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("debug testbench started. On failure, attend the one with",
    " lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = HIGH;
    repeat (5) @(negedge clk);
    i_rst = LOW;
    assert(LOW, TX_DATA_NULL, LOW, D_CNT_RST_V); // 0

    // give inputs value to prepare for debug data sending
    i_pc_q = 32'h0000_0044;
    i_pc_if_id = 32'h0000_0040;
    i_instr_if_id = 32'h0000_0003;
    i_rdata_d = 32'hDEAD_BEEF;
    i_RegWrite_id_ex = HIGH;
    i_MemtoReg_id_ex = HIGH;
    i_MemRead_id_ex = HIGH;
    i_MemWrite_id_ex = LOW;
    i_ALUSrc_id_ex = 2'b01;
    i_ALUOp_id_ex = 2'b10;
    i_pc_id_ex = 32'h0000_0036;
    i_rdata_1_id_ex = 32'h0000_0005;
    i_rdata_2_id_ex = 32'h0000_000A;
    i_imm_id_ex = 32'hBEBE_FE00;
    i_funct3_id_ex = 3'b000;
    i_funct7_5_id_ex = 1'b0;
    i_rs1_id_ex = 5'd1;
    i_rs2_id_ex = 5'd2;
    i_rd_id_ex = 5'd3;
    i_RegWrite_ex_mem = HIGH;
    i_MemtoReg_ex_mem = HIGH;
    i_MemRead_ex_mem = HIGH;
    i_MemWrite_ex_mem = LOW;
    i_ARes_ex_mem = 32'h0000_00AA;
    i_wd_dm_ex_mem = 32'h0000_00BB;
    i_funct3_ex_mem = 3'b000;
    i_rd_ex_mem = 5'd3;
    i_dm_debug_rd = 32'hCAFEBABE;
    i_RegWrite_mem_wb = HIGH;
    i_MemtoReg_mem_wb = HIGH;
    i_MemWrite_mem_wb = LOW;
    i_dm_rd_mem_wb = 32'h1122_3344;
    i_ARes_mem_wb = 32'h0000_00CC;
    i_funct3_mem_wb = 3'b000;
    i_rd_mem_wb = 5'd3;
    i_wd_dm_lh_mem_wb = 16'h5566;

    // request debug data to start the process
    @(negedge clk);
    i_dbg_req = HIGH;
    @(negedge clk);
    i_dbg_req = LOW;
    i_tx_done = HIGH;
    @(negedge clk);

    // sending pc_q debug data
    i_tx_done = LOW;
    assert(HIGH, 8'h44, LOW, D_CNT_RST_V + 9'd1); // 1 byte 0
    //wait one cycle to change done and start
    @(negedge clk);
    assert(LOW, 8'h44, LOW, D_CNT_RST_V + 9'd1); // 2 
    i_tx_done = HIGH;
    @(negedge clk);

    i_tx_done = LOW; 
    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd2); // 3 byte 1

    //repeat process for all expected debug data

    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd2); // 4
    // now, simulate tx_done
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW; 

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd3); // 5 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd3); // 6
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;
		
    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd4); // 7 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd4); // 8
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // send pc_if_id debug data
    assert(HIGH, 8'h40, LOW, D_CNT_RST_V + 9'd5); // 9 byte 0
    @(negedge clk);
    assert(LOW, 8'h40, LOW, D_CNT_RST_V + 9'd5); // 10
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd6); // 11 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd6); // 12
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd7); // 13 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd7); // 14
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd8); // 15 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd8); // 16
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // send instr_if_id debug data
    assert(HIGH, 8'h03, LOW, D_CNT_RST_V + 9'd9); // 17 byte 0
    @(negedge clk);
    assert(LOW, 8'h03, LOW, D_CNT_RST_V + 9'd9); // 18
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;
    
    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd10); // 19 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd10); // 20
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd11); // 21 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd11); // 22
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd12); // 23 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd12); // 24
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // control signals
    assert(HIGH, {2'b10, 2'b01, LOW, HIGH, HIGH, HIGH}, LOW, D_CNT_RST_V
     + 9'd13); // 25 control byte
    @(negedge clk);
    assert(LOW, {2'b10, 2'b01, LOW, HIGH, HIGH, HIGH}, LOW, D_CNT_RST_V
     + 9'd13); // 26
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // pc_id_ex debug data
    assert(HIGH, 8'h36, LOW, D_CNT_RST_V + 9'd14); // 27 byte 0
    @(negedge clk);
    assert(LOW, 8'h36, LOW, D_CNT_RST_V + 9'd14); // 28
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd15); // 29 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd15); // 30
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd16); // 31 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd16); // 32
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd17); // 33 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd17); // 34
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // rdata_1_id_ex debug data 
    assert(HIGH, 8'h05, LOW, D_CNT_RST_V + 9'd18); // 35 byte 0
    @(negedge clk);
    assert(LOW, 8'h05, LOW, D_CNT_RST_V + 9'd18); // 36
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd19); // 37 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd19); // 38
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd20); // 39 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd20); // 40
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd21); // 41 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd21); // 42
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // rdata_2_id_ex debug data 
    assert(HIGH, 8'h0A, LOW, D_CNT_RST_V + 9'd22); // 43 byte 0
    @(negedge clk);
    assert(LOW, 8'h0A, LOW, D_CNT_RST_V + 9'd22); // 44
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd23); // 45 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd23); // 46
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd24); // 47 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd24); // 48
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd25); // 49 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd25); // 50
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // imm_id_ex debug data 
    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd26); // 51 byte 0
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd26); // 52
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'hFE, LOW, D_CNT_RST_V + 9'd27); // 53 byte 1
    @(negedge clk);
    assert(LOW, 8'hFE, LOW, D_CNT_RST_V + 9'd27); // 54
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'hBE, LOW, D_CNT_RST_V + 9'd28); // 55 byte 2
    @(negedge clk);
    assert(LOW, 8'hBE, LOW, D_CNT_RST_V + 9'd28); // 56
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'hBE, LOW, D_CNT_RST_V + 9'd29); // 57 byte 3
    @(negedge clk);
    assert(LOW, 8'hBE, LOW, D_CNT_RST_V + 9'd29); // 58
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // func7_5_id_ex and func3_id_ex send
    assert(HIGH, {4'b0000, i_funct3_id_ex, i_funct7_5_id_ex}, LOW,
     D_CNT_RST_V + 9'd30); // 59 functs byte
    @(negedge clk);
    assert(LOW, {4'b0000, i_funct3_id_ex, i_funct7_5_id_ex}, LOW,
     D_CNT_RST_V + 9'd30); // 60
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // rs1_id_ex 
    assert(HIGH, {3'b000, i_rs1_id_ex}, LOW, D_CNT_RST_V + 9'd31); // 61 rs1
    @(negedge clk);
    assert(LOW, {3'b000, i_rs1_id_ex}, LOW, D_CNT_RST_V + 9'd31); // 62
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // rs2_id_ex
    assert(HIGH, {3'b000, i_rs2_id_ex}, LOW, D_CNT_RST_V + 9'd32); // 63 rs2
    @(negedge clk);
    assert(LOW, {3'b000, i_rs2_id_ex}, LOW, D_CNT_RST_V + 9'd32); // 64
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // rd_id_ex
    assert(HIGH, {3'b000, i_rd_id_ex}, LOW, D_CNT_RST_V + 9'd33); // 65 rd
    @(negedge clk);
    assert(LOW, {3'b000, i_rd_id_ex}, LOW, D_CNT_RST_V + 9'd33); // 66
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // control signals from MEM stage
    assert(HIGH, {4'h0, LOW, HIGH, HIGH, HIGH}, LOW, D_CNT_RST_V + 9'd34);
     // 67 control byte
    @(negedge clk);
    assert(LOW, {4'h0, LOW, HIGH, HIGH, HIGH}, LOW, D_CNT_RST_V + 9'd34);
     // 68 should fail
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // ARes_ex_mem debug data
    assert(HIGH, 8'hAA, LOW, D_CNT_RST_V + 9'd35); // 69 byte 0
    @(negedge clk);
    assert(LOW, 8'hAA, LOW, D_CNT_RST_V + 9'd35); // 70
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd36); // 71 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd36); // 72
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd37); // 73 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd37); // 74
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd38); // 75 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd38); // 76
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // wd_dm_ex_mem debug data
    assert(HIGH, 8'hBB, LOW, D_CNT_RST_V + 9'd39); // 77 byte 0
    @(negedge clk);
    assert(LOW, 8'hBB, LOW, D_CNT_RST_V + 9'd39); // 78
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd40); // 79 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd40); // 80
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd41); // 81 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd41); // 82
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd42); // 83 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd42); // 84
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // i_rd_ex_mem and i_funct3_ex_mem send
    assert(HIGH, {i_rd_ex_mem, i_funct3_ex_mem}, LOW,
     D_CNT_RST_V + 9'd43); // 85 rd and funct3 byte
    @(negedge clk);
    assert(LOW, {i_rd_ex_mem, i_funct3_ex_mem}, LOW,
     D_CNT_RST_V + 9'd43); // 86
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // MemWrite_mem_wb and MemtoReg_mem_wb and RegWrite_mem_wb
    assert(HIGH, {5'b00000,i_MemWrite_mem_wb , i_MemtoReg_mem_wb,
    i_RegWrite_mem_wb}, LOW, D_CNT_RST_V + 9'd44); // 87 control byte
    @(negedge clk);
    assert(LOW, {5'b00000, i_MemWrite_mem_wb, i_MemtoReg_mem_wb,
      i_RegWrite_mem_wb}, LOW, D_CNT_RST_V + 9'd44); // 88
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    //i_dm_rd_mem_wb debug data
    assert(HIGH, 8'h44, LOW, D_CNT_RST_V + 9'd45); // 89 byte 0
    @(negedge clk);
    assert(LOW, 8'h44, LOW, D_CNT_RST_V + 9'd45); // 90
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h33, LOW, D_CNT_RST_V + 9'd46); // 91 byte 1
    @(negedge clk);
    assert(LOW, 8'h33, LOW, D_CNT_RST_V + 9'd46); // 92
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h22, LOW, D_CNT_RST_V + 9'd47); // 93 byte 2
    @(negedge clk);
    assert(LOW, 8'h22, LOW, D_CNT_RST_V + 9'd47); // 94
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h11, LOW, D_CNT_RST_V + 9'd48); // 95 byte 3
    @(negedge clk);
    assert(LOW, 8'h11, LOW, D_CNT_RST_V + 9'd48); // 96
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // ARes_mem_wb debug data
    assert(HIGH, 8'hCC, LOW, D_CNT_RST_V + 9'd49); // 97 byte 0
    @(negedge clk);
    assert(LOW, 8'hCC, LOW, D_CNT_RST_V + 9'd49); // 98
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd50); // 99 byte 1
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd50); // 100
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd51); // 101 byte 2
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd51); // 102
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h00, LOW, D_CNT_RST_V + 9'd52); // 103 byte 3
    @(negedge clk);
    assert(LOW, 8'h00, LOW, D_CNT_RST_V + 9'd52); // 104
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // i_rd_mem_wb and i_funct3_mem_wb send
    assert(HIGH, {i_rd_mem_wb, i_funct3_mem_wb}, LOW,
     D_CNT_RST_V + 9'd53); // 105 rd and funct3 byte
    @(negedge clk);
    assert(LOW, {i_rd_mem_wb, i_funct3_mem_wb}, LOW,
     D_CNT_RST_V + 9'd53); // 106
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    // i_wd_dm_lh_mem_wb debug data
    assert(HIGH, 8'h66, LOW, D_CNT_RST_V + 9'd54); // 107 byte 0
    @(negedge clk);
    assert(LOW, 8'h66, LOW, D_CNT_RST_V + 9'd54); // 108
    i_tx_done = HIGH;
    @(negedge clk);
    i_tx_done = LOW;

    assert(HIGH, 8'h55, LOW, D_CNT_RST_V + 9'd55); // 109 byte 1
    @(negedge clk);

    assert(LOW, 8'h55, LOW, D_CNT_RST_V + 9'd55); // 110
    i_tx_done = HIGH;
    @(negedge clk);
    // at this point state should change to REGISTERS_S
    i_tx_done = LOW;

    assert(LOW, 8'h55, LOW, 9'd4); // 110 state changed, no start tx
    @(negedge clk);
    assert(LOW, 8'h55, LOW, 9'd4); // 111
    i_tx_done = HIGH;

    i_rdata_d = 32'h0000_0001; // x1
    @(negedge clk);
    i_tx_done = LOW;

    // send all registers debug data
    aux_cnt = 5;
    for(i = 0; i < 31; i = i + 1) begin
      
      assert(HIGH, i_rdata_d[7:0], LOW, aux_cnt); //byte 0, 112 + i
      @(negedge clk);
      assert(LOW, i_rdata_d[7:0], LOW, aux_cnt); // 113 + i
      i_tx_done = HIGH;
      @(negedge clk);
      i_tx_done = LOW;

      aux_cnt = aux_cnt + 1;
      assert(HIGH, i_rdata_d[15:8], LOW, aux_cnt); //byte 1. 114 + i
      @(negedge clk);
      assert(LOW, i_rdata_d[15:8], LOW, aux_cnt); // 115 + i
      i_tx_done = HIGH;
      @(negedge clk);
      i_tx_done = LOW;

      aux_cnt = aux_cnt + 1;
      assert(HIGH, i_rdata_d[23:16], LOW, aux_cnt); //byte 2 // 116 + i
      @(negedge clk);
      assert(LOW, i_rdata_d[23:16], LOW, aux_cnt); // 117 + i
      i_tx_done = HIGH;
      @(negedge clk);
      i_tx_done = LOW;

      aux_cnt = aux_cnt + 1;
      assert(HIGH, i_rdata_d[31:24], LOW, aux_cnt); //byte 3. 118 + i
      @(negedge clk);
      assert(LOW, i_rdata_d[31:24], LOW, aux_cnt); // 119 + i
      i_tx_done = HIGH;
      i_rdata_d = i_rdata_d + 1; // next register value
      @(negedge clk);
      i_tx_done = LOW;
      aux_cnt = aux_cnt + 1;
    end

    // at this point state should change to DMEM_S
    aux_cnt = D_CNT_RST_V;
    assert(LOW, i_rdata_d[07:00], LOW, aux_cnt); // Start low, next state
    @(negedge clk);
    assert(LOW, i_rdata_d[07:00], LOW, aux_cnt); // next will start dmem
    i_tx_done = HIGH;

    @(negedge clk);
    i_tx_done = LOW;

    // send all dmem debug data
    aux_cnt = D_CNT_RST_V + 1;
    for(i = 0; i < 64; i = i + 1) begin
      assert(HIGH, i_dm_debug_rd[7:0], LOW, aux_cnt); //byte 0
      @(negedge clk);
      assert(LOW, i_dm_debug_rd[7:0], LOW, aux_cnt);
      i_tx_done = HIGH;
      @(negedge clk);
      i_tx_done = LOW;

      aux_cnt = aux_cnt + 1;
      assert(HIGH, i_dm_debug_rd[15:8], LOW, aux_cnt); //byte 1
      @(negedge clk);
      assert(LOW, i_dm_debug_rd[15:8], LOW, aux_cnt);
      i_tx_done = HIGH;
      @(negedge clk);
      i_tx_done = LOW;

      aux_cnt = aux_cnt + 1;
      assert(HIGH, i_dm_debug_rd[23:16], LOW, aux_cnt); //byte 2
      @(negedge clk);
      assert(LOW, i_dm_debug_rd[23:16], LOW, aux_cnt);
      i_tx_done = HIGH;
      @(negedge clk);
      i_tx_done = LOW;

      aux_cnt = aux_cnt + 1;
      assert(HIGH, i_dm_debug_rd[31:24], LOW, aux_cnt); //byte 3
      @(negedge clk);
      assert(LOW, i_dm_debug_rd[31:24], LOW, aux_cnt);
      i_tx_done = HIGH;
      @(negedge clk);
      i_tx_done = LOW;
      aux_cnt = aux_cnt + 1;
    end

    // after all dmem sent, state should go to DONE_S
    assert(LOW, i_dm_debug_rd[7:0], LOW, D_CNT_RST_V); // changing state
    @(negedge clk);
    assert(LOW, i_dm_debug_rd[7:0], HIGH, D_CNT_RST_V); // dbg done high
    
    @(negedge clk);
    assert(LOW, i_dm_debug_rd[7:0], LOW, D_CNT_RST_V); // IDLE state again

    @(negedge clk);
    $display("debug testbench ended.");
    $finish;
  end
endmodule