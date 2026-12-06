# Contrato de tezontle

Fuente de verdad de lo que el sistema debe hacer y de las decisiones cerradas. Las fuentes y revisiones fijadas están en `vault/RESEARCH.md`; los límites, solo en `LIMITATIONS.md`.

## 1. Qué es

tezontle es un motor de JavaScript escrito desde cero en Rust, de código abierto (MIT), cuyo fin es quedar listado en test262.fyi con un porcentaje de aprobación por encima de QuickJS y JavaScriptCore.

El sistema debe:

1. Ejecutar ECMA-262 completo: `test/language`, `test/built-ins` (incluidos Temporal y Atomics con agentes), `test/annexB` y módulos, incluidas las propuestas en etapa 3 que test262 ya prueba bajo esas carpetas.
2. Después, en las dos últimas fases, `test/intl402` (ECMA-402) y `test/staging`.
3. Ofrecer una CLI que ejecuta un archivo con el host de test262 tal como lo invoca test262.fyi (sección 5).
4. Publicar binarios descargables para macOS arm64 y Linux x64 generados en CI desde cada commit (sección 6).
5. No incrustar, enlazar ni traducir código de otro motor de JavaScript. El motor no depende de ningún crate de terceros.

## 2. Cómo mide test262.fyi (hechos leídos en su código fijado)

- Por cada motor, el sitio tiene `engines/<motor>/setup.js` (descarga o compila el binario y devuelve `{version}`), `run.js` (lo invoca con un archivo) y `runtime.js` (texto que se antepone a cada prueba).
- El runner (`runner/index.js`, `runner/read.js`) recorre todo `test/` salvo los archivos `_FIXTURE`. A cada prueba le antepone, en este orden: `"use strict";` si es `onlyStrict`, `doneprintHandle.js` si es `async`, los `includes`, `runtime.js`, `assert.js` y `sta.js`. Las pruebas `raw` van sin prefijo.
- Escribe el resultado en `test262/test/<ruta>.<motor>` (la extensión ya no es `.js`) y llama a `run.js` con esa ruta y la bandera de módulo.
- Una corrida falla si el proceso termina por señal, sale con código distinto de 0, o si su stdout+stderr contiene, sin distinguir mayúsculas, `error`, `exception` o `panic`. El tiempo límite es de 10 s por corrida.
- Prueba negativa: pasa si hay error y, si declara `type`, ese nombre aparece en la salida. No se comprueba la fase.
- Prueba `async`: pasa si no hay error y la salida contiene `Test262:AsyncTestComplete`.
- Las pruebas que no son módulo, ni `onlyStrict`, ni `noStrict`, ni `raw` corren dos veces, la segunda con `"use strict";` antepuesto; pasan si pasan las dos.
- Un vigilante mata cada 500 ms los procesos de prueba con más de 1 GiB de RSS.
- El porcentaje del sitio es aprobados ÷ total de archivos de `test/`, intl402, staging y harness incluidos: 53,828 archivos en la revisión b0f0d09. El 5 dic 2026 QuickJS aprobó 53,226 (98.88%) y JavaScriptCore 53,176 (98.79%).
- Las cuentas por edición de `meta.json` se calculan por feature (`controller/generate.js`): una prueba cuenta una vez por cada feature que declara, en la edición que el mapa del sitio asigna a esa feature.

## 3. Fases y criterios de salida

Cada fase cierra cuando todos sus criterios pasan. Las mediciones de conformidad se hacen con el runner del sitio fijado, sobre test262 fijado, en Linux x64, con el binario de `cargo build --release`. «Alcance» es `language/` + `built-ins/` + `annexB/` (48,815 archivos en b0f0d09).

