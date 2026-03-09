# TEST 1: ALU básico
    addi x1, x0, 10        # x1 = 10
    addi x2, x0, -3        # x2 = -3 (0xFFFFFFFD)

    andi x3, x1, 6         # 10 & 6 = 2
    ori  x4, x1, 1         # 10 | 1 = 11
    xori x5, x1, 15        # 10 ^ 15 = 5

    slti  x6, x1, 20       # 1
    slti  x7, x1, 5        # 0
    sltiu x8, x2, 1       # unsigned(-3) < 1 ? -> 0

    and  x9, x1, x5       # 10 & 5 = 0
    or   x10, x1, x5       # 10 | 5 = 15
    xor  x11, x1, x5       # 10 ^ 5 = 15

    addi x1, x0, 1         # x1 = 1
    addi x2, x0, 31        # x2 = 31

    addi x12, x0, -8        # 0xFFFFFFF8 = -8
    srai x13, x12, 2        # x16 = x15 >>> 2 = -2
    srli x14, x12, 2        # x17 = x15 >> 2(logical) → 0x3FFFFFFE

    slli x15, x1, 4         # 1 << 4 = 16
    sll x16,  x1, x2        # 1 << 31 = 0x80000000

    addi x17, x0, -64         # x17 = 0xFFFFFFC0 (-64)
    addi x18, x0, 2           # x18 = 2
    srl x19, x17, x18         # x19 = x17 >> x18 (logical)   = 0x3FFFFFF0
    sra x20, x17, x18         # x20 = x17 >>> x18 (arithmetic) = 0xFFFFFFF0 (-16)

    halt                    # stop the program
