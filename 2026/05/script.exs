#!/bin/env elixir

defmodule Aoc2026.Day05.Shared do
  def parse_input(input) do
    input
    |> File.read!()
    |> String.trim()
    |> parse_line()
  end

  defp parse_line(line) do
    line
    |> String.split(~r/\s+/)
    |> Enum.map(&parse_command/1)
  end

  defp parse_command(command) do
    [
      &parse_append_command/1,
      &parse_mult_command/1,
      &parse_div_command/1,
      &parse_repl_command/1,
      &parse_op_command/1,
    ]
    |> Enum.find_value(fn fun -> fun.(command) end)
  end

  defp parse_append_command(command) do
    regex = ~r/\[(?P<number>\d+)\]/
    with %{"number" => number} <- Regex.named_captures(regex, command) do
     {:append, parse_integer!(number)}
    end
  end

  defp parse_mult_command(command) do
    regex = ~r/\[\*(?P<number>\d+)\]/
    with %{"number" => number} <- Regex.named_captures(regex, command) do
     {:mult, parse_integer!(number)}
    end
  end

  defp parse_div_command(command) do
    regex = ~r/\[\/(?P<number>\d+)\]/
    with %{"number" => number} <- Regex.named_captures(regex, command) do
     {:div, parse_integer!(number)}
    end
  end

  defp parse_repl_command(command) do
    regex = ~r/\[(?P<from>\d+)->(?P<to>\d+)\]/
    with %{"from" => from, "to" => to} <- Regex.named_captures(regex, command) do
     {:repl, parse_integer!(from), parse_integer!(to)}
    end
  end

  defp parse_op_command("[oct]"), do: :oct
  defp parse_op_command("[bksp]"), do: :bksp

  defp parse_integer!(value) do
    {n, _} = Integer.parse(value)
    n
  end

  def exec({:append, value} = _command, screen) do
    screen
    |> Integer.digits()
    |> Enum.concat([value])
    |> Integer.undigits()
  end

  def exec({:mult, value}, screen), do: value * screen

  def exec({:div, value}, screen), do: div(screen, value)

  def exec({:repl, from, to}, screen) do
    screen
    |> Integer.digits()
    |> Enum.map(fn
      ^from -> to
      value -> value
    end)
    |> Integer.undigits()
  end

  def exec(:oct, screen) do
    screen
    |> Integer.to_string(8)
    |> String.to_integer()
  end

  def exec(:bksp, screen) do
    screen
    |> Integer.digits()
    |> Enum.drop(-1)
    |> Integer.undigits()
  end

end

defmodule Aoc2026.Day05.Cache do
  def start_link do
    Agent.start_link(fn -> %{} end)
  end

  def get(pid, history, next) do
    Agent.get(pid, fn cache ->
      Map.get(cache, key(history, next))
    end)
  end
  defp key(history, next), do: {history, next}
end

defmodule Aoc2026.Day05.Part1 do
  import Aoc2026.Day05.Shared

  def run(input) do
    commands = input |> parse_input()

    0..9999
    |> Enum.filter(&find?(commands, commands, 0, &1, 3))
    |> Enum.sum()
  end

  defp find?(_all_commands, _commands, target, target, _), do: true

  defp find?(_all_commands, _commands, _screen, _target, 0), do: false

  defp find?(_all_commands, [], _screen, _target, _), do: false

  defp find?(all_commands, [command | rest], screen, target, remaining) do
    find?(all_commands, all_commands, exec(command, screen), target, remaining - 1) or
    find?(all_commands, rest, screen, target, remaining)
  end
end

defmodule Aoc2026.Day05.Part2 do
  import Aoc2026.Day05.Shared

  def run(input) do
    input
    |> parse_input()
    |> do_run(MapSet.new(), [0])
    |> Enum.sum()
  end

  defp do_run(_commands, screens, [] = _queue), do: screens

  defp do_run(commands, screens, [screen | rest]) do
    new_screens =
      Enum.reduce(commands, MapSet.new(), fn command, acc ->
        new_screen = exec(command, screen)
        cond do
          9999 < new_screen -> acc
          MapSet.member?(screens, new_screen) -> acc
          true -> MapSet.put(acc, new_screen)
        end
      end)

    screens = MapSet.union(screens, new_screens)
    queue = rest ++ MapSet.to_list(new_screens)
    do_run(commands, screens, queue)
  end

end

case System.argv() do
  [input | _tail] ->
    IO.puts("Part 1: #{Aoc2026.Day05.Part1.run(input)}")
    IO.puts("Part 2: #{Aoc2026.Day05.Part2.run(input)}")

  _otherwise ->
    IO.puts("Usage: elixir #{Path.basename(__ENV__.file)} INPUT")
end

