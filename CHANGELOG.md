# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-20

### Added

- Local pinning commands: `add/2`, `ls/1`, `rm/2`, `update/3`, and `verify/1`,
  with bang variants and options matching the Kubo RPC API.
- Remote pinning commands: `ExIpfsPin.Remote.add/3`, `ls/2`, and `rm/2`.
- Remote pinning service management: `ExIpfsPin.Service.add/3`, `ls/1`, and `rm/1`.
- Query parameter helper supporting repeated parameters and URL encoding.
- Unit and Kubo integration tests with 100% line coverage.

### Changed

- Return conventions and error handling follow the `ExIpfs` modules: bang
  functions return the raw response or an error tuple, while non-bang functions
  return `{:ok, result}` or an error tuple.
- Package metadata uses the SPDX license identifier `GPL-3.0-only`.
