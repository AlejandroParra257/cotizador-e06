defmodule Cotizador.Lote do
  def resumen([], reglas), do: Cotizador.resumen([], reglas)

  def resumen(lote, reglas) do
    lote
    |> Enum.with_index()
    |> Task.async_stream(
      fn {embarque, idx} ->
        {idx, embarque, Cotizador.cotizar(embarque, reglas)}
      end,
      ordered: false
    )
    |> Enum.reduce(
      {0, [], 0, %{comercio_mundial: 0, colombia: 0}, []},
      fn {:ok, {idx, embarque, resultado}}, {n, rechazados, total, por_puente, acc} ->
        case resultado do
          {:ok, cotizacion} ->
            nuevo_total = total + cotizacion.total
            nuevo_por_puente = Map.update!(por_puente, embarque.puente, &(&1 + cotizacion.total))
            {n + 1, rechazados, nuevo_total, nuevo_por_puente, acc}

          {:error, motivo} ->
            {n, [{idx, embarque.id, motivo} | rechazados], total, por_puente, acc}
        end
      end
    )
    |> then(fn {n, rechazados, total, por_puente, _} ->
      rechazados_ordenados =
        rechazados
        |> Enum.sort_by(fn {idx, _, _} -> idx end)
        |> Enum.map(fn {_, id, motivo} -> {id, motivo} end)

      %{
        cotizados: n,
        rechazados: rechazados_ordenados,
        total: total,
        por_puente: por_puente
      }
    end)
  end
end
