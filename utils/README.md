# Descripcion de Programas provistos

## 0. Las 7 instrucciones básicas (`RV32I_7_base_instrs_example`).

Este programa hace uso de las que se consideran las 7 instrucciones básicas/base de RV32I: LW, SW, ADD, SUB, AND, OR, y BEQ.

Los diferentes valores esperados, en este caso, están comentado inline in `RV32I_7_base_instrs_example.s`.


## 1. Operaciones ALU (`Test2_ALUops`).

Este programa ejecuta una serie de operaciones ALU básicas, cuyos resultados son guardados en diversos registros para su chequeo posterior. Las operaciones incluyen sumas, ANDs, ORs y SHIFTs.

Resultados esperados: 

| Registro | Valor esperado | Hexadecimal | Descripción                        |
| -------- | -------------- | ----------- | ---------------------------------- |
| x1       | 1              | 0x00000001  | resultado final tras varios `addi` |
| x2       | 31             | 0x0000001F  | valor usado para shift variable    |
| x3       | 2              | 0x00000002  | `10 & 6`                           |
| x4       | 11             | 0x0000000B  | `10 \| 1`                          |
| x5       | 5              | 0x00000005  | `10 ^ 15`                          |
| x6       | 1              | 0x00000001  | `10 < 20` (signed)                 |
| x7       | 0              | 0x00000000  | `10 < 5` (signed)                  |
| x8       | 0              | 0x00000000  | `unsigned(-3) < 1`                 |
| x9       | 0              | 0x00000000  | `10 & 5`                           |
| x10      | 15             | 0x0000000F  | `10 \| 5`                          |
| x11      | 15             | 0x0000000F  | `10 ^ 5`                           |
| x12      | -8             | 0xFFFFFFF8  | inmediato negativo                 |
| x13      | -2             | 0xFFFFFFFE  | `srai -8 >> 2`                     |
| x14      | 1073741822     | 0x3FFFFFFE  | `srli -8 >> 2`                     |
| x15      | 16             | 0x00000010  | `1 << 4`                           |
| x16      | -2147483648    | 0x80000000  | `1 << 31`                          |
| x17      | -64            | 0xFFFFFFC0  | valor base shifts                  |
| x18      | 2              | 0x00000002  | shift amount                       |
| x19      | 1073741808     | 0x3FFFFFF0  | `srl -64 >> 2`                     |
| x20      | -16            | 0xFFFFFFF0  | `sra -64 >>> 2`                    |


## 2. LOAD, STOREs, branching (`Test1_branching_load_store`).

Este programa abarca operaciones de LOAD y STORE, algunas operaciones ALU y saltos condicionales. El orden de las instrucciones esta armado con la intencion de provocar varios forwarding, stalls y flushes, para poner a prueba los controles de dichos mecanismos.

Resultados esperados en registros:

| Registro | Valor esperado | Hexadecimal | Descripción                         |
| -------- | -------------- | ----------- | ----------------------------------- |
| x1       | 4              | 0x00000004  | cargado desde `mem[1]`              |
| x2       | 12             | 0x0000000C  | valor leído luego de `sw x7,16(x0)` |
| x3       | 12             | 0x0000000C  | `x1 + x2`                           |
| x4       | 8              | 0x00000008  | `x3 - x1`                           |
| x5       | 8              | 0x00000008  | load después de store (`mem[3]`)    |
| x6       | 0              | 0x00000000  | `lw x6,0(x0)`                       |
| x7       | 12             | 0x0000000C  | `or` y `and` con forwarding         |
| x8       | 0              | 0x00000000  | no usado                            |
| x9       | 1              | 0x00000001  | marcador de éxito                   |

Estado de la memoria esperado:

| Dirección | Valor esperado | Hexadecimal | Descripción                 |
| --------- | -------------- | ----------- | --------------------------- |
| mem[0]    | 0              | 0x00000000  | valor leído por `lw x6`     |
| mem[1]    | 4              | 0x00000004  | dato inicial                |
| mem[2]    | 8              | 0x00000008  | dato inicial                |
| mem[3]    | 8              | 0x00000008  | resultado de `sw x4,12(x0)` |
| mem[4]    | 12             | 0x0000000C  | resultado de `sw x7,16(x0)` |


