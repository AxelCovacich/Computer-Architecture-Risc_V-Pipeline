`timescale 10ns / 1ns
module Uart_Rx_testbench;
    /* PREPARATION */
    // Constants for UUT
    localparam NB_DATA = 8;
    localparam NB_STOP = 1;

    // I/O for UUT
    reg i_clk;
    reg i_rx;
    reg i_baud_tick;
    wire [NB_DATA-1:0] o_data;
    wire o_done;

    // Clock generation: 12MHz (period 83.33ns)
    initial i_clk = 0;
    always #4 i_clk = ~i_clk; // 12MHz: 83 ns period -> 41.5 ns half-period, rounded to 41 ns (12.195 MHz

    // Variables for testbench
    integer timeout;

    // Task to generate a single baud tick
    task tick_once;

    integer m;
    begin
        // Esperar 39 ciclos de clock antes de generar el tick
        for (m = 0; m < 39; m = m + 1) @(posedge i_clk);
        i_baud_tick = 1;
        @(posedge i_clk);
        i_baud_tick = 0;
    end
    endtask

    // Task to wait n baud ticks
    task wait_ticks(input integer n);
        integer k;
        begin
            for (k = 0; k < n; k = k + 1) tick_once();
        end
    endtask

    // Task to send a byte (8N1)
    task send_byte(input [7:0] byte);
        integer j;
        begin
            // start bit
            i_rx = 0;
            wait_ticks(16);

            // data bits LSB first
            for (j = 0; j < 8; j = j + 1) begin
                i_rx = byte[j];
                wait_ticks(16);
            end

            // stop bit(s)
            i_rx = 1;
            wait_ticks(16 * NB_STOP);
        end
    endtask

    task test_uart_rx_byte(input [7:0] test_byte);
    begin
        timeout = 0;
        // Start the sending process and the receiving check in parallel
        fork
            // Sending process. 
            begin
                send_byte(test_byte);
            end

            // Receiving check process
            begin
                while (!o_done && timeout < 10000) begin
                    @(posedge i_clk);
                    timeout = timeout + 1;
                end
                if (!o_done) begin
                    $display("TIMEOUT: o_done not asserted for %h", test_byte);
                end else begin
                    $display("Received: %h", o_data);
                    if (o_data !== test_byte)
                        $display("FAIL: expected %h got %h", test_byte, o_data);
                    else
                        $display("PASS: byte %h received correctly", test_byte);
                end
            end
        join
            // Wait for o_done to be deasserted before finishing the task
            while (o_done) @(posedge i_clk);
        end
    endtask

    Uart_Rx #(
        .NB_DATA(NB_DATA),
        .NB_STOP(NB_STOP)
    ) uut (
        .i_clk(i_clk),
        .i_rx(i_rx),
        .i_baud_tick(i_baud_tick),
        .o_data(o_data),
        .o_done(o_done)
    );

     

    initial begin
        $display("Uart_Rx testbench started.");
        i_rx = 1; //idle state
        i_baud_tick = 0;

        // Wait for stabilization
        #50;

        // Test sending various bytes
        test_uart_rx_byte(8'hAA); // 10101010
        
        i_rx = 1;
        i_baud_tick = 0;
        #10000; // wait between tests
        test_uart_rx_byte(8'h55); // 01010101

        i_rx = 1;
        i_baud_tick = 0;
        #10000; // wait between tests
        test_uart_rx_byte(8'hFF); // 11111111

        i_rx = 1;
        i_baud_tick = 0;
        #10000; // wait between tests
        test_uart_rx_byte(8'h00); // 00000000

        i_rx = 1;
        i_baud_tick = 0;
        #10000; // wait between tests
        test_uart_rx_byte(8'h3C); // 00111100

        i_rx = 1;
        i_baud_tick = 0;
        #10000; // wait between tests
        test_uart_rx_byte(8'h20); // 00100000

        $display("Uart_Rx testbench finished.");
        $finish;
    end

endmodule