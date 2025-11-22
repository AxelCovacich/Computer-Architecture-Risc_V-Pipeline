 /* Module for register file 32 reg x 32 bits*/
module register_file #(
    parameter B = 32, // bits per word or register
              W = 5   // direction bits (2^5 = 32 registers)
)(
    input  wire clk,
    input  wire w_enable,                    
    input  wire [W-1:0] w_address, r_address1, r_address2,  // write/read addresses
    input  wire [B-1:0] w_data,
    output wire [B-1:0] r_data1, r_data2 
);
    reg [B-1:0] regs [2**W-1:0]; // bank of 32 registers of 32 bits

    // Combinational read
    assign r_data1 = (r_address1 != 0) ? regs[r_address1] : 0;      //x0 is always zero
    assign r_data2 = (r_address2 != 0) ? regs[r_address2] : 0;

    // synchronous write
    always @(posedge clk) begin
        if (w_enable && w_address != 0)
            regs[w_address] <= w_data;
    end
endmodule