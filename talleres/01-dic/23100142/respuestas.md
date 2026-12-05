# Taller 9 · Elegir el modelo correcto

Número de control: 23100142
Equipo: E06

## Comparación de los tres enfoques

| Enfoque | Escenario 1 (agregar recargo) | Escenario 2 (mil embarques, orden de rechazos) |
|---|---|---|
| Funciones puras con datos inmutables | **Elegido.** El recargo es un cálculo que depende solo de sus argumentos. | **Elegido.** Recorrer el lote con funciones puras conserva el orden sin esfuerzo extra. |
| Reglas declarativas | No elegido: describir el recargo como relación no aporta nada, porque solo hay que calcular un valor, no consultarlo en varias direcciones. | No elegido: el orden de los rechazos depende del recorrido, y en Prolog no lo controlo de forma directa. Además, procesar mil casos con `findall` y backtracking es más difícil de medir. |
| Procesos concurrentes | No elegido: un recargo es una operación barata y sin estado compartido; el costo de coordinar procesos sería mayor que el beneficio. | No elegido por ahora: procesar en paralelo obliga a restaurar el orden de los resultados. Solo conviene si el cálculo por embarque fuera costoso, y hoy no lo es. |

## Escenario 1: agregar un recargo

**Enfoque elegido:** funciones puras con datos inmutables.

**Ejemplo del repositorio:** `src/modelo.ts`, función `calcular`. Recibe un `Embarque` y `Reglas` y devuelve una `Cotizacion` nueva. El recargo sale de `r.recargo[e.tipo]` y de `redondeo(base, pctRecargo) + fija`. La tabla de reglas no se modifica.

**Justificación:** el recargo depende solo de los datos del embarque y de las reglas que recibe. Con una función pura se prueba aislada, y la misma entrada siempre da la misma salida.

**Limitación:** si el recargo dependiera de algo externo, como una tarifa que cambia con el tiempo o una consulta a otro servicio, la función dejaría de ser pura y habría que pasar ese dato como argumento.

## Escenario 2: procesar mil embarques conservando el orden de los rechazos

**Enfoque elegido:** funciones puras sobre listas, de forma secuencial.

**Ejemplo del repositorio:** `motor/lib/cotizador.ex`, función `resumen/2`. Aplica `cotizar/2` a cada embarque con `Enum.map` y después separa cotizados y rechazados con `Enum.filter`. Ambas funciones conservan el orden de la lista original, así que los rechazos salen en el orden de llegada.

**Justificación:** el orden de los rechazos importa y las listas lo conservan sin código adicional. Mil embarques, cada uno con un cálculo sencillo, se procesan de forma secuencial sin problema de rendimiento.

**Limitación:** el recorrido es uno tras otro. Si el lote creciera mucho o cada cotización fuera costosa, habría que paralelizar, y en ese caso el orden de los resultados tendría que restaurarse explícitamente.

## Sobre procesos concurrentes

El cotizador no es concurrente hoy. El motor procesa el lote de forma secuencial. El único código con procesos en mi repositorio es el contador del taller 8 (`motor/lib/cotizador/contador_23100142.ex`), que ilustra un proceso que posee un estado y recibe mensajes. No lo uso como ejemplo del cotizador, porque no procesa embarques.

## Lo que descarté

No apliqué IA en este cambio.