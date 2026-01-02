/* 
* Arithmetic-Logic Unit that performs 11 elemental operations:
*   AND, OR, ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, and LUI.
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
  localparam SUB = 4'b0011;
  localparam SLL = 4'b0100;
  localparam SLT = 4'b0101;
  localparam SLTU = 4'b0110;
  localparam XOR = 4'b0111;
  localparam SRL = 4'b1000;
  localparam SRA = 4'b1001;
  localparam LUI = 4'b1010;
  // others
  localparam NULL_WORD = {NB_WORD{1'b0}};
  localparam LOW = NULL_WORD;
  localparam HIGH = {{(NB_WORD-1){1'b0}}, 1'b1};
  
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
      SLL:
        // using more than the 5 LSB of i_data_b makes no sense
        o_result = i_data_a << i_data_b[4:0];
      SLT:
        // sign casting is needed
        o_result = ($signed(i_data_a) < $signed(i_data_b)) ? HIGH : LOW;
      SLTU:
        o_result = (i_data_a < i_data_b) ? HIGH : LOW;
      XOR:
        o_result = i_data_a ^ i_data_b;
      SRL:
        o_result = i_data_a >> i_data_b[4:0];
      SRA:
        // sign casting is needed
        o_result = $signed(i_data_a) >>> i_data_b[4:0];
      LUI:
        // simply bypasses the second operand
        o_result = i_data_b;  
      default:
        // on unknown opcode, this is the default value
        o_result = NULL_WORD;
    endcase
  end
endmodule
