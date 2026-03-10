 # Inicialización
        addi x1, x0, 10          # x1 = 10              (pc: 0x0 - instr: 0xA00093)
        addi x2, x0, -5          # x2 = -5 (0xFFFFFFFB) (pc: 0x4 - instr: 0xFFB00113)
        addi x3, x0, 0           # x3 = resultado SLT   (pc: 0x8 - instr: 0x193)
        addi x4, x0, 0           # x4 = resultado SLTU  (pc: 0xC - instr: 0x213)

        # --- SLT (signed) ---
        # x3 = (x2 < x1) ? 1 : 0   → (-5 < 10) = 1
        slt  x3, x2, x1                                 (pc: 0x10 - instr: 0x1121B3)

        # Si x3 != 1, error
        addi x5, x0, 1                                  (pc: 0x14 - instr: 0x100293)
        bne  x3, x5, error   (1 bubble)                 (pc: 0x18 - instr: 0x2519663)

        # --- SLTU (unsigned) ---
        # x4 = (x2 < x1) unsigned
        # (-5 = 0xFFFFFFFB) < 10 → FALSE
        sltu x4, x2, x1         #0                       (pc: 0x1C - instr: 0x113233)
        
        # Si x4 != 0, error
        bne  x4, x0, error  #(1 bubble)                 (pc: 0x20 - instr: 0x21E63)

        # --- Llamada a función ---
        jal  x6, func    # return addr en x6 (Flush por salto)   (pc: 0x24 - instr: 0x100036F)

        # Si vuelve bien, x7 debe ser 42
        addi x8, x0, 42  #                              (pc: 0x28 - instr: 0x2A00413)
        bne  x7, x8, error  #      (1xbubble)           (pc: 0x2C - instr: 0x839863)

        # Fin exitoso
        jal  x0, success  #                             (pc: 0x30 - instr: 0x140006F)

# ----------------------------
# Función de prueba
# ----------------------------
func:
        addi x7, x0, 42          # valor de retorno     (pc: 0x34 - instr: 0x2A00393)
        jalr x0, 0(x6)           # return               (pc: 0x38 - instr: 0x30067)

# ----------------------------
# Error handler
# ----------------------------
error:
        addi x9, x0, -1          # marcador de error    (pc: 0x3C - instr: 0xFFF00493)
        jal x0, end              #                      (pc: 0x40 - instr: 0x80006F)

success:
        addi x9, x0, 1           # marcador de éxito    (pc: 0x44 - instr: 0x100493)

end:
        addi x10, x0, 1          # marcador de fin      (pc: 0x48 - instr: 0x100513)
        halt                     # stop                 (pc: 0x4C - instr: 0xB)
        