#!/bin/env elixir

defmodule Aoc2026.Day02.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.trim()
    |> String.split("", trim: true)
  end

  def travel(pattern) do
    waypoints =
      "roygbv"
      |> String.split("", trim: true)
      |> Stream.cycle()
      |> Stream.drop(1)

    Enum.reduce_while(waypoints, {0, pattern}, fn
      _, {distance, []} ->
        {:halt, distance}

      waypoint, {distance, [waypoint | rest]} ->
        {:cont, {distance + 1, rest}}

      _waypoint, {distance, pattern} ->
        {:cont, {distance + 1, pattern}}
    end)
  end

end

defmodule Aoc2026.Day02.Part1 do
  import Aoc2026.Day02.Shared

  def run(input) do
    input
    |> parse_input()
    |> travel()
  end
end

defmodule Aoc2026.Day02.Part2 do
  import Aoc2026.Day02.Shared

  def run(input) do
    input
    |> parse_input()
    |> rearrange()
    |> travel()
  end

  defp rearrange(pattern) do
    freqs = Enum.frequencies(pattern)

    "rvbgyo"
    |> String.split("", trim: true)
    |> Enum.flat_map(&List.duplicate(&1, Map.get(freqs, &1, 0)))
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.Day02.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.Day02.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

