    lw x1, 4(x0)         # x1 = 4 (mem[1])                          (pc: 0x0 - instr: 0x402083)
    lw x2, 8(x0)         # x2 = 8 (mem[2])                          (pc: 0x4 - instr: 0x802103)
    add x3, x1, x2       # x3 = 12 (bubble, forwarding x2 MEM/WB)   (pc: 0x8 - instr: 0x2081B3)
    sub x4, x3, x1       # x4 = 8  (forwarding EX/MEM)              (pc: 0xC - instr: 0x40118233)
    sw  x4, 12(x0)       # mem[3] = 8 (store)                       (pc: 0x10 - instr: 0x402623)
    lw x5, 12(x0)        # x5 = 8 (load after store, debe ver el dato nuevo) (pc: 0x14 - instr: 0xC02283)
    beq x5, x4, branch1  # branch tomado (flush). Doble stall       (pc: 0x18 - instr: 0x428663)
    add x6, x1, x3       # NO se ejecuta                            (pc: 0x1C - instr: 0x308333)
branch1:
    or x7, x1, x2        # x7 = 12                                  (pc: 0x20 - instr: 20E3B3)
    and x7, x7, x3       # x7 = 12 (forwarding EX/MEM)              (pc: 0x24 - instr: 0x33F3B3)
    beq x7, x1, branch2  # no jump. Stall                           (pc: 0x28 - instr: 0x138863)
    lw x6, 0(x0)         # x6 = 0 (mem[0])                          (pc: 0x2C - instr: 0x2303)
    beq x6, x0, branch2  # branch tomado (flush)(bubblex2)          (pc: 0x30 - instr: 0x30463)
    add x1, x3, x3       # No se ejecuta                            (pc: 0x34 - instr: 0x3180B3)
branch2:
    sw x7, 16(x0)        # mem[4] = 12                              (pc: 0x38 - instr: 0x702823)
    lw x2, 16(x0)        # x2 = 12 (load after store)               (pc: 0x3C - instr: 0x1002103)
    beq x2, x7, end      # branch tomado (flush)(bubble x2)         (pc: 0x40 - instr: 0x710463)
    add x3, x0, x0       # No se ejecuta                            (pc: 0x44 - instr: 0x1B3)
end:
    addi x9, x0, 1       # marcador de exito                        (pc: 0x48 - instr: 0x100493)
    halt                 # stop the program                         (pc: 0x4C - instr: 0xB)
    