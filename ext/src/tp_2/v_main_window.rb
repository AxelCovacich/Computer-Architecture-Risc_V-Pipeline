module Fox; class MainWindow < FXMainWindow

  WIDTH = 290
  HEIGHT = 360
  
  # @param app [App]
  def initialize(app)
    # initialize app
    @app = app
    super(app, 'TP 2', icon: @app.icon, width: WIDTH, height: HEIGHT, padLeft: 6, padRight: 6,
          padBottom: 5, padTop: 5, opts: DECOR_TITLE|DECOR_MINIMIZE|DECOR_CLOSE|DECOR_BORDER)
    # initialize driver
    @artix7_uart = Artix7UART.new()
    
    # do something before going out
    connect(SEL_CLOSE) do |sen, sel, dat|
      @artix7_uart.disconnect()
      0
    end
    # trap alt + f4
    accelTable.addAccel(fxparseAccel("Alt+F4"), self, FXSEL(SEL_CLOSE, 0))

    # create fixed widgets
    create_status_bar()

    vertical_0 = FXVerticalFrame.new(self, opts: LAYOUT_FILL, padTop: 0, padLeft: 2, padRight: 2)

    group_box_0 = FXGroupBox.new(vertical_0, 'ALU inputs', LAYOUT_FILL_X|FRAME_LINE) {|gb0| gb0.font = @app.fonts[:bold]}
    horizontal_0 = FXHorizontalFrame.new(group_box_0, opts: LAYOUT_FILL_X)
    label_0 = FXLabel.new(horizontal_0, 'Data A: ', opts: LABEL_NORMAL, padTop: 4) {|label_0| label_0.font = @app.fonts[:bold]}
    tf_0 = create_text_field(horizontal_0, 'label_1')
    @tfs_prev_data = {tf_0.object_id => Artix7UART::MIN_INPUT_V}
    @label_1 = FXLabel.new(horizontal_0, "-  MSB #{Artix7UART::MIN_INPUT_V.to_s(2).rjust(8, '0')} LSB", opts: LABEL_NORMAL, padLeft: 6, padTop: 4)
    horizontal_1 = FXHorizontalFrame.new(group_box_0, opts: LAYOUT_FILL_X, padTop: 3)
    label_2 = FXLabel.new(horizontal_1, 'Data B: ', opts: LABEL_NORMAL, padTop: 4) {|label_2| label_2.font = @app.fonts[:bold]}
    tf_1 = create_text_field(horizontal_1, 'label_3')
    @tfs_prev_data[tf_1.object_id] = Artix7UART::MIN_INPUT_V
    @label_3 = FXLabel.new(horizontal_1, "-  MSB #{Artix7UART::MIN_INPUT_V.to_s(2).rjust(8, '0')} LSB", opts: LABEL_NORMAL, padLeft: 6, padTop: 4)
    horizontal_2 = FXHorizontalFrame.new(group_box_0, opts: LAYOUT_FILL_X)
    label_4 = FXLabel.new(horizontal_2, 'OpCode: ', opts: LABEL_NORMAL, padTop: 2) {|label_4| label_4.font = @app.fonts[:bold]}
    lb_0 = FXListBox.new(horizontal_2, opts: LISTBOX_NORMAL) do |lb|
      # fill box
      lb.fillItems(['ADD', 'SUB', 'AND', 'OR', 'XOR', 'SRA', 'SRL', 'NOR'])
      # set default value
      lb.currentItem = @prev_opcode_i = 0
      # features
      lb.numVisible = lb.numItems
      # functionality
      lb.connect(SEL_COMMAND) do |sender, selector, data|
        # update related label according to selected item if needed
        if(data != @prev_opcode_i)
          @prev_opcode_i = data
          @label_5.text = "-  MSB " << Artix7UART::OPCODES[Artix7UART::OPCODES.keys[data]].to_s(2).rjust(8, '0') << " LSB"
          reflect_results_outdated()
          1
        else
          0
        end
      end
    end
    # default selected opcode is ADD
    @label_5 = FXLabel.new(horizontal_2, '-  MSB 00100000 LSB', opts: LABEL_NORMAL, padLeft: 6, padTop: 2)
    horizontal_3 = FXHorizontalFrame.new(group_box_0, opts: LAYOUT_FILL_X, padBottom: 6, padLeft: 7, padRight: 6)
    button_0 = FXButton.new(horizontal_3, '&Send', opts: BUTTON_NORMAL|LAYOUT_FILL_X) do |b|
      # set functionality
      b.connect(SEL_COMMAND) do |sender, selector, data|
        update_results_widgets(*@artix7_uart.send_inputs(tf_0.text.to_i, tf_1.text.to_i, Artix7UART::OPCODES[Artix7UART::OPCODES.keys[lb_0.currentItem]]))
        1
      end
    end
    
    group_box_1 = FXGroupBox.new(vertical_0, 'ALU output', LAYOUT_FILL_X|FRAME_LINE) {|gb1| gb1.font = @app.fonts[:bold]}
    horizontal_4 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_6 = FXLabel.new(horizontal_4, 'Result State:', opts: LABEL_NORMAL, padTop: 4) {|label_0| label_0.font = @app.fonts[:bold]}
    @label_7 = FXLabel.new(horizontal_4, 'Outdated against current inputs.', opts: LABEL_NORMAL, padTop: 4) {|l| l.textColor = FXColor::DarkRed}
    horizontal_5 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_8 = FXLabel.new(horizontal_5, 'Result:', opts: LABEL_NORMAL) {|label_0| label_0.font = @app.fonts[:bold]}
    @label_9 = FXLabel.new(horizontal_5, Artix7UART::MIN_INPUT_V.to_s, opts: LABEL_NORMAL)
    @label_10 = FXLabel.new(horizontal_5, "-  MSB #{Artix7UART::MIN_INPUT_V.to_s(2).rjust(8, '0')} LSB", opts: LABEL_NORMAL)
    horizontal_6 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_11 = FXLabel.new(horizontal_6, 'Zero:', opts: LABEL_NORMAL) {|label_0| label_0.font = @app.fonts[:bold]}
    @label_12 = FXLabel.new(horizontal_6, true.to_s, opts: LABEL_NORMAL) {|l| l.textColor = FXColor::DarkGreen}
    horizontal_7 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_13 = FXLabel.new(horizontal_7, 'Carry:', opts: LABEL_NORMAL) {|label_0| label_0.font = @app.fonts[:bold]}
    @label_14 = FXLabel.new(horizontal_7, false.to_s, opts: LABEL_NORMAL) {|l| l.textColor = FXColor::DarkRed}
    
    # painter
    Painter.paint(App::MAIN_COLOR, self, vertical_0, *vertical_0.children, group_box_0, group_box_1, *group_box_0.children, *group_box_1.children, *horizontal_0.children,
                  *horizontal_1.children, *horizontal_2.children, *horizontal_4.children, *horizontal_5.children, *horizontal_6.children, *horizontal_7.children)
    Painter.paint(FXColor::White, tf_0, tf_1)
  end

  private

  def create_status_bar
    status_bar = FXStatusBar.new(self, opts: LAYOUT_FILL_X | LAYOUT_SIDE_BOTTOM | FRAME_LINE)
    text = status_bar.statusLine
    # this a special hacking, I couldn't find other way to retrieve the normal font
    @app.fonts[:normal] = text.font
    text.frameStyle = FRAME_SUNKEN
    text.normalText = App::VERSION
    Painter.paint(FXColor::LightSkyBlue, status_bar)
    text.backColor = FXRGB(124, 203, 250)
  end
  
  # @param parent_packer [FXPacker]
  # @param related_label [String]
  def create_text_field(parent_packer, related_label)
    FXTextField.new(parent_packer, 3, opts: TEXTFIELD_NORMAL|TEXTFIELD_INTEGER|TEXTFIELD_LIMITED) do |tf|
      tf.text = Artix7UART::MIN_INPUT_V.to_s
      tf.tipText = "[#{Artix7UART::MIN_INPUT_V}, #{Artix7UART::MAX_INPUT_V}]"
      tf.connect(SEL_CHANGED) do |sender, selector, data|
        v = data.to_i
        # condition range
        if(v < Artix7UART::MIN_INPUT_V)
          sender.text = (v = Artix7UART::MIN_INPUT_V).to_s
        elsif(v > Artix7UART::MAX_INPUT_V)
          sender.text = (v = Artix7UART::MAX_INPUT_V).to_s
        end
        # update binary representation
        instance_variable_get("@#{related_label}").text = "-  MSB #{v.to_s(2).rjust(8, '0')} LSB"
        # reflect if the results are outdate
        if(@tfs_prev_data[sender.object_id] != v)
          @tfs_prev_data[sender.object_id] = v
          reflect_results_outdated()
        end
        1
      end
    end
  end
              
  def update_results_widgets(result, zero, carry)
    return if !result
    @label_9.text = result.to_s
    @label_10.text = "-  MSB #{result.to_s(2).rjust(8, '0')} LSB"
    @label_12.text = zero.to_s
    @label_12.textColor = zero ? FXColor::DarkGreen : FXColor::DarkRed
    @label_14.text = carry.to_s
    @label_14.textColor = carry ? FXColor::DarkGreen : FXColor::DarkRed
    @label_7.text = 'Up to date with inputs chosen.'
    @label_7.textColor = FXColor::DarkGreen
  end
              
  def reflect_results_outdated
    @label_7.text = 'Outdated against current inputs.'
    @label_7.textColor = FXColor::DarkRed
  end
end; end
