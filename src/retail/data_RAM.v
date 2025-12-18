/*
* RAM which given an address, stores or supplies a word of data.
* Each entry holds a word of data.
* Each entry (word) has 32-bit width.
* 64 words depth, and hence addressed with 6 bits.
* Reads and writes at the clock falling edge (negedge).
* It is dual-ported, which means we have a port A, and a port B both for reading
*  and for writing, but they are used like this:
*   - Port A: used by the pipeline (read/write).
*   - Port B: used for debugging purposes only (read-only). 
* NOTE: Do not use other than the default module parameters values to
*  instantiate this module, unless you change the respective IPCore
*  configuration to fit those values.
*/
module data_RAM
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of address to operate with by default
    parameter NB_ADDR = 6
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk, i_we,
    // data means a word
    input wire [NB_ADDR-1:0] i_data_addr_a, i_data_addr_b,
    input wire [NB_WORD-1:0] i_data_a,
    output wire [NB_WORD-1:0] o_data_a, o_data_b
  );
  
  /* BODY */
  /* CONSTANTS */
  localparam LOW = 1'b0;
  localparam NULL_WORD = {NB_WORD{1'b0}};
  
  /* internal wires */
  wire clk_n;
  
  /* wiring */
  assign clk_n = ~clk;
  
  /* block instantiation */
	BMG_TDP_DRAM data_ram (
	  /* port A: pipeline usage */
    .clka(clk_n),
    // write enable
    .wea(i_we),
    // address port
    .addra(i_data_addr_a),
    // input data port (for writing)
    .dina(i_data_a),
    // output data port (word read is delivered here)
    .douta(o_data_a),
    /* port B: debugging usage */    
    .clkb(clk_n),
    // write enable; not used
    .web(LOW),
    // address port
    .addrb(i_data_addr_b),
    // input data port (for writing); not used
    .dinb(NULL_WORD),
    // output data port (word read is delivered here)
    .doutb(o_data_b)
  );
endmodule
