defmodule Cotizador.CarreraTest do
  use ExUnit.Case, async: false

  alias Cotizador.Contador

  test "dos incrementos concurrentes no pierden actualizaciones" do
    tabla = Contador.nuevo()
    prueba = self()

    # Cada proceso avisa que ya leyó y espera permiso para escribir.
    callback = fn ->
      send(prueba, {:leyo, self()})

      receive do
        :continuar -> :ok
      after
        1_000 -> flunk("no llegó :continuar")
      end
    end

    p1 = spawn(fn -> Contador.incrementar(tabla, callback) end)
    p2 = spawn(fn -> Contador.incrementar(tabla, callback) end)

    # Espera a que los dos hayan leído antes de liberar a cualquiera.
    assert_receive {:leyo, ^p1}, 1_000
    assert_receive {:leyo, ^p2}, 1_000

    send(p1, :continuar)
    send(p2, :continuar)

    # Espera a que ambos terminen.
    ref1 = Process.monitor(p1)
    ref2 = Process.monitor(p2)
    assert_receive {:DOWN, ^ref1, :process, ^p1, _}, 1_000
    assert_receive {:DOWN, ^ref2, :process, ^p2, _}, 1_000

    assert Contador.total(tabla) == 2
  end
end