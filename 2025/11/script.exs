#!/bin/env elixir

defmodule Aoc2025.Day11.Cache do
  def start_link do
    Agent.start_link(fn -> %{} end, name: __MODULE__)
  end

  def get_lazy(key, fun) do
    value = Agent.get(__MODULE__, &Map.get(&1, key))

    if is_nil(value) do
      value = fun.()
      Agent.update(__MODULE__, &Map.put(&1, key, value))
      value
    else
      value
    end
  end

  def reset do
    Agent.update(__MODULE__, fn _ -> %{} end)
  end
end

defmodule Aoc2025.Day11.Shared do
  alias Aoc2025.Day11.Cache

  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_line/1)
    |> Map.new()
  end

  defp parse_line(line) do
    [label_in, labels_out] = String.split(line, ":")

    labels_out =
      labels_out
      |> String.split(" ", trim: true)
      |> MapSet.new()

    {label_in, labels_out}
  end

  def count_paths(_map, same, same), do: 1

  def count_paths(map, from, to) do
    Cache.get_lazy(from, fn ->
      case Map.fetch(map, from) do
        {:ok, nexts} ->
          map = Map.delete(map, from)

          Enum.sum_by(nexts, fn next ->
            count_paths(map, next, to)
          end)

        :error ->
          0
      end
    end)
  end
end

defmodule Aoc2025.Day11.Part1 do
  import Aoc2025.Day11.Shared

  alias Aoc2025.Day11.Cache

  def run(input) do
    Cache.reset()

    input
    |> parse_input()
    |> count_paths("you", "out")
  end
end

defmodule Aoc2025.Day11.Part2 do
  import Aoc2025.Day11.Shared

  alias Aoc2025.Day11.Cache

  def run(input) do
    map =
      input
      |> parse_input()
      |> Map.put("out", MapSet.new())

    [
      [{"svr", "fft"}, {"fft", "dac"}, {"dac", "out"}],
      [{"svr", "dac"}, {"dac", "fft"}, {"fft", "out"}]
    ]
    |> Enum.sum_by(&count_subroutes_paths(map, &1))
  end

  defp count_subroutes_paths(map, subroutes) do
    Enum.product_by(subroutes, fn {from, to} ->
      Cache.reset()
      count_paths(map, from, to)
    end)
  end
end

Aoc2025.Day11.Cache.start_link()

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2025.Day11.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2025.Day11.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end
