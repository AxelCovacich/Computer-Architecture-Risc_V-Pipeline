# master reset; BTN1
set_property PACKAGE_PIN B18 [get_ports i_rst]
set_property IOSTANDARD LVCMOS33 [get_ports i_rst]
set_property PULLTYPE PULLDOWN [get_ports i_rst]
# UART related
set_property PACKAGE_PIN J17 [get_ports i_rx]
set_property IOSTANDARD LVCMOS33 [get_ports i_rx]
set_property PULLTYPE PULLUP [get_ports i_rx]
set_property PACKAGE_PIN J18 [get_ports o_tx]
set_property IOSTANDARD LVCMOS33 [get_ports o_tx]
set_property DRIVE 4 [get_ports o_tx]
# clock
set_property PACKAGE_PIN L17 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 83.330 -name clk -waveform {0.000 41.660} -add [get_ports clk]
