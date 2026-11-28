#!/bin/env elixir

defmodule Aoc2026.Day08.Shared do
  def parse_input(input) do
    lines =
      input
      |> File.read!()
      |> String.split("\n", trim: true)

    frequencies = parse_lines(lines)
    size = {String.length(hd(lines)), length(lines)}

    {frequencies, size}
  end

  defp parse_lines(lines) do
    lines
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} -> parse_line(line, y) end)
    |> Enum.group_by(
      fn {frequency, _value} -> frequency end,
      fn {_frequency, value} -> value end
    )
  end

  defp parse_line(line, y) do
    line
    |> String.split("", trim: true)
    |> Enum.with_index()
    |> Enum.flat_map(fn
      {".", _x} -> []
      {frequency, x} -> [{frequency, {x, y}}]
    end)
  end

  def inside?({x, y}, _size) when x < 0 or y < 0, do: false
  def inside?({x, y}, {width, height}) when width <= x or height <= y, do: false
  def inside?(_xy, _size), do: true
end

defmodule Aoc2026.Day08.Part1 do
  import Aoc2026.Day08.Shared

  def run(input) do
    {frequencies, size} = parse_input(input)

    antinodes = frequencies |> put_frequencies_antinodes()

    antinodes
    |> Enum.uniq()
    |> Enum.count(&inside?(&1, size))
  end

  defp put_frequencies_antinodes(frequencies) do
    frequencies
    |> Enum.reduce([], fn {_frequency, xys}, antinodes ->
      put_antinodes(antinodes, xys)
    end)
  end

  defp put_antinodes(antinodes, [_xy]), do: antinodes

  defp put_antinodes(antinodes, [xy1, xy2 | rest]) do
    antinodes
    |> put_antinode(xy1, xy2)
    |> put_antinodes([xy1 | rest])
    |> put_antinodes([xy2 | rest])
  end

  defp put_antinode(antinodes, {x1, y1}, {x2, y2}) do
    {vx, vy} = {x2 - x1, y2 - y1}
    [{x2 + vx, y2 + vy}, {x1 - vx, y1 - vy} | antinodes]
  end
end

defmodule Aoc2026.Day08.Part2 do
  import Aoc2026.Day08.Shared

  def run(input) do
    {frequencies, size} = parse_input(input)

    frequencies 
    |> put_frequencies_antinodes(size)
    |> Enum.uniq()
    |> Enum.count(&inside?(&1, size))
  end

  defp put_frequencies_antinodes(frequencies, size) do
    frequencies
    |> Enum.reduce([], fn {_frequency, xys}, antinodes ->
      put_antinodes(antinodes, size, xys)
    end)
  end

  defp put_antinodes(antinodes, _size, [_xy]), do: antinodes

  defp put_antinodes(antinodes, size, [xy1, xy2 | rest]) do
    antinodes
    |> put_antinode(size, xy1, xy2)
    |> put_antinodes(size, [xy1 | rest])
    |> put_antinodes(size, [xy2 | rest])
  end

  defp put_antinode(antinodes, size, {x1, y1}, {x2, y2}) do
    {vx, vy} = {x2 - x1, y2 - y1}
    antinodes
    |> do_put_antinode({x1, y1}, {vx, vy}, size)
    |> do_put_antinode({x2, y2}, {-vx, -vy}, size)
  end

  defp do_put_antinode(antinodes, {x, y}, {vx, vy}, size) do
    if inside?({x, y}, size) do
      antinodes = [{x, y} | antinodes]
      do_put_antinode(antinodes, {x + vx, y + vy}, {vx, vy}, size)
    else
      antinodes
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

