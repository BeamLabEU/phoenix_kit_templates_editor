defmodule PhoenixKitTemplatesEditor.CorePinConformanceTest do
  use ExUnit.Case, async: true

  @moduledoc """
  Guards the `:phoenix_kit` requirement against being re-narrowed to a single
  core MINOR, and against a local path override reaching a commit.

  The trap is the three-segment form: `~> 3.14.1` expands to
  `>= 3.14.1 and < 3.15.0`, so no later core minor satisfies it. The breakage
  lands on CONSUMERS, never here — a host depending on both this module and a
  newer core minor gets an unsolvable dependency set and `mix deps.get` fails
  outright.

  The requirement is `>= 3.14.1 and < 4.0.0`. The floor is core 3.14.1, the
  core this module is built and tested against. It requires Leaf 0.15 (as this
  module does; core does since 3.12.0), and it carries
  everything this module compiles against (`PhoenixKitWeb.CSP.stamp_styles/2`
  is there since 3.11). The ceiling is open through every
  core 3.x.
  """

  @must_admit ["3.14.1", "3.14.2", "3.15.0", "3.99.9"]
  @must_reject [
    "1.7.236",
    "2.0.0",
    "2.99.4",
    "3.0.0",
    "3.5.0",
    "3.10.0",
    "3.11.0",
    "3.11.9",
    "3.12.0",
    "3.12.9",
    "3.13.0",
    "3.13.9",
    "3.14.0",
    "4.0.0"
  ]

  test "the :phoenix_kit requirement admits every core >= 3.14.1 minor and nothing else" do
    requirement = core_requirement()

    assert match?({:ok, _parsed}, Version.parse_requirement(requirement)),
           "`:phoenix_kit` requirement #{inspect(requirement)} is not a valid requirement"

    for version <- @must_admit do
      assert Version.match?(version, requirement),
             "`:phoenix_kit` requirement #{inspect(requirement)} rejects core #{version}. " <>
               "A pin that excludes a core minor breaks `mix deps.get` for every host " <>
               "running this module alongside that core. Keep the floor patch-precise " <>
               "and the ceiling open (`>= 3.14.1 and < 4.0.0`), never a three-segment `~>`."
    end

    for version <- @must_reject do
      refute Version.match?(version, requirement),
             "`:phoenix_kit` requirement #{inspect(requirement)} admits core #{version}, " <>
               "which is outside the range this module is verified against."
    end
  end

  # `Mix.Project.config()` reports the dep as it resolved THIS run — and
  # `pk_dep/3` rewrites it to a `path:` tuple whenever PHOENIX_KIT_PATH is
  # exported. Reading the committed literal from mix.exs as a fallback keeps the
  # check meaningful under that override, and it still fails when a path dep is
  # COMMITTED, because then there is no literal left to find.
  defp core_requirement do
    resolved_requirement() || committed_requirement() ||
      flunk("""
      No version requirement found for `:phoenix_kit`.

      Neither the resolved dep nor mix.exs carries one, which means a `path:`
      dep has been committed. Restore the published requirement.
      """)
  end

  defp resolved_requirement do
    Mix.Project.config()
    |> Keyword.get(:deps, [])
    |> Enum.find_value(fn
      {:phoenix_kit, requirement} when is_binary(requirement) -> requirement
      {:phoenix_kit, requirement, _opts} when is_binary(requirement) -> requirement
      _ -> nil
    end)
  end

  defp committed_requirement do
    case Regex.run(~r/:phoenix_kit,\s*"([^"]+)"/, File.read!("mix.exs")) do
      [_full, requirement] -> requirement
      _ -> nil
    end
  end
end
