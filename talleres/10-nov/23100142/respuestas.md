# Taller 6 · Unificación paso a paso

Número de control: 23100142
Equipo: E06

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general` |
| 2 | No | Mismo nombre, pero 2 argumentos contra 3 (regla 3) |
| 3 | Sí | `X = a`, `R = [b, c]` |
| 4 | No | `[X, Y]` es una lista de exactamente dos elementos; `[a, b, c]` tiene tres |
| 5 | Sí | `Colombia = colombia`. `Colombia` es variable y `colombia` es constante |
| 6 | No | `X = a` en el primer argumento; en el segundo, `a` no unifica con `b` |
| 7 | Sí | `X = Y` en el primer argumento y `Y = a` en el segundo, así que `X = a` y `Y = a` |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150`; el `_` unifica con `950150` sin guardar nada |
| 9 | No | `T = 1` en el primer argumento; luego `T` (que vale 1) contra 2 falla |
| 10 | No | `[C \| R]` necesita al menos un elemento y `[]` no tiene ninguno |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta: `aplica_descuento(Peso, descuento(Umbral, _Pct, a_partir_de))`

Qué pasa en su cabeza: `Peso` liga a 8000 y `Umbral` liga a 8000. El tercer argumento
`a_partir_de` no unifica con `mas_de`, así que la cabeza falla y el cuerpo ni se ejecuta.

Segunda cláusula: `aplica_descuento(Peso, descuento(Umbral, _Pct, mas_de))`

Qué pasa en su cabeza y en su cuerpo: la cabeza unifica (`Umbral = 8000`, criterio `mas_de`).
El cuerpo evalúa `8000 > 8000`, que es falso, así que la cláusula falla.

Respuesta final de Prolog: `false.` El umbral exacto no cuenta con el criterio `mas_de`.