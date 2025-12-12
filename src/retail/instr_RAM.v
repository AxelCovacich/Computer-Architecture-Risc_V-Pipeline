/*
* RAM which given an address, stores or supplies an instruction.
* Each entry holds an instruction.
* Each entry (word) has 32-bit width.
* 64 words depth, and hence addressed with 6 bits.
* Reads and writes at the clock falling edge (negedge).
* NOTE: Do not use other than the default module parameters values to
*  instantiate this module, unless you change the respective IPCore
*  configuration to fit those values.
* NOTE: When supplied input from the PC, use its [7:2] bits.
*/
module instr_RAM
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
    input wire [NB_ADDR-1:0] i_instr_addr,
    input wire [NB_WORD-1:0] i_instr,
    output wire [NB_WORD-1:0] o_instr
  );
  
  /* BODY */
  /* internal wires */
  wire clk_n;
  
  /* wiring */
  assign clk_n = ~clk; 
  
  /* block instantiation */
	BMG_single_port_IRAM instr_ram (
	  // for the IP internal accommodations only
    .clka(clk_n),
    // write enable
    .wea(i_we),
    // address port
    .addra(i_instr_addr),
    // input data port (for writing)
    .dina(i_instr),
    // output data port (instruction read is delivered here)
    .douta(o_instr)
  );
endmodule
