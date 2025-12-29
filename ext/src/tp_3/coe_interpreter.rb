# This singleton class isn't a full interpreter; only handles radix 2 and 16. No comments on the COE accepted. A HALT instr is expected somewhere (at the end makes sense).
class COEInterpreter
  
  # decimal representation
  HALT_INSTR_MACHINE_CODE = 11
  
  # @param path [String] COE file path
  # @return [Array<Integer>] of instructions
  # May throw IOError exception.
  def self.parse(path)
    # make sure the file exist
    if(!File.file?(path))
      raise IOError, "\"#{path}\" is not a file, or it doesn't exist."
    end
    # open and parse
    coe_content = File.read(path)
    m = coe_content.match(/memory_initialization_radix\s*=\s*(2|16)\s*;\s*/i) #: MatchData or NilClass
    # make sure the radix exist and well formated as expected
    if(m.nil?)
      raise IOError, "Radix not well formatted or unexpected on \"#{File.basename(path)}\"."
    end
    radix = m[1].to_i #: Integer, i.e.: 2 or 16
    # parse vector, if possible
    m = m.post_match.match(/memory_initialization_vector\s*=\s*(.+);\s*\z/im) #: MatchData or NilClass
    if(m.nil?)
      raise IOError, "Vector not well formatted or unexpected on \"#{File.basename(path)}\"."
    end
    vector = m[1] #: String
    raw_instructions = \
      if(radix == 2)
        vector.scan(/([01]+),?/).flatten #: Array<String>
      else
        # 16
        vector.scan(/([0-9a-fA-F]+),?/).flatten #: Array<String>
      end
    # detect empty vector
    if(raw_instructions.empty?)
      raise IOError, "Vector found empty or not well formatted on \"#{File.basename(path)}\"."
    end
    # store them as integers
    instructions = raw_instructions.map {|i| i.to_i(radix)}
    # at least one HALT instruction is mandatory
    if(!instructions.include?(HALT_INSTR_MACHINE_CODE))
      raise IOError, "No HALT instruction found on \"#{File.basename(path)}\"."
    end
    # all went good
    instructions
  end
end
