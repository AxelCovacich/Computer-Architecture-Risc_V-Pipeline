`timescale 10ps / 10ps

/* This testbench is focused on one use-case, with the tested module default parameters values */
module baud_rate_generator_tb;
  /*PREPARATION*/
  // I/O for uut
  reg clk, i_rst;
  wire o_brg_tick;
  // constants to use on TVG
  localparam LOW_S = 0; 
  localparam HIGH_S = 1;
  // uut expected clk_count value at which to wrap, if instantiating with default parameters values
  localparam WRAPS_AT_CLK_COUNT = 39;
  // variables to use on TVG
  integer assert_n = 0;

  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;  

  /* UNIT UNDER TEST */
  baud_rate_generator uut (
    .clk(clk),
    .i_rst(i_rst),
    .o_brg_tick(o_brg_tick)
  );

  /* TEST VECTOR GENERATOR */
  initial begin
    $display("Baud Rate Generator testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = LOW_S;
    @(negedge clk);
    
    /* assert right-away reset behavior */
    i_rst = HIGH_S;
    @(negedge clk);
    if((o_brg_tick !== LOW_S) || (uut.clk_count !== 0)) // 0
      $display("FAIL #%d: o_brg_tick !== LOW_S or uut.clk_count !== 0 while i_rst === HIGH_S.", assert_n);
    i_rst = LOW_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if((o_brg_tick !== LOW_S) || (uut.clk_count !== 1)) // 1
      $display("FAIL #%d: non-expected value on output or internal counter.", assert_n);
        
    /* assert tick generation */
    @(negedge clk);
    assert_n = assert_n + 1;
    if((o_brg_tick !== LOW_S) || (uut.clk_count !== 2)) // 2
      $display("FAIL #%d: non-expected value on output or internal counter.", assert_n);
    
    /* assert reset during counting (counter in non-zero state) */
    i_rst = HIGH_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if((o_brg_tick !== LOW_S) || (uut.clk_count !== 0)) // 3
      $display("FAIL #%d: o_brg_tick !== LOW_S or uut.clk_count !== 0 while i_rst === HIGH_S.", assert_n);
    i_rst = LOW_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if((o_brg_tick !== LOW_S) || (uut.clk_count !== 1)) // 4
      $display("FAIL #%d: non-expected value on output or internal counter.", assert_n);
    // clean the utt before next test
    i_rst = HIGH_S;
    @(negedge clk);
    i_rst = LOW_S;
    
    /* assert counter wrapping */
    // as the uut was instantiated with default parameters, wrap shall happen after WRAPS_AT_CLK_COUNT negedge
    repeat(WRAPS_AT_CLK_COUNT - 1)
      @(negedge clk);
    // it shall be just about to wrap
    assert_n = assert_n + 1;
    if((o_brg_tick !== LOW_S) || (uut.clk_count !== (WRAPS_AT_CLK_COUNT - 1))) // 5
      $display("FAIL #%d: non-expected value on output or internal counter.", assert_n);
    @(negedge clk);
    // wrap expected now, and tick shall be generated
    assert_n = assert_n + 1;
    if((o_brg_tick !== HIGH_S) || (uut.clk_count !== 0)) // 6
      $display("FAIL #%d: non-expected value on output or internal counter.", assert_n);
    @(negedge clk);
    // tick bit shall be low now
    assert_n = assert_n + 1;
    if((o_brg_tick !== LOW_S) || (uut.clk_count !== 1)) // 7
      $display("FAIL #%d: non-expected value on output or internal counter.", assert_n);
    
    $display("Baud Rate Generator testbench finished.");
    $finish;
  end
endmodule