## 3. Casos de LOAD y STORE (`Test3_ls_cases`).

Este programa abarca todos los casos posibles de LOAD y STORE, completos y parciales, asi como tambien *load upper*s, e *inmediatos*, con y sin signo.

Estado de registros: 

| Register | Valor esperado | Hex        | Descripción                             |
| -------- | -------------- | ---------- | --------------------------------------- |
| x1       | 305419896      | 0x12345678 | Construido con `lui` + `addi`           |
| x2       | 256            | 0x00000100 | Dirección base de memoria               |
| x3       | 305419896      | 0x12345678 | `lw x3,0(x2)` luego de guardar `x1`     |
| x4       | 120            | 0x00000078 | `lb` del byte guardado con `sb`         |
| x5       | 120            | 0x00000078 | `lbu` del mismo byte                    |
| x6       | 22136          | 0x00005678 | `lh` del halfword guardado              |
| x7       | 22136          | 0x00005678 | `lhu` del mismo halfword                |
| x8       | -1             | 0xFFFFFFFF | Inicializado con `addi x8,x0,-1`        |
| x9       | -1             | 0xFFFFFFFF | `lw` luego de guardar `x8`              |
| x10      | -1             | 0xFFFFFFFF | `lb` de 0xFF (sign extend)              |
| x11      | 255            | 0x000000FF | `lbu` de 0xFF                           |
| x12      | -1             | 0xFFFFFFFF | `lh` de 0xFFFF (sign extend)            |
| x13      | 65535          | 0x0000FFFF | `lhu` de 0xFFFF                         |
| x14      | -1413693219    | 0xABBCC0DD | Construido con `lui` + `addi`           |
| x15      | -559038737     | 0xDEADBEEF | Palabra armada progresivamente con `sb` |
| x16      | 239            | 0x000000EF | Byte usado para modificar palabra       |
| x17      | 190            | 0x000000BE | Segundo byte de la palabra              |
| x18      | 173            | 0x000000AD | Tercer byte                             |
| x19      | 222            | 0x000000DE | Cuarto byte                             |
| x20      | 49374          | 0x0000C0DE | Valor usado para escribir halfword      |
| x21      | -16162         | 0xFFFFC0DE | `lh` con sign extend                    |
| x22      | -12275         | 0xFFFFD00D | `lh` del segundo halfword               |
| x23      | 53261          | 0x0000D00D | Valor usado para escribir halfword      |
| x24      | -804405026     | 0xD00DC0DE | Resultado final leído con `lw`          |

Estado de memoria: 

| Address    | Valor esperado | Hex    | Descripción                         |
| ---------- | -------------- | ------ | ----------------------------------- |
| MEM[0x100] | 222            | 0xDE   | Byte bajo de la palabra final       |
| MEM[0x101] | 192            | 0xC0   | Segundo byte de la palabra          |
| MEM[0x102] | 13             | 0x0D   | Tercer byte                         |
| MEM[0x103] | 208            | 0xD0   | Byte alto                           |
| MEM[0x104] | 120            | 0x78   | Byte guardado con `sb x1,4(x2)`     |
| MEM[0x108] | 22136          | 0x5678 | Halfword guardado con `sh x1,8(x2)` |
| MEM[0x10C] | 255            | 0xFF   | Byte guardado desde `x8`            |
| MEM[0x110] | 65535          | 0xFFFF | Halfword guardado desde `x8`        |


## 4. Saltos (Test4_jumping).

Este programa prueba todos los tipos de saltos condicionales e incondicionales.

Resultados en registros:

