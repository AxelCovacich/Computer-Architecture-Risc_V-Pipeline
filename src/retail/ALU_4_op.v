/* 
* Arithmetic-Logic Unit that performs 4 elemental operations:
*   ADD, SUB, AND, OR.
* Operation codes are hardcoded, and are 4-bit long.
* Instructions LW and SW indirectly uses ADD on the ALU.
* Operates over N-bits.
* NOTE: The parameter is accessory to the code, do not overwrite it
*  on instantiation.
*/
module ALU_4_op
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_WORD-1:0] i_data_a, i_data_b,
    input wire [3:0] i_opcode,
    output reg [NB_WORD-1:0] o_result
  );
  
  /* BODY */
  /* CONSTANTS */
  // opcodes
	localparam AND = 4'b0000;
	localparam OR = 4'b0001;
  localparam ADD = 4'b0010;
  localparam SUB = 4'b0110;
  // others
  localparam NULL_WORD = {NB_WORD{1'b0}};
  
  /* RTL */
  always @(*) begin
    case(i_opcode)
			AND:
        o_result = i_data_a & i_data_b;  
      OR:
        o_result = i_data_a | i_data_b;
      ADD:
        // regular truncation might happen here, expected
        o_result = i_data_a + i_data_b;
      SUB:
        // regular truncation might happen here, expected
        o_result = i_data_a - i_data_b;
      default:
        // on unknown opcode, this is the default value
        o_result = NULL_WORD;
    endcase
  end
endmodule
