 # Inicialización
        addi x1, x0, 10          # x1 = 10
        addi x2, x0, -5          # x2 = -5
        addi x3, x0, 0           # x3 = resultado SLT
        addi x4, x0, 0           # x4 = resultado SLTU

        # --- SLT (signed) ---
        # x3 = (x2 < x1) ? 1 : 0   → (-5 < 10) = 1
        slt  x3, x2, x1

        # Si x3 != 1, error
        addi x5, x0, 1
        bne  x3, x5, error

        # --- SLTU (unsigned) ---
        # x4 = (x2 < x1) unsigned
        # (-5 = 0xFFFFFFFB) < 10 → FALSE
        sltu x4, x2, x1

        # Si x4 != 0, error
        bne  x4, x0, error

        # --- Llamada a función ---
        jal  x6, func            # guarda return addr en x6

        # Si vuelve bien, x7 debe ser 42
        addi x8, x0, 42
        bne  x7, x8, error

        # Fin exitoso
success:
        addi x9, x0, 1           # marcador de éxito
        bne  x0, x9, success         # loop infinito
        jal  x0, error

# ----------------------------
# Función de prueba
# ----------------------------
func:
        addi x7, x0, 42          # valor de retorno
        jalr x0, 0(x6)           # return

# ----------------------------
# Error handler
# ----------------------------
error:
        addi x9, x0, -1          # marcador de error
        jal  x0, error           # loop infinito

        halt                     # stop the program