| Fase | Contenido | Criterios de salida |
| --- | --- | --- |
| K1 Núcleo | Parser, compilador, VM, GC, modelo de objetos, funciones, clases, generadores, async, módulos, built-ins base, CLI con host de test262, adaptador del sitio y binarios en CI | Compila sin crates de terceros; la CLI cumple la sección 5 en pruebas directas; el release `nightly` tiene los dos binarios del último commit; `language/` ≥ 50% |
| K2 Built-ins | Todos los built-ins de ECMA-262 y las propuestas de etapa 3 de `test/`: Unicode, String, RegExp, colecciones, iteradores, datos binarios, Atomics con agentes, BigInt, Date, Proxy, Promise, recursos explícitos, ShadowRealm, fases de importación, Temporal, annexB | Existen todos los globales del estándar; alcance ≥ 85%; ningún directorio de primer nivel de `built-ins/` bajo 50% |
| K3 Conformidad | Corrección de fallos medidos, por área | Alcance ≥ 95%; más aprobados que al cerrar K2; ningún directorio de primer nivel de `language/` o `built-ins/` bajo 80% |
| K4 Paridad | Corrección final hasta 99% y documentación de resultados | Alcance ≥ 99.0%; aprobados en alcance > QuickJS; en cada edición ES2015–ES2026, dentro del alcance, aprobados ≥ QuickJS; ninguna corrida supera 2 GB de RSS; la rama por defecto en GitHub tiene un commit de menos de 90 días |
| K5 Intl | ECMA-402 completo (con datos CLDR), calendarios no ISO y zonas con nombre en Temporal | Existen `Intl` y todos sus constructores y funciones; `intl402/` ≥ 60% |
| K6 Paridad total | Corrección de fallos medidos en `intl402/`, `staging/` y el total | Total de `test/` > QuickJS local y > 53,176 (JSC en el sitio); en cada edición ES2015–ES2026 sobre todo `test/`, aprobados ≥ QuickJS |

Correspondencia con los criterios de la idea: tasa ≥ 99% → K4; comparación con QuickJS → K4 (alcance) y K6 (total); ediciones → K4 (alcance) y K6 (total); binarios → K1 y se vuelve a comprobar en cada cierre; repo activo → K4; memoria → K4; listado en test262.fyi → no es criterio de fase (decisión D6).

## 4. Arquitectura

### 4.1 Repositorio

```
Cargo.toml              workspace: members = ["engine", "cli"]; [profile.release] opt-level = 3, lto = "thin", codegen-units = 1, panic = "abort"
rust-toolchain.toml     [toolchain] channel = "1.98.1", components = ["rustfmt"]
engine/                 crate tezontle-engine (lib, nombre de lib tezontle_engine)
cli/                    crate tezontle (bin "tezontle"); depende solo de engine
tests/js/               scripts JS de prueba propios, ejecutados por tests de integración del crate cli
tools/                  generadores en Python 3 (solo biblioteca estándar) de tablas de datos
fyi/tezontle/           setup.js, run.js, runtime.js para test262.fyi
.github/workflows/      ci.yml (solo `make check`) y release.yml (binarios)
Makefile                `make check`: cargo fmt --all --check y cargo test --workspace
```

Ningún `Cargo.toml` declara dependencias externas (`[dependencies]` solo con `path`). `Cargo.lock` se versiona.

### 4.2 Módulos de `engine/src/`

| Módulo | Responsabilidad |
| --- | --- |
| `lexer/` | Tokens de ECMAScript sobre UTF-16, literales, plantillas, regex como token crudo, ASI, comentarios HTML (annexB) |
| `parser/` | `ast.rs`, parser recursivo descendente con límite de profundidad (excederlo es SyntaxError), errores tempranos, análisis de ámbitos |
| `compiler/` | AST → bytecode de pila por función (`bytecode.rs`, `emit.rs`), resolución estática de identificadores |
| `vm/` | Intérprete, marcos en el heap (no en la pila de Rust), excepciones, generadores, async, llamadas de cola |
| `gc/` | Heap con celdas indexadas, marcado y barrido |
| `value.rs`, `string.rs`, `number.rs`, `bigint.rs` | Tipos de valor, cadenas UTF-16, conversiones numéricas, BigInt propio |
| `object/` | Modelo de objetos: propiedades, métodos internos, exóticos (Array, String, Arguments, Proxy, TypedArray, namespace de módulo, función ligada) |
| `realm.rs` | Realms e intrínsecos |
| `module.rs` | Registros de módulo cíclicos, enlace, evaluación con TLA, import dinámico, atributos, fases source y defer |
| `job.rs` | Cola de trabajos (promesas) |
| `builtins/` | Un archivo o carpeta por familia (`object.rs`, `array.rs`, `string.rs`, `regexp/`, `temporal/`, `intl/`, …) |
| `regexp/` | Motor propio: parser de patrones, compilación, matcher con backtracking sobre pila explícita |
| `unicode/` | Tablas generadas por `tools/gen_unicode.py`, no se editan a mano |
| `agent.rs` | Memoria compartida y espera de Atomics entre hilos |

