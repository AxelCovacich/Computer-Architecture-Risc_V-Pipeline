# TEST 1: ALU básico
    addi x1, x0, 10        # x1 = 10                                                (pc: 0x0 - instr: 0xA00093)
    addi x2, x0, -3        # x2 = -3 (0xFFFFFFFD)                                   (pc: 0x4 - instr: 0xFFD00113)

    andi x3, x1, 6         # 10 & 6 = 2                                             (pc: 0x8 - instr: 0x60F193)
    ori  x4, x1, 1         # 10 | 1 = 11 0xB                                        (pc: 0xC - instr: 0x10E213)
    xori x5, x1, 15        # 10 ^ 15 = 5                                            (pc: 0x10 - instr: 0xF0C293)

    slti  x6, x1, 20       # 1                                                      (pc: 0x14 - instr: 0x140A313)
    slti  x7, x1, 5        # 0                                                      (pc: 0x18 - instr: 0x50A393)
    sltiu x8, x2, 1       # unsigned(-3) < 1 ? -> 0                                 (pc: 0x1C - instr: 0x113413)

    and  x9, x1, x5       # 10 & 5 = 0                                              (pc: 0x20 - instr: 0x50F4B3)
    or   x10, x1, x5       # 10 | 5 = 15  0xF                                       (pc: 0x24 - instr: 0x50E533)
    xor  x11, x1, x5       # 10 ^ 5 = 15                                            (pc: 0x28 - instr: 0x50C5B3)

    addi x1, x0, 1         # x1 = 1                                                 (pc: 0x2C - instr: 0x100093)
    addi x2, x0, 31        # x2 = 31  0x1F                                          (pc: 0x30 - instr: 0x1F00113)

    addi x12, x0, -8        # 0xFFFFFFF8 = -8                                       (pc: 0x34 - instr: 0xFF800613)
    srai x13, x12, 2        # x13 = x12 >>> 2 = -2     (0xFFFFFFFE)                 (pc: 0x38 - instr: 0x40265693)
    srli x14, x12, 2        # x14 = x12 >> 2(logical) → 0x3FFFFFFE                  (pc: 0x3C - instr: 0x265713)

    slli x15, x1, 4         # 1 << 4 = 16  0x10                                     (pc: 0x40 - instr: 0x409793)
    sll x16,  x1, x2        # 1 << 31 = 0x80000000                                  (pc: 0x44 - instr: 0x209833)

    addi x17, x0, -64         # x17 = 0xFFFFFFC0 (-64)                              (pc: 0x48 - instr: 0xFC000893)
    addi x18, x0, 2           # x18 = 2                                             (pc: 0x4C - instr: 0x200913)
    srl x19, x17, x18         # x19 = x17 >> x18 (logical)   = 0x3FFFFFF0           (pc: 0x50 - instr: 0x128D9B3)
    sra x20, x17, x18         # x20 = x17 >>> x18 (arithmetic) = 0xFFFFFFF0 (-16)   (pc: 0x54 - instr: 0x4128DA33)

    halt                    # stop the program                                      (pc: 0x58 - instr: 0xB)
    