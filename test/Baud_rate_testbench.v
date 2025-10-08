`timescale 10ns / 1ns
module Baud_rate_testbench;
    /*PREPARATION*/
    // Constants for UUT
    localparam CLK_FREQ = 12000000; // 12 MHz
    localparam BAUD_RATE = 19200;   // 19200 bps
    // Variables for testbench
    integer i;
    integer tick_count;
    integer expected_ticks = 200/39; // Expected ticks in 200 cycles (rounded down)
    

    // I/O for UUT
    reg i_clk;
    wire o_tick;

    // Instantiate the Unit Under Test (UUT)
    Baud_rate_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uut (
        .i_clk(i_clk),
        .o_tick(o_tick)
    );

    // Clock generation
    initial i_clk = 0;
    always #4 i_clk = ~i_clk; // 12 MHz: 83 ns period -> 41.5 ns half-period, rounded to 41 ns (12.195 MHz actual)

    initial begin

        tick_count = 0;
        $display("Starting Baud Rate Generator testbench...");

        // Wait for stabilization
        #10;

        // Loop to check multiple ticks. Starts from cycle 1 to avoid initial conditions.
        for (i = 1; i < 200; i = i + 1) begin
            @(posedge i_clk);
            if (o_tick) begin
                tick_count = tick_count + 1;
                $display("Tick #%0d at cycle %0d", tick_count, i);
                // Check that the tick only lasts one cycle
                @(posedge i_clk);
                i = i + 1; // Increment cycle count
                if (o_tick !== 0)
                    $display("FAIL: Tick did not return to zero after one cycle.");
            end
        end

        if (tick_count == expected_ticks)
            $display("PASS: %0d ticks generated during the test period.", tick_count);
        else
            $display("FAIL: %0d ticks generated during the test period. Expected %0d.", tick_count, expected_ticks);
        $display("Baud Rate Generator testbench finished.");
        $finish;
    end
endmodule