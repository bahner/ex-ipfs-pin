# ex_ipfs 0.2.x requires Erlang/OTP 27 or later.
if String.to_integer(System.otp_release()) < 27 do
  Mix.raise("ex_ipfs_pin requires Erlang/OTP 27 or later, got #{System.otp_release()}")
end

defmodule ExIpfsPin.MixProject do
  @moduledoc """
  Elixir PIN for IPFS hashes.
  """
  use Mix.Project

  def project do
    [
      app: :ex_ipfs_pin,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      package: package(),
      description: description(),
      deps: deps(),
      source_url: "https://github.com/bahner/ex-ipfs-pin.git",
      test_coverage: [tool: ExCoveralls],
      preferred_cli_env: [
        coveralls: :test,
        "coveralls.detail": :test,
        "coveralls.post": :test,
        "coveralls.html": :test
      ]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ex_ipfs, "~> 0.2.2"},
      {:bypass, "~> 2.1", only: :test},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:ex_doc, "~> 0.36", only: :dev, runtime: false},
      {:excoveralls, "~> 0.18", only: :test, runtime: false}
    ]
  end

  defp description() do
    "Pin IPFS hashes to a local Kubo daemon or remote pinning services."
  end

  defp package do
    [
      files: ["lib", "mix.exs", "README*", "CHANGELOG*", "LICENSE*", "AUTHORS*"],
      maintainers: ["Lars Bahner"],
      licenses: ["GPL-3.0-only"],
      links: %{"GitHub" => "https://github.com/bahner/ex_ipfs_pin.git"}
    ]
  end
end
