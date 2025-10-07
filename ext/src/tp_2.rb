# external libraries
require 'fox16'; require 'fox16/colors'; include Fox
require 'rubyserial'

# source code
require_relative 'tp_2/v_painter'
require_relative 'tp_2/v_fonts'
require_relative 'tp_2/v_main_window'
require_relative 'tp_2/v_app'
require_relative 'tp_2/artix7_uart'

App.new()
