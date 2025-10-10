`timescale 10ns / 1ns
module Uart_Tx_testbench;
    /* PREPARATION */
    // Constants for UUT
    localparam NB_DATA = 8;
    localparam NB_STOP = 1;
    
    reg [7:0] test_byte;

    // I/O for UUT
    reg i_clk;
    reg i_tx_start;
    reg [NB_DATA-1:0] i_data;
    reg i_baud_tick;
    wire o_tx;
    wire o_tx_done;
    // Clock generation: 12MHz (period 83.33ns)
    initial i_clk = 0;
    always #4 i_clk = ~i_clk; // 12MHz: 83 ns period -> 41.5 ns half-period, rounded to 41 ns (12.195 MHz)


    // Instantiate the Unit Under Test (UUT)
    Uart_Tx #(
        .NB_DATA(NB_DATA),
        .NB_STOP(NB_STOP)
    ) uut (
        .i_clk(i_clk),
        .i_tx_start(i_tx_start),
        .i_data(i_data),
        .i_baud_tick(i_baud_tick),
        .o_tx(o_tx),
        .o_tx_done(o_tx_done)
    );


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

    task send_byte_alu(input [7:0] byte);
        begin
            // start signal
            i_tx_start = 1;
            i_data = byte;
            
        end
    endtask

    task assert_tx_line(input [7:0] exp_byte);
        integer n;
        begin
            // wait for start bit: muestrear a la mitad
            wait (o_tx == 1'b0);
            wait_ticks(8);
            if (o_tx !== 1'b0) $error("Start bit wrong (got %b)", o_tx);

            // Datos: LSB primero, muestrear cada 16 ticks
            for (n = 0; n < 8; n = n + 1) begin
                wait_ticks(16);
                if (o_tx !== exp_byte[n]) $error("Data bit %0d wrong (got %b exp %b)", n, o_tx, exp_byte[n]);
                test_byte[n] = o_tx;
            end

            // Stop: muestrear a la mitad
            wait_ticks(16);
            if (o_tx !== 1'b1) begin
                $error("Stop bit wrong (got %b)", o_tx);
            end
            wait_ticks(8); // wait to finish the stop bit
            
            
            if (test_byte !== exp_byte) begin
                $error("Received byte mismatch (got %h exp %h)", test_byte, exp_byte);
            end else begin
                $display("Byte %02X transmitted correctly. Received %02X", exp_byte, test_byte);
            end
            
        end
endtask

task test_uart_tx_byte(input [7:0] test_byte);
    begin
        // Start the sending process and the receiving check in parallel
        fork
            // Sending process. 
            begin
                send_byte_alu(test_byte);
            end

            // Receiving check process
            begin
                assert_tx_line(test_byte);
            end
        join
    end
endtask

initial begin
    // Initialize inputs
    $display("Uart_Tx testbench started.");
    i_tx_start = 0;
    i_data = 0;
    i_baud_tick = 0;
    
    #100

    test_uart_tx_byte(8'hA5);

    i_tx_start = 0;
    i_data = 0;
    i_baud_tick = 0;
    #5000

    test_uart_tx_byte(8'h3C);

    i_tx_start = 0;
    i_data = 0;
    i_baud_tick = 0;

    #5000

    test_uart_tx_byte(8'hFF);
    i_tx_start = 0;
    i_data = 0;
    i_baud_tick = 0;

    #5000

    test_uart_tx_byte(8'h00);

    $display("Uart_Tx testbench completed.");
    $stop;
end

    

endmodule