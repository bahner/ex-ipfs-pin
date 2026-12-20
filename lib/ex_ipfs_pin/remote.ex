defmodule ExIpfsPin.Remote do
  @moduledoc """
  ExIpfsPin.Remote handles pinning objects to remote pinning services.

  Remote pinning services are registered with `ExIpfsPin.Service`.
  """

  import ExIpfs.Api, only: [post_query: 2]
  import ExIpfs.Utils, only: [okify: 1]

  alias ExIpfsPin.Query

  @enforce_keys [:cid, :name, :status]
  defstruct [:cid, :name, :status]

  @typedoc """
  Struct of reply from a remote pin operation.
  """
  @type t :: %__MODULE__{
          cid: binary(),
          name: binary(),
          status: binary()
        }

  @doc false
  @spec new(map()) :: t()
  def new(%{} = response) do
    %__MODULE__{
      cid: response["Cid"],
      name: response["Name"],
      status: response["Status"]
    }
  end

  @spec new({:error, any()}) :: {:error, any()}
  def new({:error, data}), do: {:error, data}

  @doc """
  Pin a hash to a remote service.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-remote-add

  ## Parameters
    `cid` - IPFS hash or path to pin.
    `service` - Remote service to pin to.

  ## Options
  ```
  [
    name: "<string>", # An optional name for the pin. Default is the base32-encoded CID.
    background: false # Add to the queue on the remote service and return immediately. Default: false.
  ]
  ```
  """
  @spec add!(binary(), binary(), list()) :: t() | ExIpfs.Api.error_response()
  def add!(cid, service, opts \\ []) when is_binary(cid) and is_binary(service) do
    post_query("/pin/remote/add", query: Query.build([arg: cid, service: service] ++ opts))
    |> new()
  end

  @doc """
  Same as `add!/3`, but returns `{:ok, pin}` on success.
  """
  @spec add(binary(), binary(), list()) :: {:ok, t()} | ExIpfs.Api.error_response()
  def add(cid, service, opts \\ []), do: add!(cid, service, opts) |> okify()

  @doc """
  List objects pinned to a remote pinning service.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-remote-ls

  ## Parameters
    `service` - Remote pinning service to query.

  ## Options
  ```
  [
    name: "<string>", # Return pins with names that contain the value provided.
    cid: "<cid>", # Return pins for the specified CID(s). May be repeated or given as a list.
    status: ["pinned"] # Return pins with the specified statuses: "queued", "pinning", "pinned", "failed". Default: ["pinned"].
  ]
  ```
  """
  @spec ls!(binary(), list()) :: list(t()) | ExIpfs.Api.error_response()
  def ls!(service, opts \\ []) when is_binary(service) do
    post_query("/pin/remote/ls", query: Query.build([service: service] ++ opts))
    |> new_list()
  end

  @doc """
  Same as `ls!/2`, but returns `{:ok, pins}` on success.
  """
  @spec ls(binary(), list()) :: {:ok, list(t())} | ExIpfs.Api.error_response()
  def ls(service, opts \\ []), do: ls!(service, opts) |> okify()

  @doc """
  Remove pins from a remote pinning service.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-remote-rm

  ## Parameters
    `service` - Remote pinning service to remove pins from.

  ## Options
  ```
  [
    name: "<string>", # Remove pins with names that contain the provided value.
    cid: "<cid>", # Remove pins for the specified CID(s). May be repeated or given as a list.
    status: ["pinned"], # Remove pins with the specified statuses: "queued", "pinning", "pinned", "failed". Default: ["pinned"].
    force: false # Allow removal of multiple pins matching the query without confirmation. Default: false.
  ]
  ```
  """
  @spec rm!(binary(), list()) :: any() | ExIpfs.Api.error_response()
  def rm!(service, opts \\ []) when is_binary(service) do
    post_query("/pin/remote/rm", query: Query.build([service: service] ++ opts))
  end

  @doc """
  Same as `rm!/2`, but returns `{:ok, response}` on success.
  """
  @spec rm(binary(), list()) :: {:ok, any()} | ExIpfs.Api.error_response()
  def rm(service, opts \\ []), do: rm!(service, opts) |> okify()

  @doc false
  @spec new_list(any()) :: list(t()) | {:error, any()}
  def new_list({:error, data}), do: {:error, data}
  def new_list(""), do: []
  def new_list([]), do: []
  def new_list(%{} = response), do: [new(response)]
  def new_list(list) when is_list(list), do: Enum.map(list, &new/1)
end
