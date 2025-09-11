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
            SUB:
            AND:
            OR:
            XOR:
            SRA:
            SRL:
            NOR:
            default:
        endcase
    end
    
endmodule