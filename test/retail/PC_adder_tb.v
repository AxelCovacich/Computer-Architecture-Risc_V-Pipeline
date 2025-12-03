`timescale 10ps / 10ps

module PC_adder_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_WORD = 32;
  
  // I/O for UUT
  reg [NB_WORD-1:0] i_pc;
  reg clk;
  wire [NB_WORD-1:0] o_pc_next;
  // constants to use on TVG
  localparam ZERO_V = {NB_WORD{1'b0}};
  localparam FOUR_V = 32'd4;
  localparam ZERO_NEXT_V = 32'hFFFF_FFFC;
  localparam ONE_NEXT_V = 32'hFFFF_FFFD;
  localparam TWO_NEXT_V = 32'hFFFF_FFFE;
  localparam MAX_V = {NB_WORD{1'b1}};
  localparam ONE_RESULT_V = 32'd1;
  localparam TWO_RESULT_V = 32'd2;
  localparam THREE_RESULT_V = 32'd3;
  localparam EIGHT_RESULT_V = 32'd8;
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  PC_adder uut (
    .i_pc(i_pc),
    .o_pc_next(o_pc_next)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] exp_o_pc_next
    );
    begin
      assert_n = assert_n + 1;
      if( exp_o_pc_next !== o_pc_next )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("o_pc_next = %b (exp: %b)", o_pc_next, exp_o_pc_next);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("PC_adder testbench started. On failure, attend the one with ",
      "lower #n first.");
    // initialization of inputs to default values
    #1 i_pc = ZERO_V;
    @(negedge clk);
    // #0
    assert( FOUR_V );

    #1 i_pc = FOUR_V;
    @(negedge clk);
    // #1
    assert( EIGHT_RESULT_V );

    #1 i_pc = ZERO_NEXT_V;
    @(negedge clk);
    // #2
    assert( ZERO_V );

    #1 i_pc = ONE_NEXT_V;
    @(negedge clk);
    // #3
    assert( ONE_RESULT_V );

    #1 i_pc = TWO_NEXT_V;
    @(negedge clk);
    // #4
    assert( TWO_RESULT_V );

    #1 i_pc = MAX_V;
    @(negedge clk);
    // #5
    assert( THREE_RESULT_V );

    $display("PC_adder testbench finished.");
    $finish;
  end
endmodule
