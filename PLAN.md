# Plan

| Fecha | Cambio |
|---|---|
| 2026-12-06 | Repo creado con `forge init` a partir de `Bloque25.rar`. Config de `BEST_PRACTICES.md` (solc 0.8.24, cancun, CI, Slither). Contratos y test movidos sin más cambio que el pragma (0.8.26 a 0.8.24). 18 tests pasan. |
| 2026-12-06 | Fase de correcciones: `forge fmt`; `writeToMemory` valida el offset (`InvalidMemoryOffset`); bloques `memory-safe` donde procede; comentario de `isContract` corregido; 18 tests nuevos de unit (hasta 36) y 21 de fuzz diferencial contra Solidity; cobertura 72,7 % a 100 %. Con 5000 runs el fuzz de `isContract` destapó un fallo del propio test (reemplazaba el código de `utils`); corregido excluyendo direcciones. Slither local: 35 resultados, todos informativos. Mutaciones: 3 de 4 detectadas; la cuarta (`lt(result, b)` en `safeAdd`) es equivalente |

## Pendiente

- Extensiones por decidir: versión "segura" con comparativa de gas assembly contra Solidity, ejemplo de colisión de slots.
- Mentoría: recorrido de los tres contratos y de los tests.
