# Paints widgets.
class Painter

  MAIN_COLOR = FXColor::LightSkyBlue1.freeze
  SECONDARY_COLOR = FXRGB(124, 203, 250).freeze
  LABELS_DEFAULT_COLOR = FXRGB(240, 240, 240).freeze
  RED = FXRGB(255, 176, 176).freeze
  GREEN = FXRGB(197, 255, 176).freeze
  BLUE = FXRGB(83, 96, 255).freeze
  
  # @param color [FXRGB]
  # @param widgets [<Object>] each one of these will have its back color set to *color*
  def self.paint(color, *widgets)
    widgets.each do |w|
      w.backColor = color
    end
  end
end
