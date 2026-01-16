`timescale 10ps / 10ps

module halt_tb;
  /* PREPARATION */
  // constants for I/O for uut

  // I/O for UUT
  reg clk, i_rst, i_Halt;
  wire o_if_id_flush_halt, o_halt_left;
  // constants to use on TVG
  // number of bits of the state of the FSM
  localparam NB_STATE = 2;
  // possible states of the FSM
  localparam IDLE_S = 2'b00;
  localparam COUNTING_S = 2'b01;
  localparam DONE_S = 2'b10;
  localparam HIGH_V = 1;
  localparam ZERO_V = 0;
  
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
   halt uut (
    .clk(clk),
    .i_rst(i_rst),
    .i_Halt(i_Halt),
    .o_if_id_flush_halt(o_if_id_flush_halt),
    .o_halt_left(o_halt_left)
  );

  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_halt,
      input exp_o_halt_left
    );
    begin
      assert_n = assert_n + 1;
      if(o_if_id_flush_halt !== exp_halt ||
         o_halt_left !== exp_o_halt_left)
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("halt = %b (exp: %b)", o_if_id_flush_halt, exp_halt);
        $display("o_halt_left = %b (exp: %b)", o_halt_left, exp_o_halt_left);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("halt testbench started. On failure, attend the one with ",
      "lower #n first.");
    // initialization of inputs to default values
    i_rst = HIGH_V;
    i_Halt = ZERO_V;
    @(posedge clk);
    assert( ZERO_V, ZERO_V);// 0 initial values after reset

    // release reset
    i_rst = ZERO_V;
    @(posedge clk);
    assert( ZERO_V, ZERO_V);// 1 no halt yet

    // trigger halt
    i_Halt = HIGH_V;
    @(posedge clk);
    assert( HIGH_V, ZERO_V);// 2 halt triggered, first NOP in pipeline

    i_Halt = ZERO_V;
    @(posedge clk);
    assert( HIGH_V, ZERO_V);// 3 second NOP in pipeline

    @(posedge clk);
    assert( HIGH_V, ZERO_V);// 4 halt completed, pipeline drained next cycle

    @(posedge clk);
    assert( HIGH_V, HIGH_V);// 5 still halted, halt_left reflected

    i_rst = HIGH_V;
    @(posedge clk);
    assert( ZERO_V, ZERO_V);// 6 back to initial values after reset

    i_rst = ZERO_V;
    @(posedge clk);
    $display("halt testbench finished.");
    $finish;
  end
endmodule