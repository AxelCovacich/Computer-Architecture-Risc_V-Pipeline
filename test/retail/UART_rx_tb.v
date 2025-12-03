`timescale 10ps / 10ps

/*  
* Some clarifications: it might be seen some "magic numbers" in the TVG on how many negedges await
*  and so on. This was done conscientiously, as we are testing the module using its default
*  parameters values. So those numbers were calculated "by hand" and there's no need to provide a
*  runtime calculus, as this module doesn't accept parameters, hence everything is fixed.
*/
module UART_rx_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_DATA = 8; 
  // I/O for UUT
  reg clk, i_brg_tick, i_rst, i_rx;
  wire [NB_DATA-1:0] o_rx_data;
  wire o_rx_data_rdy;
  // constants to use on TVG
  localparam LOW_S = 0; 
  localparam HIGH_S = 1;
  localparam ZERO_V = 0;
  // next hardcoded values are being based on the UART_rx instantiation with default params values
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
  UART_rx uut (
    .clk(clk),
    .i_rx(i_rx),
    .i_brg_tick(i_brg_tick),
    .i_rst(i_rst),
    .o_rx_data(o_rx_data),
    .o_rx_data_rdy(o_rx_data_rdy)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_DATA-1:0] exp_rx_data,
      input exp_rx_data_rdy,
      input [1:0] exp_state,
      input [NB_OS_COUNTER-1:0] exp_os_counter,
      input [NB_CBI_COUNTER-1:0] exp_cbi_counter
    );
    begin
      assert_n = assert_n + 1;
      if((o_rx_data !== exp_rx_data) ||
        (o_rx_data_rdy !== exp_rx_data_rdy) ||
        (uut.state !== exp_state) ||
        (uut.os_counter !== exp_os_counter) ||
        (uut.cbi_counter !== exp_cbi_counter))
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display(" o_rx_data = %b (exp: %b)", o_rx_data, exp_rx_data);
        $display(" o_rx_data_rdy = %b (exp: %b)", o_rx_data_rdy, exp_rx_data_rdy);
        $display(" uut.state = %b (exp: %b)", uut.state, exp_state);
        $display(" uut.os_counter = %d (exp: %d)", uut.os_counter, exp_os_counter);
        $display(" uut.cbi_counter = %d (exp: %d)", uut.cbi_counter, exp_cbi_counter);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("UART rx testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    #1 i_rx = HIGH_S;
    i_rst = LOW_S;
    @(negedge i_brg_tick);
    
    /* reset behavior */
    i_rst = HIGH_S;
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, IDLE_S, ZERO_V, ZERO_V); // 0
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, IDLE_S, ZERO_V, ZERO_V); // 1
    i_rst = LOW_S;
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, IDLE_S, ZERO_V, ZERO_V); // 2
    
    /* noise before start bit */
    i_rx = LOW_S;
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, IDLE_S, 1, ZERO_V); // 3
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, IDLE_S, 2, ZERO_V); // 4
    i_rx = HIGH_S;
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, IDLE_S, ZERO_V, ZERO_V); // 5
    
    /* start bit detection */
    i_rx = LOW_S;
    repeat(7)
      @(negedge i_brg_tick);
    // at the edge of switching to the next state: START_S
    assert(ZERO_V, LOW_S, IDLE_S, 7, ZERO_V); // 6
    @(negedge i_brg_tick);
    // we shall be on the next state now
    assert(ZERO_V, LOW_S, START_S, ZERO_V, ZERO_V); // 7
    
    /* START_S behavior */
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, START_S, 1, ZERO_V); // 8
    @(negedge i_brg_tick);
    assert(ZERO_V, LOW_S, START_S, 2, ZERO_V); // 9
    repeat(12)
      @(negedge i_brg_tick);
    // at the edge of switching to the next state: DATA_S
    assert(ZERO_V, LOW_S, START_S, 14, ZERO_V); // 10
    @(negedge i_brg_tick);
    // we shall be on the next state now
    assert(ZERO_V, LOW_S, DATA_S, ZERO_V, ZERO_V); // 11
    
    /* DATA_S behavior */
    // first data bit will be a 1
    i_rx = HIGH_S;
    @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, 1, 1); // 12
    @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, 2, 1); // 13
    @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, 3, 1); // 14
    repeat(12)
      @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, 15, 1); // 15
    @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, ZERO_V, 1); // 16
    // second data bit will be a 0
    i_rx = LOW_S;
    @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, 1, 2); // 17
    @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, 2, 2); // 18
    repeat(13)
      @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, 15, 2); // 19
    @(negedge i_brg_tick);
    assert(8'b00000001, LOW_S, DATA_S, ZERO_V, 2); // 20
    // third data (and all the rest) bit will be a 1
    i_rx = HIGH_S;
    @(negedge i_brg_tick);
    assert(8'b00000101, LOW_S, DATA_S, 1, 3); // 21
    // let's go forward
    repeat(79)
      @(negedge i_brg_tick);
    assert(8'b01111101, LOW_S, DATA_S, ZERO_V, 7); // 22
    // next lapse shall fulfill the whole byte and switch state
    @(negedge i_brg_tick);
    assert(8'b11111101, LOW_S, STOP_S, ZERO_V, ZERO_V); // 23
    
    /* STOP_S behavior */
    @(negedge i_brg_tick);
    assert(8'b11111101, HIGH_S, STOP_S, 1, ZERO_V); // 24
    @(negedge i_brg_tick);
    assert(8'b11111101, HIGH_S, STOP_S, 2, ZERO_V); // 25
    repeat(13)
      @(negedge i_brg_tick);
    // at the edge of switching to the next state: DATA_S
    assert(8'b11111101, HIGH_S, STOP_S, 15, ZERO_V); // 26
    @(negedge i_brg_tick);
    // we shall be on the next state now
    assert(8'b11111101, HIGH_S, IDLE_S, ZERO_V, ZERO_V); // 27
    @(negedge i_brg_tick);
    // o_rx_data_rdy flag shall be low now; not counting oversampling as i_rx === HIGH_S
    assert(8'b11111101, LOW_S, IDLE_S, ZERO_V, ZERO_V); // 28
    
    $display("UART rx testbench finished.");
    $finish;
  end
endmodule
