`timescale 10ps / 10ps

module UART_tx_ALU_8_op_interface_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_DATA = 8;
  // I/O for UUT
  reg clk, i_rst;
  // I/O related to the UART_tx instance
  reg i_tx_done;
  wire [NB_DATA-1:0] o_tx_data;
  wire o_tx_start;
  // I/O related to the ALU_8_op instance
  reg [NB_DATA-1:0] i_result; 
  reg i_zero, i_carry;
  // I/O related to the UART_rx_ALU_8_op_interface instance
  reg i_send_alu_results;
  // constants to use on TVG
  localparam LOW_S = 0; 
  localparam HIGH_S = 1;
  localparam ZERO_V = 0;
  localparam EXAMPLE_RESULT_V = 8'b01010101;
  // possible cyclic states of the FSM
  localparam IDLE_S = 2'b00;
  localparam SEND_RESULT_S = 2'b01;
  localparam SEND_FLAGS_S = 2'b10;
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  UART_tx_ALU_8_op_interface uut (
    .clk(clk),
    .i_rst(i_rst),
    .i_tx_done(i_tx_done),
    .o_tx_data(o_tx_data),
    .o_tx_start(o_tx_start),
    .i_result(i_result),
    .i_zero(i_zero),
    .i_carry(i_carry),
    .i_send_alu_results(i_send_alu_results)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_DATA-1:0] exp_tx_data,
      input exp_tx_start,
      input exp_aux,
      input [1:0] exp_state,
      input [1:0] exp_flags_cache
    );
    begin
      assert_n = assert_n + 1;
      if((o_tx_data !== exp_tx_data) ||
        (o_tx_start !== exp_tx_start) ||
        (uut.aux !== exp_aux) ||
        (uut.state !== exp_state) ||
        (uut.flags_cache !== exp_flags_cache))
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display(" o_tx_data = %b (exp: %b)", o_tx_data, exp_tx_data);
        $display(" o_tx_start = %b (exp: %b)", o_tx_start, exp_tx_start);
        $display(" uut.aux = %b (exp: %b)", uut.aux, exp_aux);
        $display(" uut.state = %b (exp: %b)", uut.state, exp_state);
        $display(" uut.flags_cache = %b (exp: %b)", uut.flags_cache, exp_flags_cache);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("UART tx ALU 8 op interface testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = LOW_S;
    // #UART_tx starts idle
    i_tx_done = HIGH_S;
    // already the ALU's result is on the result buffer
    i_result = EXAMPLE_RESULT_V;
    // logic flags, due to the data in the result buffer
    i_zero = LOW_S;
    i_carry = LOW_S;
    // tx not triggered yet
    i_send_alu_results = LOW_S;
    @(negedge clk);
    
    /* reset behavior */
    i_rst = HIGH_S;
    @(negedge clk);
    assert(ZERO_V, LOW_S, LOW_S, IDLE_S, 2'b11); // 0
    @(negedge clk);
    assert(ZERO_V, LOW_S, LOW_S, IDLE_S, 2'b11); // 1
    i_rst = LOW_S;
    @(negedge clk);
    
    /* idling */
    assert(ZERO_V, LOW_S, LOW_S, IDLE_S, 2'b11); // 2
    @(negedge clk);
    assert(ZERO_V, LOW_S, LOW_S, IDLE_S, 2'b11); // 3
    // next shall be just a pulse
    i_send_alu_results = HIGH_S;
    @(negedge clk);
    assert(ZERO_V, LOW_S, LOW_S, SEND_RESULT_S, 2'b11); // 4
    i_send_alu_results = LOW_S;
    
    /* send result state */
    @(negedge clk);
    assert(EXAMPLE_RESULT_V, HIGH_S, LOW_S, SEND_RESULT_S, 2'b00); // 5
    // while i_tx_done is still high (hence didn't capture the trigger) nothing happens
    @(negedge clk);
    assert(EXAMPLE_RESULT_V, HIGH_S, LOW_S, SEND_RESULT_S, 2'b00); // 6
    i_tx_done = LOW_S;
    @(negedge clk);
    // now it does
    assert(EXAMPLE_RESULT_V, LOW_S, LOW_S, SEND_FLAGS_S, 2'b00); // 7
    
    /* send flags state */
    @(negedge clk);
    // while i_tx_done remains low, nothing happens
    assert(EXAMPLE_RESULT_V, LOW_S, LOW_S, SEND_FLAGS_S, 2'b00); // 8
    i_tx_done = HIGH_S;
    @(negedge clk);
    // now it does
    assert(8'b00000000, HIGH_S, HIGH_S, SEND_FLAGS_S, 2'b00); // 9
    @(negedge clk);
    // while i_tx_done is still high (hence didn't capture the trigger) nothing happens
    assert(8'b00000000, HIGH_S, HIGH_S, SEND_FLAGS_S, 2'b00); // 10
    i_tx_done = LOW_S;
    @(negedge clk);
    // now it does
    assert(8'b00000000, LOW_S, HIGH_S, IDLE_S, 2'b00); // 11
    
    /* cycling correctly */
    @(negedge clk);
    assert(8'b00000000, LOW_S, LOW_S, IDLE_S, 2'b00); // 12
    @(negedge clk);
    assert(8'b00000000, LOW_S, LOW_S, IDLE_S, 2'b00); // 13
    // the whole cycle goes on again
    
    $display("UART tx ALU 8 op interface testbench finished.");
    $finish;
  end
endmodule
