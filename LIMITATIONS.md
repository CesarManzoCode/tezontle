# Límites

Fuente única de lo que tezontle no demuestra. Ningún otro archivo los repite.

## Medición

- Los números locales se miden en Linux x64; el sitio corre hoy en macOS arm64 (M4). La línea base de QuickJS coincide con la corrida publicada en el total, por carpeta y por edición, pero un resultado de tezontle en local no garantiza el mismo resultado en la máquina del sitio (tiempos límite de 10 s, memoria, zona horaria).
- La revisión de test262 está fijada en `b0f0d09`. El sitio clona HEAD cada día, así que su total y sus porcentajes cambian con las pruebas nuevas.
- La regla de aprobación es la del sitio: una prueba negativa pasa con cualquier error cuyo nombre aparezca en la salida, sin comprobar la fase; una prueba normal pasa si la salida no contiene `error`, `exception` ni `panic`. Un porcentaje alto con esa regla no es una prueba de conformidad estricta.
- JavaScriptCore no se compila en local: se compara contra su conteo publicado para la misma revisión.
- El conteo por ediciones reproduce el de `meta.json`, que cuenta una prueba una vez por cada feature y deja fuera las propuestas.

## Alcance

- Quedar listado en test262.fyi depende de la decisión de su mantenedor; ningún resultado del proyecto lo asegura.
- El GC solo recolecta cuando no hay funciones nativas en la pila. Un bucle largo dentro de una llamada nativa (por ejemplo un callback de `Array.prototype.map` sobre millones de elementos) acumula memoria hasta volver.
- Las zonas horarias salen del TZif del sistema; sin `/usr/share/zoneinfo` solo hay UTC y desplazamientos fijos.
- No hay JIT ni afirmaciones de rendimiento.
