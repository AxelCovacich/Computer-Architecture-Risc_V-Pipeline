`timescale 10ps / 10ps

module register_file_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_WORD = 32;
  localparam NB_ADDR = 5;
  // I/O for UUT
  reg clk, i_we;
  reg [NB_ADDR-1:0] i_waddr, i_raddr1, i_raddr2;
  reg [NB_WORD-1:0] i_wdata;
  wire [NB_WORD-1:0] o_rdata1, o_rdata2;
  /* ports for debugging */
  reg [NB_ADDR-1:0] i_raddrd;
  wire [NB_WORD-1:0] o_rdatad;
  // constants to use on TVG
  localparam ZERO_V = 0;
  localparam ONE_V = 1;
  localparam FULL_V = 32'hFFFF_FFFF;
  localparam NULL_WORD = {NB_WORD{1'b0}};
  // variables to use on TVG
  integer assert_n = -1;
  integer i;

  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  register_file uut (
    .clk(clk),
    .i_we(i_we),
    .i_waddr(i_waddr),
    .i_raddr1(i_raddr1),
    .i_raddr2(i_raddr2),
    .i_wdata(i_wdata),
    .o_rdata1(o_rdata1),
    .o_rdata2(o_rdata2),
    .i_raddrd(i_raddrd),
    .o_rdatad(o_rdatad)
  );
  
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] rdata1_exp,
      input [NB_WORD-1:0] rdata2_exp,
      input [NB_WORD-1:0] rdatad_exp
    );
    begin
      assert_n = assert_n + 1;
      if(o_rdata1 !== rdata1_exp || o_rdata2 !== rdata2_exp ||
       o_rdatad !== rdatad_exp)
      begin
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display(" o_rdata1 = %b (exp: %b)", o_rdata1, rdata1_exp);
        $display(" o_rdata2 = %b (exp: %b)", o_rdata2, rdata2_exp);
        $display(" o_rdatad = %b (exp: %b)", o_rdatad, rdatad_exp);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("register_file testbench started. On failure, attend the one",
    " with lower #n first.");
    // initialization of inputs to default values
    #1 i_waddr = 0;
    #1 i_raddr1 = 0;
    #1 i_raddr2 = 0;
    #1 i_wdata = 0;
    #1 i_we = 0;

    /* read from x0 (should be 0) */
    i_raddr1 = 0;
    i_raddr2 = 0;
    i_raddrd = 0;
    #1 assert(ZERO_V, ZERO_V, NULL_WORD); //0

    /* write to x0 (should not change anything) */
    #1 i_waddr = 0;
    #1 i_wdata = FULL_V;
    #1 i_we = 1;
    @(posedge clk);
    #1 i_we = 0;
    /* read from x0 (should still be 0) */
    #1 assert(ZERO_V, ZERO_V, NULL_WORD); //1

    /* write to x1 */
    #1 i_waddr = 1;
    #1 i_wdata = FULL_V;
    #1 i_we = 1;
    @(posedge clk);
    #1 i_we = 0;
    /* read x1 from i_raddr1, i_raddr2 and i_raddrd
    (should be FULL_V) */
    i_raddr1 = 1;
    i_raddr2 = 1;
    i_raddrd = 1;
    #1 assert(FULL_V, FULL_V, FULL_V); //2

    /* write to x5 */
    #1 i_waddr = 5;
    #1 i_wdata = 32'hA5A5A5A5;
    #1 i_we = 1;
    @(posedge clk);
    #1 i_we = 0;
    /* read from x1 and x5 */
    i_raddr1 = 1;
    i_raddr2 = 5;
    i_raddrd = 5;
    #1 assert(FULL_V, 32'hA5A5A5A5, 32'hA5A5A5A5); //3

    /* write to x31 */
    #1 i_waddr = 31;
    #1 i_wdata = 32'hDEADBEEF;
    #1 i_we = 1;
    @(posedge clk);
    #1 i_we = 0;
    /* read from x31, x1 and x5 */
    i_raddr1 = 31;
    i_raddr2 = 1;
    i_raddrd = 5;
    #1 assert(32'hDEADBEEF, FULL_V, 32'hA5A5A5A5); //4

    /* write to x10 */
    #1 i_waddr = 10;
    #1 i_wdata = 32'hCAFEBABE;
    #1 i_we = 1;
    @(posedge clk);
    i_we = 0;
    /* read from x10, x31 and x1 */
    i_raddr1 = 10;
    i_raddr2 = 31;
    i_raddrd = 1;
    #1 assert(32'hCAFEBABE, 32'hDEADBEEF, FULL_V); //5

    /* writing to x10 again, while reading */
    #1 i_waddr = 10;
    #1 i_wdata = 32'h12345678;
    #1 i_we = 1;
    #1 i_raddr1 = 10; // reading x10
    #1 i_raddr2 = 31; // reading x31
    #1 i_raddrd = 1;  // reading x1
    /* at this clock edge, the old value should be read */
    assert(32'hCAFEBABE, 32'hDEADBEEF, FULL_V); // 6

    @(posedge clk);
    #1 i_we = 0;
    /* now reading should show the written value */
    #1 assert(32'h12345678, 32'hDEADBEEF, FULL_V); // 7

    /*writing all registers except x0*/
    for(i = 1; i < 32; i = i + 1) begin
      #1 i_waddr = i;
      #1 i_wdata = i;
      #1 i_we = 1;
      @(posedge clk);
      #1 i_we = 0;
    end

    /* reading all registers */
    for(i = 1; i < 32; i = i + 1) begin
      #1 i_raddr1 = 0; // x0
      #1 i_raddr2 = i; // xi
      #1 i_raddrd = i; // xi
      #1;
      assert(ZERO_V, i, i); // 8-39
    end

    //trying to write with we = 0 (should not change anything)
    #1 i_we = 0;
    for(i = 1; i < 32; i = i + 1) begin
      #1 i_waddr = i;
      #1 i_wdata = FULL_V;
      @(posedge clk);
    end
    /* reading all registers again (should be unchanged) */
    for(i = 1; i < 32; i = i + 1) begin
      #1 i_raddr1 = 0; // x0
      #1 i_raddr2 = i; // xi
      #1 i_raddrd = i; // xi
      #1;
      assert(ZERO_V, i, i); // 40-71
    end

    $display("register_file testbench finished.");
    $finish;
  end
endmodule