    lui  x1, 0x12345          # x1 = 0x12345000
    addi x1, x1, 0x678        # x1 = x1 + 0x678 = 0x12345678
    addi x2, x0, 0x100        # x2 = dirección base

    sw   x1, 0(x2)            # Guarda x1 en MEM[x2]
    lw   x3, 0(x2)            # x3 = MEM[x2] (debe ser 0x12345678)

    sb   x1, 4(x2)            # Guarda byte bajo de x1 en MEM[x2+4] 
    lb   x4, 4(x2)            # x4 = MEM[x2+4] (sign extend) = 78h
    lbu  x5, 4(x2)            # x5 = MEM[x2+4] (zero extend) = 78h

    sh   x1, 8(x2)            # Guarda halfword bajo de x1 en MEM[x2+8]
    lh   x6, 8(x2)            # x6 = MEM[x2+8] (sign extend) = 5678h
    lhu  x7, 8(x2)            # x7 = MEM[x2+8] (zero extend) = 5678h
    
    addi x8, x0, -1   		  # x1 = 0xFFFFFFFF
    
    sw   x8, 0(x2)            # Guarda x1 en MEM[x2]
    lw   x9, 0(x2)            # x9 = MEM[x2] (debe ser 0xFFFFFFFF) 

    sb   x8, 12(x2)           # Guarda byte bajo de x1 en MEM[x2+12]
    lb   x10, 12(x2)          # x4 = MEM[x2+12] (sign extend) -1
    lbu  x11, 12(x2)          # x5 = MEM[x2+12] (zero extend) 255(0x000000FF)

    sh   x8, 16(x2)           # Guarda halfword bajo de x1 en MEM[x2+16]
    lh   x12, 16(x2)          # x6 = MEM[x2+16] (sign extend) -1
    lhu  x13, 16(x2)          # x7 = MEM[x2+16] (zero extend) 0x0000FFFF = 65535
    
    lui  x14, 0x0ABBCC
    addi x14, x14 0xDD         # x14 = 0xABBCC0DD

    sw x14, 0(x2)
    lw x15, 0(x2)               #x15 = 0xABBCC0DD

    addi x16, x0, 0xEF
    sb x16, 0(x2)
    lw x15, 0(x2)               # x15 = 0xABBCC0EF

    addi x17, x0, 0xBE
    sb x17, 1(x2)
    lw x15, 0(x2)               # x15 = 0xABBBCEEF

    addi x18, x0, 0xAD
    sb x18, 2(x2)
    lw x15, 0(x2)               # x15 = 0xABADBEEF

    addi x19, x0, 0xDE
    sb x19, 3(x2)
    lw x15, 0(x2)               # x15 = 0xDEADBEEF

    # --- C0DE ---
    lui  x20, 0x0000C
    addi x20, x20, 0x0DE
    sh x20, 0(x2)
    lh x21, 0(x2)
    lh x22, 2(x2)

    # --- D00D ---
    lui  x23, 0x0000D
    addi x23, x23, 0x00D
    sh x23, 2(x2)
    lh x21, 0(x2)
    lh x22, 2(x2)
    lw x24, 0(x2)

    halt                        # stop the program
