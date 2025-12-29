# Include it inside an FXApp class. #initialize_fonts() should be called after the #FXApp instance gets initialized.
module Fonts

  BOLD = 'Segoe UI,90,bold,5,0,1,0'
  MINOR_INTERMEDIATE_BOLD = 'Segoe UI,103,bold,5,0,1,0'
  INTERMEDIATE_BOLD = 'Segoe UI,135,bold,5,0,1,0'
  BIG_BOLD = 'Segoe UI,180,bold,5,0,1,0'
  GIGANTIC_BOLD = 'Segoe UI,340,bold,5,0,1,0'

  attr_reader :fonts

  # Needs of a valid #FXApp as self before getting called.
  def initialize_fonts
    @fonts = {}
    @fonts[:bold] = FXFont.new(self, BOLD)
    @fonts[:minor_intermediate_bold] = FXFont.new(self, MINOR_INTERMEDIATE_BOLD)
    @fonts[:intermediate_bold] = FXFont.new(self, INTERMEDIATE_BOLD)
    @fonts[:big_bold] = FXFont.new(self, BIG_BOLD)
    @fonts[:gigantic_bold] = FXFont.new(self, GIGANTIC_BOLD)
  end
end
