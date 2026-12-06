# evm-yul-assembly

Taller de **inline assembly (Yul)** en Solidity: cómo se corresponde cada operación con un opcode de la EVM, qué comprobaciones de Solidity se pierden al bajar a ese nivel y cómo se reconstruyen a mano.

Origen: Bloque 25 de la mentoría de José Cruz. El código del curso está tal cual; el endurecimiento y las extensiones están en [`PLAN.md`](PLAN.md).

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

## Estado

Ver [`PLAN.md`](PLAN.md). Resumen: 18 tests unitarios, cobertura de líneas por debajo del 100 %, `forge fmt` pendiente.
