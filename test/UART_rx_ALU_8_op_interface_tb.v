`timescale 10ps / 10ps

module UART_rx_ALU_8_op_interface_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_DATA = 8;
  localparam NB_OPCODE = 6;
  // I/O for UUT
  reg clk, i_rst;
  // I/O related to the UART_rx instance
  reg [NB_DATA-1:0] i_rx_data;
  reg i_rx_data_rdy;
  // I/O related to the ALU_8_op instance
  wire [NB_DATA-1:0] o_data_a, o_data_b;
  wire [NB_OPCODE-1:0] o_opcode;
  // next flag shall trigger the UART tx
  wire o_send_alu_results;
  // constants to use on TVG
  localparam LOW_S = 0; 
  localparam HIGH_S = 1;
  localparam ZERO_V = 0;
  localparam EXAMPLE_A_V = 8'b01010101;
  localparam EXAMPLE_B_V = 8'b10101010;
  // next opcode is actually the ADD one
  localparam EXAMPLE_OPCODE_V = 8'b00100000;
  // possible cyclic states of the FSM
  localparam GET_A_S = 2'b00;
  localparam GET_B_S = 2'b01;
  localparam GET_OPCODE_S = 2'b10;
  localparam WAIT_ALU_RESULT_S = 2'b11;
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  UART_rx_ALU_8_op_interface uut (
    .clk(clk),
    .i_rst(i_rst),
    .i_rx_data(i_rx_data),
    .i_rx_data_rdy(i_rx_data_rdy),
    .o_data_a(o_data_a),
    .o_data_b(o_data_b),
    .o_opcode(o_opcode),
    .o_send_alu_results(o_send_alu_results)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_DATA-1:0] exp_data_a,
      input [NB_DATA-1:0] exp_data_b,
      input [NB_OPCODE-1:0] exp_opcode,
      input exp_send_alu_results,
      input exp_aux,
      input [1:0] exp_state
    );
    begin
      assert_n = assert_n + 1;
      if((o_data_a !== exp_data_a) ||
        (o_data_b !== exp_data_b) ||
        (o_opcode !== exp_opcode) ||
        (o_send_alu_results !== exp_send_alu_results) ||
        (uut.aux !== exp_aux) ||
        (uut.state !== exp_state))
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display(" o_data_a = %b (exp: %b)", o_data_a, exp_data_a);
        $display(" o_data_b = %b (exp: %b)", o_data_b, exp_data_b);
        $display(" o_opcode = %b (exp: %b)", o_opcode, exp_opcode);
        $display(" o_send_alu_results = %b (exp: %b)", o_send_alu_results, exp_send_alu_results);
        $display(" uut.aux = %b (exp: %b)", uut.aux, exp_aux);
        $display(" uut.state = %b (exp: %b)", uut.state, exp_state);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("UART rx ALU 8 op interface testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = LOW_S;
    i_rx_data = ZERO_V;
    i_rx_data_rdy = ZERO_V;
    @(negedge clk);
    
    /* reset behavior */
    i_rst = HIGH_S;
    @(negedge clk);
    assert(ZERO_V, ZERO_V, ZERO_V, LOW_S, LOW_S, GET_A_S); // 0
    @(negedge clk);
    assert(ZERO_V, ZERO_V, ZERO_V, LOW_S, LOW_S, GET_A_S); // 1
    i_rst = LOW_S;
    @(negedge clk);
    
    /* idling */
    // i_rx_data_rdy still low, nothing should happen
    assert(ZERO_V, ZERO_V, ZERO_V, LOW_S, LOW_S, GET_A_S); // 2
    @(negedge clk);
    assert(ZERO_V, ZERO_V, ZERO_V, LOW_S, LOW_S, GET_A_S); // 3
    
    /* get A state */
    @(negedge clk);
    assert(ZERO_V, ZERO_V, ZERO_V, LOW_S, LOW_S, GET_A_S); // 4
    // simulate a mock value received
    i_rx_data = EXAMPLE_A_V;
    i_rx_data_rdy = HIGH_S;
    @(negedge clk);
    assert(EXAMPLE_A_V, ZERO_V, ZERO_V, LOW_S, HIGH_S, GET_B_S); // 5
    
    /* get B state */
    @(negedge clk);
    // i_rx_data_rdy stays on for a while (longer than a clk cycle)
    assert(EXAMPLE_A_V, ZERO_V, ZERO_V, LOW_S, HIGH_S, GET_B_S); // 6
    repeat(10)
      @(negedge clk);
    // nothing happens so far
    assert(EXAMPLE_A_V, ZERO_V, ZERO_V, LOW_S, HIGH_S, GET_B_S); // 7
    // at some point the i_rx_data_rdy goes down
    i_rx_data_rdy = LOW_S;
    @(negedge clk);
    // aux gets reset
    assert(EXAMPLE_A_V, ZERO_V, ZERO_V, LOW_S, LOW_S, GET_B_S); // 8
    // until i_rx_data_rdy goes up again, nothing happens
    repeat(10)
      @(negedge clk);
    assert(EXAMPLE_A_V, ZERO_V, ZERO_V, LOW_S, LOW_S, GET_B_S); // 9
    // simulate a mock value received
    i_rx_data = EXAMPLE_B_V;
    i_rx_data_rdy = HIGH_S;
    @(negedge clk);
    assert(EXAMPLE_A_V, EXAMPLE_B_V, ZERO_V, LOW_S, HIGH_S, GET_OPCODE_S); // 10
    
    /* get opcode state */
    @(negedge clk);
    // i_rx_data_rdy stays on for a while (longer than a clk cycle)
    assert(EXAMPLE_A_V, EXAMPLE_B_V, ZERO_V, LOW_S, HIGH_S, GET_OPCODE_S); // 11
    repeat(10)
      @(negedge clk);
    // nothing happens so far
    assert(EXAMPLE_A_V, EXAMPLE_B_V, ZERO_V, LOW_S, HIGH_S, GET_OPCODE_S); // 12
    // at some point the i_rx_data_rdy goes down
    i_rx_data_rdy = LOW_S;
    @(negedge clk);
    // aux gets reset
    assert(EXAMPLE_A_V, EXAMPLE_B_V, ZERO_V, LOW_S, LOW_S, GET_OPCODE_S); // 13
    // until i_rx_data_rdy goes up again, nothing happens
    repeat(10)
      @(negedge clk);
    assert(EXAMPLE_A_V, EXAMPLE_B_V, ZERO_V, LOW_S, LOW_S, GET_OPCODE_S); // 14
    // simulate a mock value received
    i_rx_data = EXAMPLE_OPCODE_V;
    i_rx_data_rdy = HIGH_S;
    @(negedge clk);
    assert(EXAMPLE_A_V, EXAMPLE_B_V, EXAMPLE_OPCODE_V[NB_OPCODE-1:0], LOW_S, LOW_S, WAIT_ALU_RESULT_S); // 15
    
    /* holding for ALU result */
    // a delay of 1 clk cycle happens here
    @(negedge clk);
    assert(EXAMPLE_A_V, EXAMPLE_B_V, EXAMPLE_OPCODE_V[NB_OPCODE-1:0], LOW_S, HIGH_S, WAIT_ALU_RESULT_S); // 16
    @(negedge clk);
    // trigger the ALU result consumption by the another associated interface
    assert(EXAMPLE_A_V, EXAMPLE_B_V, EXAMPLE_OPCODE_V[NB_OPCODE-1:0], HIGH_S, HIGH_S, GET_A_S); // 17
    
    /* cycling correctly */
    // the previous triggering flag goes down immediately (it's just a pulse)
    @(negedge clk);
    assert(EXAMPLE_A_V, EXAMPLE_B_V, EXAMPLE_OPCODE_V[NB_OPCODE-1:0], LOW_S, HIGH_S, GET_A_S); // 18
    // while i_rx_data_rdy is high, nothing happens
    repeat(10)
      @(negedge clk);
    assert(EXAMPLE_A_V, EXAMPLE_B_V, EXAMPLE_OPCODE_V[NB_OPCODE-1:0], LOW_S, HIGH_S, GET_A_S); // 19
    // if it goes down, aux gets reset
    i_rx_data_rdy = LOW_S;
    @(negedge clk);
    assert(EXAMPLE_A_V, EXAMPLE_B_V, EXAMPLE_OPCODE_V[NB_OPCODE-1:0], LOW_S, LOW_S, GET_A_S); // 20
    // the whole cycle goes on again
    
    $display("UART rx ALU 8 op interface testbench finished.");
    $finish;
  end
endmodule
