/* 
* RV32I registers.
* File/bank of 32 registers. Each register holds a word of 32 bits.
* Register x0 is hardwired to a value of 0.
* NOTE: Do not use other than the default module parameters values to
*  instantiate this module, unless you want to violate the RV32I standard.
*/
module register_file
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of address to operate with by default
    parameter NB_ADDR = 5
  )
  /* MODULE I/O PORT DECLARATION */
  (
    /* ports for pipeline usage */
    input wire clk, i_we,
    // address ports                    
    input wire [NB_ADDR-1:0] i_waddr, i_raddr1, i_raddr2,
    // write data port
    input wire [NB_WORD-1:0] i_wdata,
    // output (read) data ports
    output wire [NB_WORD-1:0] o_rdata1, o_rdata2,
    /* ports for debugging */
    input wire [NB_ADDR-1:0] i_raddrd,
    output wire [NB_WORD-1:0] o_rdatad
  );
  
  /* BODY */
  /* CONSTANTS */
  localparam X0_ADDR = {NB_ADDR{1'b0}};
  localparam NULL_WORD = {NB_WORD{1'b0}};
  
  // registers bank; width defined first, then the depth
  reg [NB_WORD-1:0] regs [(2**NB_ADDR)-1:0];

  // combinational read; x0 hardcoded
  assign o_rdata1 = (i_raddr1 != X0_ADDR) ? regs[i_raddr1] : NULL_WORD;
  assign o_rdata2 = (i_raddr2 != X0_ADDR) ? regs[i_raddr2] : NULL_WORD;
  // debugging related only
  assign o_rdatad = (i_raddrd != X0_ADDR) ? regs[i_raddrd] : NULL_WORD;

  /* RTL */
  // sequential write
  always @(posedge clk) begin
    // do not overwrite x0
    if (i_we && (i_waddr != X0_ADDR))
      regs[i_waddr] <= i_wdata;
  end
endmodule
