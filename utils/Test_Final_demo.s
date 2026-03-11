# -------------------------
# Inicialización
# -------------------------
        addi x2, x0, 0x100        # base memoria        (pc: 0x0  - Instruction: 10000113)
        addi x1, x0, 10           # x1 = A              (pc: 0x4  - Instruction: 00A00093)
        addi x7, x0, 5            # x7 = 5              (pc: 0x8  - Instruction: 00500393)

# -------------------------
# Lógica básica
# -------------------------
        or   x10, x1, x7          # 10 | 5 = F          (pc: 0xC  - Instruction: 0070E533)
        xor  x11, x1, x7          # 10 ^ 5 = F          (pc: 0x10 - Instruction: 0070C5B3)

        bne  x10, x11, error      #(burbuja x1)         (pc: 0x14 - Instruction: 04B51E63)

# -------------------------
# Comparaciones
# -------------------------
        addi x12, x0, -4          # 0xFFFFFFFC          (pc: 0x18 - Instruction: FFC00613)
        slt  x13, x12, x1         # -4 < 10 → 1         (pc: 0x1C - Instruction: 001626B3)
        sltu x14, x12, x1         # unsigned → false 0  (pc: 0x20 - Instruction: 00163733)

        addi x15, x0, 1           #                     (pc: 0x24 - Instruction: 00100793)
        bne  x13, x15, error      # (burbuja x1)        (pc: 0x28 - Instruction: 04F69463)
        bne  x14, x0, error       # (no burbuja)        (pc: 0x2C - Instruction: 04071263)

# -------------------------
# Shifts (dependencias RAW)
# -------------------------
        addi x16, x0, -64         # 0xFFFFFFC0          (pc: 0x30 - Instruction: FC000813)
        addi x17, x0, 2           #                     (pc: 0x34 - Instruction: 00200893)
        srl  x18, x16, x17        # 0x3FFFFFF0          (pc: 0x38 - Instruction: 01185933)
        sra  x19, x16, x17        # 0xFFFFFFF0          (pc: 0x3C - Instruction: 411859B3)

        addi x20, x0, -16         # 0xFFFFFFFF0         (pc: 0x40 - Instruction: FF000A13)
        bne  x19, x20, error      # (burbuja x1)        (pc: 0x44 - Instruction: 03499663)

# -------------------------
# Memoria
# -------------------------
        sw   x10, 0(x2)           # guarda 15(F) en 0x100   (pc: 0x48 - Instruction: 00A12023)
        lw   x21, 0(x2)           #                      (pc: 0x4C - Instruction: 00012A83)

        bne  x21, x10, error      # (burbuja x2)         (pc: 0x50 - Instruction: 02AAA063)

# -------------------------
# Llamada a función
# -------------------------
        jal  x6, demo_func        # (flush) return = x6 (pc: 0x54 - Instruction: 0100036F)

        addi x22, x0, 42          # 0x2A                 (pc: 0x58 - Instruction: 02A00B13)
        bne  x23, x22, error      # (bubble x1)         (pc: 0x5C - Instruction: 056B9A63)

        jal  x0, success          #  (flush)            (pc: 0x60 - Instruction: 0180006F)

# =============================
# Función de demostración
# =============================
demo_func:
        addi x23, x0, 40          # 0x28              (pc: 0x64 - Instruction: 02800B93)
        addi x23, x23, 2          # x23 = 42            (pc: 0x68 - Instruction: 002B8B93)
        jalr x0, 0(x6)            # return (flush)      (pc: 0x6C - Instruction: 00030067)

# =============================
# ERROR
# =============================
error:
        addi x9, x0, -1           # ERROR               (pc: 0x70 - Instruction: FFF00493)
        jal  x0, end              #                     (pc: 0x74 - Instruction: 0080006F)

# -------------------------
# SUCCESS
# -------------------------
success:
        addi x9, x0, 1            # SUCCESS             (pc: 0x78 - Instruction: 00100493)

end:
        addi x24, x0, 1           # marcador de fin     (pc: 0x7C - Instruction: 00100C13)
        halt                      # stop the program    (pc: 0x80 - Instruction: 0000000B)