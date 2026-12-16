#!/bin/env elixir

defmodule Aoc2026.Day06.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> parse_lines()
    |> Enum.reduce(%{}, fn {light1, lights}, grid ->
      Enum.reduce(lights, grid, fn light2, grid ->
        grid
        |> Map.update(light1, MapSet.new([light2]), &MapSet.put(&1, light2))
        |> Map.update(light2, MapSet.new([light1]), &MapSet.put(&1, light1))
      end)
    end)
  end

  defp parse_lines(lines) do
    Enum.map(lines, &parse_line/1)
  end

  defp parse_line(line) do
    regex = ~r/(?P<light_id>\d+)-(?P<light_ids>\S+)/
    case Regex.named_captures(regex, line) do
      %{"light_id" => light_id, "light_ids" => light_ids} ->
        {
          parse_integer!(light_id),
          light_ids
          |> String.split(",", trim: true)
          |> Enum.map(&parse_integer!/1)
        }
    end
  end

  defp parse_integer!(value) do
    {n, _} = Integer.parse(value)
    n
  end
end

defmodule Aoc2026.Day06.Part1 do
  import Aoc2026.Day06.Shared

  def run(input) do
    input
    |> parse_input()
    |> find_center()
  end

  def find_center(grid) when map_size(grid) == 1 do
    grid
    |> Map.keys()
    |> hd()
  end

  def find_center(grid) do
    border_pieces =
      Enum.flat_map(grid, fn {piece, neighbours} ->
        if MapSet.size(neighbours) in 2..3,
          do: [piece],
          else: []
      end)

    border_pieces_set = MapSet.new(border_pieces)

    grid
    |> Map.drop(border_pieces)
    |> Enum.reduce(%{}, fn {piece, neighbours}, new_grid ->
      Map.put(new_grid, piece, MapSet.difference(neighbours, border_pieces_set))
    end)
    |> find_center()
  end

end

defmodule Aoc2026.Day06.Part2 do
  import Aoc2026.Day06.Shared

  # sample
  #@coord_1 {11, 20}
  #@coord_2 {10, 22}
  #@coord_3 {12, 20}
  #@target 7

  # input
  @coord_1 {47, 30}
  @coord_2 {29, 59}
  @coord_3 {56, 35}
  @target 2026

  def run(input) do
    grid = parse_input(input)

    map_size =
      grid
      |> map_size()
      |> :math.sqrt()
      |> trunc()

    map = rebuild_map(grid, map_size)

    oriented_map =
      map
      |> Stream.iterate(&rotate(&1, map_size))
      |> Stream.take(4)
      |> Stream.flat_map(&[&1, flip(&1, map_size)])
      |> Enum.find(&oriented?/1)

    {x0, y0} = @coord_1
    {x1, y1} = coords_of(oriented_map, 1)
    {xt, yt} = coords_of(oriented_map, @target)

    case {x0 + xt - x1, y0 + yt - y1} do
      {x, y} -> "#{x},#{y}"
    end
  end

  defp oriented?(map) do
    {x1, y1} = coords_of(map, 1)
    {x2, y2} = coords_of(map, 2)
    {x3, y3} = coords_of(map, 3)

    {x12, y12} = {x2 - x1, y2 - y1}
    {x13, y13} = {x3 - x1, y3 - y1}
    {x23, y23} = {x3 - x2, y3 - y2}

    {cx1, cy1} = @coord_1
    {cx2, cy2} = @coord_2
    {cx3, cy3} = @coord_3

    {x12, y12} == {cx2 - cx1, cy2 - cy1} and
      {x13, y13} == {cx3 - cx1, cy3 - cy1} and
      {x23, y23} == {cx3 - cx2, cy3 - cy2}
  end

  defp coords_of(map, value) do
    Enum.find_value(map, fn
      {xy, ^value} -> xy
      _ -> false
    end)
  end

  defp rotate(map, map_size) do
    n = div(map_size - 1, 2)
    for y <- -n..n,
      x <- -n..n,
      into: %{} do
      {{y, -x}, Map.fetch!(map, {x, y})}
    end
  end

  defp flip(map, map_size) do
    n = div(map_size - 1, 2)
    for y <- -n..n,
      x <- -n..n,
      into: %{} do
      {{-x, y}, Map.fetch!(map, {x, y})}
    end
  end

  defp rebuild_map(grid, map_size) do
    center = Aoc2026.Day06.Part1.find_center(grid)
    map = %{{0, 0} => center}
    visited = MapSet.new([center])

    layers = div(map_size - 1, 2) 

    {map, _visited} =
      1..layers
      |> Enum.reduce({map, visited}, fn layer, {map, visited} ->
        rebuild_layer(map, grid, layer, visited)
      end)

    map
  end

  defp rebuild_layer(map, grid, layer, visited) do
    layer
    |> gen_layer_coords()
    |> then(&(resolve(map, grid, &1, visited)))
  end

  defp gen_layer_coords(layer) when 1 <= layer do
    acc = %{xy: {0, -layer}, dxy: {+1, 0}}

    acc
    |> Stream.unfold(fn
      %{remain: 0} ->
        nil

      %{xy: {x, y}, dxy: {dx, dy}} ->
        {dx, dy} =
          if (2 * layer) == abs(x) + abs(y),
            do: {-dy, dx},
            else: {dx, dy}

        {
          {x, y},
          %{xy: {x + dx, y + dy}, dxy: {dx, dy} }
        }
    end)
    |> Enum.take(8 * layer)
  end

  defp resolve(map, _grid, [], visited), do: {map, visited}

  defp resolve(map, grid, [xy | rest], visited) do
    map
    |> common_cross_ids(grid, xy, visited)
    |> Enum.find_value(fn light_id ->
      visited = MapSet.put(visited, light_id)
      map = Map.put(map, xy, light_id)
      resolve(map, grid, rest, visited)
    end)
  end

  defp common_cross_ids(map, grid, {x, y}, visited) do
    [
      {x, y - 1},
      {x + 1, y},
      {x, y + 1},
      {x - 1, y}
    ]
    |> Enum.flat_map(fn xy ->
      case Map.fetch(map, xy) do
        {:ok, n} -> [n]
        :error -> []
      end
    end)
    |> Enum.map(fn n -> Map.fetch!(grid, n) end)
    |> Enum.reduce(&MapSet.intersection(&1, &2))
    |> MapSet.difference(visited)
    |> MapSet.to_list()
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.Day06.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.Day06.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

