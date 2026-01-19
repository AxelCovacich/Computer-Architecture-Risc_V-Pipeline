`timescale 10ps / 10ps

module ldst_aligner_tb;
  /* PREPARATION */
  // constants for I/O for uut
  localparam NB_WORD = 32;
  // number of bits of the funct3 instruction field
  localparam NB_FUNCT3 = 3;
  // number of bits of the selector of the byte or halfword from a word
  localparam NB_BYTE_SEL = 2;
  // number of bits of the read data #2 (from registers), lower halfword 
  localparam NB_RDATA_2_LH = 16;
  // I/O for UUT
  reg [NB_WORD-1:0] i_reg_wd;
  reg [1:0] i_MemtoReg, i_MemWrite;
  reg [NB_FUNCT3-1:0] i_funct3;
  reg [NB_RDATA_2_LH-1:0] i_wd_dm_lh;
  reg [NB_BYTE_SEL-1:0] i_byte_n;
  wire [NB_WORD-1:0] o_reg_wd;
  wire o_loop_back_store;
  
  // constants to use on TVG
  localparam NULL_WORD = {NB_WORD{1'b0}};
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
    /* i_funct3 possible interesting (load/store ones) values */
  localparam FUNCT3_LB = 3'b000;
  localparam FUNCT3_LH = 3'b001;
  localparam FUNCT3_LW = 3'b010;
  localparam FUNCT3_LBU = 3'b100;
  localparam FUNCT3_LHU = 3'b101;
  localparam FUNCT3_SB = 3'b000;
  localparam FUNCT3_SH = 3'b001;
  localparam FUNCT3_SW = 3'b010;
  /* i_byte_n possible values */
  localparam BYTE_0 = 2'b00;
  localparam BYTE_1 = 2'b01;
  localparam BYTE_2 = 2'b10;
  localparam BYTE_3 = 2'b11;
  
  // size encoding
  localparam SIZE_BYTE = 2'b00;
  localparam SIZE_HALFWORD = 2'b01;
  localparam SIZE_WORD = 2'b10;
  
  // variables to use on TVG
  integer assert_n = -1;
  
  /* UNIT UNDER TEST */
  ldst_aligner uut (
    .i_reg_wd(i_reg_wd),
    .i_MemtoReg(i_MemtoReg),
    .i_MemWrite(i_MemWrite),
    .i_funct3(i_funct3),
    .i_wd_dm_lh(i_wd_dm_lh),
    .i_byte_n(i_byte_n),
    .o_reg_wd(o_reg_wd),
    .o_loop_back_store(o_loop_back_store)
  );

/* Auxiliary assertion task; displays message if fails */
  task assert
    (
      input [NB_WORD-1:0] exp_reg_wd,
      input exp_loop_back_store
    );
    begin
      assert_n = assert_n + 1;
      if( o_reg_wd !== exp_reg_wd || o_loop_back_store !== exp_loop_back_store )
      begin  
        $display("FAIL #%d: non-expected values on outputs.", assert_n);
        $display("o_reg_wd = %h (exp: %h)", o_reg_wd, exp_reg_wd);
        $display("o_loop_back_store = %b (exp: %b)", o_loop_back_store, exp_loop_back_store);
      end
    end
  endtask
  
  /* TEST VECTOR GENERATOR */
    initial begin
        $display("ldst_aligner testbench started. On failure, attend the",
        "one with lower #n first.");
        // initialization of inputs to default values
        #1 i_reg_wd = NULL_WORD;
        #1 i_MemtoReg = LOW;
        #1 i_MemWrite = LOW;
        #10 assert( NULL_WORD, LOW ); // 0: default values

        //load instructions 
        //LB from byte 2
        #1 i_reg_wd = 32'h00FE_80FF;
        #1 i_MemtoReg = HIGH;
        #1 i_funct3 = FUNCT3_LB;
        #1 i_byte_n = BYTE_2;
        #10 assert( 32'hFFFF_FFFE, LOW ); // 1:

        //LB from byte 0
        #1 i_reg_wd = 32'h0000_007F;
        #1 i_byte_n = BYTE_0;
        #10 assert( 32'h0000_007F, LOW ); // 2

        //LH from lower halfword
        #1 i_reg_wd = 32'h8000_7FFF;
        #1 i_funct3 = FUNCT3_LH;
        #1 i_byte_n = BYTE_0;
        #10 assert( 32'h0000_7FFF, LOW ); // 3

        //LH from higher halfword
        #1 i_reg_wd = 32'h7FFF_8000;
        #1 i_byte_n = BYTE_2;
        #10 assert( 32'h0000_7FFF, LOW ); // 4

        //LHU from lower halfword
        #1 i_reg_wd = 32'hFFFF_8000;
        #1 i_funct3 = FUNCT3_LHU;
        #1 i_byte_n = BYTE_0;
        #10 assert( 32'h0000_8000, LOW ); // 5

        //LHU from higher halfword
        #1 i_reg_wd = 32'h8000_FFFF;
        #1 i_byte_n = BYTE_2;
        #10 assert( 32'h0000_8000, LOW ); // 6  

        //LW
        #1 i_reg_wd = 32'hDEAD_BEEF;
        #1 i_funct3 = FUNCT3_LW;
        #10 assert( 32'hDEAD_BEEF, LOW ); // 7

        //LBU from byte 1
        #1 i_reg_wd = 32'hFFFF_80AB;
        #1 i_funct3 = FUNCT3_LBU;
        #1 i_byte_n = BYTE_1;
        #10 assert( 32'h0000_0080, LOW ); // 8

        //LBU from byte 3
        #1 i_reg_wd = 32'h80EE_FFFF;
        #1 i_funct3 = FUNCT3_LBU;
        #1 i_byte_n = BYTE_3;
        #10 assert( 32'h0000_0080, LOW ); // 9


        //store instructions
        //SB to byte 0
        #1 i_MemtoReg = LOW;
        #1 i_MemWrite = HIGH;
        #1 i_funct3 = FUNCT3_SB;
        #1 i_byte_n = BYTE_0;
        #1 i_reg_wd = 32'h1234_5678;
        #1 i_wd_dm_lh = 16'h00BE;
        #10 assert( 32'h1234_56BE, HIGH ); // 10
        //SB to byte 1
        #1 i_byte_n = BYTE_1;
        #10 assert( 32'h1234_BE78, HIGH ); // 11
        //SB to byte 2
        #1 i_byte_n = BYTE_2;
        #10 assert( 32'h12BE_5678, HIGH ); // 12
        //SB to byte 3
        #1 i_byte_n = BYTE_3;
        #10 assert( 32'hBE34_5678, HIGH ); // 13

        //SH to lower halfword
        #1 i_funct3 = FUNCT3_SH;
        #1 i_byte_n = BYTE_0;
        #1 i_wd_dm_lh = 16'hC0DE;
        #10 assert( 32'h1234_C0DE, HIGH ); // 14
        //SH to higher halfword
        #1 i_byte_n = BYTE_2;
        #10 assert( 32'hC0DE_5678, HIGH ); // 15

        //SW
        #1 i_funct3 = FUNCT3_SW;
        #1 i_reg_wd = 32'hDEAD_BEEF;
        #10 assert( 32'hDEAD_BEEF, LOW ); // 16
                
        $display("ldst_aligner testbench finished.");
    end
endmodule