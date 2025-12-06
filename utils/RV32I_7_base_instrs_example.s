# results assumes "utils/BMG_single_port_RAM_addr_map.coe" loaded on data_ram
lw x1, 4(x0) # 4
lw x2, 8(x0) # 8
add x3, x1, x2 # 12
sub x4, x2, x1 # 4
and x5, x3, x1 # 4
or x6, x1, x4 # 12
sw x3, 16(x0) # 12
lw x7, 16(x0) # 12
beq x3, x7, 4 # must jump out the next instruction
beq x0, x0, 0 # infinite loop
add x4, x3, x1 # 16
beq x0, x0, 0 # infinite loop
