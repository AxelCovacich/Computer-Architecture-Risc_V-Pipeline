`timescale 10ps / 10ps

module flip_flop_tb;
  /* PREPARATION */
  // I/O for uut
  localparam NB_DATA = 8;
  reg clk, i_rst, i_enable;
  reg [NB_DATA-1:0] i_d;
  wire [NB_DATA-1:0] o_q;
  // constants to use on TVG
  localparam ZERO_V = 0;
  localparam NON_ZERO_V = 1;
  localparam NON_ZERO_V_2 = 2;
  localparam LOW_S = 0; 
  localparam HIGH_S = 1;
  // variables to use on TVG
  integer assert_n = 0;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;

  /* UNIT UNDER TEST */
  flip_flop uut (
    .i_rst(i_rst),
		.clk(clk),
    .i_enable(i_enable),
    .i_d(i_d),
    .o_q(o_q)
  );
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("Flip-Flop testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    i_rst = LOW_S;
    i_enable = LOW_S;
    i_d = ZERO_V;
    @(negedge clk);
  
    /* reset behavior */
    // set non-zero value on q
    i_d = NON_ZERO_V;
    i_enable = HIGH_S;
    @(negedge clk);
    i_enable = LOW_S;
    @(negedge clk);
    
    // assert finding i_d value on i_q
    if(o_q !== i_d) // 0
      $display("FAIL #%d: o_q !== i_d after i_enable === HIGH_S.", assert_n);  
    i_rst = HIGH_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if(o_q !== ZERO_V) // 1
      $display("FAIL #%d: o_q !== ZERO_V after i_rst === HIGH_S.", assert_n);
    i_rst = LOW_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if(o_q !== ZERO_V) // 2
      $display("FAIL #%d: o_q !== ZERO_V after i_rst === HIGH_S and restored to LOW_S.", assert_n);
    
    /* enable low & change on d */
    // set non-zero value on q; equal to the one in d
    i_enable = HIGH_S;
    @(negedge clk);
    i_enable = LOW_S;
    @(negedge clk);
    // assert finding i_d value on i_q
    assert_n = assert_n + 1;
    if(o_q !== i_d) // 3
      $display("FAIL #%d: o_q !== i_d after i_enable === HIGH_S.", assert_n);
    // after changing d, we expect no changes on q if i_enable == LOW_S
    i_d = NON_ZERO_V_2;
    @(negedge clk);
    assert_n = assert_n + 1;
    if(o_q === NON_ZERO_V_2) // 4
      $display("FAIL #%d: o_q !== to the value expected.", assert_n);
    
    /* enable high */
    // if previous assert didn't fail, then o_q != i_d
    i_enable = HIGH_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if(o_q !== i_d) // 5
      $display("FAIL #%d: o_q !== i_d when i_enable === HIGH_S.", assert_n);
    i_enable = LOW_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if(o_q !== i_d) // 6
      $display("FAIL #%d: o_q !== i_d after i_enable === HIGH_S.", assert_n);
    
    /* rst + enable at the same time */
    // set a different value on i_d than in o_q (which shall be NON_ZERO_V_2 rn)
    i_d = NON_ZERO_V;
    i_rst = HIGH_S;
    i_enable = HIGH_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if(o_q !== ZERO_V) // 7
      $display("FAIL #%d: o_q !== ZERO_V when i_rst === HIGH_S & i_enable === HIGH_S.", assert_n);  
    i_enable = LOW_S;
    i_rst = LOW_S;
    @(negedge clk);
    assert_n = assert_n + 1;
    if(o_q !== ZERO_V) // 8
      $display("FAIL #%d: o_q !== ZERO_V after i_rst === HIGH_S.", assert_n);
    
    $display("Flip-Flop testbench finished.");
    $finish;
  end
endmodule
