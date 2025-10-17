`timescale 10ps / 10ps

module control_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_DATA = 8; 
  // I/O for uut
  reg clk, i_rst, i_rx;
  wire o_tx;
  // constants to use on TVG
  localparam LOW_S = 0; 
  localparam HIGH_S = 1;
  localparam EXAMPLE_A_V = 8'b01010101;
  localparam EXAMPLE_B_V = 8'b10101010;
  // next is an ADD opcode
  localparam EXAMPLE_OPCODE_V = 8'b00100000;
  localparam RESULT_V = 8'b11111111;
  localparam FLAGS_V = 8'b00000000;
  // for a clk of 12 MHz and baud rate of 19200 bit/s (with x16 oversampling)
  localparam CLK_CYCLES_PER_BIT = 624;
  // variables to use on TVG
  integer assert_n = -1;
  integer i;
  
  // clock generation: 12 MHz (period ~83.33 ns)
  initial clk = 0;
  always #4166 clk = ~clk;
  
  /* UNIT UNDER TEST */
  control uut(
    .clk(clk),
    .i_rst(i_rst),
    .i_rx(i_rx),
    .o_tx(o_tx)
  );
  
  // AUX TASKS
  /* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input exp_tx
    );
    begin
      assert_n = assert_n + 1;
      if(o_tx !== exp_tx) begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display(" o_tx = %b (exp: %b)", o_tx, exp_tx);
      end
    end
  endtask
  
  /* Auxiliary send data through UART task; last hold isn't done */
  task send_data
    (
      input [NB_DATA-1:0] data
    );
    begin
      // send start bit
      i_rx = LOW_S;
      repeat(CLK_CYCLES_PER_BIT)
        @(negedge clk);
      // send data itself
      for (i = 0; i < NB_DATA; i = i + 1) begin
        i_rx = data[i];
        repeat(CLK_CYCLES_PER_BIT)
          @(negedge clk);
      end
      // send stop bit (and leave on idle)
      i_rx = HIGH_S;
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
  initial begin
    $display("Control testbench started. On failure, attend the one with lower #n first.");
    // initialization of inputs to default values
    #1 i_rst = LOW_S;
    i_rx = HIGH_S;
    @(negedge clk);
    
    /* reset behavior */
    i_rst = HIGH_S;
    @(negedge clk);
    assert(HIGH_S); // 0
    i_rst = LOW_S;
    @(negedge clk);
    assert(HIGH_S); // 1
    
    /* rx EXAMPLE_A_V */
    // send first word
    send_data(EXAMPLE_A_V);
    // there's no waiting inside the task for the stop bit
    repeat(CLK_CYCLES_PER_BIT)
      @(negedge clk);
    
    /* rx EXAMPLE_B_V */
    // send second word
    send_data(EXAMPLE_B_V);
    // there's no waiting inside the task for the stop bit
    repeat(CLK_CYCLES_PER_BIT)
      @(negedge clk);
      
    /* rx EXAMPLE_OPCODE_V */
    // send third word
    send_data(EXAMPLE_OPCODE_V);
    // let time pass to get on the middle of the bits-send
    repeat((CLK_CYCLES_PER_BIT / 2) + 3)
      @(negedge clk);
      
    /* tx RESULT_V */
    // start bit shall be being send
    assert(LOW_S); // 2
    repeat(CLK_CYCLES_PER_BIT)
      @(negedge clk);
    // check for the rest of the bits of the first byte being send
    for (i = 0; i < NB_DATA; i = i + 1) begin
      assert(HIGH_S); // 3 to 10
      repeat(CLK_CYCLES_PER_BIT)
        @(negedge clk);
    end
    // check for the stop bit being send
    assert(HIGH_S); // 11
    repeat(CLK_CYCLES_PER_BIT)
      @(negedge clk);
    
    /* tx FLAGS_V */
    // start bit shall be being send
    assert(LOW_S); // 12
    repeat(CLK_CYCLES_PER_BIT)
      @(negedge clk);
    // check for the rest of the bits of the second byte being send
    for (i = 0; i < NB_DATA; i = i + 1) begin
      assert(LOW_S); // 13 to 20
      repeat(CLK_CYCLES_PER_BIT)
        @(negedge clk);
    end
    // check for the stop bit being send
    assert(HIGH_S); // 21
    repeat(CLK_CYCLES_PER_BIT)
      @(negedge clk);
    // on idling, high state value is expected on o_tx
    assert(HIGH_S); // 22
    
    $display("Control testbench finished.");     
    $finish;
  end  
endmodule
