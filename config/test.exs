import Config

config :logger,
  level: :error

config :bypass,
  listen_ip: System.get_env("BYPASS_LISTEN_IP", "127.0.0.1")
