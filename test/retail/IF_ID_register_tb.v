`timescale 10ps / 10ps

module IF_ID_register_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_WORD = 32;
  // I/O for UUT
  reg clk, i_rst, i_we, i_IF_ID_Write, i_IF_Flush;
  reg [NB_WORD-1:0] i_pc_d, i_instr_d;
  wire [NB_WORD-1:0] o_pc_q, o_instr_q;
  // constants to use on TVG
  localparam HIGH_V = 1;
  localparam ZERO_V = 0;
  localparam FIRST_V = 32'h00000004;
  localparam SECOND_V = 32'h00000008;
  localparam INSTR_ONE_V = 32'h00402083;
  localparam INSTR_TWO_V = 32'h00802103;
  localparam NOP = 32'h0000002b;
  localparam FULL_ONE_V = {NB_WORD{1'b1}};
  // variables to use on TVG
  integer assert_n = -1;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  IF_ID_register uut (
    .clk(clk), .i_rst(i_rst), .i_we(i_we),
    .i_pc_d(i_pc_d), .o_pc_q(o_pc_q),
    .i_instr_d(i_instr_d), .o_instr_q(o_instr_q),
    .i_IF_ID_Write(i_IF_ID_Write),
    .i_IF_Flush(i_IF_Flush)
  );

  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] exp_o_pc_q,
      input [NB_WORD-1:0] exp_o_instr_q
    );
    begin
      assert_n = assert_n + 1;
      if( exp_o_pc_q !== o_pc_q || exp_o_instr_q !== o_instr_q )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("o_pc_q = %b (exp: %b)", o_pc_q, exp_o_pc_q);
        $display("o_instr_q = %b (exp: %b)", o_instr_q, exp_o_instr_q);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("IF_ID_register testbench started. On failure, attend the one with ",
      "lower #n first.");
    // initialization of inputs to default values
    i_pc_d = ZERO_V;
    i_instr_d = ZERO_V;
    i_rst = HIGH_V;
    @(negedge clk);
    assert( ZERO_V, ZERO_V );// 0

    // reset is still high, no outputs change expected
    @(posedge clk);
    i_pc_d = FIRST_V;
    @(negedge clk);
    i_instr_d = INSTR_ONE_V;
    i_we = HIGH_V;
    i_IF_ID_Write = HIGH_V;
    i_IF_Flush = HIGH_V;
    @(negedge clk);
    assert( ZERO_V, ZERO_V );// 1

    i_we = ZERO_V;
    repeat(20)
     @(negedge clk);
    i_rst = ZERO_V;

    // Reset low, enable is low, no outputs change expected
    @(negedge clk);
    assert( ZERO_V, ZERO_V ); // 2

    // Both enable and flush high, flush has priority
    i_we = HIGH_V;
    i_IF_Flush = HIGH_V;
    i_IF_ID_Write = HIGH_V;
    @(negedge clk);
    assert( FIRST_V, NOP ); // 3

    // Enable high, flush low, normal operation
    i_pc_d = SECOND_V;
    i_instr_d = INSTR_TWO_V;
    i_IF_Flush = 0;
    i_IF_ID_Write = 1;      
    @(negedge clk);
    assert( SECOND_V, INSTR_TWO_V ); // 4
    // Enable low, no outputs change expected
    i_IF_ID_Write = 0;
    i_pc_d = FIRST_V + SECOND_V;
    i_instr_d = INSTR_ONE_V;
    @(negedge clk);
    assert( SECOND_V, INSTR_TWO_V ); // 5
    // Enable high, normal operation
    i_IF_ID_Write = 1;
    i_pc_d = FIRST_V + SECOND_V;
    i_instr_d = FULL_ONE_V;
    @(negedge clk);
    assert( FIRST_V + SECOND_V, FULL_ONE_V ); // 6

    //Flush high, Write low, flush has priority
    i_IF_Flush = 1;
    i_IF_ID_Write = 0;
    i_pc_d = FIRST_V;
    i_instr_d = FULL_ONE_V;
    @(negedge clk);
    assert( FIRST_V, NOP ); // 7

    @(posedge clk);
    $display("IF_ID_register testbench finished.");
    $finish;
  end
endmodule