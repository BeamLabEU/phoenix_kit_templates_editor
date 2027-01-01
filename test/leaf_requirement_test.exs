defmodule PhoenixKitTemplatesEditor.LeafRequirementTest do
  use ExUnit.Case, async: true

  test "Leaf starts at 0.18.3, as in core 3.15, and admits later 0.x releases" do
    requirement = Keyword.fetch!(Mix.Project.config()[:deps], :leaf)

    for version <- ~w(0.18.3 0.18.4 0.19.0 0.99.0) do
      assert Version.match?(version, requirement), "Leaf #{version} must be supported"
    end

    for version <- ~w(0.15.0 0.17.2 0.18.2 1.0.0) do
      refute Version.match?(version, requirement),
             "Leaf #{version} is outside the supported range"
    end
  end
end
