defmodule ExIpfsPin do
  @moduledoc """
  ExIpfsPin is where the local pinning commands of the IPFS API reside.

  Pinning protects objects in local storage from garbage collection. To manage pins
  on remote pinning services, see `ExIpfsPin.Remote` and `ExIpfsPin.Service`.
  """

  import ExIpfs.Api, only: [post_query: 2]
  import ExIpfs.Utils, only: [okify: 1]

  alias ExIpfsPin.Query

  @type pin_response :: map()

  @doc """
  Add a hash to the pinset.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-add

  ## Parameters
    `path` - IPFS path or list of paths to pin.

  ## Options
  ```
  [
    recursive: true, # Recursively pin the object linked to by the specified object(s). Default: true.
    name: "<string>", # An optional name for created pin(s).
    progress: false, # Show progress.
    :"fast-provide-root": false, # Immediately provide root CID to DHT after pinning.
    :"fast-provide-dag": false, # Walk and provide the full DAG according to Provide.Strategy after pinning.
    :"fast-provide-wait": false # Block until the immediate provide completes.
  ]
  ```
  """
  @spec add!(Path.t() | [Path.t()], list()) :: pin_response() | ExIpfs.Api.error_response()
  def add!(path, opts \\ []) when is_binary(path) or is_list(path) do
    post_query("/pin/add", query: Query.build([arg: path] ++ opts))
  end

  @doc """
  Same as `add!/2`, but returns `{:ok, response}` on success.
  """
  @spec add(Path.t() | [Path.t()], list()) :: {:ok, pin_response()} | ExIpfs.Api.error_response()
  def add(path, opts \\ []), do: add!(path, opts) |> okify()

  @doc """
  List all the objects pinned to local storage.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-ls

  ## Options
  ```
  [
    arg: "<ipfs-path>", # Path to object(s) to be listed. May be repeated or given as a list.
    type: "all", # The type of pinned keys to list: "direct", "indirect", "recursive", or "all". Default: "all".
    quiet: false, # Output only the CIDs of pins.
    name: "<string>", # Limit returned pins to ones with names that contain the value provided.
    names: false, # Include pin names in the output.
    stream: false # Enable streaming of pins as they are discovered.
  ]
  ```
  """
  @spec ls!(list()) :: map() | ExIpfs.Api.error_response()
  def ls!(opts \\ []) do
    post_query("/pin/ls", query: Query.build(opts))
  end

  @doc """
  Same as `ls!/1`, but returns `{:ok, response}` on success.
  """
  @spec ls(list()) :: {:ok, map()} | ExIpfs.Api.error_response()
  def ls(opts \\ []), do: ls!(opts) |> okify()

  @doc """
  Remove a pin from local storage.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-rm

  ## Parameters
    `path` - IPFS path or list of paths to unpin.

  ## Options
  ```
  [
    recursive: true # Recursively unpin the object linked to by the specified object(s). Default: true.
  ]
  ```
  """
  @spec rm!(Path.t() | [Path.t()], list()) :: pin_response() | ExIpfs.Api.error_response()
  def rm!(path, opts \\ []) when is_binary(path) or is_list(path) do
    post_query("/pin/rm", query: Query.build([arg: path] ++ opts))
  end

  @doc """
  Same as `rm!/2`, but returns `{:ok, response}` on success.
  """
  @spec rm(Path.t() | [Path.t()], list()) :: {:ok, pin_response()} | ExIpfs.Api.error_response()
  def rm(path, opts \\ []), do: rm!(path, opts) |> okify()

  @doc """
  Update a recursive pin from old path to new path.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-update

  ## Parameters
    `from` - IPFS path to old object to be unpinned.
    `to` - IPFS path to new object to be pinned.

  ## Options
  ```
  [
    unpin: true, # Remove the old pin. Default: true.
    :"fast-provide-root": false, # Immediately provide new root CID to DHT after update.
    :"fast-provide-dag": false, # Walk and provide the full DAG according to Provide.Strategy after update.
    :"fast-provide-wait": false # Block until the immediate provide completes.
  ]
  ```
  """
  @spec update!(Path.t(), Path.t(), list()) :: pin_response() | ExIpfs.Api.error_response()
  def update!(from, to, opts \\ []) when is_binary(from) and is_binary(to) do
    post_query("/pin/update", query: Query.build([arg: from, arg: to] ++ opts))
  end

  @doc """
  Same as `update!/3`, but returns `{:ok, response}` on success.
  """
  @spec update(Path.t(), Path.t(), list()) :: {:ok, pin_response()} | ExIpfs.Api.error_response()
  def update(from, to, opts \\ []), do: update!(from, to, opts) |> okify()

  @doc """
  Verify that recursive pins are complete.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-verify

  ## Options
  ```
  [
    verbose: false, # Also write the hashes of non-broken pins.
    quiet: false # Write just hashes of broken pins.
  ]
  ```
  """
  @spec verify!(list()) :: list(map()) | ExIpfs.Api.error_response()
  def verify!(opts \\ []) do
    post_query("/pin/verify", query: Query.build(opts))
    |> new_list()
  end

  @doc """
  Same as `verify!/1`, but returns `{:ok, response}` on success.
  """
  @spec verify(list()) :: {:ok, list(map())} | ExIpfs.Api.error_response()
  def verify(opts \\ []), do: verify!(opts) |> okify()

  @doc false
  @spec new_list(any()) :: list(map()) | {:error, any()}
  def new_list({:error, data}), do: {:error, data}
  def new_list(""), do: []
  def new_list([]), do: []
  def new_list(%{} = response), do: [response]
  def new_list(list) when is_list(list), do: list
end
