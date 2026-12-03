#!/bin/env elixir

defmodule Aoc2026.Day03.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> parse_lines()
    |> MapSet.new()
  end

  defp parse_lines(lines) do
    lines
    |> Enum.with_index()
    |> Enum.flat_map(&parse_line/1)
  end

  defp parse_line({line, y}) do
    line
    |> String.split("", trim: true)
    |> Enum.with_index()
    |> Enum.flat_map(fn
      {"#", x} -> [{x, y}]
      _ -> []
    end)
  end
end

defmodule Aoc2026.Day03.Part1 do
  import Aoc2026.Day03.Shared

  def run(input) do
    map = input |> parse_input()

    map 
    |> MapSet.to_list() 
    |> build_pairs()
    |> Enum.count(fn {{x1, y1}, {x2, y2}} ->
      xy3 = {x1, y2}
      xy4 = {x2, y1}
      MapSet.member?(map, xy3) and MapSet.member?(map, xy4)
    end)
  end

  defp build_pairs([]), do: []

  defp build_pairs([tree | rest]) do
    build_pair(tree, rest, []) ++ build_pairs(rest)
  end

  defp build_pair(_tree, [], acc), do: acc

  defp build_pair({x1, y1} = tree1, [{x2, y2} = tree2 | rest], acc) do
    acc =
      case {x2 - x1, y2 - y1} do
        {v, v} -> [{tree1, tree2} | acc]
        _ -> acc
      end
    build_pair(tree1, rest, acc)
  end
end

defmodule Aoc2026.Day03.Part2 do
  import Aoc2026.Day03.Shared

  def run(input) do
    map = parse_input(input)

    map 
    |> MapSet.to_list() 
    |> build_pairs()
    |> count_squares(map)
  end

  defp count_squares(pairs, map) do
    Enum.count(pairs, fn {{x1, y1}, {x2, y2}} ->
      {vx, vy} = {x2 - x1, y2 - y1}
      {vx2, vy2} = {vx / 2, vy / 2}
      {cx, cy} = {x1 + vx2, y1 + vy2}
      xy3 = {cx - vy2, cy + vx2} |> fix_float()
      xy4 = {cx + vy2, cy - vx2} |> fix_float()

      MapSet.member?(map, xy3) and MapSet.member?(map, xy4)
    end)
    |> div(2)
  end

  defp fix_float({x, y} = xy) do
    nx = trunc(x)
    ny = trunc(y)
    dx = Float.round(x - nx)
    dy = Float.round(y - ny)

    if dx == 0.0 and dy == 0.0,
      do: {nx, ny},
      else: xy
  end

  defp build_pairs([]), do: []

  defp build_pairs([tree | rest]) do
    build_pair(tree, rest, []) ++ build_pairs(rest)
  end

  defp build_pair(_tree, [], acc), do: acc

  defp build_pair(tree1, [tree2 | rest], acc) do
    acc = [{tree1, tree2} | acc]
    build_pair(tree1, rest, acc)
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.Day03.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.Day03.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