### 4.3 Tipos centrales (nombres fijos)

- `Runtime`: un agente de ECMAScript. Posee el heap, los realms, la pila de la VM, la cola de trabajos, el mapa de módulos y un `Box<dyn HostHooks>`. Toda operación recibe `rt: &mut Runtime`. Un `Runtime` vive en un solo hilo; no hay estado global mutable fuera de él.
- `Value`: `Undefined`, `Null`, `Boolean(bool)`, `Number(f64)`, `String(JsString)`, `Symbol(SymbolRef)`, `BigInt(BigIntRef)`, `Object(ObjectRef)`. Los huecos de TDZ y de arreglos no son `Value`: se representan aparte.
- `ObjectRef(u32)` y `SymbolRef(u32)`: índices de celdas del heap. `JsString`: UTF-16 inmutable con `Rc`; `BigIntRef`: `Rc` a un BigInt inmutable. Ni cadenas ni BigInt tienen ciclos, así que no los recorre el GC.
- `PropertyKey`: `Index(u32)` para índices de arreglo canónicos, `String(JsString)`, `Symbol(SymbolRef)`. Las propiedades propias se guardan en orden de inserción y se enumeran según OrdinaryOwnPropertyKeys.
- Celda de objeto: prototipo, extensibilidad, propiedades y `ObjectKind` (enum con un caso por cada conjunto de ranuras internas: `Ordinary`, `Array`, `Function`, `NativeFunction`, `BoundFunction`, `Error`, `Proxy`, `ArrayBuffer`, `TypedArray`, `Promise`, `Generator`, …). Cada fase agrega casos.
- Arreglos: almacenamiento denso con huecos y paso a almacenamiento disperso cuando la longitud es grande frente a los elementos; `length` hasta 2^32−1 sin reservar memoria.
- `JsResult<T> = Result<T, Throw>`; `Throw` lleva el valor lanzado. Los errores se crean en el realm actual con helpers del tipo `rt.throw_type_error(msg)`.
- Funciones nativas: `fn(rt: &mut Runtime, this: Value, args: &[Value], new_target: Option<ObjectRef>) -> JsResult<Value>`, más ranuras de valores capturados para funciones como los resolvedores de promesas.
- `HostHooks`: carga de módulos (ruta del referente, especificador, atributos → ruta canónica y texto), `print`, reloj, zona horaria local y la parte de agentes que necesita la CLI.

### 4.4 Invariantes

- GC de marcado y barrido. Solo corre en puntos seguros del bucle del intérprete cuando no hay ninguna función nativa en la pila de llamadas; así ningún valor guardado en variables locales de Rust queda sin raíz. `$262.gc()` pide una recolección completa, que ocurre en el siguiente punto seguro. Raíces: pila y marcos de la VM, realms, cola de trabajos, mapa de módulos, generadores suspendidos y valores que retenga el host.
- Las llamadas JS→JS no usan recursión de Rust. La reentrada nativo→JS sí, con contador: al pasar el límite se lanza RangeError. La CLI corre el motor en un hilo con pila de 256 MiB. Ninguna recursión infinita en JS puede tumbar el proceso.
- Llamadas de cola propias (ECMA-262 §15.10) en código estricto: el marco se reutiliza.
- Números: `Number::toString` usa los dígitos más cortos que reproducen el valor (`format!("{:e}")` de la biblioteca estándar) y el formato de la especificación. `toFixed`, `toExponential` y `toPrecision` usan expansión decimal exacta propia, con los empates de la especificación (el `n` mayor), no el redondeo al par de Rust. La lectura de cadenas usa `str::parse::<f64>`, que redondea correctamente.
- Cadenas UTF-16 de principio a fin. Las tablas de Unicode salen de UCD 17.0.0.
- Fechas y Temporal leen zonas horarias del TZif del sistema (`/usr/share/zoneinfo`, `TZ`, `/etc/localtime`). Sin ellas solo hay UTC y desplazamientos fijos.
- Agentes: cada agente es un `Runtime` en su propio hilo. Solo se comparte el almacenamiento de `SharedArrayBuffer` (`Arc` de bytes atómicos) y las colas de mensajes del host.

## 5. CLI y host de test262

