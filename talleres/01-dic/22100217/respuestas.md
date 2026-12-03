# Taller 9 — Elegir el modelo correcto

## Escenario 1: Agregar un recargo

**Enfoque elegido: Funciones puras con datos inmutables (Elixir)**

En el cotizador, agregar un recargo nuevo significa añadir una entrada al mapa `reglas.recargo`. La función `cotizar/2` recibe las reglas como dato inmutable y calcula el resultado sin modificar nada. Para agregar el recargo solo se pasa un mapa actualizado; el resto del código no cambia.

**Justificación:** El cálculo del recargo es una transformación matemática pura: dado un embarque y unas reglas, siempre produce el mismo resultado. Las funciones puras son ideales porque son fáciles de probar y no tienen efectos secundarios.

**Limitación:** Si las reglas cambian en tiempo de ejecución (por ejemplo, tarifas que varían por hora), hay que pasar el mapa actualizado en cada llamada. No hay un lugar centralizado que todos los procesos consulten automáticamente.

**Ejemplo del repositorio:** `motor/lib/cotizador.ex` — la función `cotizar/2` recibe `reglas` como parámetro y nunca lo modifica.

---

## Escenario 2: Procesar mil embarques conservando el orden de los rechazos

**Enfoque elegido: Procesos concurrentes (Elixir)**

Para procesar mil embarques en paralelo y conservar el orden de los rechazos, se lanza un proceso por embarque y se recolectan los resultados en el mismo orden en que se enviaron, usando `Task.async/1` y `Task.await/1`.

**Justificación:** Mil cotizaciones independientes se pueden calcular en paralelo sin que una dependa de otra. Los procesos concurrentes aprovechan los núcleos del procesador y reducen el tiempo total. El orden se conserva porque `Task.await` se llama en el mismo orden en que se crearon las tareas.

**Limitación:** Si el sistema tiene pocos núcleos o los embarques son muy simples, el overhead de crear mil procesos puede ser mayor que el beneficio. También hay que manejar timeouts si algún proceso tarda demasiado.

**Ejemplo del repositorio:** El módulo `Cotizador.Contador` en `motor/lib/contador.ex` muestra cómo múltiples procesos pueden trabajar sobre un recurso compartido, y la prueba en `motor/test/carrera_test.exs` demuestra la coordinación entre procesos.
