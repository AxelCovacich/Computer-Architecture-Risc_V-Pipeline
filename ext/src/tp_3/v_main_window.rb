module Fox; class MainWindow < FXMainWindow

  WIDTH = 1366
  HEIGHT = 500
  MAX_CHARS_ON_PATH = 260
  # value in seconds
  TIMEOUT_FOR_CMDS = 0.5
  
  # @param app [App]
  def initialize(app)
    # initialize app
    @app = app
    super(app, 'TP 3', icon: @app.icon, width: WIDTH, height: HEIGHT, padLeft: 4, padRight: 6,
          padBottom: 5, padTop: 5, opts: DECOR_TITLE|DECOR_MINIMIZE|DECOR_CLOSE|DECOR_BORDER)
    # initialize embedded system state holder
    @rv32 = RV32.new()
    # initialize driver
    @artix7_uart = Artix7UART.new(@rv32)
    
    # try driver disconnection before going out
    connect(SEL_CLOSE) do |sender, selector, data|
      @artix7_uart.disconnect()
      0
    end
    # trap alt + f4
    accelTable.addAccel(fxparseAccel("Alt+F4"), self, FXSEL(SEL_CLOSE, 0))

    # create fixed widgets
    create_status_bar()

    # create dynamic widgets
    v_0 = FXVerticalFrame.new(self, opts: LAYOUT_FILL, padTop: 0, padLeft: 2, padRight: 2)
    
    # upper part
    h_0 = FXHorizontalFrame.new(v_0, opts: LAYOUT_FILL, padTop: 0)
    # IF
    gb_0 = FXGroupBox.new(h_0, 'IF', LAYOUT_FILL_Y|FRAME_LINE, padTop: 0) {|w| w.font = @app.fonts[:bold]}
    h_1 = FXHorizontalFrame.new(gb_0, padding: 0)
    v_1 = FXVerticalFrame.new(h_1, LAYOUT_FIX_WIDTH, width: 120, padTop: 0, vSpacing: 0)
    h_2 = FXHorizontalFrame.new(v_1, padding: 0)
    # solo entry here, no need of a complex creation mechanic
    FXLabel.new(h_2, 'pc:', opts: LABEL_NORMAL) {|w| w.font = @app.fonts[:bold]}
    FXLabel.new(h_2, '-', opts: LABEL_NORMAL) {|w| w.connect(SEL_UPDATE, method(:update_tap))}
    # ID
    gb_1 = FXGroupBox.new(h_0, 'ID', LAYOUT_FILL_Y|FRAME_LINE, padTop: 0) {|w| w.font = @app.fonts[:bold]}
    h_3 = FXHorizontalFrame.new(gb_1, padding: 0)
    v_2 = FXVerticalFrame.new(h_3, LAYOUT_FIX_WIDTH, width: 130, padTop: 0, vSpacing: 0)
    @rv32.stages[:id].each_key do |k|
      h = FXHorizontalFrame.new(v_2, padding: 0)
      FXLabel.new(h, "#{k}:", opts: LABEL_NORMAL) {|w| w.font = @app.fonts[:bold]}
      FXLabel.new(h, '-', opts: LABEL_NORMAL) {|w| w.connect(SEL_UPDATE, method(:update_tap))}
      Painter.paint(Painter::MAIN_COLOR, h, *h.children)
    end
    # registers
    gb_2 = FXGroupBox.new(h_3, 'Registers', LAYOUT_FILL_Y|FRAME_LINE, padTop: 0, padBottom: 1, padRight: 5) {|w| w.font = @app.fonts[:bold]}
    h_4 = FXHorizontalFrame.new(gb_2, padding: 0)
    m_0 = FXMatrix.new(h_4, 2, opts: MATRIX_BY_COLUMNS, padTop: 0, vSpacing: 0, hSpacing: 12)
    RV32::N_REGISTERS.times do |i|
      h = FXHorizontalFrame.new(m_0, LAYOUT_FIX_WIDTH, padding: 0, width: 94)
      FXLabel.new(h, "x#{i}:", opts: LABEL_NORMAL) {|w| w.font = @app.fonts[:bold]}
      FXLabel.new(h, '-', opts: LABEL_NORMAL, padRight: 0) {|w| w.connect(SEL_UPDATE, method(:update_register))}
      Painter.paint(Painter::MAIN_COLOR, h, *h.children)
    end
    # EX
    gb_3 = FXGroupBox.new(h_0, 'EX', LAYOUT_FILL_Y|FRAME_LINE, padTop: 0) {|w| w.font = @app.fonts[:bold]}
    h_5 = FXHorizontalFrame.new(gb_3, padding: 0)
    v_5 = FXVerticalFrame.new(h_5, LAYOUT_FIX_WIDTH, width: 140, padding: 0, vSpacing: 0)
    @rv32.stages[:ex].each_key do |k|
      h = FXHorizontalFrame.new(v_5, padding: 0)
      FXLabel.new(h, "#{k}:", opts: LABEL_NORMAL) {|w| w.font = @app.fonts[:bold]}
      FXLabel.new(h, '-', opts: LABEL_NORMAL) {|w| w.connect(SEL_UPDATE, method(:update_tap))}
      Painter.paint(Painter::MAIN_COLOR, h, *h.children)
    end
    # MEM
    gb_4 = FXGroupBox.new(h_0, 'MEM', LAYOUT_FILL_Y|FRAME_LINE, padTop: 0) {|w| w.font = @app.fonts[:bold]}
    h_6 = FXHorizontalFrame.new(gb_4, padding: 0)
    v_6 = FXVerticalFrame.new(h_6, LAYOUT_FIX_WIDTH, width: 130, padTop: 0, vSpacing: 0)
    @rv32.stages[:mem].each_key do |k|
      h = FXHorizontalFrame.new(v_6, padding: 0)
      FXLabel.new(h, "#{k}:", opts: LABEL_NORMAL) {|w| w.font = @app.fonts[:bold]}
      FXLabel.new(h, '-', opts: LABEL_NORMAL) {|w| w.connect(SEL_UPDATE, method(:update_tap))}
      Painter.paint(Painter::MAIN_COLOR, h, *h.children)
    end
    # data memory
    gb_5 = FXGroupBox.new(h_6, 'DMEM', LAYOUT_FILL_Y|FRAME_LINE, padTop: 0, padBottom: 1, padRight: 5) {|w| w.font = @app.fonts[:bold]}
    h_7 = FXHorizontalFrame.new(gb_5, padding: 0)
    m_1 = FXMatrix.new(h_7, 4, opts: MATRIX_BY_COLUMNS, padTop: 0, vSpacing: 0, hSpacing: 12)
    RV32::N_DMEM_ENTRIES.times do |i|
      h = FXHorizontalFrame.new(m_1, LAYOUT_FIX_WIDTH, padding: 0, width: 87)
      FXLabel.new(h, "#{'%02d' % i}:", opts: LABEL_NORMAL) {|w| w.font = @app.fonts[:bold]}
      FXLabel.new(h, '-', opts: LABEL_NORMAL, padRight: 0) {|w| w.connect(SEL_UPDATE, method(:update_dmem_entry))}
      Painter.paint(Painter::MAIN_COLOR, h, *h.children)
    end
    # WB
    gb_6 = FXGroupBox.new(h_0, 'WB', LAYOUT_FILL_Y|FRAME_LINE, padTop: 0) {|w| w.font = @app.fonts[:bold]}
    h_8 = FXHorizontalFrame.new(gb_6, padding: 0)
    v_11 = FXVerticalFrame.new(h_8, LAYOUT_FIX_WIDTH, width: 130, padTop: 0, vSpacing: 0)
    @rv32.stages[:wb].each_key do |k|
      h = FXHorizontalFrame.new(v_11, padding: 0)
      FXLabel.new(h, "#{k}:", opts: LABEL_NORMAL) {|w| w.font = @app.fonts[:bold]}
      FXLabel.new(h, '-', opts: LABEL_NORMAL) {|w| w.connect(SEL_UPDATE, method(:update_tap))}
      Painter.paint(Painter::MAIN_COLOR, h, *h.children)
    end
    
    # bottom part
    h_9 = FXHorizontalFrame.new(v_0, PACK_UNIFORM_WIDTH|LAYOUT_FILL_X, padding: 0, hSpacing: 0)
    v_12 = FXVerticalFrame.new(h_9, LAYOUT_FILL)
    v_13 = FXVerticalFrame.new(h_9, LAYOUT_FILL|PACK_UNIFORM_HEIGHT)
    # buttons
    @buttons = []
    @buttons << FXButton.new(v_12, '&RUN', opts: BUTTON_NORMAL|LAYOUT_FILL_X) do |w|
      # functionality
      w.connect(SEL_UPDATE) {|sender, selector, data| (@rv32.halt_left || @busy) ? sender.disable : sender.enable; 1}
      w.connect(SEL_COMMAND) {|sender, selector, data| tx_fwd_cmd(:run)}
    end
    @buttons << FXButton.new(v_12, '&STEP', opts: BUTTON_NORMAL|LAYOUT_FILL_X) do |w|
      # functionality
      w.connect(SEL_UPDATE) {|sender, selector, data| (@rv32.halt_left || @busy) ? sender.disable : sender.enable; 1}
      w.connect(SEL_COMMAND) {|sender, selector, data| tx_fwd_cmd(:step)}
    end
    @buttons << FXButton.new(v_12, '&IM_RW', opts: BUTTON_NORMAL|LAYOUT_FILL_X) do |w|
      # functionality
      w.connect(SEL_UPDATE) do |sender, selector, data|
        # this delayed action prevents glitches on the button
        @app.addChore do |sender, selector, data|
          (!@busy && (@rv32.pristine || @rv32.halt_left)) ? w.enable : w.disable
          1
        end
        0
      end
      w.connect(SEL_COMMAND, method(:tx_im_rw_cmd))
    end
    # right part
    h_10 = FXHorizontalFrame.new(v_13, LAYOUT_FILL|PACK_UNIFORM_WIDTH, padding: 0)
    FXLabel.new(h_10, 'pristine', opts: LABEL_NORMAL|LAYOUT_FILL|FRAME_LINE) {|w| w.connect(SEL_UPDATE, method(:update_pristine))}
    @l_rdd = FXLabel.new(h_10, 'receiving debug data', opts: LABEL_NORMAL|LAYOUT_FILL|FRAME_LINE)
    h_11 = FXHorizontalFrame.new(v_13, LAYOUT_FILL|PACK_UNIFORM_WIDTH, padding: 0)
    @l_ri = FXLabel.new(h_11, 'rewriting IMEM', opts: LABEL_NORMAL|LAYOUT_FILL|FRAME_LINE)
    FXLabel.new(h_11, 'HALT left', opts: LABEL_NORMAL|LAYOUT_FILL|FRAME_LINE) {|w| w.connect(SEL_UPDATE, method(:update_halt_left))}
    @tf = FXTextField.new(v_13, MAX_CHARS_ON_PATH, opts: TEXTFIELD_NORMAL|TEXTFIELD_ENTER_ONLY|TEXTFIELD_LIMITED|LAYOUT_FILL_X) do |w|
      # starting configuration
      w.backColor = FXColor::White
      w.tipText = 'COE path'
      w.helpText = 'Write the *.coe file path here, that shall be used for IM_RW.'
      w.text = File.join(File.dirname(Dir.pwd()), 'utils', 'RV32I_7_base_instrs_example.coe')
    end
    
    # when possible, start the thread that listens for UART rx data
    @app.addChore(method(:start_rx_thread))
    
    # painter
    Painter.paint(Painter::MAIN_COLOR, self, v_0, h_0, gb_0, h_1, v_1, h_2, *h_2.children, gb_1, h_3, v_2, gb_2, h_4, m_0, gb_3, h_5, v_5, gb_4, h_6, v_6, gb_5, h_7, m_1,
                  gb_6, h_8, v_11, h_9, v_12, v_13, h_10, h_11)
  end

  # @param action [Symbol] one of :rdd (receiving debug data), :ri (rewriting IMEM), or :none
  # Disables the ability to press buttons, and shows a "wait cursor".
  def reflect_busy(action)
    @busy = true
    # this method can be called not from the main thread, and only the main thread perform actions on the GUI, hence invoke a chore
    @app.addChore do |sender, selector, data|
      @buttons.each {|b| b.disable}
      instance_variable_get("@l_#{action}").backColor = Painter::BLUE unless action == :none
      @app.beginWaitCursor()
      force_immediate_gui_refresh()
    end
  end

  # Enables the ability to press buttons (given other conditions), and re-stablish the normal cursor.
  def finished_busy
    # this method can be called not from the main thread, and only the main thread perform actions on the GUI, hence invoke a chore
    @app.addChore do |sender, selector, data|
      @l_rdd.backColor = Painter::LABELS_DEFAULT_COLOR
      @l_ri.backColor = Painter::LABELS_DEFAULT_COLOR
      @busy = false
      @buttons.each {|b| b.enable}
      @app.endWaitCursor()
      force_immediate_gui_refresh()
    end
  end

  private

  # Creates the bottom bar of the window.
  def create_status_bar
    status_bar = FXStatusBar.new(self, opts: LAYOUT_FILL_X | LAYOUT_SIDE_BOTTOM | FRAME_LINE)
    text = status_bar.statusLine
    # this a special hacking, I couldn't find other way to retrieve the normal font
    @app.fonts[:normal] = text.font
    text.frameStyle = FRAME_SUNKEN
    text.normalText = App::VERSION
    Painter.paint(Painter::MAIN_COLOR, status_bar)
    Painter.paint(Painter::SECONDARY_COLOR, text)
  end
              
