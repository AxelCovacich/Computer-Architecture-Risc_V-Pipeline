/*
* In UART a bit is considered a symbol, and a baud measures symbols/s, meaning
*  1 baud == 1 bit/s.
* The baud rate used on embedded systems nowadays is about 19200 bauds minimum.
* The master clock of our FPGA board runs at 12 MHz. This means that we need a
*  clock divider, in order to deal with an UART comm. This is what the module is
* about: a clock divider. There's a lone input (besides the usual reset): the
*  master clock; and there's a lone output: the UART ticker.
* There's a detail to be noticed: due to potential problems if we tick exactly
*  at the baud rate chosen for the UART comm, we prefer to oversample, as our
*  master clock is fast enough to allow us to do it. The oversampling chosen is
*  x16, as x8 might be too little, and x32 might be in vain (this was studied).
*/
module baud_rate_generator
  /* MODULE PARAMETERS */
  #(
    // input clock frequency in Hz
    parameter CLK_FREQ = 12000000,
    // desired baud rate (bit/s)
    parameter BAUD_RATE = 19200
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_rst,
    output reg o_brg_tick
  );

  /* BODY */
  /* AUX FUNCTIONS */
  function integer clog2
  (
    input integer v
  );
    integer i;
    begin
      clog2 = 0;
      for(i = (v - 1); i > 0; i = (i >> 1))
        clog2 = clog2 + 1;
    end
  endfunction  

  /* CONSTANTS */
  localparam OVERSAMPLING_FACTOR = 16;
  localparam CLKS_PER_TICK = (CLK_FREQ / (BAUD_RATE * OVERSAMPLING_FACTOR));

  /* INTERNAL AUX REGISTERS */
  // internal counter
  reg [(clog2(CLKS_PER_TICK))-1:0] clk_count;

  /* RTL */
  always @(posedge clk) begin
    if(i_rst) begin
      clk_count <= 0;
      o_brg_tick <= 0;
    end else if(clk_count == (CLKS_PER_TICK - 1)) begin
      clk_count <= 0;
      o_brg_tick <= 1;
    end else begin
      clk_count <= (clk_count + 1);
      o_brg_tick <= 0;
    end
  end
endmodule
