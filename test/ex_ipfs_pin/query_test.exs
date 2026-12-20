defmodule ExIpfsPin.QueryTest do
  @moduledoc false
  use ExUnit.Case, async: true

  alias ExIpfsPin.Query

  test "build/1 keeps scalar options" do
    assert Query.build(type: "all", quiet: true) == [type: "all", quiet: true]
  end

  test "build/1 expands list values into repeated parameters" do
    assert Query.build(arg: ["a", "b"], status: ["pinned", "pinning"]) == [
             {:arg, "a"},
             {:arg, "b"},
             {:status, "pinned"},
             {:status, "pinning"}
           ]
  end

  test "build/1 drops nil values" do
    assert Query.build(type: "all", name: nil) == [type: "all"]
  end
end
