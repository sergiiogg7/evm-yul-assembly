# Seguridad

## Estado

**Sin auditoría externa.** Son contratos didácticos: no gestionan fondos y no están pensados para producción.

## Medidas

| Medida | Dónde |
|---|---|
| `writeToMemory` rechaza offsets menores que `0x80` (scratch space, puntero de memoria libre y slot cero) con `InvalidMemoryOffset` | `AssemblyBasics.writeToMemory` |
| Bloques `assembly ("memory-safe")` en todo el código que solo usa el scratch space, la pila o termina con `revert` | los tres contratos |
| Fuzz diferencial contra Solidity y 100 % de cobertura | `test/` |

`writeToMemory` no lleva `("memory-safe")` a propósito: escribe en un offset elegido por el llamante y el compilador no puede asumir qué memoria toca. `readFromMemory` sí lo lleva (leer no corrompe nada) y permite offsets por debajo de `0x80`, porque enseña el diseño de la memoria.

## Limitaciones conocidas

| Hallazgo | Dónde | Efecto |
|---|---|---|
| `store(slot, value)` escribe en cualquier slot y sin control de acceso | `AssemblyBasics.store` | Demuestra el patrón que causa colisiones de slots en proxies; sin estado propio que proteger. Se deja abierto porque es lo que enseña la función |
| Aritmética sin comprobaciones por diseño | `assemblyAdd/Sub/Mul/Div/Mod` | Envuelve en overflow y devuelve 0 al dividir por cero; es lo que se quiere enseñar |
| `extcodesize` es 0 durante el constructor | `AssemblyUtils.isContract` | No sirve para excluir contratos |
| Offsets muy grandes en `writeToMemory` | `AssemblyBasics.writeToMemory` | El coste de expandir la memoria crece de forma cuadrática: se agota el gas y revierte |

## Cómo reportar

Advisory privado de GitHub en este repositorio.
