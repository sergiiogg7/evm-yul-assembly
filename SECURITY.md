# Seguridad

## Estado

**Sin auditoría externa.** Son contratos didácticos: no gestionan fondos y no están pensados para producción.

## Limitaciones conocidas (código del curso, sin corregir)

| Hallazgo | Dónde | Efecto |
|---|---|---|
| `store(slot, value)` escribe en cualquier slot y sin control de acceso | `AssemblyBasics.store` | Demuestra el patrón que causa colisiones de slots en proxies; sin estado propio que proteger |
| `writeToMemory` y `readFromMemory` aceptan cualquier offset | `AssemblyBasics` | Con `0x40` se pisa el puntero de memoria libre; con `0x00` a `0x3f`, el scratch space |
| Bloques `assembly` sin `("memory-safe")` | los tres contratos | El compilador no puede asumir qué memoria se toca (relevante con `via_ir`) |
| Aritmética sin comprobaciones por diseño | `assemblyAdd/Sub/Mul/Div/Mod` | Envuelve en overflow y devuelve 0 al dividir por cero; es lo que se quiere enseñar |
| `extcodesize` es 0 durante el constructor | `AssemblyUtils.isContract` | No sirve para excluir contratos |

## Cómo reportar

Advisory privado de GitHub en este repositorio.
