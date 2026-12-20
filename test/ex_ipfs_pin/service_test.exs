defmodule ExIpfsPin.ServiceTest do
  @moduledoc false
  use ExUnit.Case, async: false

  alias ExIpfsPin.Service

  test "new/1 builds a service from a map" do
    response = %{
      "Service" => "my-service",
      "ApiEndpoint" => "https://api.example.com/psa",
      "Stat" => %{"Status" => "valid"}
    }

    assert %Service{
             service: "my-service",
             api_endpoint: "https://api.example.com/psa",
             stat: %{"Status" => "valid"}
           } = Service.new(response)
  end

  test "new/1 passes error tuples through" do
    error = {:error, "invalid response"}
    assert ^error = Service.new(error)
  end

  test "new_list/1 builds services from a RemoteServices response" do
    response = %{
      "RemoteServices" => [
        %{"Service" => "my-service", "ApiEndpoint" => "https://api.example.com/psa"}
      ]
    }

    assert [%Service{service: "my-service", api_endpoint: "https://api.example.com/psa"}] =
             Service.new_list(response)
  end

  test "new_list/1 handles empty responses" do
    assert [] = Service.new_list("")
    assert [] = Service.new_list([])
    assert [] = Service.new_list(%{})
    assert [] = Service.new_list(%{"RemoteServices" => nil})
  end

  test "new_list/1 passes error tuples through" do
    error = {:error, "invalid response"}
    assert ^error = Service.new_list(error)
  end

  test "add/3, ls/1 and rm/1 manage a remote pinning service" do
    service = "ex-ipfs-pin-test-service-#{System.unique_integer([:positive])}"
    endpoint = "https://example.invalid/psa"

    on_exit(fn -> Service.rm(service) end)

    assert {:ok, ""} = Service.add(service, endpoint, "secret-key")

    assert {:ok, services} = Service.ls()

    assert %Service{service: ^service, api_endpoint: ^endpoint, stat: nil} =
             Enum.find(services, &(&1.service == service))

    assert {:ok, ""} = Service.rm(service)

    assert {:ok, services} = Service.ls()
    refute Enum.any?(services, &(&1.service == service))
  end

  test "add!/3 and ls!/1 return service data" do
    service = "ex-ipfs-pin-test-service-#{System.unique_integer([:positive])}"
    endpoint = "https://example.invalid/psa"

    on_exit(fn -> Service.rm(service) end)

    assert "" = Service.add!(service, endpoint, "secret-key")
    assert %Service{service: ^service} = Enum.find(Service.ls!(), &(&1.service == service))
  end

  test "ls/1 returns an error for invalid options" do
    assert {:error, _} = Service.ls(stat: "bogus")
    assert {:error, _} = Service.ls!(stat: "bogus")
  end

  test "add/3 returns an error for a duplicate service" do
    service = "ex-ipfs-pin-test-service-#{System.unique_integer([:positive])}"
    endpoint = "https://example.invalid/psa"

    on_exit(fn -> Service.rm(service) end)

    assert {:ok, ""} = Service.add(service, endpoint, "secret-key")

    assert {:error, %ExIpfs.ApiError{} = error} =
             Service.add(service, endpoint, "secret-key")

    assert error.message =~ "already present"
  end
end
