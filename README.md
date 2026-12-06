# evm-yul-assembly

Taller de **inline assembly (Yul)** en Solidity: cómo se corresponde cada operación con un opcode de la EVM, qué comprobaciones de Solidity se pierden al bajar a ese nivel y cómo se reconstruyen a mano.

Origen: Bloque 25 de la mentoría de José Cruz. Sobre el código del curso se añadió validación del offset de memoria, marcas `memory-safe` y una batería de tests; el detalle está en [`PLAN.md`](PLAN.md).

> Sin auditoría externa. Es material didáctico: no despliegues estos contratos con fondos reales. Ver [`SECURITY.md`](SECURITY.md).

## Contratos

| Contrato | Qué enseña |
|---|---|
| [`AssemblyBasics`](src/AssemblyBasics.sol) | `sstore`/`sload` sobre cualquier slot, aritmética sin comprobaciones (`add`, `sub`, `mul`, `div`, `mod`), operaciones bit a bit y desplazamientos, comparaciones, `mstore`/`mload` |
| [`AssemblyUtils`](src/AssemblyUtils.sol) | `balance`, `extcodesize`, `caller` y `origin`, `keccak256` sobre el scratch space, empaquetado de dos `uint128` en un `uint256` |
| [`AssemblyErrors`](src/AssemblyErrors.sol) | `Error(string)` codificado a mano, `require` con error custom, `safeAdd` y `safeMul` con detección de overflow |

## Uso

```bash
git clone --recurse-submodules <url>
forge build
forge test -vvv
```

## Tests

| Capa | Fichero | Qué comprueba |
|---|---|---|
| Unit | [`test/unit/AssemblyTest.t.sol`](test/unit/AssemblyTest.t.sol) | Cada función, el overflow silencioso de la aritmética, los desplazamientos de 256 bits o más, el diseño de la memoria, `Error(string)` byte a byte |
| Fuzz | [`test/fuzz/AssemblyFuzz.t.sol`](test/fuzz/AssemblyFuzz.t.sol) | Comparación diferencial: cada operación de assembly contra su equivalente en Solidity (`unchecked`, división por cero a 0, `keccak256(abi.encode(...))`, empaquetado) |

## Estado

57 tests (36 unitarios y 21 fuzz), 100 % de cobertura de líneas, ramas y funciones en `src/`, `forge fmt` limpio y Slither sin hallazgos de severidad low o superior (solo informativos: uso de assembly y literales largos). Sin auditoría externa.
