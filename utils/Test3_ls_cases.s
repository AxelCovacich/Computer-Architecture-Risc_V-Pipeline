lui  x1, 0x12345          # x1 = 0x12345000                 (pc: 0x0  - Instruction: 123450B7)
addi x1, x1, 0x678        # x1 = x1 + 0x678 = 0x12345678    (pc: 0x4  - Instruction: 67808093)
addi x2, x0, 0x100        # x2 = dirección base             (pc: 0x8  - Instruction: 10000113)

sw   x1, 0(x2)            # Guarda x1 en MEM[0x100]            (pc: 0xC  - Instruction: 112023)
lw   x3, 0(x2)            # x3 = MEM[x2] (debe ser 0x12345678) (pc: 0x10 - Instruction: 12183)

sb   x1, 4(x2)            # Guarda byte bajo de x1 en MEM[x2+4]             (pc: 0x14 - Instruction: 110223)
lb   x4, 4(x2)            # x4 = MEM[x2+4] (sign extend) = 78h (burbuja x1) (pc: 0x18 - Instruction: 410203)
lbu  x5, 4(x2)            # x5 = MEM[x2+4] (zero extend) = 78h              (pc: 0x1C - Instruction: 414283)

sh   x1, 8(x2)            # Guarda halfword bajo de x1 en MEM[x2+8]         (pc: 0x20 - Instruction: 111423)
lh   x6, 8(x2)            # x6 = MEM[x2+8] (sign extend) = 5678h            (pc: 0x24 - Instruction: 811303)
lhu  x7, 8(x2)            # x7 = MEM[x2+8] (zero extend) = 5678h            (pc: 0x28 - Instruction: 815383)

addi x8, x0, -1           # x8 = 0xFFFFFFFF                                 (pc: 0x2C - Instruction: FFF00413)

sw   x8, 0(x2)            # Guarda x8 en MEM[x2]                            (pc: 0x30 - Instruction: 812023)
lw   x9, 0(x2)            # x9 = MEM[x2] (debe ser 0xFFFFFFFF)              (pc: 0x34 - Instruction: 12483)

sb   x8, 12(x2)           # Guarda byte bajo de x8 en MEM[x2+12] (burbuja x1)           (pc: 0x38 - Instruction: 810623)
lb   x10, 12(x2)          # sign extend      0xFFFFFFFF                                 (pc: 0x3C - Instruction: C10503)
lbu  x11, 12(x2)          # zero extend      0x000000FF                                 (pc: 0x40 - Instruction: C14583)

sh   x8, 16(x2)           # Guarda halfword bajo de x8 (burbuja x1)                     (pc: 0x44 - Instruction: 811823)
lh   x12, 16(x2)          # sign extend        0xFFFFFFFF                               (pc: 0x48 - Instruction: 1011603)
lhu  x13, 16(x2)          # zero extend        0xFFFF                                   (pc: 0x4C - Instruction: 1015683)

lui  x14, 0xABBCC         #                                                     (pc: 0x50 - Instruction: ABBCC737)
addi x14, x14, 0xDD       # x14 = 0xABBCC0DD                                    (pc: 0x54 - Instruction: DD70713)

sw x14, 0(x2)             #                                                     (pc: 0x58 - Instruction: E12023)
lw x15, 0(x2)             # x15 = 0xABBCC0DD                                    (pc: 0x5C - Instruction: 12783)

addi x16, x0, 0xEF        #                                                     (pc: 0x60 - Instruction: EF00813)
sb x16, 0(x2)             #                                                     (pc: 0x64 - Instruction: 1010023)
lw x15, 0(x2)             # x15 = 0xABBCC0EF                                    (pc: 0x68 - Instruction: 12783)

addi x17, x0, 0xBE        #                                                     (pc: 0x6C - Instruction: BE00893)
sb x17, 1(x2)             #                                                     (pc: 0x70 - Instruction: 11100A3)
addi x18, x0, 0xAD        #                                                     (pc: 0x74 - Instruction: AD00913)

sb x18, 2(x2)             #                                                     (pc: 0x78 - Instruction: 1210123)
lw x15, 0(x2)             # x15 = 0xABADBEEF                                    (pc: 0x7C - Instruction: 12783)

addi x19, x0, 0xDE        #                                                     (pc: 0x80 - Instruction: DE00993)
sb x19, 3(x2)             #                                                     (pc: 0x84 - Instruction: 13101A3)
lw x15, 0(x2)             # x15 = 0xDEADBEEF                                    (pc: 0x88 - Instruction: 12783)

# --- C0DE ---
lui  x20, 0x0000C         #                                                     (pc: 0x8C - Instruction: CA37)
addi x20, x20, 0x0DE      #   0x0000C0DE                                        (pc: 0x90 - Instruction: DEA0A13)
sh x20, 0(x2)             #                                                     (pc: 0x94 - Instruction: 1411023)
lh x21, 0(x2)             #   0xFFFFC0DE                                        (pc: 0x98 - Instruction: 11A83)
lh x22, 2(x2)             #   0xFFFFDEAD                                        (pc: 0x9C - Instruction: 211B03)

# --- D00D ---
lui  x23, 0x0000D         #                                                     (pc: 0xA0 - Instruction: DBB7)
addi x23, x23, 0x00D      #                                                     (pc: 0xA4 - Instruction: DB8B93)
sh x23, 2(x2)             #                                                     (pc: 0xA8 - Instruction: 1711123)
lh x21, 0(x2)             #    0xFFFFC0DE                                       (pc: 0xAC - Instruction: 11A83)
lh x22, 2(x2)             #    0xFFFFD00D                                       (pc: 0xB0 - Instruction: 211B03)
lw x24, 0(x2)             #    0xD00DC0DE                                       (pc: 0xB4 - Instruction: 12C03)

halt                      # stop the program                                    (pc: 0xB8 - Instruction: B)