```
tezontle [--module] [--test262] <archivo>
tezontle --version
```

- `<archivo>` se lee como UTF-8 con cualquier extensión y se evalúa como script, o como módulo con `--module`. Los especificadores relativos se resuelven contra el directorio del archivo.
- Tras evaluar, se vacía la cola de trabajos. Las promesas rechazadas sin manejar no imprimen nada.
- Una excepción no capturada, incluido un error de sintaxis o de enlace, escribe en stderr una sola línea `Uncaught <Nombre>: <mensaje>` (para valores que no son error: `Uncaught exception: <ToString seguro>`) y sale con código 1.
- Si no hay excepción, sale con 0 y no escribe nada más que lo que imprima `print`. La CLI nunca escribe advertencias. Ningún texto propio de una ejecución correcta contiene `error`, `exception` ni `panic`.
- `--version` imprime `tezontle <versión del paquete>` y sale con 0. Argumentos inválidos: uso en stderr y código 2.
- `print` existe siempre como propiedad del objeto global escribible, configurable y no enumerable. `--test262` instala además, de forma nativa y antes de evaluar el archivo, `$262` con los mismos atributos (INTERPRETING.md). Tienen que existir antes de que corran los `includes`, porque `atomicsHelper.js` usa `$262.agent` al cargarse, y por eso `fyi/tezontle/runtime.js` queda vacío. `$262` tiene `global`, `createRealm` (crea un realm con su propio `$262` y `print` y devuelve su `$262`), `evalScript` (ParseScript + ScriptEvaluation en el realm de ese `$262`), `detachArrayBuffer`, `gc`, `IsHTMLDDA` (objeto con [[IsHTMLDDA]]; al llamarlo sin argumentos o con `""` devuelve `null`), `AbstractModuleSource` y `agent` (`start`, `broadcast`, `getReport`, `sleep`, `monotonicNow`; dentro de un agente: `receiveBroadcast`, `report`, `sleep`, `leaving`, `monotonicNow`).
- `print(x)` escribe `ToString(x)` y un salto de línea en stdout.

`fyi/tezontle/run.js`, idéntico en forma a los del sitio:

```js
import { $$ } from '../../util.js';

export default (file, module = false) => {
  const args = [ '--test262', file ];
  if (module) args.unshift('--module');

  return $$('./tezontle', args);
};
```

`fyi/tezontle/setup.js` descarga `https://github.com/CesarManzoCode/tezontle/releases/download/nightly/<asset>` a `./tezontle`, le da permiso de ejecución y devuelve `{ version }` con la salida de `./tezontle --version`. `<asset>` es `tezontle-macos-arm64` en `darwin`/`arm64` y `tezontle-linux-x64` en `linux`/`x64`.

## 6. Distribución

- `.github/workflows/release.yml` corre en cada push a las ramas `k*` y `main`. Compila `aarch64-apple-darwin` en `macos-15` y `x86_64-unknown-linux-musl` (estático) en `ubuntu-24.04`. Sube cada binario como artefacto con retención de 90 días y reemplaza el prerelease `nightly`: lo borra con su tag (`gh release delete nightly --cleanup-tag -y`) y lo crea de nuevo con `--prerelease --target <sha>`, con los assets `tezontle-macos-arm64` y `tezontle-linux-x64` (ejecutables sin comprimir). Corre con `permissions: contents: write`, `concurrency` de grupo único sin cancelación y `GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}`.
- `.github/workflows/ci.yml` solo corre `make check`.

## 7. Datos externos

| Dato | Versión | Uso |
| --- | --- | --- |
| UCD | 17.0.0 (la que declaran las pruebas generadas de test262 b0f0d09) | Identificadores, mayúsculas y minúsculas, normalización, propiedades y secuencias de emoji de RegExp. `tools/gen_unicode.py` descarga a `.cache/` y genera `engine/src/unicode/tables.rs` |
| tzdata | La del sistema (TZif) | Date y Temporal |
| CLDR | cldr-json 49.0.0 | ECMA-402 en K5; `tools/gen_cldr.py` genera tablas compactas para las configuraciones regionales que usan las pruebas de intl402 |

## 8. Reglas de código

