# CLAUDE.md

Taller de inline assembly (Yul). Contratos didácticos sin estado propio ni dependencias externas.

- Comandos: `forge build`, `forge test -vvv`, `forge fmt`, `forge snapshot`.
- `foundry.toml` fija solc 0.8.24 y evm cancun. Dependencia: solo `forge-std`.
- `src/`: `AssemblyBasics`, `AssemblyUtils`, `AssemblyErrors`. `test/unit/AssemblyTest.t.sol` y `test/fuzz/AssemblyFuzz.t.sol` (diferencial contra Solidity) los prueban.
- Las funciones de aritmética sin comprobaciones son así a propósito: el fuzz las compara con `unchecked`. No "arreglar" el overflow silencioso.
- `writeToMemory` no lleva `("memory-safe")` a propósito (ver `SECURITY.md`).
- Sin `Co-Authored-By`. No se commitea ni se pushea sin aprobación del dueño.
