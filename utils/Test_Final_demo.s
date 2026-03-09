        # -------------------------
        # Inicialización
        # -------------------------
        addi x2, x0, 0x100        # base memoria
        addi x1, x0, 10           # x1 = 10
        addi x7, x0, 5            # x7 = 5

        # -------------------------
        # Lógica básica
        # -------------------------
        or   x10, x1, x7          # 10 | 5 = 15
        xor  x11, x1, x7          # 10 ^ 5 = 15

        bne  x10, x11, error      # deben coincidir

        # -------------------------
        # Comparaciones
        # -------------------------
        addi x12, x0, -4          # negativo
        slt  x13, x12, x1         # -4 < 10  → 1
        sltu x14, x12, x1         # unsigned → false

        addi x15, x0, 1
        bne  x13, x15, error
        bne  x14, x0, error

        # -------------------------
        # Shifts (dependencias RAW)
        # -------------------------
        addi x16, x0, -64
        addi x17, x0, 2
        srl  x18, x16, x17        # logical  = 0x3FFFFFF0
        sra  x19, x16, x17        # arithmetic = -16

        addi x20, x0, -16
        bne  x19, x20, error    

        # -------------------------
        # Memoria
        # -------------------------
        sw   x10, 0(x2)           # guarda 15
        lw   x21, 0(x2)

        bne  x21, x10, error

        # -------------------------
        # Llamada a función
        # -------------------------
        jal  x6, demo_func        # return addr en x6

        addi x22, x0, 42
        bne  x23, x22, error

        jal  x0, success          # end success

# =============================
# Función de demostración
# =============================
demo_func:
        addi x23, x0, 40
        addi x23, x23, 2          # x23 = 42
        jalr x0, 0(x6)            # return

# =============================
# ERROR
# =============================
error:
        addi x9, x0, -1           # ERROR
        jal  x0, end

# -------------------------
# SUCCESS
# -------------------------
        
success:
        addi x9, x0, 1            # SUCCESS

end:
        addi x24, x0, 1           # marcador de fin
        halt                      # stop the program
