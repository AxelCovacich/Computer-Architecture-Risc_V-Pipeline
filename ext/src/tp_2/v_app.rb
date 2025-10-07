class App < FXApp

  include Fonts

  VERSION = '0.1-alpha'.freeze 
  MAIN_COLOR = FXColor::LightSkyBlue1.freeze
  SECONDARY_COLOR = FXRGB(174, 171, 239).freeze
  ICON_PATH = "#{File.dirname(File.dirname(File.dirname(__FILE__)))}/data/icon.png".freeze

  attr_reader :icon, :fonts, :main_window

  # @param wd [String]
  def initialize
    super
    initialize_fonts()
    @icon = File.open(ICON_PATH, 'rb') {|f| FXPNGIcon.new(self, f.read)}
    @main_window = MainWindow.new(self)
    create_app()
    FXToolTip.new(self).create
    @main_window.show(PLACEMENT_SCREEN)
    run()
  end

  private

  def create_app
    create()
    disableThreads()
  end
end
