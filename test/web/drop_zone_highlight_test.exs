defmodule PhoenixKitCatalogue.Web.DropZoneHighlightTest do
  @moduledoc """
  LiveView adds `phx-drop-target-active` to a `phx-drop-target` element while
  files are dragged over it. Every drop zone in `lib/` must style that state
  the way core's own zones do, or the drag gives no visual feedback.
  """
  use ExUnit.Case, async: true

  # Documentation, HEEx comments and Elixir comment lines are prose, not markup.
  @doc_heredoc ~r/@(?:moduledoc|doc|typedoc)\s+(?:~[sS])?"""\n.*?\n\s*"""/s

  @border "[&.phx-drop-target-active]:border-primary"
  @bg "[&.phx-drop-target-active]:bg-primary/10"

  test "every phx-drop-target element styles the active drag state" do
    zones =
      for file <- Path.wildcard("lib/**/*.{ex,heex}"),
          src = file |> File.read!() |> markup_source(),
          [{idx, _}] <- Regex.scan(~r/phx-drop-target=/, src, return: :index),
          do: {file, tag_around(src, idx)}

    assert zones != [], "expected at least one phx-drop-target in lib/"

    for {file, tag} <- zones do
      assert tag =~ @border, "#{file}: drop zone lacks #{@border}\n#{tag}"
      assert tag =~ @bg, "#{file}: drop zone lacks #{@bg}\n#{tag}"
    end
  end

  defp markup_source(source) do
    source
    |> then(&Regex.replace(@doc_heredoc, &1, ""))
    |> then(&Regex.replace(~r/<%!--.*?--%>/s, &1, ""))
    |> then(&Regex.replace(~r/^[ \t]*#[^\n]*$/m, &1, ""))
  end

  # The opening tag containing the attribute at `idx`: from the last `<`
  # before it to the first `>` after it (neither occurs inside the attributes).
  defp tag_around(src, idx) do
    before = binary_part(src, 0, idx)
    {start, _} = :binary.matches(before, "<") |> List.last()
    rest = binary_part(src, idx, byte_size(src) - idx)
    {stop, _} = :binary.match(rest, ">")
    binary_part(src, start, idx - start + stop + 1)
  end
end
