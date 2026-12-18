#!/bin/env elixir

defmodule Aoc2026.Day08.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> parse_lines()
  end

  defp parse_lines(lines) do
    lines
    |> Enum.reduce(%{}, fn line, map ->
      {key, value} = parse_line(line)
      Map.put(map, key, value)
    end)
  end

  defp parse_line(line) do
      [
        &parse_seed/1,
        &parse_start/1,
        &parse_length/1,
      ]
      |> Enum.find_value(& &1.(line))
  end

  defp parse_seed(line) do
    seed_regex = ~r/Seed:\s+(?P<seed>\S+)$/
    case Regex.named_captures(seed_regex, line) do
      %{"seed" => seed} -> {:seed, seed}
      _otherwise -> nil
    end
  end

  defp parse_start(line) do
    start_regex = ~r/Password start:\s+(?P<start>\S+)$/
    case Regex.named_captures(start_regex, line) do
      %{"start" => start} -> {:start, parse_integer!(start)}
      _otherwise -> nil
    end
  end

  defp parse_length(line) do
    length_regex = ~r/Password length:\s+(?P<length>\S+)$/
    case Regex.named_captures(length_regex, line) do
      %{"length" => length} -> {:length, parse_integer!(length)}
      _otherwise -> nil
    end
  end

  defp parse_integer!(value) do
    {n, _} = Integer.parse(value)
    n
  end
end

defmodule Aoc2026.Day08.Part1 do
  import Aoc2026.Day08.Shared

  def run(input) do
    input
    |> parse_input()
    |> extend("", 0)
  end

  defp extend(%{seed: seed} = data, _password, 0),
    do: extend(data, seed, 1)

  defp extend(%{start: start, length: length} = data, password, step) do
    if start + length <= String.length(password) do
      String.slice(password, start - 1, length)
    else
      substring = 
        password
        |> String.slice(step - 1, step)
        |> String.reverse()

      password = password <> substring

      extend(data, password, step + 1)
    end
  end
end

defmodule Aoc2026.Day08.Part2 do
  import Aoc2026.Day08.Shared

  def run(input) do
    data =
      input
      |> parse_input()
      |> Map.update!(:start, & &1 - 1)
      |> Map.update!(:start, & &1 + 100_000_000_000_000)

    data.start..data.start + data.length - 1
    |> Enum.map(&solve(data.seed, &1))
    |> Enum.join()
  end

   #4  0 -- 0

   #5  1 -- 2
   #6  2 -- 1

   #7  3 -- 4
   #8  4 -- 3
   #9  5 -- 2

  #10  6 -- 6
  #11  7 -- 5
  #12  8 -- 4
  #13  9 -- 3

  #14 10 -- 8
  #15 11 -- 7 
  #16 12 -- 6
  #17 13 -- 5
  #18 14 -- 4

  #19 15 -- 10
  #20 16 --  9
  #21 17 --  8
  #22 18 --  7
  #23 19 --  6
  #24 20 --  5

  def solve(seed, i) do
    length = String.length(seed)

    if i < length do
      seed
      |> String.graphemes()
      |> Enum.at(i)
    else
      ranges =
        {0..0, 0..0//-1}
        |> Stream.iterate(fn {s0..e0//1, _r1} ->
          length = e0 - s0 + 1

          s0 = e0 + 1
          e0 = s0 + length

          s1 = length * 2
          e1 = s1 - length

          {s0..e0, s1..e1//-1}
        end)

      Enum.find_value(ranges, fn {r0, r1} ->
        n = i - length
        if n in r0 do
          r0
          |> Enum.find_index(& &1 == n)
          |> then(&Enum.at(r1, &1))
          |> then(&solve(seed, &1))
        else
          false
        end
      end)
    end
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.Day08.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.Day08.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

