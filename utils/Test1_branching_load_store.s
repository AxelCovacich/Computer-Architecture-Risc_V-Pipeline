    lw x1, 4(x0)         # x1 = 4 (mem[1])
    lw x2, 8(x0)         # x2 = 8 (mem[2])
    add x3, x1, x2       # x3 = 12 (bubble, forwarding x2 MEM/WB)
    sub x4, x3, x1       # x4 = 8  (forwarding EX/MEM)
    sw  x4, 12(x0)       # mem[3] = 8 (store)
    lw x5, 12(x0)        # x5 = 8 (load after store, debe ver el dato nuevo)
    beq x5, x4, branch1  # branch tomado (flush). Doble stall
    add x6, x1, x3       # NO se ejecuta 
branch1:
    or x7, x1, x2        # x7 = 12
    and x7, x7, x3       # x7 = 12 (forwarding EX/MEM)
    beq x7, x1, branch2  # no jump. Stall
    lw x6, 0(x0)         # x6 = 0 (mem[0])
    beq x6, x0, branch2  # branch tomado (flush)
    add x1, x3, x3       # No se ejecuta
branch2:
    sw x7, 16(x0)        # mem[4] = 12
    lw x2, 16(x0)        # x2 = 12 (load after store)
    beq x2, x7, end      # branch tomado (flush)
    add x3, x0, x0       # No se ejecuta
end:
    # Loop 
    beq x0, x0, end      # branch a sí mismo
    halt                 # stop the program
