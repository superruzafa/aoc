#!/bin/env elixir

defmodule Aoc2024.Day01.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> parse_lines()
  end

  defp parse_lines(lines) do
    Enum.map(lines, &parse_line/1)
  end

  defp parse_line(line) do
    [id1, id2] =
      line
      |> String.split(~r/\s+/)
      |> Enum.map(&parse_integer/1)

    {id1, id2}
  end

  defp parse_integer(value) do
    {int, _} = Integer.parse(value)
    int
  end
end

defmodule Aoc2024.Day01.Part1 do
  import Aoc2024.Day01.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.unzip()
    |> then(fn {ids1, ids2} -> Enum.map([ids1, ids2], &Enum.sort/1) end)
    |> Enum.zip()
    |> Enum.sum_by(fn {id1, id2} -> abs(id2 - id1) end)
  end
end

defmodule Aoc2024.Day01.Part2 do
  import Aoc2024.Day01.Shared

  def run(input) do
    {ids1, ids2} =
      input
      |> parse_input()
      |> Enum.unzip()

    freqs = Enum.frequencies(ids2)
    Enum.sum_by(ids1, &(&1 * Map.get(freqs, &1, 0)))
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2024.Day01.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2024.Day01.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