- Rust estable 1.98.1, `cargo fmt`. Sin `unsafe` salvo en `agent.rs` para los accesos atómicos a memoria compartida, con un comentario que justifique cada bloque.
- Cada cambio de código lleva su prueba: tests de Rust junto al módulo (`#[cfg(test)]`) o scripts en `tests/js/` ejecutados por el test de integración del crate cli.
- Las pruebas de test262 no se copian al repositorio.
- Los algoritmos siguen la especificación paso a paso, con el id de sección (`// sec-…`) en cada función que implementa una operación abstracta.

## 9. Decisiones cerradas

### D1. Lenguaje de implementación y forma interna del motor
**Decisión:** Rust 1.98.1, sin crates de terceros. Workspace con `engine` (biblioteca) y `cli` (binario `tezontle`). Bytecode de pila con marcos en el heap, GC de marcado y barrido con celdas indexadas y puntos seguros solo sin nativos en la pila (sección 4).
**Razón:** Rust está instalado y lo traen las imágenes de los runners de macOS y Ubuntu. Da seguridad de memoria sin depender de un GC del lenguaje anfitrión. Los marcos en el heap hacen triviales los generadores, async y las llamadas de cola. Los índices en lugar de punteros convierten un error de raíz en un valor equivocado, no en corrupción de memoria. Sin crates se cumple «desde cero» sin tener que auditar dependencias.

### D2. Runner de test262 y revisión fijada
**Decisión:** el runner del propio test262.fyi (`runner/index.js` en el commit b178cdd9) sobre test262 b0f0d0972a66d8d35665c16edba725889faef15b, la revisión de la corrida del 5 dic 2026. QuickJS 1febd3c, el que midió el sitio, se compila en local y corre con el adaptador `qjs` del sitio.
**Razón:** solo el runner del sitio reproduce su regla de aprobación (texto `error` en la salida, doble corrida estricta, 10 s). Fijar la misma revisión que la corrida publicada permite cotejar el conteo local de QuickJS con el del sitio.

### D3. Cómo cubrir macOS arm64 sin Mac
**Decisión:** compilación nativa en el runner `macos-15` (arm64, M1) de GitHub Actions, gratis e ilimitado en repositorios públicos, publicada en el prerelease `nightly` (sección 6). Las mediciones de conformidad se hacen en Linux x64.
**Razón:** el sitio corre hoy en macOS arm64 y Linux x64 está en su v3. El motor no tiene código dependiente de la plataforma salvo la lectura de TZif y los hilos de agentes, ambos de la biblioteca estándar.

### D4. Cómo confirmar el formato de binario y CLI que espera test262.fyi
**Decisión:** confirmado leyendo `engines/`, `runner/` y `controller/` del repositorio del sitio con la API de GitHub (el bloqueo era solo de robots en la web). tezontle entrega `fyi/tezontle/{setup,run,runtime}.js` con la misma forma que los de Boa, Nova y Porffor, y ejecutables sin comprimir en el release `nightly`.
**Razón:** es exactamente lo que el sitio ejecuta para los motores que hoy lista. Un asset de release fijo no caduca, a diferencia de los artefactos que sacaron a Nova del sitio.

### D5. Si el porcentaje del sitio incluye intl402 y staging, y si eso cambia el alcance
**Decisión:** sí los incluye: el total son los 53,828 archivos de `test/`, con 3,409 de intl402, 1,487 de staging y 117 de harness. Los criterios de tasa, QuickJS y ediciones de la idea se miden sobre el alcance `language/` + `built-ins/` + `annexB/` en K4. K5 implementa ECMA-402 y K6 corrige intl402 y staging y compara sobre el total.
**Razón:** sin intl402 el techo en el sitio es 93.7%, por debajo de QuickJS, que ahora aprueba 3,399 de intl402. Quedar por encima de QuickJS y JSC en el sitio exige ambas carpetas, pero la idea pone intl402 después de lo demás, así que va al final.

### D6. Orden de las fases hasta 99% y momento de pedir el alta
**Decisión:** K1 núcleo → K2 built-ins → K3 conformidad → K4 paridad (99% en alcance) → K5 ECMA-402 → K6 paridad total (intl402 y staging). El alta se pide al cerrar K4, cuando se cumplen los criterios de tasa, QuickJS, ediciones, memoria, binarios y repo activo. La pide César con un issue «engine request» en test262-fyi/data, y K5 y K6 siguen mientras tanto. El listado no es criterio de ninguna fase.
**Razón:** las peticiones abiertas tardan (Jint, engine262, Escargot siguen abiertas), así que conviene pedir en cuanto se pueda defender el resultado, y el sitio vuelve a medir cada día, así que K5 y K6 se reflejarán después sin otro trámite. El listado depende del criterio de un tercero; ponerlo como criterio bloquearía una fase por algo que el proyecto no controla. Ningún contacto con el sitio sin orden de César.

