`timescale 10ps / 10ps

module PC_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_WORD = 32;
  // I/O for UUT
  reg [NB_WORD-1:0] i_pc_d;
  reg clk, i_rst, i_pc_we, i_pc_PCWrite;
  wire [NB_WORD-1:0] o_pc_q;

  // constants to use on TVG
  localparam ZERO_V = {NB_WORD{1'b0}};
  localparam ONE_V = 32'd1;
  localparam MAX_V = {NB_WORD{1'b1}};
  localparam MID_V = 32'h8000_0000;
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  PC uut (
    .clk(clk),
    .i_rst(i_rst),
    .i_d(i_pc_d),
    .o_q(o_pc_q),
    .i_we(i_pc_we),
    .i_PCWrite(i_pc_PCWrite)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] exp_o_pc_q
    );
    begin
      assert_n = assert_n + 1;
      if( exp_o_pc_q !== o_pc_q )
      begin
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("o_pc_q = %b (exp: %b)", o_pc_q, exp_o_pc_q);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("PC testbench started. On failure, attend the one with lower #n ",
      "first.");
    // initialization of inputs to default values
    #1 i_rst = 1;
    i_pc_d = ONE_V;
    @(negedge clk);
    // #0 Reset behavior
    assert(ZERO_V);

    // reset priority over write enables
    i_pc_we = 1;
    i_pc_PCWrite = 1;
    @(negedge clk); // #1
    assert(ZERO_V);

    i_rst = 0;
    @(negedge clk);
    // #2 Hold behavior
    assert(ONE_V);

    //disable write enables
    i_pc_we = 0;
    i_pc_PCWrite = 0;
    i_pc_d = MAX_V;
    @(negedge clk);
    assert(ONE_V); // #3 (no change)

    //enable only global write enable
    i_pc_we = 1;
    @(negedge clk);
    assert(ONE_V); // #4 (no change)

    //enable only PCWrite, no global
    i_pc_we = 0;
    i_pc_PCWrite = 1;
    i_pc_d = MAX_V;
    @(negedge clk);
    assert(ONE_V); // #5 (no change)

    //enable both write enables
    i_pc_we = 1;
    i_pc_d = ONE_V;
    @(negedge clk);
    // #6
    assert(ONE_V);

    i_pc_d = MID_V;
    @(negedge clk);
    // #7
    assert(MID_V);

    $display("PC testbench finished.");
    $finish;
  end
endmodule
