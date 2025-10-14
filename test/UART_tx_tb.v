`timescale 10ps / 10ps

/*  
* Some clarifications: it might be seen some "magic numbers" in the TVG on how many negedges await
*  and so on. This was done conscientiously, as we are testing the module using its default
*  parameters values. So those numbers were calculated "by hand" and there's no need to provide a
*  runtime calculus, as this module doesn't accept parameters, hence everything is fixed.
*/
module UART_tx_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_DATA = 8; 
  // I/O for UUT
  reg clk, i_brg_tick, i_rst, i_tx_start;
  reg [NB_DATA-1:0] i_tx_data;
  wire o_tx, o_tx_done;
  // constants to use on TVG
  localparam LOW_S = 0; 
  localparam HIGH_S = 1;
  localparam ZERO_V = 0;
  localparam [NB_DATA-1:0] EXAMPLE_TX_DATA_V = 8'b01010101;
  // next hardcoded values are being based on the UART_tx instantiation with default params values
  localparam NB_OS_COUNTER = 4;
  localparam NB_CBI_COUNTER = 3;
  // possible cyclic states of the FSM
  localparam IDLE_S = 2'b00;
  localparam START_S = 2'b01;
  localparam DATA_S = 2'b10;
  localparam STOP_S = 2'b11;
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  // this mimics a baud_rate_generator output, instantiated with its default params values
  initial i_brg_tick = 0;
  always begin
    repeat(39) @(negedge clk);
    i_brg_tick = 1;
    @(negedge clk);
    i_brg_tick = 0;
  end  
  
  /* UNIT UNDER TEST */
  UART_tx uut (
    .clk(clk),
    .i_brg_tick(i_brg_tick),
    .i_rst(i_rst),
    .i_tx_start(i_tx_start),
    .i_tx_data(i_tx_data),
    .o_tx(o_tx),
    .o_tx_done(o_tx_done)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_tx,
      input exp_tx_done,
      input [1:0] exp_state,
      input [NB_OS_COUNTER-1:0] exp_os_counter,
      input [NB_CBI_COUNTER-1:0] exp_cbi_counter
    );
    begin
      assert_n = assert_n + 1;
      if((o_tx !== exp_tx) ||
        (o_tx_done !== exp_tx_done) ||
        (uut.state !== exp_state) ||
        (uut.os_counter !== exp_os_counter) ||
        (uut.cbi_counter !== exp_cbi_counter))
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display(" o_tx = %b (exp: %b)", o_tx, exp_tx);
        $display(" o_tx_done = %b (exp: %b)", o_tx_done, exp_tx_done);
        $display(" uut.state = %b (exp: %b)", uut.state, exp_state);
        $display(" uut.os_counter = %d (exp: %d)", uut.os_counter, exp_os_counter);
        $display(" uut.cbi_counter = %d (exp: %d)", uut.cbi_counter, exp_cbi_counter);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("UART tx testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values 
    #1 i_tx_start = LOW_S;
    i_tx_data = EXAMPLE_TX_DATA_V;
    i_rst = LOW_S;
    @(negedge i_brg_tick);
    
    /* reset behavior */
    i_rst = HIGH_S;
    @(negedge i_brg_tick);
    assert(HIGH_S, HIGH_S, IDLE_S, ZERO_V, ZERO_V); // 0
    @(negedge i_brg_tick);
    assert(HIGH_S, HIGH_S, IDLE_S, ZERO_V, ZERO_V); // 1
    i_rst = LOW_S;
    @(negedge i_brg_tick);
    assert(HIGH_S, HIGH_S, IDLE_S, ZERO_V, ZERO_V); // 2
    
    /* idle state behavior */
    i_tx_start = HIGH_S;
    @(negedge i_brg_tick);
    // 1 i_brg_tick of delay before actually starting the process of sending the data
    assert(HIGH_S, LOW_S, START_S, ZERO_V, ZERO_V); // 3
    // we just want to send one byte, not an array of them
    i_tx_start = LOW_S;
    
    /* start bit transmission */
    @(negedge i_brg_tick);
    assert(LOW_S, LOW_S, START_S, 1, ZERO_V); // 4
    @(negedge i_brg_tick);
    assert(LOW_S, LOW_S, START_S, 2, ZERO_V); // 5
    repeat(13)
      @(negedge i_brg_tick);
    // at the edge of switching to the next state    
    assert(LOW_S, LOW_S, START_S, 15, ZERO_V); // 6
    @(negedge i_brg_tick);
    assert(LOW_S, LOW_S, DATA_S, ZERO_V, ZERO_V); // 7
    
    /* data bit transmission */
    @(negedge i_brg_tick);
    // first bit (1)
    assert(HIGH_S, LOW_S, DATA_S, 1, ZERO_V); // 8
    @(negedge i_brg_tick);
    assert(HIGH_S, LOW_S, DATA_S, 2, ZERO_V); // 9
    repeat(13)
      @(negedge i_brg_tick);   
    assert(HIGH_S, LOW_S, DATA_S, 15, ZERO_V); // 10
    @(negedge i_brg_tick);
    // at the edge of switching to transmit the next bit
    assert(HIGH_S, LOW_S, DATA_S, 0, 1); // 11
    @(negedge i_brg_tick);
    // second bit (0)
    assert(LOW_S, LOW_S, DATA_S, 1, 1); // 12
    repeat(14)
      @(negedge i_brg_tick);
    assert(LOW_S, LOW_S, DATA_S, 15, 1); // 13
    @(negedge i_brg_tick);
    // at the edge of switching to transmit the next bit
    assert(LOW_S, LOW_S, DATA_S, 0, 2); // 14
    @(negedge i_brg_tick);
    // third bit (1)
    assert(HIGH_S, LOW_S, DATA_S, 1, 2); // 15
    // let the time pass, until the edge of switching to transmit the stop bit
    repeat(94)
      @(negedge i_brg_tick);
    assert(LOW_S, LOW_S, DATA_S, 15, 7); // 16
    @(negedge i_brg_tick);
    assert(LOW_S, LOW_S, STOP_S, ZERO_V, ZERO_V); // 17
    
    /* stop bit transmission */
    @(negedge i_brg_tick);
    assert(HIGH_S, LOW_S, STOP_S, 1, ZERO_V); // 18
    @(negedge i_brg_tick);
    assert(HIGH_S, LOW_S, STOP_S, 2, ZERO_V); // 19
    repeat(13)
      @(negedge i_brg_tick);
    // at the edge of switching to the next state
    assert(HIGH_S, LOW_S, STOP_S, 15, ZERO_V); // 20
    @(negedge i_brg_tick);
    assert(HIGH_S, LOW_S, IDLE_S, ZERO_V, ZERO_V); // 21
    // back to idle
    @(negedge i_brg_tick);
    assert(HIGH_S, HIGH_S, IDLE_S, ZERO_V, ZERO_V); // 22
    // i_tx_start is still in LOW_S, so nothing shall change
    @(negedge i_brg_tick);
    assert(HIGH_S, HIGH_S, IDLE_S, ZERO_V, ZERO_V); // 23
    
    $display("UART tx testbench finished.");
    $finish;
  end
endmodule
