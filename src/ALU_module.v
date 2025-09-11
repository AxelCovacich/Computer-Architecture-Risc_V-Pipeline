`default_nettype none     // Disable implicit nets. Reduces some types of bugs.
module ALU_module 
#(
    parameter NB_DATA = 8   // 8 bits by default
)
(
    input wire [NB_DATA-1:0] i_dataA,
    input wire [NB_DATA-1:0] i_dataB,
    input wire [5:0]         i_opcode, //opcode is 6 bits. (Parametrizable o no?)
    output reg [NB_DATA-1:0] o_result,
    output reg               o_zero,
    output reg               o_carry
);

    // Opcodes
    localparam ADD = 6'b100000;
    localparam SUB = 6'b100010;
    localparam AND = 6'b100100;
    localparam OR = 6'b100101;
    localparam XOR = 6'b100110;
    localparam SRA = 6'b000011; // Shift Right Arithmetic
    localparam SRL = 6'b000010; // Shift Right Logical
    localparam NOR = 6'b100111;

    always @(*) begin

        case(i_opcode)
            ADD:
                {o_carry, o_result} = i_dataA + i_dataB; // Concatenate carry with result
                o_zero = (o_result == 0);
            SUB:
                {o_carry, o_result} = i_dataA - i_dataB;
                o_zero = (o_result == 0);
            AND:
                o_result = i_dataA & i_dataB;
                o_zero = (o_result == 0);
                o_carry = 0; // No carry for AND
            OR:
                o_result = i_dataA | i_dataB;
                o_zero = (o_result == 0);
                o_carry = 0; // No carry for OR
            XOR:
                o_result = i_dataA ^ i_dataB;
                o_zero = (o_result == 0);
                o_carry = 0; // No carry for XOR
            SRA:
                {o_carry, o_result} = i_dataA >>> i_dataB;  // Arithmetic right shift, preserving sign bit
                o_zero = (o_result == 0);
            SRL:
                {o_carry, o_result} = i_dataA >> i_dataB;   // Logical right shift, filling with zeros
                o_zero = (o_result == 0);
            NOR:
                o_result = ~(i_dataA | i_dataB);
                o_zero = (o_result == 0);
                o_carry = 0; // No carry for NOR
            default:
                o_result = {NB_DATA{1'b0}};     // Unknown opcode. Neutral output, all zeros
                o_zero = 1'b1;
                o_carry = 1'b0;
        endcase
    end

endmodule