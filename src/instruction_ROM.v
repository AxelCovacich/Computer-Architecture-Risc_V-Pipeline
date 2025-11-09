/*
* Flash ROM which holds instructions.
* Each entry holds an instruction.
* Each entry (word) has 32-bit width.
* 64 words depth, and hence addressed with 6 bits.
* Do not use other than the default module parameters to
*  instantiate this module, unless you change the respective
*  IPCore configuration to fit those values.
*/
module instruction_ROM
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to operate with by default
    parameter NB_DATA = 32,
    parameter NB_ADDR = 6
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire clk,
    input wire [NB_ADDR-1:0] i_instr_addr,
    output wire [NB_DATA-1:0] o_instr
  );
  
  /* BODY */
	BMG_single_port_ROM rom (
    .clka(clk),
    .addra(i_instr_addr),
    .douta(o_instr)
  );
endmodule
