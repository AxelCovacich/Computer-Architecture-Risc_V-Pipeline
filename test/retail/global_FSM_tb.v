`timescale 10ps / 10ps

module global_FSM_tb;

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
  // incoming input data
  reg [NB_DATA-1:0] i_rx_data;
  // data-ready-to-consume flag
  reg i_rx_data_rdy;
  /* pipeline related */
  // stays high when a HALT instruction leaves the pipeline
  reg i_halt_left;
  // global write enable
  wire o_we;
  /* im_rewriter related */
  // goes high when receiving newer instructions is required
  wire o_rw_im_req;
  // alerts when the rewriting of the instr_ram was completed 
  reg i_rw_im_done;
  /* debug related */
  // goes high when sending debug data is required
  wire o_dbg_req;
  // alerts when the debugging data was already sent
  reg i_dbg_done;
  // constants to use on TVG
  // cmd codes (received through uart_rx)
  localparam STEP_CMD = 8'b10100101;
  localparam RUN_CMD = 8'b01011010;
  localparam RW_IM_CMD = 8'b00111100;
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;

  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  global_FSM uut (
    .clk(clk),
    .i_rst(i_rst),
    .i_rx_data(i_rx_data),
    .i_rx_data_rdy(i_rx_data_rdy),
    .i_halt_left(i_halt_left),
    .o_we(o_we),
    .o_rw_im_req(o_rw_im_req),
    .i_rw_im_done(i_rw_im_done),
    .o_dbg_req(o_dbg_req),
    .i_dbg_done(i_dbg_done)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_o_we,
      input exp_o_rw_im_req,
      input exp_o_dbg_req
    );
    begin
      assert_n = assert_n + 1;
      if( o_we !== exp_o_we || o_rw_im_req !== exp_o_rw_im_req ||
          o_dbg_req !== exp_o_dbg_req )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display(" o_we = %b (exp: %b)", o_we, exp_o_we);
        $display(" o_rw_im_req = %b (exp: %b)", o_rw_im_req, exp_o_rw_im_req);
        $display(" o_dbg_req = %b (exp: %b)", o_dbg_req, exp_o_dbg_req);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("global_FSM testbench started. On failure, attend the one with",
    " lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = 1;
    repeat (5) @(negedge clk);
    assert(LOW, LOW, LOW);    // 0

    i_rst = 0;
    #1 i_rx_data_rdy = 0;
    #1 i_halt_left = 0;
    #1 i_rw_im_done = 0;
    #1 i_dbg_done = 0;
    @(negedge clk);
    assert(LOW, LOW, HIGH);   // 1: dbg_req high after reset

    // simulate debug done
    #1 i_dbg_done = 1;
    @(negedge clk);
    assert(LOW, LOW, LOW);    // 2: dbg_req low after dbg

    // send STEP command
    #1 i_rx_data = STEP_CMD;
    #1 i_rx_data_rdy = 1;
    #1 i_dbg_done = 0;
    @(negedge clk);
    assert(HIGH, LOW, LOW);   // 3: we high after STEP cmd

    // next cycle: we low, dbg_req high
    #1 i_rx_data_rdy = 0;
    @(negedge clk);
    assert(LOW, LOW, HIGH);    // 4: dbg_req high after STEP

    i_dbg_done = 1;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 5: dbg_req low after dbg 

    //another step
    #1 i_rx_data = STEP_CMD;
    #1 i_rx_data_rdy = 1;
    #1 i_dbg_done = 0;
    @(negedge clk);
    assert(HIGH, LOW, LOW);    // 6: we high after STEP cmd

    i_dbg_done = 1;
    #1 i_rx_data_rdy = 0;
    @(negedge clk);
    assert(LOW, LOW, HIGH);    // 7: dbg_req high after STEP

    i_dbg_done = 1;
    @(negedge clk);
    assert(LOW, LOW, LOW);    // 8: dbg_req low after dbg

    // Run command
    #1 i_rx_data = RUN_CMD;
    #1 i_rx_data_rdy = 1;
    #1 i_dbg_done = 0;
    @(negedge clk);
    assert(HIGH, LOW, LOW);    // 9: we high after RUN cmd

    // simulate halt left while running
    #1 i_halt_left = 1;
    #1 i_rx_data_rdy = 0;
    @(negedge clk);
    assert(LOW, LOW, HIGH);    // 10: dbg_req high after halt

    i_dbg_done = 1;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 11: dbg_req low after dbg
    // RW_IM command
    #1 i_rx_data = RW_IM_CMD;
    #1 i_rx_data_rdy = 1;
    #1 i_halt_left = 1;
    #1 i_dbg_done = 0;
    @(negedge clk);
    assert(LOW, HIGH, LOW);    // 12: rw_im_req high after RW_IM cmd

    // simulate im_rewriter done
    #1 i_rw_im_done = 1;
    #1 i_rx_data_rdy = 0;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 13: rw_im_req low after im_rewriter done

    // commands ignored while rx_data_rdy not ready
    #1 i_rw_im_done = 0;
    #1 i_rx_data = RW_IM_CMD;
    #1 i_rx_data_rdy = 0;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 14: nothing happens

    i_rx_data = STEP_CMD;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 15: nothing happens
    i_rx_data = RUN_CMD;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 16: nothing happens

    // run and step after halt left
    #1 i_halt_left = 1;
    #1 i_rx_data = STEP_CMD;
    #1 i_rx_data_rdy = 1;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 17: nothing happens

    #1 i_rx_data = RUN_CMD;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 18: nothing happens

    // reset the FSM and try rw_im, should be pristine
    #1 i_rst = 1;
    #1 i_rx_data_rdy = 0;
    #1 i_halt_left = 0;
    @(negedge clk);
    assert(LOW, LOW, LOW);    // 19

    i_rst = 0;
    @(negedge clk);
    assert(LOW, LOW, HIGH);    // 20: After reset, debug is forced

    #1 i_dbg_done = 1;
    @(negedge clk);
    assert(LOW, LOW, LOW);     // 21: dbg_req low after dbg

    // now rw_im should be accepted as pristine
    #1 i_rx_data = RW_IM_CMD;
    #1 i_rx_data_rdy = 1;
    #1 i_dbg_done = 0;
    @(negedge clk);
    assert(LOW, HIGH, LOW);     // 22 : rw_im_req high after RW_IM cmd

    $display("global_FSM testbench finished.");
    $finish;
  end
endmodule