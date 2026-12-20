# ExIpfsPin

[![Pin Unit and integration tests](https://github.com/bahner/ex-ipfs-pin/actions/workflows/testsuite.yaml/badge.svg)](https://github.com/bahner/ex-ipfs-pin/actions/workflows/testsuite.yaml)
[![Coverage Status](https://coveralls.io/repos/github/bahner/ex-ipfs-pin/badge.svg?branch=main)](https://coveralls.io/github/bahner/ex-ipfs-pin?branch=main)

Elixir [IPFS][ipfs] pin module. It is part of the [ExIpfs][ex-ipfs] suite of modules.

Pinning means making sure files are not garbage collected by the Kubo daemon. It is
possible to register with remote pinning services and make sure CIDs are kept alive
in the IPFS ecosystem.

## Requirements

* A running Kubo daemon with the RPC API available (default: `http://127.0.0.1:5001/api/v0`)
* Elixir `~> 1.18` and Erlang/OTP `>= 27` (required by `ex_ipfs 0.2.x`)

## Usage

### Local pins

```elixir
iex(1)> ExIpfsPin.add("Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z")
{:ok, %{"Pins" => ["Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z"]}}
iex(2)> ExIpfsPin.ls(type: "recursive")
{:ok, %{"Keys" => %{"Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z" => %{"Type" => "recursive", "Name" => ""}}}}
iex(3)> ExIpfsPin.rm("Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z")
{:ok, %{"Pins" => ["Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z"]}}
```

The local pin commands are `ExIpfsPin.add/2`, `ExIpfsPin.ls/1`, `ExIpfsPin.rm/2`,
`ExIpfsPin.update/3` and `ExIpfsPin.verify/1`, with bang variants that return the raw
response or an error tuple.

### Remote pinning services

```elixir
iex(1)> ExIpfsPin.Service.add("my-service", "https://api.example.com/psa", "secret-key")
{:ok, ""}
iex(2)> ExIpfsPin.Service.ls()
{:ok, [%ExIpfsPin.Service{service: "my-service", api_endpoint: "https://api.example.com/psa", stat: nil}]}
iex(3)> ExIpfsPin.Remote.add("Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z", "my-service", name: "backup")
{:ok, %ExIpfsPin.Remote{cid: "Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z", name: "backup", status: "pinned"}}
iex(4)> ExIpfsPin.Remote.ls("my-service")
{:ok, [%ExIpfsPin.Remote{cid: "Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z", name: "backup", status: "pinned"}]}
iex(5)> ExIpfsPin.Remote.rm("my-service", cid: "Qmc5gCcjYypU7y28oCALwfSvxCBskLuPKWpK4qpterKC7z", force: true)
{:ok, ""}
iex(6)> ExIpfsPin.Service.rm("my-service")
{:ok, ""}
```

A Kubo daemon must be running and its RPC API available. See the
[Kubo RPC API documentation][kubo-rpc] for all options and responses.

[ex-ipfs]: https://hex.pm/packages/ex_ipfs "Core Elixir IPFS module"
[ipfs]: https://ipfs.tech/ "Interplanetary File System"
[kubo-rpc]: https://docs.ipfs.tech/reference/kubo/rpc/ "Kubo RPC API reference"
