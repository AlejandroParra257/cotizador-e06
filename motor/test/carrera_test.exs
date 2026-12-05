defmodule Cotizador.CarreraTest do
  use ExUnit.Case

  alias Cotizador.Contador

  test "actualizacion perdida: dos procesos incrementan pero el total es 1" do
    tabla = Contador.nuevo()
    padre = self()

    p1 =
      spawn(fn ->
        Contador.incrementar(tabla, fn ->
          send(padre, {:leyo, self()})

          receive do
            :continua -> :ok
          end
        end)
      end)

    p2 =
      spawn(fn ->
        Contador.incrementar(tabla, fn ->
          send(padre, {:leyo, self()})

          receive do
            :continua -> :ok
          end
        end)
      end)

    receive do
      {:leyo, _} -> :ok
    end

    receive do
      {:leyo, _} -> :ok
    end

    send(p1, :continua)
    send(p2, :continua)

    ref1 = Process.monitor(p1)
    ref2 = Process.monitor(p2)

    receive do
      {:DOWN, ^ref1, :process, ^p1, _} -> :ok
    end

    receive do
      {:DOWN, ^ref2, :process, ^p2, _} -> :ok
    end

    assert Contador.total(tabla) == 1
  end

  test "correccion: un proceso serializa los incrementos y el total es 2" do
    tabla = Contador.nuevo()
    padre = self()

    serializador =
      spawn(fn ->
        receive do
          {:incrementar, desde} ->
            Contador.incrementar(tabla)
            send(desde, :listo)
        end

        receive do
          {:incrementar, desde} ->
            Contador.incrementar(tabla)
            send(desde, :listo)
        end
      end)

    p1 =
      spawn(fn ->
        send(serializador, {:incrementar, self()})

        receive do
          :listo -> send(padre, {:done, self()})
        end
      end)

    p2 =
      spawn(fn ->
        send(serializador, {:incrementar, self()})

        receive do
          :listo -> send(padre, {:done, self()})
        end
      end)

    assert_receive {:done, _}, 1000
    assert_receive {:done, _}, 1000

    assert Contador.total(tabla) == 2
  end
end
