=begin
  An instance of this class represents the abstract state of a pseudo-RV32I, 5 stages pipeline. This is just a model class (on the MVC paradigm), and hence the state of thy
   instance is expected to be updated from the control machinery (#Artix7UART).
=end
class RV32
  
  # number of registers
  N_REGISTERS = 32
  # number of data memory entries
  N_DMEM_ENTRIES = 64
  # NOP machine code instruction word value as a decimal
  NOP_INSTR_WORD = 43
  
  # everything but @pristine and @halt_left (those are booleans) save integers on its inner values 
  attr_accessor :stages, :registers, :d_mem, :halt_left
  attr_writer :pristine
  
  # Initializes a default/unknown state of the pipeline.
  def initialize
    @stages = {
      if: {
        pc: nil
      },
      id: {
        pc: nil,
        instr: nil
      },
      ex: {
        MemRead: nil,
        MemtoReg: nil,
        ALUOp: nil,
        MemWrite: nil,
        ALUSrc: nil,
        RegWrite: nil,
        pc: nil,
        read_data_1: nil,
        read_data_2: nil,
        imm: nil,
        funct3: nil,
        funct7_5: nil,
        rs1: nil,
        rs2: nil,
        rd: nil
      },
      mem: {
        MemRead: nil,
        MemtoReg: nil,
        MemWrite: nil,
        RegWrite: nil,
        ALU_res: nil,
        wd_dm: nil,
        funct3: nil,
        rd: nil
      },
      wb: {
        MemtoReg: nil,
        MemWrite: nil,
        RegWrite: nil,
        dm_rd: nil,
        ALU_res: nil,
        wd_dm_lh: nil,
        funct3: nil,
        rd: nil
      }}
    # N_REGISTERS entries long, only register x0 has a fixed value = 0
    @registers = [0]
    # N_DMEM_ENTRIES entries long
    @d_mem = []
    # assuming just-after-manual-rst FPGA current state
    @pristine = true
    @halt_left = false
  end

  # @pristine getter.
  def pristine
    if(@pristine.nil?)
      @pristine = pristine?()
    end
    @pristine
  end
  
  private

  # @return [Boolean]
  # Checks by introspection, if the RV32 is in a pristine state.
  def pristine?
    @stages.each_value do |stage|
      stage.each_pair do |k, v|
        if((v != 0) && (v != nil))
          # everything must be 0 or nil (which in this last case means: debugging data not received yet)
          return false
        end
      end
    end
    true
  end
end
