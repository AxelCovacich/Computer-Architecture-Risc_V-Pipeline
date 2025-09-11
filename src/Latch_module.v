`default_nettype none     // Disable implicit nets. Reduces some types of bugs.
module latch_module 
#(
    parameter NB_DATA = 8   // 8 bits by default
)
(
    input  wire                 i_clk,
    input  wire                 i_reset,
    input  wire                 i_enable,
    input  wire [NB_DATA-1:0]   i_data,
    output reg  [NB_DATA-1:0]   o_data
);

    always @(posedge i_clk) begin
        if(i_reset)
            o_data <= {NB_DATA{1'b0}};
        else if(i_enable)
            o_data <= i_data;
    end

endmodule