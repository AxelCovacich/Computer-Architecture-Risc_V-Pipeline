`timescale 10ps / 10ps

module data_RAM_tb;
  /* PREPARATION */
  // constants for I/O for uut
    localparam NB_ADDR = 6;
    localparam NB_WORD = 32;
  
  // I/O for UUT
    reg clk, i_we;
    reg [NB_ADDR-1:0] i_data_addr_a, i_data_addr_b;
    reg [NB_WORD-1:0] i_data_a;
    wire [NB_WORD-1:0] o_data_a, o_data_b;
  // constants to use on TVG
    localparam ZERO_V = {NB_WORD{1'b0}};
  // variables to use on TVG
  integer assert_n = -1;
  integer addr_cnt;
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  data_RAM uut (
    .clk(clk),
    .i_we(i_we),
    .i_data_addr_a(i_data_addr_a),
    .i_data_addr_b(i_data_addr_b),
    .i_data_a(i_data_a),
    .o_data_a(o_data_a),
    .o_data_b(o_data_b)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] exp_data_a,
      input [NB_WORD-1:0] exp_data_b
    );
    begin
      assert_n = assert_n + 1;
      if( o_data_a !== exp_data_a || o_data_b !== exp_data_b )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("o_data_a = %b (exp: %b)", o_data_a, exp_data_a);
        $display("o_data_b = %b (exp: %b)", o_data_b, exp_data_b);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("data_RAM testbench started. On failure, attend the",
    "one with lower #n first.");
    // initialization of inputs to default values
    #1 i_we = 0;
    #1 i_data_addr_a = 0;
    #1 i_data_addr_b = 0;
    #1 i_data_a = ZERO_V;
    repeat(2) @(posedge clk);
    assert( ZERO_V, ZERO_V ); // 0: read addr 0

    // Read all addresses to check initial content

    for( addr_cnt = 0; addr_cnt < 64; addr_cnt = addr_cnt + 1 ) begin
      #1 i_data_addr_a = addr_cnt;
      #1 i_data_addr_b = addr_cnt;
      //Must wait for a clock edge to allow read operation to complete
      @(posedge clk);
      //read addr addr_cnt(.coe loaded values)
      assert( (addr_cnt * 4), (addr_cnt * 4) ); // 1..64
    end

    // Write all addresses with their address*8 value
    for( addr_cnt = 0; addr_cnt < 64; addr_cnt = addr_cnt + 1 ) begin
      #1 i_data_addr_a = addr_cnt;
      #1 i_data_a = addr_cnt * 8;
      i_we = 1;
      //Write occurs at clock edge, so one write per clock cycle
      @(posedge clk);
      i_we = 0;
    end

    // Read all addresses to check written content
    for( addr_cnt = 0; addr_cnt < 64; addr_cnt = addr_cnt + 1 ) begin
      #1 i_data_addr_a = addr_cnt;
      #1 i_data_addr_b = addr_cnt;
      //Must wait for a clock edge to allow read operation to complete
      @(posedge clk);
      assert( addr_cnt * 8, addr_cnt * 8 ); // 65..128: read addr addr_cnt
    end

    // Reading during write operation
    for( addr_cnt = 0; addr_cnt < 64; addr_cnt = addr_cnt + 1 ) begin
      #1 i_data_addr_a = addr_cnt;
      #1 i_data_addr_b = addr_cnt;
      #1 i_data_a = addr_cnt * 16;
      i_we = 1;
      //Write occurs at clock edge
      @(negedge clk);
      i_we = 0;
      // READ_FIRST configuration
      // reading at this point should give old values
      @(posedge clk); // give time for o_data to update (200ps after posedge)
      assert( addr_cnt * 8, addr_cnt * 8 ); // 129..192

      // Next read should give written values
      @(posedge clk);
      assert( addr_cnt * 16, addr_cnt * 16 ); // 193..257
    end

    // trying to write when i_we=0
    for( addr_cnt = 0; addr_cnt < 64; addr_cnt = addr_cnt + 1 ) begin
      #1 i_data_addr_a = addr_cnt;
      #1 i_data_addr_b = addr_cnt;
      i_we = 0;
      #1 i_data_a = addr_cnt * 32;
      repeat (2) @(posedge clk);
      // reading should give old values
      assert( addr_cnt * 16, addr_cnt * 16 ); // 257..325
    end

    $display("data_RAM testbench finished.");
    $finish;
  end
endmodule