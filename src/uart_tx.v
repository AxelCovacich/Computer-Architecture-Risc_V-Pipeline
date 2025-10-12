/* UART Transmitter */
module Uart_Tx
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to transmit by default
    parameter NB_DATA = 8,
    // number of stop bits to send (1 or 2)
    parameter NB_STOP = 1
    )
    (
    input wire i_clk,
    input wire i_tx_start,
    input wire [NB_DATA-1:0] i_data,
    input wire i_baud_tick,
    output reg o_tx,
    output reg o_tx_done
    );

    /* INTERNAL SIGNALS */
    reg [1:0] t_state;
    reg [NB_DATA-1:0] data_reg;
    reg [$clog2(NB_DATA)-1:0] bit_count = 0; // to count bits transmitted. [2:0] if NB_DATA=8
    reg [4:0] tick_count = 0; // to count ticks (16 per bit)

    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam DATA = 2'b10;
    localparam STOP = 2'b11;

    integer i;

    initial begin
      o_tx = 1'b1; // line is idle high
      o_tx_done = 1'b0;
      t_state = IDLE;
      bit_count = 0;
      tick_count = 0;
    end

    always @(posedge i_clk) begin
        if(i_baud_tick) begin
            tick_count <= tick_count + 1;
        end

        case(t_state)
            IDLE: begin
                o_tx <= 1'b1;
                o_tx_done <= 1'b0;
                if(i_tx_start) begin
                    t_state <= START;
                    data_reg <= i_data;
                    tick_count <= 0;
                end
            end
            START: begin
                o_tx <= 1'b0; // start bit
                if(tick_count == 16) begin
                    t_state <= DATA;
                    tick_count <= 0;
                    bit_count <= 0;
                end
            end
            DATA: begin
                o_tx <= data_reg[bit_count];
                if(tick_count == 16) begin
                    tick_count <= 0;
                    bit_count <= bit_count + 1;
                    if(bit_count == NB_DATA - 1) begin
                        t_state <= STOP;
                    end
                end
            end
            STOP: begin
                o_tx <= 1'b1; // stop bit
                if(tick_count == 16) begin
                    tick_count <= 0;
                    t_state <= IDLE;
                    o_tx_done <= 1'b1;
                end
            end
        endcase
    end

endmodule