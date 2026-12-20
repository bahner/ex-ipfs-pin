defmodule ExIpfsPin.Query do
  @moduledoc false

  @typedoc """
  A query parameter pair sent to the Kubo RPC API.
  """
  @type pair :: {atom() | binary(), term()}

  @doc false
  @spec build(list(pair())) :: list(pair())
  def build(opts) when is_list(opts) do
    Enum.flat_map(opts, fn
      {_key, nil} -> []
      {key, values} when is_list(values) -> Enum.map(values, &{key, &1})
      {key, value} -> [{key, value}]
    end)
  end
end
