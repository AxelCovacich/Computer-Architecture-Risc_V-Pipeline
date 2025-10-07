module Fox; class MainWindow < FXMainWindow

  WIDTH = 640
  HEIGHT = 360

  # WIP: ...
  # @param app [App]
  def initialize(app)
    @app = app
    super(app, 'TP 2', icon: @app.icon, width: WIDTH, height: HEIGHT, padLeft: 6, padRight: 6,
          padBottom: 5, padTop: 5, opts: DECOR_TITLE|DECOR_MINIMIZE|DECOR_CLOSE|DECOR_BORDER)

    # create fixed widgets
    create_status_bar()
    
    

    # painter
    # Painter.paint(App::MAIN_COLOR, *widgets)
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