| Register | Valor esperado       | Hex        | Descripción                                                 |
| -------- | -------------------- | ---------- | ----------------------------------------------------------- |
| x1       | 10                   | 0x0000000A | Inicializado con `addi x1, x0, 10`                          |
| x2       | -5                   | 0xFFFFFFFB | Inicializado con `addi x2, x0, -5`                          |
| x3       | 1                    | 0x00000001 | Resultado de `slt x3, x2, x1` → (-5 < 10)                   |
| x4       | 0                    | 0x00000000 | Resultado de `sltu x4, x2, x1` (unsigned comparación falsa) |
| x5       | 1                    | 0x00000001 | Constante usada para verificar resultado de `slt`           |
| x6       | dirección de retorno | 0x0000028  | Guardada por `jal x6, func`                                 |
| x7       | 42                   | 0x0000002A | Valor de retorno calculado en `func:`                       |
| x8       | 42                   | 0x0000002A | Constante usada para verificar el retorno de la función     |
| x9       | 1                    | 0x00000001 | Marcador de **éxito** asignado en `success:`                |
| x10      | 1                    | 0x00000001 | Marca final del programa en `end:`                          |


## 5. Overall test (Test_final_demo).

Este programa trata de abarcar un poco todas las instrucciones y combinaciones simulando mas un programa real pero sin loops infinitos.

Registros:

| Register | Valor esperado       | Hex        | Descripción                                        |
| -------- | -------------------- | ---------- | -------------------------------------------------- |
| x1       | 10                   | 0x0000000A | Cargado al inicio con `addi x1, x0, 10`            |
| x2       | 256                  | 0x00000100 | Base de memoria cargada con `addi x2, x0, 0x100`   |
| x6       | dirección de retorno | 0x00000058 | Guardada por `jal x6, demo_func`                   |
| x7       | 5                    | 0x00000005 | Inicializado con `addi x7, x0, 5`                  |
| x9       | 1                    | 0x00000001 | Marcador de **éxito** asignado en `success:`       |
| x10      | 15                   | 0x0000000F | Resultado de `or x10, x1, x7` → 10 | 5             |
| x11      | 15                   | 0x0000000F | Resultado de `xor x11, x1, x7` → 10 ^ 5            |
| x12      | -4                   | 0xFFFFFFFC | Valor negativo cargado con `addi x12, x0, -4`      |
| x13      | 1                    | 0x00000001 | `slt x13, x12, x1` → (-4 < 10)                     |
| x14      | 0                    | 0x00000000 | `sltu x14, x12, x1` comparación unsigned           |
| x15      | 1                    | 0x00000001 | Constante usada para verificar resultado de `slt`  |
| x16      | -64                  | 0xFFFFFFC0 | Inicializado con `addi x16, x0, -64`               |
| x17      | 2                    | 0x00000002 | Cantidad de bits para shift                        |
| x18      | 1073741808           | 0x3FFFFFF0 | `srl x18, x16, x17` (shift lógico de -64 >> 2)     |
| x19      | -16                  | 0xFFFFFFF0 | `sra x19, x16, x17` (shift aritmético de -64 >> 2) |
| x20      | -16                  | 0xFFFFFFF0 | Valor esperado cargado para comparar con `x19`     |
| x21      | 15                   | 0x0000000F | Cargado desde memoria con `lw x21, 0(x2)`          |
| x22      | 42                   | 0x0000002A | Constante para verificar retorno de función        |
| x23      | 42                   | 0x0000002A | Calculado en `demo_func` (40 + 2)                  |
| x24      | 1                    | 0x00000001 | Marca final del programa en `end:`                 |

Memoria: 

| Dirección  | Valor | Hex  | Descripción                                     |
| ---------- | ----- | ---- | ----------------------------------------------- |
| MEM[0x100] | 15    | 0x0F | Byte menos significativo del `sw x10, 0(x2)`    |
| MEM[0x101] | 0     | 0x00 |  byte almacenado (little-endian)         |
| MEM[0x102] | 0     | 0x00 | Tercer byte almacenado                          |
| MEM[0x103] | 0     | 0x00 | Byte más significativo de la palabra almacenada |
