`timescale 10ps / 10ps

module top_layer_tb;
  /* PREPARATION */
  // constants for I/O for uut
  
  // number of bits of word to operate with by default
  localparam NB_WORD = 32;
  // number of bits of the persisted control signals, bundled
  localparam NB_PERSISTED_CTRL_SIGNALS = 6;
  // number of bits for the rs1, rs2, and rd instruction fields
  localparam NB_FIELDS = 5;
  // number of bits for the funct3 instruction field
  localparam NB_FUNCT3 = 3;  
  // number of bits for the ALU operation code
  localparam NB_ALU_OPCODE = 4;
  // number of bits for the forwarding control signals on muxes
  localparam NB_FW = 2;
  // number of bits of the general debug counter to operate with by default
  localparam NB_D_CNT = 9;
  // number of bits of instr_ram address to operate with by default
  localparam NB_ADDR = 6;
  // number of bits in a byte
  localparam NB_BYTE = 8;

  // I/O for UUT
  reg clk;
  reg i_rst;
  reg i_rx_data_rdy;
  reg[NB_BYTE-1:0] i_rx_data;
  
  // constants to use on TVG
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  localparam ZERO_V = {NB_WORD{1'b0}};
  localparam FOUR_V = 32'd4;
  localparam FILLER_V = 32'h00000013;
  // d_cnt related
  localparam D_CNT_RST_V = {NB_D_CNT{1'b0}};
  //IM_rewriter related
  localparam IM_ADDR_CNT_RST_V = {NB_ADDR{1'b1}};
  // cmd codes (received through uart_rx)
  localparam STEP_CMD = 8'b10100101;
  localparam RUN_CMD = 8'b01011010;
  localparam RW_IM_CMD = 8'b00111100;
  // variables to use on TVG
  integer assert_n = -1;
  integer instr_cnt = 0;
  integer pos_clk_n = 0;
  integer debuging = 0;
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  top_layer uut (
    .clk(clk),
    .i_rst(i_rst),
    .i_rx_data_rdy(i_rx_data_rdy),
    .i_rx_data(i_rx_data)
  );
  
  always @(posedge clk) begin
    if (!debuging) begin

        if (!i_rst) begin
            
            $display("CLK=%0d | PC=%h | INSTR=%h | x1=%0d x2=%0d x3=%0d x4=%0d x5=%0d x6=%0d x7=%0d | ",
                pos_clk_n,
                uut.w_pc_q,
                uut.w_instr,
                uut.registers.regs[1],
                uut.registers.regs[2],
                uut.registers.regs[3],
                uut.registers.regs[4],
                uut.registers.regs[5],
                uut.registers.regs[6],
                uut.registers.regs[7]
            );
            pos_clk_n = pos_clk_n + 1;

            // Halt unit
            $display("  HALT UNIT: halt_left=%b if_id_flush_halt=%b",
                uut.halt.o_halt_left,
                uut.halt.o_if_id_flush_halt
            );
            
            // Data memory read/write monitoring
            if (uut.w_MemRead_ex_mem) begin
                $display("  DATA READ: addr=%0d data=%0d",
                    uut.w_ARes_ex_mem[7:2],
                    uut.w_dm_rd
                );
            end
            if (uut.w_MemWrite_ex_mem) begin
                $display("  DATA WRITE: addr=%0d data=%0d",
                    uut.w_ARes_ex_mem[7:2],
                    uut.w_wd_dm_ex_mem
                );
            end

            //IF-ID register monitoring
            $display("  IF/ID: pc=%h instr=%h",
                uut.if_id_register.o_pc_q,
                uut.if_id_register.o_instr_q
            );

            //Flush signals monitoring
            $display("  FLUSH SIGNAL: IF_Flush=%b",
                uut.if_id_register.i_IF_Flush
            );

            //Hazard detection unit monitoring
            $display("  HAZARD DETECTION UNIT: PCWrite=%b IF_IDWrite=%b Bubble=%b",
                uut.hazard_detection.o_pc_write,
                uut.hazard_detection.o_if_id_write,
                uut.hazard_detection.o_id_ex_bubble
            );

            //control signals monitoring
            $display("  CONTROL SIGNALS: RegWrite=%b MemtoReg=%b MemRead=%b MemWrite=%b ALUOp=%b ALUSrc=%b Branch=%b",
                uut.control.o_ALUSrc,
                uut.control.o_MemtoReg,
                uut.control.o_MemRead,
                uut.control.o_MemWrite,
                uut.control.o_ALUOp,
                uut.control.o_ALUSrc,
                uut.control.o_Halt,
                uut.control.o_uses_rs1,
                uut.control.o_uses_rs2,
                uut.control.o_pc_src,
                uut.control.o_jump
            );

            //ID-EX register monitoring
            $display("  ID/EX: RegWrite=%b MemtoReg=%b MemRead=%b MemWrite=%b ALUsrc=%b ALUOp=%b rd=%0d rs1=%0d rs2=%0d imm=%0d funct3=%b funct7_5=%b read_data_1=%0d read_data_2=%0d",
                uut.id_ex_register.o_RegWrite_q,
                uut.id_ex_register.o_MemtoReg_q,
                uut.id_ex_register.o_MemRead_q,
                uut.id_ex_register.o_MemWrite_q,
                uut.id_ex_register.o_ALUSrc_q,
                uut.id_ex_register.o_ALUOp_q,
                uut.id_ex_register.o_rd_q,
                uut.id_ex_register.o_rs1_q,
                uut.id_ex_register.o_rs2_q,
                uut.id_ex_register.o_imm_q,
                uut.id_ex_register.o_funct3_q,
                uut.id_ex_register.o_funct7_5_q,
                uut.id_ex_register.o_read_data_1_q,
                uut.id_ex_register.o_read_data_2_q
            );

            //ALU control monitoring

            if(uut.alu_control.o_ALU_operation == 4'b0000)
                $display("  ALU OPERATION: AND");
            else if(uut.alu_control.o_ALU_operation == 4'b0001)
                $display("  ALU OPERATION: OR");
            else if(uut.alu_control.o_ALU_operation == 4'b0010)
                $display("  ALU OPERATION: ADD");
            else if(uut.alu_control.o_ALU_operation == 4'b0110)
                $display("  ALU OPERATION: SUB");

            //Forwarding unit monitoring
            if(uut.forwarding.o_fw_0 == 2'b00)
                $display("  FORWARDING UNIT: Forward0(rs1-branch)= NULL");
            else if(uut.forwarding.o_fw_0 == 2'b10)
                $display("  FORWARDING UNIT: Forward0(rs1-branch)= EX_MEM");
            else if(uut.forwarding.o_fw_0 == 2'b01)
                $display("  FORWARDING UNIT: Forward0(rs1-branch)= MEM_WB");
            if(uut.forwarding.o_fw_1 == 2'b00)
                $display("  FORWARDING UNIT: Forward1(rs2-branch)= NULL");
            else if(uut.forwarding.o_fw_1 == 2'b10)
                $display("  FORWARDING UNIT: Forward1(rs2-branch)= EX_MEM");
            else if(uut.forwarding.o_fw_1 == 2'b01)
                $display("  FORWARDING UNIT: Forward1(rs2-branch)= MEM_WB");
            if(uut.forwarding.o_fw_2 == 2'b00)
                $display("  FORWARDING UNIT: Forward2(rs1-ALU)= NULL");
            else if(uut.forwarding.o_fw_2 == 2'b10)
                $display("  FORWARDING UNIT: Forward2(rs1-ALU)= EX_MEM");
            else if(uut.forwarding.o_fw_2 == 2'b01)
                $display("  FORWARDING UNIT: Forward2(rs1-ALU)= MEM_WB");
            if(uut.forwarding.o_fw_3 == 2'b00)
                $display("  FORWARDING UNIT: Forward3(rs2-ALU)= NULL");
            else if(uut.forwarding.o_fw_3 == 2'b10)
                $display("  FORWARDING UNIT: Forward3(rs2-ALU)= EX_MEM");
            else if(uut.forwarding.o_fw_3 == 2'b01)
                $display("  FORWARDING UNIT: Forward3(rs2-ALU)= MEM_WB");

            //EX-MEM register monitoring
            $display("  EX/MEM: RegWrite=%b MemtoReg=%b MemRead=%b MemWrite=%b ALU_res=%0d rd=%0d read_data_2=%0d",
                uut.ex_mem_register.o_RegWrite_q,
                uut.ex_mem_register.o_MemtoReg_q,
                uut.ex_mem_register.o_MemRead_q,
                uut.ex_mem_register.o_MemWrite_q,
                uut.ex_mem_register.o_ALU_res_q,
                uut.ex_mem_register.o_rd_q,
                uut.ex_mem_register.o_wd_dm_q,
                uut.ex_mem_register.o_funct3_q
            );
            //MEM-WB register monitoring
            $display("  MEM/WB: RegWrite=%b MemtoReg=%b dm_rd=%0d ALU_res=%0d rd=%0d",
                uut.mem_wb_register.o_RegWrite_q,
                uut.mem_wb_register.o_MemtoReg_q,
                uut.mem_wb_register.o_dm_rd_q,
                uut.mem_wb_register.o_ALU_res_q,
                uut.mem_wb_register.o_rd_q
            );
        end
    end
  end

  // Auxiliary assertion task; displays message if fails 
  task assert
    (
      input [NB_WORD-1:0] observed,
      input [NB_WORD-1:0] expected,
      input [127:0] msg
    );
    begin
      assert_n = assert_n + 1;
      if(observed !== expected)
      begin
        $display("FAIL #%d: ", assert_n);
        $display("Message: %s", msg);
        $display("Observed= %b (exp: %b)", observed, expected);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("Top layer module testbench started. On failure, attend the one ",
      "with lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = 1;

    repeat(10) @(negedge clk);
    #2000;
    // PC register output should be zero after reset
    assert(uut.pc.o_q, ZERO_V, 
      "PC register o_q should be zero after reset."); // 0
    //IF-ID outputs should be zero after reset
    assert(uut.if_id_register.o_pc_q, ZERO_V, 
      "IF/ID register o_pc_q should be zero after reset."); // 1
    assert(uut.if_id_register.o_instr_q, ZERO_V,
      "IF/ID register o_instr_q should be zero after reset."); // 2

    // Halt unit outputs should be zero after reset
    assert(uut.halt.o_if_id_flush_halt, LOW,
      "Halt unit o_if_id_flush_halt should be zero after reset."); // 3
    assert(uut.halt.o_halt_left, LOW,
      "Halt unit o_halt_left should be zero after reset."); // 4

    //ID-EX outputs should be zero after reset
    assert(uut.id_ex_register.o_RegWrite_q, ZERO_V,
      "ID/EX register o_RegWrite_q should be zero after reset."); // 5
    assert(uut.id_ex_register.o_MemtoReg_q, ZERO_V,
      "ID/EX register o_MemtoReg_q should be zero after reset."); // 6
    assert(uut.id_ex_register.o_MemRead_q, ZERO_V,
      "ID/EX register o_MemRead_q should be zero after reset."); // 7
    assert(uut.id_ex_register.o_MemWrite_q, ZERO_V,
      "ID/EX register o_MemWrite_q should be zero after reset."); // 8
    assert(uut.id_ex_register.o_ALUOp_q, ZERO_V,
      "ID/EX register o_ALUOp_q should be zero after reset.");// 9
    assert(uut.id_ex_register.o_read_data_1_q, ZERO_V,
      "ID/EX register o_read_data_1_q should be zero after reset."); // 10
    assert(uut.id_ex_register.o_read_data_2_q, ZERO_V,
      "ID/EX register o_read_data_2_q should be zero after reset."); // 11
    assert(uut.id_ex_register.o_imm_q, ZERO_V,
      "ID/EX register o_imm_q should be zero after reset."); // 12
    assert(uut.id_ex_register.o_funct3_q, ZERO_V,
      "ID/EX register o_funct3_q should be zero after reset."); // 13
    assert(uut.id_ex_register.o_funct7_5_q, ZERO_V,
      "ID/EX register o_funct7_5_q should be zero after reset."); // 14
    assert(uut.id_ex_register.o_rs1_q, ZERO_V,
      "ID/EX register o_rs1_q should be zero after reset."); // 15
    assert(uut.id_ex_register.o_rs2_q, ZERO_V,
      "ID/EX register o_rs2_q should be zero after reset."); // 16
    assert(uut.id_ex_register.o_rd_q, ZERO_V,
      "ID/EX register o_rd_q should be zero after reset."); // 17
    assert(uut.id_ex_register.o_ALUSrc_q, ZERO_V,
      "ID/EX register o_ALUSrc_q should be zero after reset."); // 18
    assert(uut.id_ex_register.o_pc_q, ZERO_V,
      "ID/EX register o_pc_q should be zero after reset."); // 19
    //EX-MEM outputs should be zero after reset
    assert(uut.ex_mem_register.o_RegWrite_q, ZERO_V,
      "EX/MEM register o_RegWrite_q should be zero after reset."); // 20
    assert(uut.ex_mem_register.o_MemtoReg_q, ZERO_V,
      "EX/MEM register o_MemtoReg_q should be zero after reset."); // 21
    assert(uut.ex_mem_register.o_MemRead_q, ZERO_V,
      "EX/MEM register o_MemRead_q should be zero after reset."); // 22
    assert(uut.ex_mem_register.o_MemWrite_q, ZERO_V,
      "EX/MEM register o_MemWrite_q should be zero after reset."); // 23
    assert(uut.ex_mem_register.o_ALU_res_q, ZERO_V,
      "EX/MEM register o_ALU_res_q should be zero after reset."); // 24
    assert(uut.ex_mem_register.o_wd_dm_q, ZERO_V,
      "EX/MEM register o_wd_dm_q should be zero after reset."); // 25
    assert(uut.ex_mem_register.o_rd_q, ZERO_V,
      "EX/MEM register o_rd_q should be zero after reset."); // 26
    assert(uut.ex_mem_register.o_funct3_q, ZERO_V,
      "EX/MEM register o_funct3_q should be zero after reset."); // 27
    //MEM-WB outputs should be zero after reset
    assert(uut.mem_wb_register.o_RegWrite_q, ZERO_V,
      "MEM/WB register o_RegWrite_q should be zero after reset."); // 28
    assert(uut.mem_wb_register.o_MemtoReg_q, ZERO_V,
      "MEM/WB register o_MemtoReg_q should be zero after reset."); // 29
    assert(uut.mem_wb_register.o_MemWrite_q, ZERO_V,
      "MEM/WB register o_MemWrite_q should be zero after reset."); // 30
    assert(uut.mem_wb_register.o_dm_rd_q, ZERO_V,
      "MEM/WB register o_dm_rd_q should be zero after reset."); // 31
    assert(uut.mem_wb_register.o_ALU_res_q, ZERO_V,
      "MEM/WB register o_ALU_res_q should be zero after reset."); // 32
    assert(uut.mem_wb_register.o_rd_q, ZERO_V,
      "MEM/WB register o_rd_q should be zero after reset."); // 33
    assert(uut.mem_wb_register.o_funct3_q, ZERO_V,
      "MEM/WB register o_funct3_q should be zero after reset."); // 34
    assert(uut.mem_wb_register.o_wd_dm_lh_q, ZERO_V[15:0],
      "MEM/WB register o_wd_dm_lh_q should be zero after reset."); // 35
    //debug unit
    assert(uut.debug.o_tx_start, LOW,
      "Debug unit o_tx_start should be zero after reset."); // 36
    assert(uut.debug.o_dbg_done, LOW,
      "Debug unit o_dbg_done should be zero after reset."); // 37
    assert(uut.debug.o_d_cnt,D_CNT_RST_V,
      "Debug unit o_d_cnt should be zero after reset."); // 38
    // global_FSM
    assert(uut.global_fsm.state, 3'b000,
      "Global FSM state should be IDLE_S after reset."); // 39
    assert(uut.global_fsm.o_we, LOW,
      "Global FSM o_we should be LOW after reset."); // 40
    assert(uut.global_fsm.o_rw_im_req, LOW,
      "Global FSM o_rw_im_req should be LOW after reset."); // 41
    assert(uut.global_fsm.o_dbg_req, LOW,
      "Global FSM o_dbg_req should be LOW after reset."); // 42
    // im_rewriter
    assert(uut.im_rewriter.state, 3'b000,
      "IM Rewriter FSM state should be IDLE_S after reset."); // 43
    assert(uut.im_rewriter.o_rw_im_done, LOW,
      "IM Rewriter o_rw_im_done should be LOW after reset."); // 44
    assert(uut.im_rewriter.o_rst_rw_im, LOW,
      "IM Rewriter o_rst_rw_im should be LOW after reset."); // 45
    assert(uut.im_rewriter.o_im_addr_cnt, IM_ADDR_CNT_RST_V,
      "IM Rewriter o_im_addr_cnt should be ZERO_V after reset."); // 46
    assert(uut.im_rewriter.o_instr_load, LOW,
      "IM Rewriter o_instr_load should be LOW after reset."); // 47
    assert(uut.im_rewriter.o_we_im, LOW,
      "IM Rewriter o_we_im should be LOW after reset."); // 48
    @(negedge clk);


    i_rst = 0;
    debuging = 1;
    repeat(3000000) @(negedge clk);
    // Send Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(100) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

     // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    // send another Step command through uart_rx
    i_rx_data_rdy = HIGH;
    i_rx_data = STEP_CMD;
    repeat(10) @(negedge clk);
    i_rx_data_rdy = LOW;
    i_rx_data = ZERO_V[NB_BYTE-1:0];
    repeat(3000000) @(negedge clk);

    $display("Top layer module testbench finished.");
    $finish;
  end
endmodule