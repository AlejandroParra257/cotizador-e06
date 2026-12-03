# Taller 8 · Actualización perdida

Número de control: 23100142
Equipo: E06

## Commits

- Prueba que falla: https://github.com/AlejandroParra257/cotizador-e06/commit/e514e23
- Corrección: https://github.com/AlejandroParra257/cotizador-e06/commit/3c1f547

## Qué pasa en `incrementar/2`

La función hace tres pasos: lee el total, ejecuta el callback y escribe el total más uno.

| Paso | Proceso A | Proceso B | Total en ETS |
|---|---|---|---|
| 1 | lee `0` | | 0 |
| 2 | ejecuta callback (espera) | lee `0` | 0 |
| 3 | ejecuta callback (espera) | ejecuta callback (espera) | 0 |
| 4 | escribe `0 + 1 = 1` | | 1 |
| 5 | | escribe `0 + 1 = 1` | 1 |

Los dos procesos leyeron el mismo valor antes de que alguno escribiera, así que una de las dos actualizaciones se pierde.

## Cómo lo muestra la prueba

La prueba espera a que ambos procesos avisen que ya leyeron, y solo entonces los libera. Por eso fuerza el caso del paso 3. El resultado es `1` en lugar de `2`, y la prueba falla con `left: 1` y `right: 2`.

## Lo que descarté

No apliqué IA en este cambio.