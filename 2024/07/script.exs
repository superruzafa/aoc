#!/bin/env elixir

defmodule Aoc2024.Day07.Shared do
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
    equation =
      ~r/^\s*(?P<result>\d+):(?P<operands>.+)/
      |> Regex.named_captures(line)

    {
      equation |> Map.get("result") |> parse_integer!(),
      equation
      |> Map.get("operands")
      |> String.split(" ", trim: true)
      |> Enum.map(&parse_integer!/1)
    }
  end

  defp parse_integer!(value) do
    {n, _} = Integer.parse(value)
    n
  end
end

defmodule Aoc2024.Day07.Part1 do
  import Aoc2024.Day07.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.sum_by(fn {result, operands} ->
      if solves?(result, operands),
        do: result,
        else: 0
    end)
  end

  defp solves?(result, [value]), do: result == value

  defp solves?(result, [v1, v2 | rest]) do
    solves?(result, [v1 + v2 | rest]) ||
      solves?(result, [v1 * v2 | rest])
  end
end

defmodule Aoc2024.Day07.Part2 do
  import Aoc2024.Day07.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.sum_by(fn {result, operands} ->
      if solves?(result, operands),
        do: result,
        else: 0
    end)
  end

  defp solves?(result, [value]), do: result == value

  defp solves?(result, [v1, v2 | rest]) do
    solves?(result, [v1 + v2 | rest]) ||
      solves?(result, [v1 * v2 | rest]) ||
      solves?(result, [concat(v1, v2) | rest])
  end

  defp concat(v1, v2) do
    digits = v2 |> Integer.digits() |> length()
    v1 * :math.pow(10, digits) + v2
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2024.Day07.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2024.Day07.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