=begin
  SEL_UPDATE RELATED
=end
  
  # @param sender [FXObject]
  # @param selector [Integer]
  # @param data [Object]
  # @return [Integer]
  # Updates the given (*sender*) debug data label, belonging to a pipeline stage.
  def update_tap(sender, selector, data)
    debug_entry = sender.prev.text.[](0...-1).to_sym #: Symbol, i.e.: :pc
    stage = sender.parent.parent.parent.parent.text.downcase.to_sym #: Symbol, i.e.: :if
    # all debugging values are presented as either an hex value, or '-' if no data was received yet
    sender.text = (v = @rv32.stages[stage][debug_entry]) ? v.to_s(16).upcase : '-'
    1
  end

  # @param sender [FXObject]
  # @param selector [Integer]
  # @param data [Object]
  # @return [Integer]
  # Updates the given (*sender*) debug data label, belonging to registers.
  def update_register(sender, selector, data)
    register_entry = sender.prev.text.[](1...-1).to_i #: Integer, i.e.: 31
    # all registers values are presented as either an hex value, or '-' if no data was received yet
    sender.text = (v = @rv32.registers[register_entry]) ? v.to_s(16).upcase : '-'
    1
  end

  # @param sender [FXObject]
  # @param selector [Integer]
  # @param data [Object]
  # @return [Integer]
  # Updates the given (*sender*) debug data label, belonging to data memory entries.
  def update_dmem_entry(sender, selector, data)
    dmem_entry = sender.prev.text.[](0...-1).to_i #: Integer, i.e.: 63
    # all dmem values are presented as either an hex value, or '-' if no data was received yet
    sender.text = (v = @rv32.d_mem[dmem_entry]) ? v.to_s(16).upcase : '-'
    1
  end

  # @param sender [FXObject]
  # @param selector [Integer]
  # @param data [Object]
  # @return [Integer]
  # Updates the given (*sender*) "pristine" label.
  def update_pristine(sender, selector, data)
    sender.backColor = @rv32.pristine ? Painter::GREEN : Painter::RED
    1
  end

  # @param sender [FXObject]
  # @param selector [Integer]
  # @param data [Object]
  # @return [Integer]
  # Updates the given (*sender*) "halt left" label.
  def update_halt_left(sender, selector, data)
    sender.backColor = @rv32.halt_left ? Painter::GREEN : Painter::RED
    1
  end

  # Can be called from non-main threads, and hence an indirect command must be used, as the main thread is the only one able to deal with the GUI.
  def force_immediate_gui_refresh
    @app.addTimeout(0) do |sender, selector, data|
      self.update()
      self.repaint()
      1
    end
  end
  
