/* UART Receiver */
module Uart_Rx
  /* MODULE PARAMETERS */
  #(
    // number of bits of data to receive by default
    parameter NB_DATA = 8,
    // number of stop bits to expect (1 or 2)
    parameter NB_STOP = 1
    )
    (
    input wire i_clk,
    input wire i_rx,
    input wire i_baud_tick,
    output reg [NB_DATA-1:0] o_data,
    output reg o_done,
  );

  /* INTERNAL SIGNALS */
  reg [1:0] r_state = 0;
  localparam IDLE = 2'b00;
  localparam START = 2'b01;
  localparam DATA = 2'b10;
  localparam STOP = 2'b11;

  
  reg [$clog2(NB_DATA)-1:0] bit_count = 0; // to count bits received. [2:0] if NB_DATA=8
  reg [NB_DATA-1:0] shift_reg = 0; // to shift in received bits
  reg [4:0] tick_count = 0; // to count ticks (16 per bit)

  always @(posedge i_clk) begin

    if(i_baud_tick) begin
      tick_count <= tick_count + 1;
    end

    case (r_state)
      IDLE: begin
        o_done <= 0;
        if (i_rx == 0) begin
          r_state <= START;
          tick_count <= 0;
        end
      end
      START: begin
        if (tick_count == 8) begin
          r_state <= DATA;
          bit_count <= 0;
          shift_reg <= 0;
          tick_count <= 0;
        end
      end
      DATA: begin
        if (tick_count == 16) begin
          shift_reg <= {i_rx, shift_reg[NB_DATA-1:1]};
          bit_count <= bit_count + 1;
          if (bit_count == NB_DATA-1) begin
            r_state <= STOP;
          end
          tick_count <= 0;
        end
      end
      STOP: begin
        if (tick_count == 16) begin
          if (i_rx == 1) begin
            //successful reception
            o_done <= 1;
            o_data <= shift_reg;
            //o_error <= 0; // Agregar un flag de error?
          end
          else begin
            o_done <= 0;
            o_data <= 0;
            //o_error <= 1; // Agregar un flag de error?
          end
          r_state <= IDLE;
          tick_count <= 0;
        end
      end
      default: begin
        r_state <= IDLE;
      end
    endcase
  end


endmodule