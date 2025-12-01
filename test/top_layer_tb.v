`timescale 10ps / 10ps

module top_layer_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_WORD = 32;

  // I/O for UUT
  reg clk;
  reg i_rst;
  wire [NB_WORD-1:0] o_instr;

  // constants to use on TVG
  localparam ZERO_V = {NB_WORD{1'b0}};
  localparam FOUR_V = 32'd4;
  localparam FILLER_V = 32'h00000013;
  // variables to use on TVG
  integer assert_n = -1;
  integer instr_counter = 0;
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  top_layer uut (
    .clk(clk),
    .i_rst(i_rst),
    .o_instr(o_instr)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] exp_o_instr 
    );
    begin
      assert_n = assert_n + 1;
      if(o_instr !== exp_o_instr)
      begin
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("  = %b (exp: %b)", o_instr, exp_o_instr);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("Top layer module testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = 1;
    repeat(10)
      @(negedge clk);
    assert( ZERO_V );// #0 Reset behavior

    i_rst = 0;
    for( instr_counter = 0; instr_counter < 64; instr_counter = instr_counter + 1 ) begin
        // Expected instruction value according to the hardwired instr_RAM content
      @(negedge clk);
      $display("PC=%0d, o_instr=%h", instr_counter*4, o_instr);
      assert( instr_counter*4 );  
    end

    @(negedge clk);
    assert(ZERO_V); // #65 Out of range PC behavior. Should return to 0 and repeat the instructions from start( only bits 7:2 are used in instr_RAM addressing )

    @(negedge clk);
    i_rst = 1;
    repeat(5)
      @(negedge clk);
    assert( ZERO_V ); // #66 Reset behavior again
    i_rst = 0;
    repeat(2)
      @(negedge clk);
    assert( FOUR_V ); // #67

    $display("Top layer module testbench finished.");
    $finish;
  end
endmodule