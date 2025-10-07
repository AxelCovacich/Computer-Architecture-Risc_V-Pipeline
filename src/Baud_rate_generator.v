/*
Baud Rate Generator
This module generates a baud rate signal (o_tick every CLKS_PER_TICK clock cycles) 
based on the input clock frequency and desired baud rate.
*/

module Baud_rate_generator
    /* MODULE PARAMETERS */
    #(
        // Input clock frequency in Hz
        parameter CLK_FREQ = 12000000,
        // Desired baud rate in bps
        parameter BAUD_RATE = 19200
    )
    /* MODULE I/O PORT DECLARATION */
    (
        input wire i_clk,
        output reg o_tick
    );
    /* LOCAL PARAMETERS */
    localparam integer CLKS_PER_TICK = (CLK_FREQ / (BAUD_RATE * 16)); // Calculated as CLK_FREQ / (BAUD_RATE * 16) with rounding and 0.16% error margin

    /* INTERNAL SIGNALS */
    reg [$clog2(CLKS_PER_TICK)-1:0] clk_count = 0;  // Counter to track clock cycles. Width is log2(CLKS_PER_TICK) to ensure it can count up to CLKS_PER_TICK-1.

    /* BODY */
    always @(posedge i_clk) begin
        if (clk_count == CLKS_PER_TICK - 1) begin
            clk_count <= 0;
            o_tick <= 1;
        end else begin
            clk_count <= clk_count + 1;
            o_tick <= 0;
        end
    end
endmodule