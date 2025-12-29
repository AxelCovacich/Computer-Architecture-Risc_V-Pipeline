# core libraries
require 'timeout'

# external libraries
require 'fox16'; require 'fox16/colors'; include Fox
require 'rubyserial'

# source code
require_relative 'tp_3/v_painter'
require_relative 'tp_3/v_fonts'
require_relative 'tp_3/v_main_window'
require_relative 'tp_3/v_app'
require_relative 'tp_3/rv32'
require_relative 'tp_3/coe_interpreter'
require_relative 'tp_3/artix7_uart'

App.new()
