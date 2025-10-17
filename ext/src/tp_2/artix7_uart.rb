# UART interface to the Artix-7 FPGA. Customized purpose.
class Artix7UART
  
  DEFAULT_PORT = "COM7".freeze
  BAUD_RATE = 19200
  SAFETY_DELAY = 0.01
  MIN_INPUT_V = 0
  MAX_INPUT_V = 255
  OPCODES = {
    'ADD' => 0b100000,
    'SUB' => 0b100010,
    'AND' => 0b100100,
    'OR' => 0b100101,
    'XOR' => 0b100110,
    'SRA' => 0b000011,
    'SRL' => 0b000010,
    'NOR' => 0b100111
  }

  # @param data_a [Integer] must be on range [0, 255]
  # @param data_b [Integer] must be on range [0, 255]
  # @param opcode [Integer] must be on range [0, 255], and not all values are valids, but that's a problem of the ALU
  # @return [Array(Integer, Boolean, Boolean), FalseClass] if there's success: the result, zero, and carry flags; if not, then *false*
  # Writes to DEFAULT_PORT the "3 inputs", and returns a potential result received as response.
  def send_inputs(data_a, data_b, opcode)
    if(try_connection())
      # prepare the stream to send
      bytes = [data_a, data_b, opcode]
      # send bytes
      bytes.each do |byte|
        @serial.write([byte].pack("C"))
        sleep(SAFETY_DELAY)
      end
      # receive bytes (result byte, and another one in which the zero and carry flags are encoded as: 0b000000ZC)
      sleep(SAFETY_DELAY)
      result = @serial.getbyte
      encoded_zc = @serial.getbyte
      zero = (encoded_zc & 2) == 2
      carry = (encoded_zc & 1) == 1
      return [result, zero, carry]
    end
    # something went wrong
    [false, false, false]
  end
  
  def disconnect
    if(@serial && !@serial.closed?)
      @serial.close()
      puts("SUCCESS: Connection successfully ended with #{DEFAULT_PORT}.")
    end
  end
  
  private

  # @return [Boolean]
  def try_connection
    if(@serial && !@serial.closed?)
      return true
    else
      begin
        @serial = Serial.new(DEFAULT_PORT, BAUD_RATE)
      rescue RubySerial::Error
        warn("WARNING: Unable to connect to #{DEFAULT_PORT}.")
        return false
      else
        puts("SUCCESS: Connection stablished with #{DEFAULT_PORT}.")
        return true
      end
    end
  end
end
