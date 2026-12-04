<!-- badges:start -->
[![AI cost](https://img.shields.io/badge/AI_cost-about_4677_USD-blue)](docs/development-effort.en.md)
[![Tests](https://img.shields.io/badge/Tests-3369-blue)](docs/development-effort.en.md)
[![Line coverage](https://img.shields.io/badge/Line_coverage-92_%25-green)](docs/development-effort.en.md)
<!-- badges:end -->

# MergeWarden: programs

> [Deutsch](README.md) · **English**

MergeWarden is the deterministic guard rail for AI-assisted development workflows:
an agent plans, implements and delivers. MergeWarden verifies that the process is
followed and enforces human approvals where they cannot be delegated. The website
lives at [mergewarden.de](https://mergewarden.de).

This repository holds only what belongs to downloading and using the product: the
built programs, their checksums and the license notices. The source code of
MergeWarden lives in another, non-public repository.

## Contents of a release

Each release under [Releases](../../releases) has one archive per platform (Linux x86_64, Linux aarch64, macOS aarch64) with:

- `mergewarden`: the command line,
- `mergewarden-mcp`: the MCP server,
- the `LICENSE` and the license notices of the libraries used (`NOTICE`),
- `README.en.md`, `AGENTS.en.md` and the documentation (`docs/`).

The file `SHA256SUMS` holds the checksums of all archives.

How an agent installs and uses MergeWarden is described in [AGENTS.en.md](AGENTS.en.md).

<!-- docs:start -->
## Documentation

- [User handbook](docs/guide.en.md)
- [MCP server](docs/mcp.en.md)
- [Glossary](docs/glossary.en.md)
- [Language](docs/language.en.md)
- [How it works and the trust model](docs/how-it-works.en.md)
- [Assessment against the state of AI-assisted development](docs/landscape-assessment.en.md)
- [Development effort](docs/development-effort.en.md)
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
