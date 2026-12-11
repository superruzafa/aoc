#!/bin/env elixir

defmodule Aoc2026.Day04.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> parse_lines()
  end

  defp parse_lines(lines) do
    Enum.map(lines, &String.split(&1, "", trim: true))
  end

  def min_prefix_length(barcode) do
    1..length(barcode)
    |> Task.async_stream(&prefix_length?(barcode, &1))
    |> Stream.with_index(1)
    |> Enum.find_value(fn
      {{:ok, true}, length} -> length
      {{:ok, false}, _length} -> nil
    end)
  end

  defp prefix_length?(barcode, length) do
    barcode 
    |> Stream.chunk_every(length, length, List.duplicate("?", length))
    |> Stream.zip()
    |> Enum.reduce_while(true, fn colors, true ->
      unique_colors =
        colors
        |> Tuple.to_list()
        |> Enum.uniq()
        |> Enum.reject(& &1 == "?")

      case unique_colors do
        [] -> {:cont, true}
        [_color] -> {:cont, true}
        _otherwise -> {:halt, false}
      end
    end)
  end
end

defmodule Aoc2026.Day04.Part1 do
  import Aoc2026.Day04.Shared

  def run(input) do
    input
    |> parse_input()
    |> Task.async_stream(&min_prefix_length/1, timeout: :infinity)
    |> Enum.sum_by(fn {:ok, length} -> length end)
  end
end

defmodule Aoc2026.Day04.Part2 do
  import Aoc2026.Day04.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.concat()
    |> min_prefix_length()
  end

end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.Day04.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.Day04.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

