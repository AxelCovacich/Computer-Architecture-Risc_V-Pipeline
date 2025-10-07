# Paints widgets.
class Painter

  # @param color [FXRGB]
  # @param widgets [<Object>] each one of these will have its back color settled to *color*
  def self.paint(color, *widgets)
    widgets.each do |w|
      w.backColor = color
    end
  end
end
