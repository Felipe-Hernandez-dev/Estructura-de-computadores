# Informe de Laboratorio: Estructura de Computadores

**Nombre del Estudiante:** Brayan Felipe Tovar Hernandez  
**Fecha:** 28/02/2026  
**Asignatura:** Estructura de Computadores
 
**Enlace del repositorio en GitHub:** https://github.com/Felipe-Hernandez-dev/Estructura-de-computadores.git
 

---

## 1. Análisis del Código Base

### 1.1. Evidencia de Ejecución
Adjunte aquí las capturas de pantalla de la ejecución del `programa_base.asm` utilizando las siguientes herramientas de MARS:
*   **MIPS X-Ray** (Ventana con el Datapath animado).
*   **Instruction Counter** (Contador de instrucciones totales).
*   **Instruction Statistics** (Desglose por tipo de instrucción).

 > ![Captura-1](Capturas/MIPS-X-Ray.png)
 ![Captura-2](./Capturas/Counter.png)
 ![Captura-3](./Capturas/Statistics.png)



### 1.2. Identificación de Riesgos (Hazards)
Completa la siguiente tabla identificando las instrucciones que causan paradas en el pipeline:

| Instrucción Causante | Instrucción Afectada | Tipo de Riesgo (Load-Use, etc.) | Ciclos de Parada |
|----------------------|----------------------|---------------------------------|------------------|
| `lw $t6, 0($t5)`     | `mul $t7, $t6, $t0`  | Load-Use                        |        1         |
| `mul $t7, $t6, $t0`  | `addu $t8, $t7, $t1` | RAW (Data Hazard)               |        0         |

### 1.3. Estadísticas y Análisis Teórico
Dado que MARS es un simulador funcional, el número de instrucciones ejecutadas será igual en ambas versiones. Sin embargo, en un procesador real, el tiempo de ejecución (ciclos) varía. Completa la siguiente tabla de análisis teórico:

| Métrica                                       | Código Base | Código Optimizado |
|-----------------------------------------------|-------------|-------------------|
| Instrucciones Totales (según MARS)            |      94     |        82         |
| Stalls (Paradas) por iteración                |       1     |         0         |
| Total de Stalls (8 iteraciones)               |       8     |         0         |
| **Ciclos Totales Estimados** (Inst + Stalls)  |     102     |        82         |
| **CPI Estimado** (Ciclos / Inst) |            |     1.08    |       1.00        |

---

## 2. Optimización Propuesta

### 2.1. Evidencia de Ejecución (Código Optimizado)
Adjunte aquí las capturas de pantalla de la ejecución del `programa_optimizado.asm` utilizando las mismas herramientas que en el punto 1.1:
*   **MIPS X-Ray**.
*   **Instruction Counter**.
*   **Instruction Statistics**.

> ![Captura-4](./Capturas/MIPS-X-Ray-Mejorado.png)
> ![Captura-5](./Capturas/Counter-Mejorado.png)
> ![Captura-6](./Capturas/Statistics-Mejorado.png)



### 2.2. Código Optimizado
Pega aquí el fragmento de tu bucle `loop` reordenado:

```asm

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

```

### 2.2. Justificación Técnica de la Mejora
Explica qué instrucción moviste y por qué colocarla entre el `lw` y el `mul` elimina el riesgo de datos:
En el código original, el riesgo Load-Use generaba 1 ciclo de parada porque el procesador debía esperar a que el dato cargado en lw llegara desde la memoria para poder multiplicarlo con mul. Al implementar la técnica de Loop Unrolling (desenrollado de bucle), he agrupado la carga de dos elementos del vector de forma consecutiva (lw $t2 y luego lw $t3).

La clave es que la instrucción lw $t3 es completamente independiente y actúa como un "NOP útil" que rellena el ciclo de espera (stall) provocado por lw $t2. Cuando el procesador llega a la instrucción mul $t2, el primer dato ya ha completado su etapa de memoria (MEM) y está disponible para la ALU a través de la técnica de forwarding, eliminando el riesgo de datos por completo y reduciendo los stalls de 8 a 0.

---

## 3. Comparativa de Resultados

| Métrica           | Código Base | Código Optimizado | Mejora (%) |
|-------------------|-------------|-------------------|------------|
| Ciclos Totales    |      102    |        82         |   19.61%   |
| Stalls (Paradas)  |        8    |         0         |    100%    |
| CPI |             |      1.08   |        1.00       |    8.25%   |

---

## 4. Conclusiones
¿Qué impacto tiene la segmentación en el diseño de software de bajo nivel? ¿Es siempre posible eliminar todas las paradas?
En el código original, el riesgo Load-Use generaba 1 ciclo de parada porque el procesador debía esperar a que el dato cargado en lw llegara desde la memoria para poder multiplicarlo con mul. Al implementar la técnica de Loop Unrolling (desenrollado de bucle), he agrupado la carga de dos elementos del vector de forma consecutiva (lw $t2 y luego lw $t3).

La clave es que la instrucción lw $t3 es completamente independiente y actúa como un "NOP útil" que rellena el ciclo de espera (stall) provocado por lw $t2. Cuando el procesador llega a la instrucción mul $t2, el primer dato ya ha completado su etapa de memoria (MEM) y está disponible para la ALU a través de la técnica de forwarding, eliminando el riesgo de datos por completo y reduciendo los stalls de 8 a 0.