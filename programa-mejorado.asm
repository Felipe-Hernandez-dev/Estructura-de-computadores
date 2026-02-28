# Laboratorio: Estructura de Computadores
# Calcula Y[i] = A * X[i] + B
# Optimizacion Nivel 2: Reordenamiento + Loop Unrolling x2

.data
    vector_x:  .word 1, 2, 3, 4, 5, 6, 7, 8
    vector_y:  .space 32
    const_a:   .word 3
    const_b:   .word 5
    n_elements:.word 8

.text
.globl main

# Registro   Rol
# $s0        base_x    - direccion base de vector X
# $s1        base_y    - direccion base de vector Y
# $s2        coef_a    - constante A
# $s3        coef_b    - constante B
# $s4        n         - numero de elementos (debe ser par)
# $s5        index     - indice actual i
# $t0        offset_i  - offset de X[i]   en bytes
# $t1        offset_i1 - offset de X[i+1] en bytes
# $t2        val_xi    - valor y resultado de X[i]
# $t3        val_xi1   - valor y resultado de X[i+1]
# $t4        addr_xi   - direccion de X[i]
# $t5        addr_xi1  - direccion de X[i+1]
# $t6        addr_yi   - direccion de Y[i]
# $t7        addr_yi1  - direccion de Y[i+1]

main:
    la   $s0, vector_x
    la   $s1, vector_y
    lw   $s2, const_a
    lw   $s3, const_b
    lw   $s4, n_elements
    li   $s5, 0

transform_loop:
    beq  $s5, $s4, end_transform

    sll  $t0, $s5, 2
    addi $t1, $t0, 4

    addu $t4, $s0, $t0
    addu $t5, $s0, $t1
    addu $t6, $s1, $t0
    addu $t7, $s1, $t1

    lw   $t2, 0($t4)
    lw   $t3, 0($t5)

    mul  $t2, $t2, $s2
    addu $t2, $t2, $s3
    sw   $t2, 0($t6)

    mul  $t3, $t3, $s2
    addu $t3, $t3, $s3
    sw   $t3, 0($t7)

    addi $s5, $s5, 2
    j    transform_loop

end_transform:
    li   $v0, 10
    syscall

.end