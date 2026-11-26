#!/bin/env elixir

defmodule Aoc2024.Day02.Shared do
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
    line
    |> String.split(~r/\s+/, trim: true)
    |> Enum.map(&parse_integer/1)
  end

  defp parse_integer(value) do
    {n, _} = Integer.parse(value)
    n
  end
end

defmodule Aoc2024.Day02.Part1 do
  import Aoc2024.Day02.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.count(&safe?/1)
  end

  defguardp increasing?(l1, l2) when l1 < l2
  defguardp decreasing?(l1, l2) when l1 > l2
  defguardp adjacent?(l1, l2) when abs(l1 - l2) in 1..3

  def safe?(report, order \\ nil)

  def safe?([], _order), do: true
  def safe?([_l], _order), do: true

  def safe?([l1, l2 | rest], nil) when adjacent?(l1, l2) do
    order =
      cond do
        l1 == l2 -> nil
        l1 < l2 -> :increasing
        l1 > l2 -> :decreasing
      end

    safe?([l2 | rest], order)
  end

  def safe?([l1, l2 | rest], :increasing = order)
    when increasing?(l1, l2) and adjacent?(l1, l2),
    do: safe?([l2 | rest], order)

  def safe?([l1, l2 | rest], :decreasing = order)
    when decreasing?(l1, l2) and adjacent?(l1, l2),
    do: safe?([l2 | rest], order)

  def safe?(_, _order), do: false
end

defmodule Aoc2024.Day02.Part2 do
  import Aoc2024.Day02.Shared

  def run(input) do
    input
    |> parse_input()
    |> Enum.count(fn report ->
      variations = report_variations([], report, 1)
      Enum.any?(variations, &Aoc2024.Day02.Part1.safe?(&1, nil))
    end)
  end

  defp report_variations(prefix, [], _),
    do: [prefix]

  defp report_variations(prefix, suffix, 0),
    do: [prefix ++ suffix]

  defp report_variations(prefix, [l | rest], n),
    do: report_variations(prefix ++ [l], rest, n) ++ report_variations(prefix, rest, n - 1)
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2024.Day02.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2024.Day02.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

