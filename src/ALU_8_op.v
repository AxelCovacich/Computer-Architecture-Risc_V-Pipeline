/* 
* Arithmetic-Logic Unit that performs 8 operations: ADD, SUB, AND, OR, XOR, SRA, SRL, NOR.
* Operation codes are hardcoded and are 6-bit long.
* Operates over N-bits, and provides Carry bit, and Zero bit outputs.
* So far only unsigned numbers are supported, unless for SRA operation.
*/
module ALU_8_op
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to operate with by default
    parameter NB_DATA = 8
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_DATA-1:0] i_data_a,
    input wire [NB_DATA-1:0] i_data_b,
    input wire [5:0] i_opcode,
    output reg [NB_DATA-1:0] o_result,
    output reg o_zero,
    output reg o_carry
  );
  
  /* BODY */
  /* OPCODES */
  localparam ADD = 6'b100000;
  localparam SUB = 6'b100010;
  localparam AND = 6'b100100;
  localparam OR = 6'b100101;
  localparam XOR = 6'b100110;
  // Shift-Right Arithmetical
  localparam SRA = 6'b000011;
  // Shift-Right Logical
  localparam SRL = 6'b000010;
  localparam NOR = 6'b100111;
  
  /* RTL */
  always @(*) begin
    case(i_opcode)
      ADD:
        begin
          {o_carry, o_result} = i_data_a + i_data_b;
          o_zero = (o_result == {NB_DATA{1'b0}});
        end
      SUB:
        begin
          // A 1 in o_carry means that two's complement shall be applied to the result
          {o_carry, o_result} = i_data_a - i_data_b;
          o_zero = (o_result == {NB_DATA{1'b0}});
        end  
      AND:
        begin
          o_result = i_data_a & i_data_b;
          o_zero = (o_result == {NB_DATA{1'b0}});
          o_carry = 1'b0;
        end  
      OR:
        begin
          o_result = i_data_a | i_data_b;
          o_zero = (o_result == {NB_DATA{1'b0}});
          o_carry = 1'b0;
        end
      XOR:
        begin
          o_result = i_data_a ^ i_data_b;
          o_zero = (o_result == {NB_DATA{1'b0}});
          o_carry = 1'b0;
        end
      SRA:
        begin
          // On shifting, preserves sign bit
          o_result = $unsigned($signed(i_data_a) >>> i_data_b);
          o_zero = (o_result == {NB_DATA{1'b0}});
          o_carry = 1'b0;
        end  
      SRL:
        begin
          // On shifting, gets filled with zeros
          o_result = i_data_a >> i_data_b;
          o_zero = (o_result == {NB_DATA{1'b0}});
          o_carry = 1'b0;
        end
      NOR:
        begin
          o_result = ~(i_data_a | i_data_b);
          o_zero = (o_result == {NB_DATA{1'b0}});
          o_carry = 1'b0;
        end
      default:
        begin
          // On unknown opcode, these are the default values
          o_result = {NB_DATA{1'b0}};
          o_zero = 1'b1;
          o_carry = 1'b0;
        end
    endcase
  end
endmodule
