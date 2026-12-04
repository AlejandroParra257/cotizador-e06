# Taller 9 · Elegir el modelo correcto

Número de control: 23100142
Equipo: E06

## Escenario 1: agregar un recargo

**Enfoque elegido:** funciones puras con datos inmutables.

**Ejemplo del repositorio:** `src/modelo.ts`, función `calcular`. Recibe un `Embarque` y `Reglas` y devuelve una `Cotizacion` nueva. El recargo se calcula con `r.recargo[e.tipo]`, y la tabla de reglas no se modifica.

**Justificación:** agregar un recargo es un cambio de cálculo que depende solo de los datos de entrada. Con funciones puras, el recargo se prueba aislado, el resultado depende solo de sus argumentos, y la misma entrada siempre da la misma salida.

**Limitación:** si el recargo depende de algo externo, como una tarifa que cambia en el tiempo, la función deja de ser pura y hay que pasar ese dato como argumento.

## Escenario 2: procesar mil embarques conservando el orden de los rechazos

**Enfoque elegido:** funciones puras sobre listas (secuencial), con `Enum.map` y `Enum.filter`.

**Ejemplo del repositorio:** `motor/lib/cotizador.ex`, función `resumen/2`. Hace `Enum.map` sobre el lote, y después `Enum.filter` para separar cotizados y rechazados. Como `Enum.filter` conserva el orden de la lista original, los rechazados salen en el orden de llegada.

**Justificación:** el orden de los rechazos importa, y las listas lo conservan de forma natural. Mil embarques es un volumen pequeño para un proceso secuencial.

**Limitación:** el recorrido es uno tras otro. Si el lote creciera mucho, o si cada cotización tardara mucho, habría que paralelizar, y con ello el orden de los resultados tendría que restaurarse explícitamente. Ver el ejemplo del contador en el taller 8 (`motor/lib/cotizador/contador_23100142.ex`): ahí un proceso serializa las operaciones, con el mismo cuidado de no mezclar el orden.

## Comparación

| Enfoque | Cuándo conviene | Costo principal |
|---|---|---|
| Funciones puras | Cálculo que depende solo de sus datos | Hay que pasar todo como argumento |
| Reglas declarativas | Describir relaciones que se consultan en varias direcciones | Es más difícil de depurar y de optimizar |
| Procesos concurrentes | Estado compartido o trabajo independiente que se puede paralelizar | Coordinación y orden de resultados |

## Lo que descarté

No apliqué IA en este cambio.