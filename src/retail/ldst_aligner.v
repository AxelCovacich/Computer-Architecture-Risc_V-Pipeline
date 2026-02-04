/* 
* Aligns, if aplicable, i_reg_wd, converting it onto o_reg_wd, otherwise,
*  bypasses the value.
* The alignment is a need for instructions LB, LH, LBU, LHU, SB, SH.
* As a second objective, flags the MEM stage if there's the need of make a
*  "loop back" of the current instruction, this is: instead of following the
*  natural course of an instruction ... -> MEM -> WB, there are 2 instructions
*  that needs to violate this: SB and SH; they need to do ... -> MEM -> MEM. 
*/
module ldst_aligner
  /* MODULE PARAMETERS */
  #(
    // number of bits of word to operate with by default
    parameter NB_WORD = 32,
    // number of bits of the funct3 instruction field
    parameter NB_FUNCT3 = 3,
    // number of bits of the selector of the byte or halfword from a word
    parameter NB_BYTE_SEL = 2,
    // number of bits of the read data #2 (from registers), lower halfword 
    parameter NB_RDATA_2_LH = 16
  )
  /* MODULE I/O PORT DECLARATION */
  (
    input wire [NB_WORD-1:0] i_reg_wd,
    input wire i_MemtoReg, i_MemWrite,
    input wire [NB_FUNCT3-1:0] i_funct3,
    // former read_data_2[15:0] in the EX stage
    input wire [NB_RDATA_2_LH-1:0] i_wd_dm_lh,
    // byte number; or the MSB signals which halfword
    input wire [NB_BYTE_SEL-1:0] i_byte_n,
    output reg [NB_WORD-1:0] o_reg_wd,
    output reg o_loop_back_store
  );
  
  /* BODY */
  /* CONSTANTS */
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
  /* bit locations among a word */
  localparam BYTE0_LSB = 0;
  localparam BYTE0_MSB = 7;
  localparam BYTE1_LSB = 8;
  localparam BYTE1_MSB = 15;
  localparam BYTE2_LSB = 16;
  localparam BYTE2_MSB = 23;
  localparam BYTE3_LSB = 24;
  localparam BYTE3_MSB = 31;
  /* others */
  // aux single bit flags
  localparam LOW = 1'b0;
  localparam HIGH = 1'b1;
  // masks
  localparam B_MASK = 32'hFF;
  localparam HW_MASK = 32'hFFFF; 
  // number of bits of a byte; and halfword
  localparam NB_B = 8;
  localparam NB_HW = 16;
  
  /* RTL */
  always @(*) begin
    if(i_MemtoReg & !i_MemWrite) begin
      // a load instruction
      case(i_funct3)
        FUNCT3_LB:
          begin
            case(i_byte_n)
              BYTE_0:
                o_reg_wd = {{(NB_B*3){i_reg_wd[BYTE0_MSB]}},
                  i_reg_wd[BYTE0_MSB:BYTE0_LSB]};
              BYTE_1:
                o_reg_wd = {{(NB_B*3){i_reg_wd[BYTE1_MSB]}},
                  i_reg_wd[BYTE1_MSB:BYTE1_LSB]};
              BYTE_2:
                o_reg_wd = {{(NB_B*3){i_reg_wd[BYTE2_MSB]}},
                  i_reg_wd[BYTE2_MSB:BYTE2_LSB]};
              BYTE_3:
                o_reg_wd = {{(NB_B*3){i_reg_wd[BYTE3_MSB]}},
                  i_reg_wd[BYTE3_MSB:BYTE3_LSB]};
            endcase
            o_loop_back_store = LOW;
          end
        FUNCT3_LH:
          begin
            if(i_byte_n[1]) begin
              // higher halfword; sign-extend
              o_reg_wd = {{(NB_B*2){i_reg_wd[BYTE3_MSB]}},
                i_reg_wd[BYTE3_MSB:BYTE2_LSB]};
            end else begin
              // lower halfword; sign-extend
              o_reg_wd = {{(NB_B*2){i_reg_wd[BYTE1_MSB]}},
                i_reg_wd[BYTE1_MSB:BYTE0_LSB]};
            end
            o_loop_back_store = LOW;
          end
        FUNCT3_LW:
          begin
            // bypass
            o_reg_wd = i_reg_wd;
            o_loop_back_store = LOW;
          end
        FUNCT3_LBU:
          begin
            case(i_byte_n)
              BYTE_0:
                o_reg_wd = {{(NB_B*3){1'b0}}, i_reg_wd[BYTE0_MSB:BYTE0_LSB]};
              BYTE_1:
                o_reg_wd = {{(NB_B*3){1'b0}}, i_reg_wd[BYTE1_MSB:BYTE1_LSB]};
              BYTE_2:
                o_reg_wd = {{(NB_B*3){1'b0}}, i_reg_wd[BYTE2_MSB:BYTE2_LSB]};
              BYTE_3:
                o_reg_wd = {{(NB_B*3){1'b0}}, i_reg_wd[BYTE3_MSB:BYTE3_LSB]};
            endcase
            o_loop_back_store = LOW;
          end
        FUNCT3_LHU:
          begin
            if(i_byte_n[1]) begin
              // higher halfword; zero-extend
              o_reg_wd = {{(NB_B*2){1'b0}}, i_reg_wd[BYTE3_MSB:BYTE2_LSB]};
            end else begin
              // lower halfword; zero-extend
              o_reg_wd = {{(NB_B*2){1'b0}}, i_reg_wd[BYTE1_MSB:BYTE0_LSB]};
            end
            o_loop_back_store = LOW;
          end
        // shall never get here
        default:
          begin
            // bypass
            o_reg_wd = i_reg_wd;
            o_loop_back_store = LOW;
          end
      endcase
    end else if(i_MemWrite) begin
      // a store instruction
      case(i_funct3)
        FUNCT3_SB:
          begin
            // clean target bits first, then load the new ones
            o_reg_wd = (i_reg_wd & ~(B_MASK << (i_byte_n * NB_B))) |
              ({{(NB_B*3){1'b0}}, i_wd_dm_lh[BYTE0_MSB:BYTE0_LSB]} <<
              (i_byte_n * NB_B));
            o_loop_back_store = HIGH;
          end
        FUNCT3_SH:
          begin
            // clean target bits first, then load the new ones
            o_reg_wd = (i_reg_wd & ~(HW_MASK << (i_byte_n[1] * NB_HW))) |
              ({{(NB_B*2){1'b0}}, i_wd_dm_lh} << (i_byte_n[1] * NB_HW));
            o_loop_back_store = HIGH;
          end
        FUNCT3_SW:
          begin
            // bypass
            o_reg_wd = i_reg_wd;
            o_loop_back_store = LOW;      
          end
        // shall never get here
        default:
          begin
            // bypass
            o_reg_wd = i_reg_wd;
            o_loop_back_store = LOW;
          end
      endcase
    end else begin
      // other non load/store instruction; bypass
      o_reg_wd = i_reg_wd;
      o_loop_back_store = LOW;
    end
  end
endmodule
