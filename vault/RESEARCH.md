# Investigación de tezontle

Fuentes primarias con su revisión fijada, consultadas el 5 dic 2026. Cada entrada separa lo observado ([hecho]) de lo inferido ([hipótesis]).

## Revisiones fijadas

| Fuente | Revisión | Uso |
| --- | --- | --- |
| tc39/test262 | `b0f0d0972a66d8d35665c16edba725889faef15b` (2026-12-04) | Suite medida; es la revisión de la corrida del sitio del 5 dic 2026 |
| test262-fyi/test262.fyi | `b178cdd900a20c9a535f5b47e396c38164d308f7` (2026-11-15) | Runner, adaptadores de motores, vigilante de memoria, cálculo de ediciones |
| bellard/quickjs | `1febd3c32a91a246a452428b33020a4a5ebc2c21` (2026-11-28) | Versión de QuickJS que midió el sitio; se compila en local (`run-test262`) |
| tc39/ecma262 | `7cff4afe1dd8ee44d877de8dd7e6853f71cf1fd1` (2026-11-24) | Borrador ES2027 que sigue test262 |
| tc39/ecma402 | `6b8ddbe0f794a3a46aebe4f254ba42f41d5061b5` (2026-11-26) | Borrador de ECMA-402 para K5 |
| tc39/proposal-temporal | `b038883fe9c6aa871ccab3238c90daf9eb5e9b17` (2026-11-11) | Especificación de Temporal |
| tc39/proposal-decorators | `24882c7bb1340078fc69751a5891aa4db57643e2` | Decorators |
| tc39/proposal-shadowrealm | `9ff2a01f1ec68a427f6f37ce710aa7cba8150678` | ShadowRealm |
| tc39/proposal-defer-import-eval | `6fefd29d9698595d4e345fee226c78ecb03e2a25` | import defer |
| tc39/proposal-source-phase-imports | `360899f1a810d9d68753ea5e968bad51365ea510` | Fase source de importación |
| tc39/proposal-explicit-resource-management | `38c13295dc20c2273ba0a6ed82555f1fabb37764` | `using`, DisposableStack |
| Unicode UCD | 17.0.0 (`https://www.unicode.org/Public/17.0.0/ucd/`, emoji en `.../17.0.0/ucd/emoji/` y secuencias en `.../17.0.0/emoji/`) | Tablas de Unicode |
| unicode-org/cldr-json | tag `49.0.0`, commit `a4b67247b446fd51b475991017a2481911210c60` | Datos de ECMA-402 |
| IANA tzdata | La del sistema; última publicada 2026f (2026-10-27) | Zonas horarias |
| Rust | 1.98.1 (local); los runners traen 1.100.1 y rustup 1.29.3 | Toolchain fijado con `rust-toolchain.toml` |

## test262.fyi

