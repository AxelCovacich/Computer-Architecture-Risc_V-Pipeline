/*
* RAM which given an address, stores or supplies a word of data.
* Each entry holds a word of data.
* Each entry (word) has 32-bit width.
* 64 words depth, and hence addressed with 6 bits.
* Reads and writes at the clock falling edge (negedge).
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
    input wire [NB_ADDR-1:0] i_data_addr,
    input wire [NB_WORD-1:0] i_data,
    output wire [NB_WORD-1:0] o_data
  );
  
  /* BODY */
  /* internal wires */
  wire clk_n;
  
  /* wiring */
  assign clk_n = ~clk;
  
  /* block instantiation */
	BMG_single_port_DRAM data_ram (
	  // for the IP internal accommodations only
    .clka(clk_n),
    // write enable
    .wea(i_we),
    // address port
    .addra(i_data_addr),
    // input data port (for writing)
    .dina(i_data),
    // output data port (word read is delivered here)
    .douta(o_data)
  );
endmodule
