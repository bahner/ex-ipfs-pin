defmodule ExIpfsPin.RemoteTest do
  @moduledoc false
  use ExUnit.Case, async: false

  alias ExIpfsPin.Remote
  alias ExIpfsPin.Service

  setup do
    unique = System.unique_integer([:positive])

    {:ok, %ExIpfs.AddResult{hash: cid}} =
      ExIpfs.add("ex-ipfs-pin-remote-test-#{unique}", pin: false)

    on_exit(fn -> ExIpfsPin.rm(cid) end)

    %{cid: cid, service: "ex-ipfs-pin-test-remote-#{unique}"}
  end

  test "new/1 builds a pin from a map" do
    response = %{"Cid" => "cid", "Name" => "name", "Status" => "pinned"}

    assert %Remote{cid: "cid", name: "name", status: "pinned"} = Remote.new(response)
  end

  test "new/1 passes error tuples through" do
    error = {:error, "invalid response"}
    assert ^error = Remote.new(error)
  end

  test "new_list/1 handles a single pin and a list of pins" do
    pin = %{"Cid" => "cid", "Name" => "name", "Status" => "pinned"}

    assert [%Remote{cid: "cid", name: "name", status: "pinned"}] = Remote.new_list(pin)
    assert [%Remote{name: "name"}, %Remote{name: "name"}] = Remote.new_list([pin, pin])
  end

  test "new_list/1 handles empty responses" do
    assert [] = Remote.new_list("")
    assert [] = Remote.new_list([])
  end

  test "new_list/1 passes error tuples through" do
    error = {:error, "invalid response"}
    assert ^error = Remote.new_list(error)
  end

  test "add/3 pins an object to a remote service", %{cid: cid, service: service} do
    bypass = Bypass.open()
    expected = pin_object(cid, "test-pin")
    register_service(bypass, service)
    stub_pin_creation(bypass, expected)

    assert {:ok, %Remote{cid: ^cid, name: "test-pin", status: "pinned"}} =
             Remote.add(cid, service, name: "test-pin")
  end

  test "add!/3 returns an error for an unknown service", %{cid: cid} do
    assert {:error, %ExIpfs.ApiError{} = error} =
             Remote.add!(cid, "ex-ipfs-pin-no-such-service")

    assert error.message =~ "service not known"
  end

  test "ls/2 lists pins from a remote service", %{cid: cid, service: service} do
    bypass = Bypass.open()
    pins = [pin_object(cid, "pin-1", "req-1"), pin_object(cid, "pin-2", "req-2")]
    register_service(bypass, service)

    Bypass.stub(bypass, "GET", "/pins", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"count" => 2, "results" => pins}))
    end)

    assert {:ok, [%Remote{name: "pin-1"}, %Remote{name: "pin-2"}]} =
             Remote.ls(service, status: ["pinned", "pinning"], cid: [cid])

    assert [%Remote{}, %Remote{}] = Remote.ls!(service)
  end

  test "ls/2 handles a single pin", %{cid: cid, service: service} do
    bypass = Bypass.open()
    pin = pin_object(cid, "pin-1", "req-1")
    register_service(bypass, service)

    Bypass.stub(bypass, "GET", "/pins", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"count" => 1, "results" => [pin]}))
    end)

    assert {:ok, [%Remote{name: "pin-1", status: "pinned"}]} = Remote.ls(service)
  end

  test "ls/2 returns an empty list when the service has no pins", %{service: service} do
    bypass = Bypass.open()
    register_service(bypass, service)

    Bypass.stub(bypass, "GET", "/pins", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"count" => 0, "results" => []}))
    end)

    assert {:ok, []} = Remote.ls(service)
  end

  test "ls/2 returns an error for an unknown service" do
    assert {:error, %ExIpfs.ApiError{} = error} =
             Remote.ls("ex-ipfs-pin-no-such-service")

    assert error.message =~ "service not known"
  end

  test "rm/2 removes a pin from a remote service", %{cid: cid, service: service} do
    bypass = Bypass.open()
    pin = pin_object(cid, "pin-1", "req-1")
    register_service(bypass, service)

    Bypass.stub(bypass, "GET", "/pins", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"count" => 1, "results" => [pin]}))
    end)

    Bypass.stub(bypass, "DELETE", "/pins/req-1", fn conn ->
      Plug.Conn.resp(conn, 202, "")
    end)

    assert {:ok, _response} = Remote.rm(service, cid: cid, force: true)
  end

  defp register_service(bypass, service) do
    assert {:ok, ""} =
             Service.add(service, "http://#{service_host()}:#{bypass.port}", "secret-key")

    on_exit(fn -> Service.rm(service) end)
  end

  defp service_host do
    System.get_env("KUBO_REMOTE_PIN_HOST", "localhost")
  end

  defp stub_pin_creation(bypass, expected) do
    Bypass.stub(bypass, "POST", "/pins", fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      request = Jason.decode!(body)
      assert request["cid"] == expected["pin"]["cid"]
      assert request["name"] == expected["pin"]["name"]

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(202, Jason.encode!(expected))
    end)

    Bypass.stub(bypass, "GET", "/pins/req-1", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(expected))
    end)
  end

  defp pin_object(cid, name, requestid \\ "req-1") do
    %{
      "requestid" => requestid,
      "status" => "pinned",
      "created" => "2026-12-20T00:00:00Z",
      "pin" => %{"cid" => cid, "name" => name},
      "delegates" => [],
      "info" => %{}
    }
  end
end
