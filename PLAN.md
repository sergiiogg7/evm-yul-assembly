# Plan

| Fecha | Cambio |
|---|---|
| 2026-12-06 | Repo creado con `forge init` a partir de `Bloque25.rar`. Config de `BEST_PRACTICES.md` (solc 0.8.24, cancun, CI, Slither). Contratos y test movidos sin más cambio que el pragma (0.8.26 a 0.8.24). 18 tests pasan. |

## Pendiente (fase de correcciones)

- `forge fmt` (el CI falla en `forge fmt --check` con el código del curso).
- Cobertura al 100 % en `src/`: hoy 72,7 % de líneas. Faltan tests de `revertWithMessage`, comparaciones, `getCodeSize`, `getCallerAndOrigin`, overflows de `assemblyAdd/Sub/Mul` y límites de `unpackTwo128`.
- Fuzz que compare cada operación de assembly con su equivalente en Solidity.
- Validar el offset en `writeToMemory` y `readFromMemory`, y marcar los bloques `("memory-safe")` donde proceda.
- Corregir el comentario de `isContract` (menciona `iszero(iszero(x))` pero el código usa `gt`).
- Extensiones por decidir: versión "segura" con comparativa de gas assembly contra Solidity, ejemplo de colisión de slots.
