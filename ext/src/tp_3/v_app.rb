# An instance of this class is a FXRuby GUI.
class App < FXApp

  include Fonts

  VERSION = '3.12.0-alpha'.freeze
  ICON_PATH = "#{File.dirname(File.dirname(File.dirname(__FILE__)))}/data/icon.png".freeze

  attr_reader :icon, :fonts, :main_window
  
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
