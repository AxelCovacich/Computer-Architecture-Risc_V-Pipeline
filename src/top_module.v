`default_nettype none     // Disable implicit nets. Reduces some types of bugs.
module top_module 
#(
    parameter TOP_NB_DATA = 8   // 8 bits by default
)
(
    input  wire                 i_top_clk,
    input  wire                 i_top_reset,    // Active high reset, (un solo reset para los 3 FF??)
    input  wire [NB_DATA-1:0]   i_top_dataA,
    input  wire [NB_DATA-1:0]   i_top_dataB,
    input  wire [5:0]           i_top_opcode,   // 6 bits opcode
    input  wire                 i_top_enable_A,
    input  wire                 i_top_enable_B,  
    input  wire                 i_top_enable_opcode, 
    output wire [NB_DATA-1:0]   o_top_result,
    output wire                 o_top_zero,
    output wire                 o_top_carry
);

    // Internal wires
    wire [TOP_NB_DATA-1:0] w_dataA_ff;
    wire [TOP_NB_DATA-1:0] w_dataB_ff;
    wire [5:0]             w_opcode_ff;

    // Flip-Flop modules

    FlipFlops_module #( .NB_DATA(TOP_NB_DATA)) Data_A_FF (
        .i_clk(i_top_clk),
        .i_reset(i_top_reset),
        .i_enable(i_top_enable_A),
        .i_data(i_top_dataA),
        .o_data(w_dataA_ff)
    );

    FlipFlops_module #( .NB_DATA(TOP_NB_DATA)) Data_B_FF (
        .i_clk(i_top_clk),
        .i_reset(i_top_reset),
        .i_enable(i_top_enable_B),
        .i_data(i_top_dataB),
        .o_data(w_dataB_ff)
    );

    FlipFlops_module #( .NB_DATA(6)) Opcode_FF (
        .i_clk(i_top_clk),
        .i_reset(i_top_reset),
        .i_enable(i_top_enable_opcode),
        .i_data(i_top_opcode),
        .o_data(w_opcode_ff)
    );

    // ALU module
    ALU_module #( .NB_DATA(TOP_NB_DATA)) my_alu (
        .i_dataA(w_dataA_ff),
        .i_dataB(w_dataB_ff),
        .i_opcode(w_opcode_ff),
        .o_result(o_top_result),
        .o_zero(o_top_zero),
        .o_carry(o_top_carry)
    );

endmodule