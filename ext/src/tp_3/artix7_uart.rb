=begin
  UART interface to the Artix-7 FPGA. Customized purpose. It's recommended that the board is already plugged to the DEFAULT_PORT when starting this program; and as a second
   step, perform a manual rst on the board, so to receive the first mandatory debug data burst from the FPGA, and hence its pristine actual state.
=end
class Artix7UART
  
  # comm related
  DEFAULT_PORT = 'COM6'.freeze
  BAUD_RATE = 19200
  # tx commands
  STEP_CMD_CODE = 165
  RUN_CMD_CODE = 90
  IM_RW_CMD_CODE = 60
  # single bit states
  HIGH = 1
  LOW = 0
  # aux strs for #%(), in order to pass certain number to its binary str representation 
  BYTE_FMT = '%08b'.freeze
  WORD_FMT = '%032b'.freeze
  # number of bytes per word
  N_BYTES_PER_WORD = 4
  # others
  DEBUGGING_BYTES_TO_RCV = 435
  APPROX_RCV_FRAME_TIMING = 0.23
  RCV_FRAME_TIMEOUT = APPROX_RCV_FRAME_TIMING * 2
  BIT_MASKS = [1, 2, 4, 8, 16, 32, 64, 128].freeze
  
  # @param rv32 [RV32]
  def initialize(rv32)
    # holds the state of the pipeline
    @rv32 = rv32
    # try connection against the FPGA
    try_connection()
  end

  # @return [Boolean] false on being unable to connect to the FPGA
  # Sends to the FPGA the RUN command.
  def tx_run_cmd
    # if can't connect to the board, do nothing
    return false if !try_connection()
    # reached this point, the connection was successfull
    @serial.write([RUN_CMD_CODE].pack('C'))
    # mirror FPGA state locally
    @rv32.pristine = false
    # probably @rv32.halt_left (unless there's an infinite loop in the running program), but that's discovered through the incoming debugging data automatically
    true
  end

  # @return [Boolean] false on being unable to connect to the FPGA
  # Sends to the FPGA the STEP command.
  def tx_step_cmd
    # if can't connect to the board, do nothing
    return false if !try_connection()
    # reached this point, the connection was successfull
    @serial.write([STEP_CMD_CODE].pack('C'))
    # mirror FPGA state locally
    @rv32.pristine = false
    # we won't know if @rv32.halt_left until the incoming debugging data frame is received
    true
  end
  
  # @param instructions [Array<Integer>]
  # @return [Boolean] false on being unable to connect to the FPGA
  # Sends to the FPGA the IM_RW command, along with the instructions.
  def tx_im_rw_cmd(instructions)
    # if can't connect to the board, do nothing
    return false if !try_connection()
    # reached this point, the connection was successfull
    @serial.write([IM_RW_CMD_CODE].pack('C'))
    # send the new instructions
    instructions.each do |instr|
      instr_s = WORD_FMT % instr
      # LSB first
      @serial.write([instr_s[24..31].to_i(2)].pack('C'))
      @serial.write([instr_s[16..23].to_i(2)].pack('C'))
      @serial.write([instr_s[8..15].to_i(2)].pack('C'))
      @serial.write([instr_s[0..7].to_i(2)].pack('C'))
    end
    # mirror FPGA state locally
    @rv32.stages[:if][:pc] = 0
    @rv32.pristine = true
    @rv32.halt_left = false
    true
  end
  
  # @return [Integer, FalseClass] false on being unable to connect to the FPGA
  # As there's no way to peek the buffer using *rubyserial*, at least a byte must be consumed from the buffer. This method is blocking until then. Shall be called
  # before #receive_debugging_data().
  def check_rx_buffer
    # if can't connect to the board, do nothing
    return false if !try_connection()
    @rx_frame ||= []
    # next call is non-blocking, hence the workaround
    begin
      while(!(byte = @serial.getbyte()))
        # hold for FPGA to start sending debugging data
        sleep(0.1)
      end
    rescue RubySerial::Error => e
      # expected when closing the main window as the main thread uses #disconnect(); terminate this non-main thread
      if(e.message == 'ERROR_INVALID_HANDLE')
        exit(true)
      # this is usually thrown on board manual disconnection
      elsif(e.message == 'ERROR_ACCESS_DENIED' || e.message == 'RubySerial::Error')
        disconnect(false)
        # clear possible partial frame
        @rx_frame.clear()
        return false
      else
        raise e
      end
    end
    @rx_frame << byte
  end
  
  # This method shall be called after #check_rx_buffer(), they work in tandem. This method doesn't check for an active connection.
  def receive_debugging_data
    # receive the rest of the frame
    Timeout.timeout(RCV_FRAME_TIMEOUT, Timeout::Error, 'Timeout achieved to receive debugging frame. Discarding partial frame.') do
      while(@rx_frame.length() != (DEBUGGING_BYTES_TO_RCV))
        begin
          # next call is non-blocking, hence the workaround
          while(!(byte = @serial.getbyte()))
            # minimum hold time for UART rx buffer to receive a byte
            sleep(0.01)
          end
        rescue RubySerial::Error => e
          # expected when closing the main window as the main thread uses #disconnect(); terminate this non-main thread
          if(e.message == 'ERROR_INVALID_HANDLE')
            exit(true)
            # this is usually thrown on board manual disconnection  
          elsif(e.message == 'ERROR_ACCESS_DENIED' || e.message == 'RubySerial::Error')
            disconnect(false)
            # clear partial frame
            @rx_frame.clear()
            return
          else
            raise e
          end  
        end
        @rx_frame << byte
      end
    end
    
    # aux lambda to decode a word
    dw = ->(bytes) {(bytes.reverse.inject('') {|s, b| s << (BYTE_FMT % b)}).to_i(2)}
    # then decode
    stages = @rv32.stages
    # IF
    stages[:if][:pc] = dw.call(@rx_frame[0..3])
    # ID
    stage = stages[:id]
    stage[:pc] = dw.call(@rx_frame[4..7])
    stage[:instr] = dw.call(@rx_frame[8..11])
    # EX
    stage = stages[:ex]
    # undecoded byte
    ub = @rx_frame[12]
    stage[:MemRead] = (ub & BIT_MASKS[2]) != 0 ? HIGH : LOW
    stage[:MemtoReg] = (ub & BIT_MASKS[1]) != 0 ? HIGH : LOW
    # bits 6, and 7 used for ALUOp
    stage[:ALUOp] = (ub & 0b11000000) >> 6
    stage[:MemWrite] = (ub & BIT_MASKS[3]) != 0 ? HIGH : LOW
    # bits 4, and 5 used for ALUSrc
    stage[:ALUSrc] = (ub & 0b00110000) >> 4
    stage[:RegWrite] = (ub & BIT_MASKS[0]) != 0 ? HIGH : LOW
    stage[:pc] = dw.call(@rx_frame[13..16])
    stage[:read_data_1] = dw.call(@rx_frame[17..20])
    stage[:read_data_2] = dw.call(@rx_frame[21..24])
    stage[:imm] = dw.call(@rx_frame[25..28])
    ub = @rx_frame[29]
    # bits 0, 1, and 2 used for funct3
    stage[:funct3] = (ub & 0b00000111)
    stage[:funct7_5] = (ub & BIT_MASKS[3]) != 0 ? HIGH : LOW
    # to not send another byte just for this flag, it's sent embedded between other data
    @rv32.halt_left = (ub & BIT_MASKS[4]) != 0 ? true : false
    stage[:rs1] = @rx_frame[30]
    stage[:rs2] = @rx_frame[31]
    stage[:rd] = @rx_frame[32]
    # MEM
    stage = stages[:mem]
    ub = @rx_frame[33]
    stage[:MemRead] = (ub & BIT_MASKS[2]) != 0 ? HIGH : LOW
    stage[:MemtoReg] = (ub & BIT_MASKS[1]) != 0 ? HIGH : LOW
    stage[:MemWrite] = (ub & BIT_MASKS[3]) != 0 ? HIGH : LOW
    stage[:RegWrite] = (ub & BIT_MASKS[0]) != 0 ? HIGH : LOW
    stage[:ALU_res] = dw.call(@rx_frame[34..37])
    stage[:wd_dm] = dw.call(@rx_frame[38..41])
    ub = @rx_frame[42]
    # bits 0, 1, and 2 used for funct3
    stage[:funct3] = (ub & 0b00000111)
    # bits 3, 4, 5, 6, and 7 used for rd
    stage[:rd] = (ub & 0b11111000) >> 3
    # WB
    stage = stages[:wb]
    ub = @rx_frame[43]
    stage[:MemtoReg] = (ub & BIT_MASKS[1]) != 0 ? HIGH : LOW
    stage[:MemWrite] = (ub & BIT_MASKS[2]) != 0 ? HIGH : LOW
    stage[:RegWrite] = (ub & BIT_MASKS[0]) != 0 ? HIGH : LOW
    stage[:dm_rd] = dw.call(@rx_frame[44..47])
    stage[:ALU_res] = dw.call(@rx_frame[48..51])
    ub = @rx_frame[52]
    # bits 0, 1, and 2 used for funct3
    stage[:funct3] = (ub & 0b00000111)
    # bits 3, 4, 5, 6, and 7 used for rd
    stage[:rd] = (ub & 0b11111000) >> 3
    stage[:wd_dm_lh] = dw.call(@rx_frame[53..54])
    # registers
    @rx_frame[55..178].each_slice(N_BYTES_PER_WORD).with_index do |bytes_tuple, index|
      @rv32.registers[index + 1] = dw.call(bytes_tuple)
    end
    # data memory
    @rx_frame[179...DEBUGGING_BYTES_TO_RCV].each_slice(N_BYTES_PER_WORD).with_index do |bytes_tuple, index|
      @rv32.d_mem[index] = dw.call(bytes_tuple)
    end
    # set to discover if the RV32 is in a pristine state
    @rv32.pristine = nil
    # cleaning
    @rx_frame.clear()
    
  # too much time passed awaiting for the full debugging data frame  
  rescue Timeout::Error => e
    warn(e.message)
    # discard partial frame
    @rx_frame.clear()
  end

  # @param kill_non_main_threads [Boolean] pass `false` here if you are not terminating the entire app
  # Tries to terminate a possible active communication with the FPGA.
  # This method can be accessed by the "UART rx" thread, and the "UART tx" one (the one that send commands), hence proper sync is performed to evade race conditions.
  def disconnect(kill_non_main_threads = true)
    @mutex ||= Mutex.new()
    @mutex.synchronize do
      if(@serial && !@serial.closed?)
        @serial.close()
        # if there's an active @serial, there's an active rx thread too, kill it to prevent reconnection before exiting
        Thread.list.each {|t| t.kill() unless t == Thread.main()} if kill_non_main_threads
        puts("SUCCESS: Connection successfully ended with #{DEFAULT_PORT}.")
      end
    end
  end

  private
  
  # @return [Boolean]
  # Tries to establish communication with the FPGA through the UART-USB *DEFAULT_PORT*. 
  # This method can be accessed by the "UART rx" thread, and the "UART tx" one (the one that send commands), hence proper sync is performed to evade race conditions.
  def try_connection
    @mutex ||= Mutex.new()
    @mutex.synchronize do
      if(@serial && !@serial.closed?)
        true
      else
        begin
          @serial = Serial.new(DEFAULT_PORT, BAUD_RATE)
        rescue RubySerial::Error
          warn("WARNING: Unable to connect to #{DEFAULT_PORT}.") if !@cfb
          # connection feedback warned; useful to evade the message spam
          @cfb = true
          false
        else
          puts("SUCCESS: Connection stablished with #{DEFAULT_PORT}.")
          @cfb = false
          true
        end
      end
    end
  end
end