### D7. Licencia
**Decisión:** MIT, titular César Alberto Manzo Olivares.
**Razón:** la idea pide una licencia compatible con MIT y repositorio público. Los runners gratuitos de macOS exigen repositorio público.

### D8. Límite de memoria
**Decisión:** se reproduce el vigilante del sitio (1 GiB de RSS, cada 500 ms) en la medición local, y el criterio de la idea (ninguna corrida > 2 GB) se mide aparte con el máximo de RSS de cada proceso (`/usr/bin/time`).
**Razón:** el comentario del sitio dice 2G pero el valor del código es 1 GiB. Las pruebas que el sitio mataría tienen que contar como fallos en local, y el criterio de la idea se conserva tal como está escrito.

### D9. Repo activo con `main` intocable
**Decisión:** el criterio se mide sobre la rama por defecto del repositorio en GitHub, sea cual sea.
**Razón:** el flujo de desarrollo nunca toca `main` (cada fase vive en su rama). Lo que ve el mantenedor del sitio es la rama por defecto, y cuál es esa rama lo decide César.

### D10. Comparación con JavaScriptCore
**Decisión:** contra el conteo publicado por el sitio en b0f0d09 (53,176), no contra una compilación local.
**Razón:** compilar JSC en local excede la máquina y el costo cero sin aportar a la pregunta; el número publicado es el que hay que superar.

### D11. Propuestas de etapa 3 dentro del alcance
**Decisión:** se implementan en K2 todas las features de propuesta que tienen pruebas bajo `language/`, `built-ins/` y `annexB/` (decorators, ShadowRealm, source-phase-imports, import-defer, explicit-resource-management, immutable-arraybuffer, iterator helpers nuevos, entre otras, según `features.txt` fijado).
**Razón:** cuentan en el total. QuickJS falla ShadowRealm (64 de 64) y la mayoría de `language/import`: son el margen para superarlo.

### D12. Publicación continua
**Decisión:** prerelease `nightly` recreado en cada push a `k*` o `main`; versión del paquete 0.x hasta K4 y 1.0.0 al cerrar K4.
**Razón:** el sitio descarga siempre el último binario, como hace con Boa. Borrar y recrear evita forzar el movimiento del tag.

### D13. Binario de Linux estático
**Decisión:** `x86_64-unknown-linux-musl`.
**Razón:** el sitio no documenta la distribución de su máquina Linux. Un binario estático no depende de su glibc.

### D14. Subcarpetas del vault
**Decisión:** ninguna.
**Razón:** un contrato y una investigación bastan. Los ADR solo entran si una decisión cambia un resultado.

### D15. Fases de corrección separadas de las de implementación
**Decisión:** K3, K4 y K6 solo corrigen fallos medidos; K2 y K5 implementan. Cada fase de corrección parte de la medición completa (fallos con su salida, brecha con QuickJS, ediciones) tomada al cerrar la fase anterior.
**Razón:** la suite completa se mide al cerrar cada fase, no dentro de ella. Corregir intl402 con una medición anterior a Intl, o el 99% con una sola ronda de fallos, sería trabajar a ciegas; tres rondas de medición entre K2 y K4 y una después de K5 son el mínimo que da información nueva a cada fase.

## 10. Contradicciones resueltas

- La idea pide «último commit en `main` con menos de 90 días» y el método prohíbe tocar `main` → D9.
- La meta de quedar por encima de QuickJS y JSC en el sitio choca con dejar intl402 para después → D5 y D6.
- La idea fija 2 GB de RSS y el sitio mata a 1 GiB → D8.
- La investigación da QuickJS 98.7% sobre 63,394 pruebas: esa cifra suma los conteos por edición, que cuentan una prueba por cada feature. El total real son 53,828 archivos, con QuickJS en 98.88% y JSC en 98.79%.
- El CI mínimo solo corre tests y la idea exige binarios generados en CI → los binarios van en un workflow aparte (`release.yml`), que es parte del producto.
