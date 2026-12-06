# tezontle

Motor de JavaScript escrito desde cero en Rust, sin dependencias de terceros y sin código de otros motores. Su meta es medirse en [test262.fyi](https://test262.fyi) junto a V8, SpiderMonkey, JavaScriptCore, QuickJS y los demás, y quedar por encima de QuickJS y JavaScriptCore.

El contrato del sistema y sus decisiones están en [`vault/CONTRACT.md`](vault/CONTRACT.md); las fuentes, con sus revisiones fijadas, en [`vault/RESEARCH.md`](vault/RESEARCH.md). Lo que el proyecto no demuestra está en [`LIMITATIONS.md`](LIMITATIONS.md).

## Estado por fase

| Fase | Contenido | Estado |
| --- | --- | --- |
| K0 | Fundación: contrato, investigación, medición local reproducible | Cerrada |
| K1 | Núcleo: parser, VM, GC, objetos, funciones, módulos, CLI con host de test262, binarios en CI | Pendiente |
| K2 | Todos los built-ins de ECMA-262, Temporal y Atomics con agentes | Pendiente |
| K3 | Conformidad: corrección de fallos medidos | Pendiente |
| K4 | Paridad: ≥ 99% en language + built-ins + annexB, por encima de QuickJS | Pendiente |
| K5 | ECMA-402 (intl402) | Pendiente |
| K6 | Paridad total: intl402, staging y total de test262 por encima de QuickJS y JavaScriptCore | Pendiente |

## Resultados

La medición usa el runner del propio test262.fyi sobre test262 `b0f0d09`, en Linux x64. La línea base de QuickJS (`1febd3c`, compilado en local) reproduce exactamente la corrida publicada del 5 dic 2026:

| Motor | Total `test/` (53,828) | language + built-ins + annexB (48,815) |
| --- | --- | --- |
| QuickJS 1febd3c (local) | 53,226 (98.88%) | 48,276 (98.90%) |
| JavaScriptCore (publicado por el sitio) | 53,176 (98.79%) | 48,256 (98.85%) |
| tezontle | Sin producto todavía | Sin producto todavía |

## Uso

```
cargo build --release
target/release/tezontle archivo.js
target/release/tezontle --module modulo.mjs
target/release/tezontle --test262 prueba.js   # además instala $262, el host de test262
make check                                    # formato y tests
```

Binarios de cada commit: release [`nightly`](https://github.com/CesarManzoCode/tezontle/releases/tag/nightly) (`tezontle-macos-arm64`, `tezontle-linux-x64`). El adaptador para test262.fyi está en `fyi/tezontle/`.

## Licencia

MIT. Ver [`LICENSE`](LICENSE).
