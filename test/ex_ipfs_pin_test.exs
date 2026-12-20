defmodule ExIpfsPinTest do
  @moduledoc false
  use ExUnit.Case, async: true

  alias ExIpfsPin

  @invalid_path "invalid_path"

  setup do
    unique = System.unique_integer([:positive])

    {:ok, %ExIpfs.AddResult{hash: cid}} =
      ExIpfs.add("ex-ipfs-pin-test-#{unique}-one", pin: false)

    {:ok, %ExIpfs.AddResult{hash: cid2}} =
      ExIpfs.add("ex-ipfs-pin-test-#{unique}-two", pin: false)

    on_exit(fn ->
      ExIpfsPin.rm(cid)
      ExIpfsPin.rm(cid2)
    end)

    %{cid: cid, cid2: cid2}
  end

  describe "new_list/1" do
    test "handles a single result and a list of results" do
      result = %{"Cid" => "cid", "Ok" => true}

      assert [^result] = ExIpfsPin.new_list(result)
      assert [^result, ^result] = ExIpfsPin.new_list([result, result])
    end

    test "handles empty responses" do
      assert [] = ExIpfsPin.new_list("")
      assert [] = ExIpfsPin.new_list([])
    end

    test "passes error tuples through" do
      error = {:error, "invalid response"}
      assert ^error = ExIpfsPin.new_list(error)
    end
  end

  describe "add/2" do
    test "returns :ok on successful addition", %{cid: cid} do
      assert {:ok, %{"Pins" => pins}} = ExIpfsPin.add(cid, recursive: false)
      assert cid in pins
    end

    test "pins a list of paths", %{cid: cid, cid2: cid2} do
      assert {:ok, %{"Pins" => pins}} = ExIpfsPin.add([cid, cid2], recursive: false)
      assert cid in pins
      assert cid2 in pins
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} = ExIpfsPin.add(@invalid_path, recursive: true)
      assert error.message =~ "invalid path"
    end
  end

  describe "add!/2" do
    test "returns a response on successful addition", %{cid: cid} do
      assert %{"Pins" => pins} = ExIpfsPin.add!(cid, recursive: false)
      assert cid in pins
    end

    test "supports naming a pin", %{cid: cid} do
      assert %{"Pins" => [^cid]} =
               ExIpfsPin.add!(cid, recursive: false, name: "ex-ipfs-pin-test")

      assert %{"Keys" => %{^cid => %{"Name" => "ex-ipfs-pin-test"}}} =
               ExIpfsPin.ls!(arg: cid, names: true)
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} =
               ExIpfsPin.add!(@invalid_path, recursive: true)

      assert error.message =~ "invalid path"
    end
  end

  describe "ls/1" do
    test "returns :ok on successful listing" do
      assert {:ok, %{"Keys" => keys}} = ExIpfsPin.ls(type: "all")
      assert is_map(keys)
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} = ExIpfsPin.ls(type: "invalid")
      assert error.message =~ "invalid type"
    end
  end

  describe "ls!/1" do
    test "returns a response on successful listing" do
      assert %{"Keys" => keys} = ExIpfsPin.ls!(type: "all")
      assert is_map(keys)
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} = ExIpfsPin.ls!(type: "invalid")
      assert error.message =~ "invalid type"
    end
  end

  describe "rm/2" do
    test "returns :ok on successful removal", %{cid: cid} do
      ExIpfsPin.add!(cid, recursive: false)

      assert {:ok, %{"Pins" => pins}} = ExIpfsPin.rm(cid)
      assert cid in pins
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} = ExIpfsPin.rm(@invalid_path)
      assert error.message =~ "invalid path"
    end
  end

  describe "rm!/2" do
    test "returns a response on successful removal", %{cid: cid} do
      ExIpfsPin.add!(cid, recursive: false)

      assert %{"Pins" => pins} = ExIpfsPin.rm!(cid)
      assert cid in pins
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} = ExIpfsPin.rm!(@invalid_path)
      assert error.message =~ "invalid path"
    end
  end

  describe "update/3" do
    test "returns :ok on successful update", %{cid: cid, cid2: cid2} do
      ExIpfsPin.add!(cid, recursive: true)

      assert {:ok, %{"Pins" => pins}} = ExIpfsPin.update(cid, cid2, unpin: true)
      assert cid2 in pins
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} = ExIpfsPin.update(@invalid_path, @invalid_path)
      assert error.message =~ "invalid path"
    end
  end

  describe "update!/3" do
    test "returns a response on successful update", %{cid: cid, cid2: cid2} do
      ExIpfsPin.add!(cid, recursive: true)

      assert %{"Pins" => pins} = ExIpfsPin.update!(cid, cid2, unpin: true)
      assert cid2 in pins
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} =
               ExIpfsPin.update!(@invalid_path, @invalid_path, unpin: true)

      assert error.message =~ "invalid path"
    end
  end

  describe "verify/1" do
    test "returns :ok on successful verification" do
      assert {:ok, response} = ExIpfsPin.verify(verbose: true)
      assert is_list(response)
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} =
               ExIpfsPin.verify(verbose: true, quiet: true)

      assert error.message =~ "verbose and --quiet"
    end
  end

  describe "verify!/1" do
    test "returns a response on successful verification" do
      assert response = ExIpfsPin.verify!(verbose: true)
      assert is_list(response)
    end

    test "returns an error on failure" do
      assert {:error, %ExIpfs.ApiError{} = error} =
               ExIpfsPin.verify!(verbose: true, quiet: true)

      assert error.message =~ "verbose and --quiet"
    end
  end
end
