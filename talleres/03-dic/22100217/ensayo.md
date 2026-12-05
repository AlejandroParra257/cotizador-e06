# Ensayo individual — Tercer Parcial

**Nombre:** Ramon Alejandro Parra Pascual
**Número de control:** 22100217
**Equipo:** E06

## ¿Qué aprendí en este parcial?

En este parcial trabajé con tres paradigmas de programación: lógico (Prolog), declarativo (SQL) y concurrente (Elixir).

En Prolog aprendí cómo funciona la unificación: el motor intenta hacer coincidir términos y variables automáticamente. No se programan instrucciones paso a paso, sino que se declaran hechos y reglas, y el motor busca la solución.

En SQL usé GROUP BY para agrupar embarques por puente y SUM para sumar los totales. También usé IS NOT NULL para filtrar solo los embarques que tienen cotización.

En Elixir implementé Cotizador.Lote.resumen/2 usando Task.async_stream para procesar embarques en paralelo. Aprendí que la concurrencia introduce condiciones de carrera cuando dos procesos leen y escriben el mismo valor sin sincronización. La solución es usar un proceso serializador que recibe los incrementos uno a uno.

## ¿Qué fue lo más difícil?

Lo más difícil fue entender la condición de carrera en Elixir. Dos procesos pueden leer el mismo valor antes de que alguno escriba, y entonces uno de los dos incrementos se pierde. Esto no se ve a simple vista en el código.

## Conclusión

Cada paradigma tiene su forma de pensar. Prolog declara relaciones, SQL agrupa y resume datos, y Elixir maneja procesos concurrentes. Saber cuándo usar cada uno es la habilidad más importante que desarrollé en este parcial.
