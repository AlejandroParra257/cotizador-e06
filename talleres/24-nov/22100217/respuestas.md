# Taller 8 — Actualización perdida

## ¿Qué pasa cuando dos procesos leen antes de que cualquiera escriba?

1. El proceso P1 lee el total: obtiene 0.
2. El proceso P2 lee el total: también obtiene 0 (P1 aún no escribió).
3. P1 calcula 0 + 1 = 1 y escribe 1.
4. P2 calcula 0 + 1 = 1 y escribe 1 (sobreescribe lo que escribió P1).

El resultado final es 1 en lugar de 2. Se perdió una actualización porque ambos procesos leyeron el mismo valor antes de que cualquiera escribiera.

## Commit de la prueba que falla

El primer test (`actualizacion perdida`) demuestra el problema: lanza dos procesos, espera a que ambos lean, los libera al mismo tiempo y verifica que el total es 1 (no 2).

## Corrección

Un proceso serializador recibe los incrementos uno por uno. Cada proceso le manda un mensaje y espera confirmación antes de continuar. Así nunca hay dos lecturas simultáneas del mismo valor y el total siempre llega a 2.