- [hecho] `runner/read.js` y `runner/index.js` (b178cdd9): recorrido de `test/`, prefijos, doble corrida estricta, regla de aprobación por texto `error`/`exception`/`panic`, señal o código ≠ 0, y `Test262:AsyncTestComplete` para async. `util.js` fija 10 s por corrida. Detalle en CONTRACT §2.
- [hecho] `controller/oom-killer.js`: `limit = 1 * 1024 * 1024 * 1024`, con el comentario `// 2G`; mata procesos con `test262/test` en la línea de comandos.
- [hecho] `controller/index.js` clona test262 con `--depth=1` en cada corrida (HEAD del día) y corre los motores uno tras otro. `controller/generate.js` escribe `meta.json` con las ediciones por feature y el mapa feature→edición; el mapa usa 99 para propuestas, que no cuentan en ninguna edición.
- [hecho] Adaptadores: Boa descarga `releases/download/nightly/<asset>`; Nova toma artefactos del último workflow exitoso en `main`; Porffor toma el asset del último release; Kiesel descarga de su sitio. El de QuickJS clona y compila HEAD y corre `run-test262 -N`, que evalúa el archivo con un `$262` nativo.
- [hecho] `engines/platform.js` solo admite `darwin-arm64` y `linux-x64`.
- [hecho] `data.test262.fyi/index.json` (corrida del 5 dic 2026, macOS 15.3.1, M4, test262 b0f0d09): total 53,828; qjs 53,226; sm_exp 53,204; jsc 53,176; v8 52,560; porffor 51,393; boa 51,390; kiesel 51,026; nova 41,345. Por carpeta: language 23,832, built-ins 23,897, annexB 1,086, intl402 3,409, staging 1,487, harness 117. En el alcance, qjs aprueba 48,276 de 48,815.
- [hecho] En b0f0d09, qjs falla 64 de 64 en `built-ins/ShadowRealm`, aprueba 34 de 129 en `language/import` y 505 de 599 en `language/module-code`.
- [hecho] Las peticiones de alta son issues «engine request» en test262-fyi/data (#116, #113, #105, #84, #101, abiertas). Nova salió del sitio por inactividad de más de 90 días y artefactos caducados (#121). Fuente: investigación adjunta.
- [hipótesis] El mantenedor decide el alta sin requisitos escritos.

## test262

- [hecho] `INTERPRETING.md` (b0f0d09): `print` y `$262` (`createRealm`, `detachArrayBuffer`, `evalScript`, `gc`, `global`, `IsHTMLDDA`, `AbstractModuleSource`, `agent` con `start`/`broadcast`/`getReport`/`sleep`/`monotonicNow` y, en el agente, `receiveBroadcast`/`report`/`sleep`/`leaving`/`monotonicNow`).
- [hecho] `harness/atomicsHelper.js` usa `$262.agent.getReport` al cargarse. Como el runner antepone los `includes` antes de `runtime.js`, `$262` tiene que existir de forma nativa.
- [hecho] Las pruebas generadas de propiedades de Unicode declaran «Unicode v17.0.0».
- [hecho] `harness/tcoHelper.js` existe: hay pruebas de llamadas de cola (feature `tail-call-optimization`, ES2015).

## GitHub Actions

- [hecho] docs.github.com, «GitHub-hosted runners»: para repositorios públicos, `ubuntu-24.04`/`ubuntu-latest` (x64, 4 CPU, 16 GB) y `macos-15`/`macos-26`/`macos-latest` (arm64, 3 CPU M1, 7 GB); «free and unlimited on public repositories».
- [hecho] Imágenes de runner: Rust 1.100.1 y rustup 1.29.3 en Ubuntu 24.04 y macOS 15 arm64. GitHub CLI preinstalado; requiere `GH_TOKEN` por paso.
- [hecho] Tags vigentes: `actions/checkout` v7 (v7.0.1), `actions/upload-artifact` v7 (v7.0.2), `actions/download-artifact` v8 (v8.0.2).
- [hecho] REST: `GET /repos/{owner}/{repo}/releases/tags/{tag}` devuelve `target_commitish` y `assets[].name`.
- [hecho] Sintaxis de workflow: `permissions: contents: write` permite crear releases; en filtros de rama, `*` no cruza `/`.
- [hecho] `gh` 2.104.0 local: `gh release create --prerelease --target`, `gh release delete --cleanup-tag -y`, `GH_REPO` y `GH_TOKEN` como variables de entorno.

## Rust

- [hecho] rustup: `rust-toolchain.toml` con sección `[toolchain]` y claves `channel`, `components`, `targets`, `profile`; `RUSTUP_AUTO_INSTALL` vale 1 por defecto e instala el toolchain ausente.
- [hecho] Cargo: `[profile.release]` acepta `opt-level`, `lto`, `codegen-units`, `panic`, `debug`, `strip`. `cargo test --workspace` y `cargo fmt --all --check` existen en cargo 1.98.1 local.
- [hecho] `rustup target list` incluye `x86_64-unknown-linux-musl` y `aarch64-apple-darwin`.

## Máquina local

- [hecho] Arch Linux x64, 12 hilos (`os.availableParallelism()` = 12, el runner usa 9), 16 GB; rustc/cargo 1.98.1, Node 26.13.0, Python 3.14.10, GNU Make 4.4.1, gcc 16.2.1, GNU time 1.10, gh 2.104.0 con sesión en CesarManzoCode. No hay QuickJS del sistema.

## Motores de referencia fuera del sitio

- [hecho] JSSE (Rust, hecho por un agente) declara 100% de test262 sin staging en 42 días; yanmajs declara 100%; kataan 0.0.8 ≈99.45%. Fuente: investigación adjunta (`01-dominio.md`).
- [hipótesis] Un 100% autodeclarado no da peso por sí solo; el peso está en que un tercero mida el motor.