=begin
  OTHERS
=end  
  
  # @param sender [FXObject]
  # @param selector [Integer]
  # @param data [Object]
  # @return [Integer]
  # This thread doesn't return; it just get killed once the main thread ends.
  def start_rx_thread(sender, selector, data)
    Thread.new() do
      loop do
        # next method is blocking (unless there's no connection established); when unblocks, means that debugging data is being received
        if(@artix7_uart.check_rx_buffer)
          reflect_busy(:rdd)
          @artix7_uart.receive_debugging_data
          # some things have to be recalculated ASAP, as the "HALT left" state
          @app.addTimeout(0) {|sender, selector, data| self.forceRefresh(); 1}
          finished_busy()
        else
          # hold for FPGA being plugged in
          sleep(0.1)
        end
      end  
    end
    0
  end

  # @param cmd [Symbol] one of :run, or :step
  # @return [Integer]
  # Transmits certain "go forward" command.
  def tx_fwd_cmd(cmd)
    if(!@artix7_uart.public_send("tx_#{cmd}_cmd"))
      @app.addChore {|sender, selector, data| FXMessageBox.warning(self, MBOX_OK, 'Warning', 'Unexistent connection with the FPGA.')}
    else
      reflect_busy(:none)
      # sleep enough time (actual calc is < 2 ms, given default values) for the "UART rx" thread to grab the "business"
      @app.addTimeout(100) {|sender, selector, data| finished_busy()}
    end
    1
  end

  # @param sender [FXObject]
  # @param selector [Integer]
  # @param data [Object]
  # @return [Integer]
  # Transmits the IM_RW_CMD.
  def tx_im_rw_cmd(sender, selector, data)
    begin
      # just in case, arrange Windows path for Ruby convenience; this call might throw IOError exception
      coe_path = @tf.text.gsub('\\', '/')
      instructions = COEInterpreter.parse(coe_path)
      # safe from exception, reached next line
      reflect_busy(:ri)
      # heavy duty task, must be done on another thread to avoid starvation of the GUI
      Thread.new() do
        begin
          Timeout.timeout(TIMEOUT_FOR_CMDS, Timeout::Error, 'Timeout achieved for IM_RW_CMD.') do
            if(!@artix7_uart.tx_im_rw_cmd(instructions))
              @app.addChore {|sender, selector, data| FXMessageBox.warning(self, MBOX_OK, 'Warning', 'Unexistent connection with the FPGA.')}
            end
          end
        rescue => e
          @app.addTimeout(0) {|sender, selector, data| FXMessageBox.error(self, MBOX_OK, 'Error', e.message)}
        else
          # success
          @app.addChore {|sender, selector, data| FXMessageBox.information(self, MBOX_OK, 'Info', "\"#{File.basename(coe_path)}\" successfully loaded.")}
        ensure
          @app.addTimeout(0) {|sender, selector, data| finished_busy()}
        end
      end
    rescue IOError => e
      FXMessageBox.error(self, MBOX_OK, 'Error', e.message)
    end
    1
  end
end; end
