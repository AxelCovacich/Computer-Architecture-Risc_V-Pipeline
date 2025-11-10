/*
* Flash ROM which stores instructions, and supply an instruction given
*  an address.
* Each entry holds an instruction.
* Each entry (word) has 32-bit width.
* 64 words depth, and hence addressed with 6 bits.
* Despite that the *BMG_single_port_ROM* instantiation requires a clock, it is
*  pure combinational.
* NOTE: Do not use other than the default module parameters values to
*  instantiate this module, unless you change the respective IPCore
*  configuration to fit those values.
* NOTE: When supplied input from the PC, use its [7:2] bits.
*/
module instruction_ROM
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of address to operate with by default
    parameter NB_ADDR = 6
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk,
    input wire [NB_ADDR-1:0] i_instr_addr,
    output wire [NB_WORD-1:0] o_instr
  );
  
  /* BODY */
	BMG_single_port_ROM rom (
    .clka(clk),
    .addra(i_instr_addr),
    .douta(o_instr)
  );
endmodule
