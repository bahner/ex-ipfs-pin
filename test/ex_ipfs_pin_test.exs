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

  describe "add/2" do
    test "returns :ok on successful addition", %{cid: cid} do
      assert {:ok, %{"Pins" => pins}} = ExIpfsPin.add(cid, recursive: false)
      assert cid in pins
    end

    test "returns an error on failure" do
      assert {:error, message} = ExIpfsPin.add(@invalid_path, recursive: true)
      assert message =~ "invalid path"
    end
  end

  describe "add!/2" do
    test "returns a response on successful addition", %{cid: cid} do
      assert %{"Pins" => pins} = ExIpfsPin.add!(cid, recursive: false)
      assert cid in pins
    end

    test "raises an error on failure" do
      assert_raise RuntimeError, ~r/invalid path/, fn ->
        ExIpfsPin.add!(@invalid_path, recursive: true)
      end
    end
  end

  describe "ls/1" do
    test "returns :ok on successful listing" do
      assert {:ok, %{"Keys" => keys}} = ExIpfsPin.ls(type: "all")
      assert is_map(keys)
    end

    test "returns an error on failure" do
      assert {:error, message} = ExIpfsPin.ls(type: "invalid")
      assert message =~ "invalid type"
    end
  end

  describe "ls!/1" do
    test "returns a response on successful listing" do
      assert %{"Keys" => keys} = ExIpfsPin.ls!(type: "all")
      assert is_map(keys)
    end

    test "raises an error on failure" do
      assert_raise RuntimeError, ~r/invalid type/, fn ->
        ExIpfsPin.ls!(type: "invalid")
      end
    end
  end

  describe "rm/2" do
    test "returns :ok on successful removal", %{cid: cid} do
      ExIpfsPin.add!(cid, recursive: false)

      assert {:ok, %{"Pins" => pins}} = ExIpfsPin.rm(cid)
      assert cid in pins
    end
  end

  describe "rm!/2" do
    test "returns a response on successful removal", %{cid: cid} do
      ExIpfsPin.add!(cid, recursive: false)

      assert %{"Pins" => pins} = ExIpfsPin.rm!(cid)
      assert cid in pins
    end

    test "raises an error on failure" do
      assert_raise RuntimeError, ~r/invalid path/, fn ->
        ExIpfsPin.rm!(@invalid_path)
      end
    end
  end

  describe "update/3" do
    test "returns :ok on successful update", %{cid: cid, cid2: cid2} do
      ExIpfsPin.add!(cid, recursive: true)

      assert {:ok, %{"Pins" => pins}} = ExIpfsPin.update(cid, cid2, unpin: true)
      assert cid2 in pins
    end
  end

  describe "update!/3" do
    test "returns a response on successful update", %{cid: cid, cid2: cid2} do
      ExIpfsPin.add!(cid, recursive: true)

      assert %{"Pins" => pins} = ExIpfsPin.update!(cid, cid2, unpin: true)
      assert cid2 in pins
    end

    test "raises an error on failure" do
      assert_raise RuntimeError, ~r/invalid path/, fn ->
        ExIpfsPin.update!(@invalid_path, @invalid_path, unpin: true)
      end
    end
  end

  describe "verify/1" do
    test "returns :ok on successful verification" do
      assert {:ok, response} = ExIpfsPin.verify(verbose: true)
      assert is_list(response)
    end
  end

  describe "verify!/1" do
    test "returns a response on successful verification" do
      assert response = ExIpfsPin.verify!(verbose: true)
      assert is_list(response)
    end

    test "raises an error on failure" do
      assert_raise RuntimeError, ~r/verbose and --quiet/, fn ->
        ExIpfsPin.verify!(verbose: true, quiet: true)
      end
    end
  end
end
