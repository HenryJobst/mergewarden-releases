<!-- badges:start -->
![Tests](https://img.shields.io/badge/Tests-3189-blue)
![Test budget](https://img.shields.io/badge/Test_budget-25_s-blue)
![Line coverage](https://img.shields.io/badge/Coverage-92_%25-green)
![AI costs](https://img.shields.io/badge/AI_costs-about_4650_USD-blueviolet)
<!-- Downloads: follow with the first release -->
<!-- badges:end -->

# MergeWarden: programs

> [Deutsch](README.md) · **English**

> **Draft.** This repository is not public yet and contains no programs yet.
> Platforms, file names and links are not settled.

MergeWarden is the deterministic guard rail for AI-assisted development workflows:
an agent plans, implements and delivers. MergeWarden verifies that the process is
followed and enforces human approvals where they cannot be delegated. The website
lives at [mergewarden.de](https://mergewarden.de).

This repository holds only what belongs to downloading and using the product: the
built programs, their checksums and the license notices. The source code of
MergeWarden lives in another, non-public repository.

## Contents of a release

Each release under [Releases](../../releases) is meant to contain:

- `mergewarden`: the command line,
- `mergewarden-mcp`: the MCP server,
- checksums of the archives,
- this `LICENSE` and the license notices of the libraries used.

How an agent installs and uses MergeWarden is described in [AGENTS.en.md](AGENTS.en.md).

<!-- docs:start -->
<!-- docs:end -->

## License

MergeWarden is licensed under the [Functional Source License 1.1, Apache 2.0 Future
License](LICENSE) (`FSL-1.1-ALv2`), Copyright 2026 Henry Jobst. The license permits
any non-commercial use as well as commercial use that does not compete with the
product; two years after a version is published, Apache 2.0 applies to that
version. The license text is included in every archive.

This is not an open-source license as defined by the Open Source Definition; the
source code is not provided. The name "MergeWarden" is not covered by the license
(see the "Trademarks" section of `LICENSE`).
