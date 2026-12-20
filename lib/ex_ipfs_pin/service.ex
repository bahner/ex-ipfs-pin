defmodule ExIpfsPin.Service do
  @moduledoc """
  ExIpfsPin.Service manages remote pinning service registrations.

  A service is registered locally in Kubo with an API endpoint and a key, and can
  then be used with `ExIpfsPin.Remote`.
  """

  import ExIpfs.Api, only: [post_query: 2]
  import ExIpfs.Utils, only: [okify: 1]

  alias ExIpfsPin.Query

  @enforce_keys [:service, :api_endpoint]
  defstruct [:service, :api_endpoint, :stat]

  @typedoc """
  A registered remote pinning service.

  `stat` is only populated when listing with `stat: true`.
  """
  @type t :: %__MODULE__{
          service: binary(),
          api_endpoint: binary(),
          stat: map() | nil
        }

  @doc false
  @spec new(map()) :: t()
  def new(%{} = response) do
    %__MODULE__{
      service: response["Service"],
      api_endpoint: response["ApiEndpoint"],
      stat: response["Stat"]
    }
  end

  @spec new({:error, any()}) :: {:error, any()}
  def new({:error, data}), do: {:error, data}

  @doc """
  Add a remote pinning service.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-remote-service-add

  ## Parameters
    `service` - Service name.
    `endpoint` - Service API endpoint.
    `key` - Service API key.
  """
  @spec add!(binary(), binary(), binary()) :: any() | ExIpfs.Api.error_response()
  def add!(service, endpoint, key)
      when is_binary(service) and is_binary(endpoint) and is_binary(key) do
    post_query(
      "/pin/remote/service/add",
      query: Query.build(arg: service, arg: endpoint, arg: key)
    )
  end

  @doc """
  Same as `add!/3`, but returns `{:ok, response}` on success.
  """
  @spec add(binary(), binary(), binary()) :: {:ok, any()} | ExIpfs.Api.error_response()
  def add(service, endpoint, key), do: add!(service, endpoint, key) |> okify()

  @doc """
  List remote pinning services.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-remote-service-ls

  ## Options
  ```
  [
    stat: false # Try to fetch and display current pin count on remote service. Default: false.
  ]
  ```
  """
  @spec ls!(list()) :: list(t()) | ExIpfs.Api.error_response()
  def ls!(opts \\ []) do
    post_query("/pin/remote/service/ls", query: Query.build(opts))
    |> new_list()
  end

  @doc """
  Same as `ls!/1`, but returns `{:ok, services}` on success.
  """
  @spec ls(list()) :: {:ok, list(t())} | ExIpfs.Api.error_response()
  def ls(opts \\ []), do: ls!(opts) |> okify()

  @doc """
  Remove a remote pinning service.

  https://docs.ipfs.tech/reference/kubo/rpc/#api-v0-pin-remote-service-rm

  ## Parameters
    `service` - Name of the remote pinning service to remove.
  """
  @spec rm!(binary()) :: any() | ExIpfs.Api.error_response()
  def rm!(service) when is_binary(service) do
    post_query("/pin/remote/service/rm", query: Query.build(arg: service))
  end

  @doc """
  Same as `rm!/1`, but returns `{:ok, response}` on success.
  """
  @spec rm(binary()) :: {:ok, any()} | ExIpfs.Api.error_response()
  def rm(service), do: rm!(service) |> okify()

  defp new_list({:error, data}), do: {:error, data}
  defp new_list(""), do: []
  defp new_list([]), do: []

  defp new_list(%{"RemoteServices" => services}) when is_list(services),
    do: Enum.map(services, &new/1)

  defp new_list(%{"RemoteServices" => nil}), do: []
  defp new_list(%{} = response) when map_size(response) == 0, do: []
end
