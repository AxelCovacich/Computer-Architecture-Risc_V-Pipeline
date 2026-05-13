# results assumes "utils/BMG_single_port_RAM_addr_map.coe" loaded on data_ram
lw x1, 4(x0) # 0x4 (pc: 0x0 - instr: 0x402083)
lw x2, 8(x0) # 0x8 (pc: 0x4 - instr: 0x802103)
add x3, x1, x2 # 0xC (pc: 0x8 - instr: 0x2081B3) NOTE: Introduces a STALL
sub x4, x2, x1 # 0x4 (pc: 0xC - instr: 0x40110233)
and x5, x3, x1 # 0x4 (pc: 0x10 - instr: 0x11F2B3)
or x6, x1, x4 # 0x4 (pc: 0x14 - instr: 0x40E333)
sw x3, 16(x0) # 0xC (pc: 0x18 - instr: 0x302823)
lw x7, 16(x0) # 0xC (pc: 0x1C - instr: 0x1002383)
beq x3, x7, 4 # jumps out next instr (pc: 0x20 - instr: 0x718463) NOTE: Introduces 3 STALLs
beq x0, x0, 0 # infinite loop (pc: 0x24 - instr: 0x63)
add x4, x3, x1 # 0x10 (pc: 0x28 - instr: 0x118233)
halt # stop the program (pc: 0x30 - instr: 0xB)
