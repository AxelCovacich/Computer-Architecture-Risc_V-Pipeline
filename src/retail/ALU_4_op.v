/* 
* Arithmetic-Logic Unit that performs 4 elemental operations:
*   ADD, SUB, AND, OR.
* Operation codes are hardcoded, and are 4-bit long.
* Instructions LW and SW indirectly uses ADD on the ALU.
* Instruction BEQ indiretly uses SUB on the ALU.
* Operates over N-bits, and provides Carry bit, and Zero bit outputs.
* NOTE: Do not use other than the default module parameter value to
*  instantiate this module, unless you want to violate the RV32I standard.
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
    output reg [NB_WORD-1:0] o_result,
    output reg o_zero, o_carry
  );
  
  /* BODY */
  /* CONSTANTS */
  // opcodes
	localparam AND = 4'b0000;
	localparam OR = 4'b0001;
  localparam ADD = 4'b0010;
  localparam SUB = 4'b0110;
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // others
  localparam NULL_WORD = {NB_WORD{1'b0}};
  
  /* RTL */
  always @(*) begin
    case(i_opcode)
			AND:
        begin
          o_result = i_data_a & i_data_b;
          o_zero = (o_result == NULL_WORD);
          o_carry = LOW;
        end  
      OR:
        begin
          o_result = i_data_a | i_data_b;
          o_zero = (o_result == NULL_WORD);
          o_carry = LOW;
        end
      ADD:
        begin
          {o_carry, o_result} = i_data_a + i_data_b;
          o_zero = (o_result == NULL_WORD);
        end
      SUB:
        begin
          // A 1 in o_carry means that two's complement shall
          // be applied to the result
          {o_carry, o_result} = i_data_a - i_data_b;
          o_zero = (o_result == NULL_WORD);
        end
      default:
        begin
          // On unknown opcode, these are the default values
          o_result = NULL_WORD;
          o_zero = HIGH;
          o_carry = LOW;
        end
    endcase
  end
endmodule
