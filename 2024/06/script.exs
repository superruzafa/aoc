#!/bin/env elixir

defmodule Aoc2026.DayX.Shared do
  def parse_input(input) do
    {map, xy0, dir} =
      input
      |> File.read!()
      |> String.split("\n", trim: true)
      |> parse_lines()

    {xm, ym} =
      Enum.reduce(map, {0, 0}, fn
        {x, y}, {xm, ym} -> {max(x, xm), max(y, ym)}
      end)


    {map, xy0, dir, {xm + 1, ym + 1}}
  end

  defp parse_lines(lines) do
    lines
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} -> parse_line(line, y) end)
    |> Enum.reduce({MapSet.new(), nil, nil}, fn
      {xy, :column}, {map, xy0, dir} -> {MapSet.put(map, xy), xy0, dir}
      {xy, dir}, {map, _, _} -> {map, xy, dir}
    end)
  end

  defp parse_line(line, y) do
    line
    |> String.graphemes()
    |> Enum.with_index()
    |> Enum.flat_map(fn
      {"#", x} -> [{{x, y}, :column}]
      {"^", x} -> [{{x, y}, :up}]
      {"v", x} -> [{{x, y}, :down}]
      {">", x} -> [{{x, y}, :right}]
      {"<", x} -> [{{x, y}, :left}]
      _ -> []
    end)
  end

  def outside_map?({x, y}, _size) when x < 0 or y < 0, do: true
  def outside_map?({x, y}, {width, height}) when width <= x or height <= y, do: true
  def outside_map?(_xy, _size), do: false

  def on_wall?({x, y}, :up, map), do: MapSet.member?(map, {x, y - 1})
  def on_wall?({x, y}, :right, map), do: MapSet.member?(map, {x + 1, y})
  def on_wall?({x, y}, :down, map), do: MapSet.member?(map, {x, y + 1})
  def on_wall?({x, y}, :left, map), do: MapSet.member?(map, {x - 1, y})
  def on_wall?(_xy, _dir, _map), do: false

  def turn90(:up), do: :right
  def turn90(:right), do: :down
  def turn90(:down), do: :left
  def turn90(:left), do: :up

  def step({x, y}, :up), do: {x, y - 1}
  def step({x, y}, :right), do: {x + 1, y}
  def step({x, y}, :down), do: {x, y + 1}
  def step({x, y}, :left), do: {x - 1, y}

  def draw(map, visited, {width, height}) do
    for y <- 0..height-1 do
      for x <- 0..width-1 do
        IO.write(
          cond do
            MapSet.member?(visited, {x, y}) -> "X"
            MapSet.member?(map, {x, y}) -> "#"
            true -> "."
          end
        )
      end
      IO.puts("")
    end
  end

end

defmodule Aoc2026.DayX.Part1 do
  import Aoc2026.DayX.Shared

  def run(input) do
    {map, xy0, dir, size} = parse_input(input)

    move(map, xy0, dir, size, MapSet.new())
    |> MapSet.size()
  end

  defp move(map, xy, dir, size, visited) do
    cond do
      outside_map?(xy, size) -> visited
      on_wall?(xy, dir, map) -> move(map, xy, turn90(dir), size, visited)
      true -> move(
        map,
        step(xy, dir),
        dir,
        size,
        MapSet.put(visited, xy)
      )
    end
  end

end

defmodule Aoc2026.DayX.Part2 do
  import Aoc2026.DayX.Shared

  def run(input) do
    {map, xy0, dir, size} = parse_input(input)

    map
    |> variations(xy0, size)
    |> Task.async_stream(fn map -> loop?(map, xy0, dir, size, MapSet.new()) end)
    |> Enum.count(fn {:ok, loop} -> loop end)
  end

  defp variations(map, xy0, {width, height}) do
    0..height - 1
    |> Stream.flat_map(fn y ->
      0..width - 1
      |> Stream.flat_map(fn x ->
        cond do
          {x, y} == xy0 -> []
          MapSet.member?(map, {x, y}) -> []
          true -> [MapSet.put(map, {x, y})]
        end
      end)
    end)
  end

  defp loop?(map, xy, dir, size, visited) do
    cond do
      MapSet.member?(visited, {xy, dir}) -> true
      outside_map?(xy, size) -> false
      on_wall?(xy, dir, map) -> 
        loop?(
          map,
          xy,
          turn90(dir),
          size,
          MapSet.put(visited, {xy, dir})
        )
      true -> loop?(
        map,
        step(xy, dir),
        dir,
        size,
        MapSet.put(visited, {xy, dir})
      )
    end
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.DayX.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.DayX.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

