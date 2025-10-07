module Fox; class MainWindow < FXMainWindow

  WIDTH = 290
  HEIGHT = 360

  # WIP: ...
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
    tf_0 = FXTextField.new(horizontal_0, 3, opts: TEXTFIELD_NORMAL|TEXTFIELD_INTEGER|TEXTFIELD_LIMITED|TEXTFIELD_ENTER_ONLY)
    label_1 = FXLabel.new(horizontal_0, '-  MSB 10101010 LSB', opts: LABEL_NORMAL, padLeft: 6, padTop: 4)
    horizontal_1 = FXHorizontalFrame.new(group_box_0, opts: LAYOUT_FILL_X, padTop: 3)
    label_2 = FXLabel.new(horizontal_1, 'Data B: ', opts: LABEL_NORMAL, padTop: 4) {|label_2| label_2.font = @app.fonts[:bold]}
    tf_1 = FXTextField.new(horizontal_1, 3, opts: TEXTFIELD_NORMAL|TEXTFIELD_INTEGER|TEXTFIELD_LIMITED|TEXTFIELD_ENTER_ONLY)
    label_3 = FXLabel.new(horizontal_1, '-  MSB 10101010 LSB', opts: LABEL_NORMAL, padLeft: 6, padTop: 4)
    horizontal_2 = FXHorizontalFrame.new(group_box_0, opts: LAYOUT_FILL_X)
    label_4 = FXLabel.new(horizontal_2, 'OpCode: ', opts: LABEL_NORMAL, padTop: 2) {|label_4| label_4.font = @app.fonts[:bold]}
    # TODO: Give real functionality to the next widget.
    lb_0 = FXListBox.new(horizontal_2, opts: LISTBOX_NORMAL) do |lb|
      # fill box
      lb.fillItems(['ADD', 'SUB', 'AND', 'OR', 'XOR', 'SRA', 'SRL', 'NOR'])
      # select current item
      lb.currentItem = 0
      # features
      lb.numVisible = lb.numItems
      # functionality
      lb.connect(SEL_COMMAND) do |sender, selector, data|
        case data
          when 0
            
          when 1
            
          else
            
        end
      end
    end
    label_5 = FXLabel.new(horizontal_2, '-  MSB 10101010 LSB', opts: LABEL_NORMAL, padLeft: 6, padTop: 2)
    horizontal_3 = FXHorizontalFrame.new(group_box_0, opts: LAYOUT_FILL_X, padBottom: 6, padLeft: 7, padRight: 6)
    button_0 = FXButton.new(horizontal_3, '&Send', opts: BUTTON_NORMAL|LAYOUT_FILL_X)
    
    group_box_1 = FXGroupBox.new(vertical_0, 'ALU output', LAYOUT_FILL_X|FRAME_LINE) {|gb1| gb1.font = @app.fonts[:bold]}
    horizontal_4 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_6 = FXLabel.new(horizontal_4, 'Result State:', opts: LABEL_NORMAL, padTop: 4) {|label_0| label_0.font = @app.fonts[:bold]}
    label_7 = FXLabel.new(horizontal_4, 'Outdated against current inputs.', opts: LABEL_NORMAL, padTop: 4)
    horizontal_5 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_8 = FXLabel.new(horizontal_5, 'Result:', opts: LABEL_NORMAL) {|label_0| label_0.font = @app.fonts[:bold]}
    label_9 = FXLabel.new(horizontal_5, '13', opts: LABEL_NORMAL)
    label_10 = FXLabel.new(horizontal_5, '-  MSB 00001101 LSB', opts: LABEL_NORMAL)
    horizontal_6 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_11 = FXLabel.new(horizontal_6, 'Zero:', opts: LABEL_NORMAL) {|label_0| label_0.font = @app.fonts[:bold]}
    label_12 = FXLabel.new(horizontal_6, 'false', opts: LABEL_NORMAL)
    horizontal_7 = FXHorizontalFrame.new(group_box_1, opts: LAYOUT_FILL_X)
    label_13 = FXLabel.new(horizontal_7, 'Carry:', opts: LABEL_NORMAL) {|label_0| label_0.font = @app.fonts[:bold]}
    label_14 = FXLabel.new(horizontal_7, 'false', opts: LABEL_NORMAL)
    
    # painter
    Painter.paint(App::MAIN_COLOR, self, vertical_0, group_box_0, group_box_1, horizontal_0, label_0, horizontal_1,
                  label_1, horizontal_2, label_2, label_3, label_4, label_5, lb_0, horizontal_3, horizontal_4, label_6, label_7,
                  horizontal_5, horizontal_6, horizontal_7, label_8, label_9, label_10, label_11, label_12, label_13, label_14)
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
end; end
