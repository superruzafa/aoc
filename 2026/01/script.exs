#!/bin/env elixir

defmodule Aoc2026.Day01.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> parse_lines()
  end

  defp parse_lines(lines) do
    Enum.map(lines, &parse_integer!/1)
  end

  defp parse_integer!(value) do
    {n, _} = Integer.parse(value)
    n
  end
end

defmodule Aoc2026.Day01.Part1 do
  import Aoc2026.Day01.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_id, count} -> count end, :desc)
    |> Enum.take(3)
    |> Enum.product_by(fn {id, _count} -> id end)
  end
end

defmodule Aoc2026.Day01.Part2 do
  import Aoc2026.Day01.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_id, count} -> count end, :asc)
    |> Enum.take(3)
    |> Enum.product_by(fn {id, _count} -> id end)
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.Day01.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.Day01.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

