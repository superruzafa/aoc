#!/bin/env elixir

defmodule Aoc2024.Day09.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.split("\n", trim: true)
    |> hd()
    |> String.split("", trim: true)
    |> Enum.map(&parse_integer!/1)
    |> Enum.chunk_every(2, 2, [0])
    |> Enum.map(&List.to_tuple/1)
  end

  defp parse_integer!(value) do
    {n, _} = Integer.parse(value)
    n
  end
end

defmodule Aoc2024.Day09.Part1 do
  import Aoc2024.Day09.Shared

  def run(input) do
    input
    |> parse_input()
    |> expand()
    |> compact()
    |> checksum()
  end

  defp checksum(disk_map) do 
    Enum.sum_by(disk_map, fn
      {_pos, "."} -> 0
      {pos, id} -> pos * id
    end)
  end

  defp expand(disk_map) do
    disk_map
    |> Enum.with_index()
    |> Enum.reduce([], fn {{file, space}, id}, acc ->
      acc ++ List.duplicate(id, file) ++ List.duplicate(".", space)
    end)
    |> Enum.with_index()
    |> Map.new(fn {id, pos} -> {pos, id} end)
  end

  defp compact(disk_map, i_space \\ 0, i_id \\ nil) do
    i_id = if is_nil(i_id), do: map_size(disk_map) - 1, else: i_id
    i_id = find_last_id(disk_map, i_id)
    i_space = find_first_space(disk_map, i_space)

    if i_id <= i_space do
      disk_map
    else
      disk_map
      |> swap(i_space, i_id)
      |> compact(i_space, i_id)
    end
  end

  defp swap(disk_map, a, b) do
    v1 = Map.fetch!(disk_map, a)
    v2 = Map.fetch!(disk_map, b)

    disk_map
    |> Map.replace!(a, v2)
    |> Map.replace!(b, v1)
  end

  defp find_last_id(map, i) do
    if Map.get(map, i) != ".",
      do: i,
      else: find_last_id(map, i - 1)
  end

  defp find_first_space(map, i) do
    if Map.get(map, i) == ".",
      do: i,
      else: find_first_space(map, i + 1)
  end

end

defmodule Aoc2024.Day09.Part2 do
  import Aoc2024.Day09.Shared

  def run(_input) do
    :todo
  end
end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2024.Day09.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2024.Day09.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

