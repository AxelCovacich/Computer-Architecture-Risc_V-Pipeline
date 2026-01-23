  `timescale 10ps / 10ps

  module im_rewriter_tb;

  /* PREPARATION */
  // constants for I/O for uut
  // number of bits of data received per rx
  localparam NB_DATA = 8;
  // number of bits of word to operate with by default
  localparam NB_WORD = 32;
  // number of bits of instr_ram address to operate with by default
  localparam NB_ADDR = 6;
  
  // I/O for UUT
  reg clk, i_rst;
  /* uart_rx related */
  // input data incoming
  reg [NB_DATA-1:0] i_rx_data;
  // rdy-to-consume flag
  reg i_rx_data_rdy;
  /* global_fsm related */
  // expected high when receiving newer instructions is required
  reg i_rw_im_req;
  // alerts when the rewriting of the instr_ram was completed 
  wire o_rw_im_done;
  /* pipeline related */
  // pc & halt resetter (ctrl); needed after the rewrite of the instr_ram
  wire o_rst_rw_im;
  // shall contain the instr_ram address to rewrite
  wire [NB_ADDR-1:0] o_im_addr_cnt;
  // data word to (re)write on certain instr_ram address
  wire [NB_WORD-1:0] o_wd_im;
  // ctrl for mux that switches between pc and rw addresses
  wire o_instr_load;
  // write enable for the instr_ram
  wire o_we_im;
  // constants to use on TVG
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  localparam ZERO_BYTE = 8'b00000000;
  localparam HALT_BYTE = 8'b00001011; // opcode of HALT instruction
  localparam ZERO_WORD = 32'h00000000;
  localparam ZERO_ADDR = 6'b000000;
  localparam IM_ADDR_CNT_RST_V = {NB_ADDR{1'b1}};
  localparam IM_ADDR_CNT_ZERO_V = {NB_ADDR{1'b0}};
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  IM_rewriter uut (
    .clk(clk), .i_rst(i_rst),
    /* uart_rx related */
    .i_rx_data(i_rx_data),
    .i_rx_data_rdy(i_rx_data_rdy),
    /* global_fsm related */
    .i_rw_im_req(i_rw_im_req),
    .o_rw_im_done(o_rw_im_done),
    /* pipeline related */
    .o_rst_rw_im(o_rst_rw_im),
    .o_im_addr_cnt(o_im_addr_cnt),
    .o_wd_im(o_wd_im),
    .o_instr_load(o_instr_load),
    .o_we_im(o_we_im)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_o_rw_im_done,
      input exp_o_rst_rw_im,
      input [NB_ADDR-1:0]e_o_im_addr_cnt,
      input [NB_WORD-1:0] exp_o_wd_im,
      input exp_o_instr_load,
      input exp_o_we_im
    );
    begin
      assert_n = assert_n + 1;
      if(o_rw_im_done !== exp_o_rw_im_done ||
         o_rst_rw_im !== exp_o_rst_rw_im ||
         o_im_addr_cnt !== e_o_im_addr_cnt ||
         o_wd_im !== exp_o_wd_im ||
         o_instr_load !== exp_o_instr_load ||
         o_we_im !== exp_o_we_im
        )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("rw_im_done = %b (exp: %b)", o_rw_im_done, exp_o_rw_im_done);
        $display("rst_rw_im = %b (exp: %b)", o_rst_rw_im, exp_o_rst_rw_im);
        $display("im_addr_cnt = %b (exp: %b)", o_im_addr_cnt, e_o_im_addr_cnt);
        $display("wd_im = %h (exp: %h)", o_wd_im, exp_o_wd_im);
        $display("instr_load = %b (exp: %b)", o_instr_load, exp_o_instr_load);
        $display("we_im = %b (exp: %b)", o_we_im, exp_o_we_im);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("IM_rewriter testbench started. On failure, attend the one",
    " with lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = HIGH;
    i_rx_data = ZERO_BYTE;
    i_rx_data_rdy = LOW;
    i_rw_im_req = LOW;
    repeat (5) @(negedge clk);

    assert(LOW, LOW, IM_ADDR_CNT_RST_V, ZERO_WORD, LOW, LOW);    // 0	
		
    i_rst = LOW;
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_RST_V, ZERO_WORD, LOW, LOW);    // 1

    // request rewriting of instr_ram
    i_rw_im_req = HIGH;
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_RST_V, ZERO_WORD, HIGH, LOW);    // 2

    //wait one cycle
    i_rw_im_req = LOW;
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_RST_V, ZERO_WORD, HIGH, LOW);    // 3

    // simulate rx_done
    i_rx_data = 8'hEE; // byte 0
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = 8'hBB; // byte 1
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = 8'hEE; // byte 2
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = 8'hBB; // byte 3
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    i_rx_data_rdy = LOW;

    //WRITE WORD CYCLE
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_ZERO_V, 32'hBB_EE_BB_EE, HIGH, HIGH);    // 4

    // Back to LET_GO_BYTE_S
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_ZERO_V, 32'hBB_EE_BB_EE, HIGH, LOW);    // 5

    // Send another word (0xDE_AD_BE_EF)
    i_rx_data = 8'hEF; // byte 0
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_ZERO_V, 32'hBB_EE_BB_EF, HIGH, LOW);    // 6

    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = 8'hBE; // byte 1
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_ZERO_V, 32'hBB_EE_BE_EF, HIGH, LOW);    // 7

    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = 8'hAD; // byte 2
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_ZERO_V, 32'hBB_AD_BE_EF, HIGH, LOW);    // 8

    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = 8'hDE; // byte 3
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, IM_ADDR_CNT_ZERO_V, 32'hDE_AD_BE_EF, HIGH, LOW);    // 9
    i_rx_data_rdy = LOW;

    //WRITE WORD CYCLE
    @(negedge clk);
    assert(LOW, LOW, 6'b000001, 32'hDE_AD_BE_EF, HIGH, HIGH);    // 10

    // Back to LET_GO_BYTE_S
    @(negedge clk);
    assert(LOW, LOW, 6'b000001, 32'hDE_AD_BE_EF, HIGH, LOW);    // 11

    //Halt instruction received
    i_rx_data = HALT_BYTE; // byte 0, halt opcode
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, 6'b000001, 32'hDE_AD_BE_0B, HIGH, LOW);    // 12

    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = ZERO_BYTE; // byte 1
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, 6'b000001, 32'hDE_AD_00_0B, HIGH, LOW);    // 13

    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = ZERO_BYTE; // byte 2
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, 6'b000001, 32'hDE_00_00_0B, HIGH, LOW);    // 14

    i_rx_data_rdy = LOW;
    @(negedge clk);
    i_rx_data = ZERO_BYTE; // byte 3
    i_rx_data_rdy = HIGH;
    @(negedge clk);
    assert(LOW, LOW, 6'b000001, 32'h00_00_00_0B, HIGH, LOW);    // 15

    i_rx_data_rdy = LOW;

    //writing cycle
    @(negedge clk);
    assert(LOW, LOW, 6'b000010, 32'h00_00_00_0B, HIGH, HIGH);    // 16

    // WAIT_RX_IDLE_S state
    @(negedge clk);
    assert(LOW, LOW, 6'b000010, 32'h00_00_00_0B, HIGH, LOW);    // 17

    // done state should be reached now
    @(negedge clk);
    assert(HIGH, HIGH, IM_ADDR_CNT_RST_V, 32'h00_00_00_0B, LOW, LOW);    // 18

    @(negedge clk);
    $display("IM_rewriter testbench finished.");
    $finish;
  end
endmodule