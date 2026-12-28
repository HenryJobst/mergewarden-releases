# Contributing

> [Deutsch](CONTRIBUTING.de.md) · **English**

> Status: version 0.3.0, 2026-12-28

The source code of MergeWarden is not public, so there are no pull requests.
Feedback, wishes and bug reports are welcome all the same, and this
repository is where they go: as an [issue](https://github.com/HenryJobst/mergewarden-releases/issues).

## What to send

- **A bug:** something behaves differently from [the documentation](docs/guide.md), or a
  check gives a result you cannot explain.
- **A wish:** something the program does not do yet, or does in a way that gets in your
  way.
- **A question** about how something works, if the documentation does not answer it.
- **A mistake in the documentation or on [mergewarden.de](https://mergewarden.de):** a
  wrong statement, a broken link, a missing step.

## Before you open an issue

1. Search the [open and closed issues](https://github.com/HenryJobst/mergewarden-releases/issues?q=is%3Aissue). Add to an existing
   issue instead of opening a second one.
2. Check that you run the latest [release](https://github.com/HenryJobst/mergewarden-releases/releases); `mergewarden --version`
   prints the version.
3. For a bug, read [AGENTS.md](AGENTS.md) and the [user handbook](docs/guide.md) once; the
   most common stumbling blocks are there.

## What a good issue holds

- the version of `mergewarden` and your platform,
- what you did, what you expected and what happened instead; the command and its output
  help most,
- for a bug in a run: the output of `mergewarden doctor` and the relevant lines of
  `.mergewarden/runs/<run>/log.jsonl`,
- for a wish: the problem you want to solve, before the solution you have in mind.

Remove tokens, passwords, internal addresses and anything else that must not be public
before you paste output. The issues of this repository are visible to everyone.

## Security problems

Do not report a vulnerability in a public issue. Write to the maintainer privately
instead, through the contact on [mergewarden.de](https://mergewarden.de). Name the
version, the command or code path, and the impact.

## Pull requests

This repository takes no pull requests. Everything goes through issues, including fixes for the website and the documentation; a pull request is closed with a pointer to this file.

## Language

Issues in English or German are both fine.

## License

By sending a contribution you agree that it may be used under the terms of the
[license of this repository](LICENSE).
