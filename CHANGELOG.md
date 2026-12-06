# Cambios

## [Sin publicar]

### Fundación (K0)

- Contrato del motor: alcance (ECMA-262 completo, después ECMA-402 y staging), arquitectura en Rust sin dependencias, CLI con host de test262 y distribución por un release `nightly` con binarios de macOS arm64 y Linux x64.
- Medición local con el runner de test262.fyi sobre test262 `b0f0d09`; la línea base de QuickJS reproduce la corrida publicada (53,226 de 53,828).
