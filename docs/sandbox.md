# Sandbox for the agent

> [Deutsch](sandbox.de.md) · **English**

> Status: version 0.3.0, 2026-12-28

With `mergewarden agent --harness …`, Claude Code or OpenCode runs in a small virtual machine on your computer. That is
the default; a project can [switch it off](#configure-the-project) for Claude Code. The agent
sees a copy of the project there, but not your home directory, your keychain or your tokens. It reaches only the hosts it
needs and cannot grant an approval. This page covers setup, the course of a run and the limits. What applies only to
OpenCode is under [OpenCode](#opencode).

<!-- toc -->
- [Requirements](#requirements)
- [Setup](#setup)
  - [Add the tools of the project](#add-the-tools-of-the-project)
  - [An image of your own with Docker](#an-image-of-your-own-with-docker)
  - [One image for the team](#one-image-for-the-team)
  - [Log in to a private registry](#log-in-to-a-private-registry)
  - [Configure the project](#configure-the-project)
  - [Log in](#log-in)
  - [Check](#check)
  - [MergeWarden from the source code](#mergewarden-from-the-source-code)
- [A run](#a-run)
- [OpenCode](#opencode)
  - [Set up the image](#set-up-the-image)
  - [Model and effort](#model-and-effort)
  - [Providers and keys](#providers-and-keys)
  - [A configuration file of your own](#a-configuration-file-of-your-own)
  - [A model on this computer or in the local network](#a-model-on-this-computer-or-in-the-local-network)
  - [LiteLLM](#litellm)
  - [Cost and budget](#cost-and-budget)
  - [Training](#training)
  - [Limits of OpenCode](#limits-of-opencode)
- [Hooks and filters of the project](#hooks-and-filters-of-the-project)
- [What does not work](#what-does-not-work)
- [Limits](#limits)
- [Duration](#duration)
<!-- /toc -->

## Requirements

- Linux with KVM or a Mac with an Apple processor. On Linux your user needs read and write access to `/dev/kvm`, mostly
  through the group `kvm`. A macOS that itself runs in a virtual machine is mostly not enough. The sandbox is checked on
  x86-64 and on the Mac; Linux on ARM is intended but not tried. It does not exist on Windows yet.
- About 1.2 GB of free space for the build, more with tools of your own, plus the space for the finished image.
- A direct way to the net. If all traffic has to go through a proxy, the setup does not work: `mergewarden` downloads
  through `HTTPS_PROXY`, but `msb` does not get the variable and can pull neither the base image nor an image from a
  registry.
- A login for Claude Code as an environment variable or, for OpenCode, the API key of a provider.

`msb` (microsandbox) in version 0.8.7 and an image with MergeWarden and the agent are needed too.
`mergewarden sandbox-setup` sets up both, for Claude Code unless you say otherwise. MergeWarden compares the checksums of `msb` before every start and refuses any
other version. The MergeWarden in the image must have the same version as the one on the host.

## Setup

The computer only needs MergeWarden [installed](guide.md#download-and-install). The command exists from version 0.3.0 on.

First look whether `.mergewarden/config.json` on the base branch already has `sandbox.image`:

- **An image from a registry**, such as `registry.example.com/app-sandbox:1@sha256:…`: call
  `mergewarden sandbox-setup --image` with exactly this value and do not change the configuration. A build of your own mostly
  has another checksum; if you entered it there, the sandbox would no longer start for anyone else. Continue with
  [Log in](#log-in).
- **A name without a registry**, such as `mergewarden-sandbox:0.3.0-0123456789ab@sha256:…`: somebody built this image on
  their own computer. `--image` helps only where it is loaded already; otherwise the command looks for the name on Docker
  Hub and does not find it there. Do not overwrite the line. Ask that person to put the image into a registry
  [for the team](#one-image-for-the-team) and to enter the new name. Only if you work on the project alone, build again and replace
  the line.
- **Nothing yet**: build the image.

```bash
mergewarden sandbox-setup
```

It needs neither Docker nor the source code. The first call downloads and checks `msb` and the MergeWarden for the guest.
Then it builds the image in a virtual machine, mostly in one to two minutes. At the end it prints one line:

```text
"image": "mergewarden-sandbox:0.3.0-0123456789ab@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
```

What comes next:

1. Enter the line in the section `sandbox` of the configuration and bring the change to the base branch
   ([Configure the project](#configure-the-project)). The command does not change the file.
2. Set the token for Claude Code ([Log in](#log-in)) or the key for OpenCode ([Providers and keys](#providers-and-keys)).
3. Check both with `doctor` ([Check](#check)) and start the agent ([A run](#a-run)).

When nothing has changed, a second call builds nothing and prints the same line. If you interrupt the command with Ctrl+C,
the build machine can go on running. The next call removes it and everything else that was left, also with `--image`.
Without one it ends after 30 minutes at the latest.

After an update of MergeWarden the project needs a new image. If you work alone, run the command again and enter the new
line. In a team one person does that, see [One image for the team](#one-image-for-the-team).

The whole setup is checked on a Mac with an Apple processor and on Linux on x86-64.

`msb` and the images are in `~/.cache/mergewarden/msb`. `MERGEWARDEN_MSB_HOME` names another directory. Its path may be at
most 53 bytes long, because `msb` creates sockets below it. Then replace `$HOME/.cache/mergewarden/msb` in all `msb`
commands on this page as well.

MergeWarden does not remove old images, and each takes more than 500 MB. Look which ones are loaded, and remove those that
no project names in `sandbox.image` any more:

```bash
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image list
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image rm mergewarden-sandbox:0.3.0-0123456789ab
```

### Add the tools of the project

The image holds Git, MergeWarden and Claude Code or OpenCode, but no compiler and no language runtime. Tests and checks run in the
sandbox. A script installs what they need, here `tools.sh`:

```bash
#!/bin/sh
set -eu
apt-get update
apt-get install -y --no-install-recommends nodejs npm
rm -rf /var/lib/apt/lists/*
```

```bash
mergewarden sandbox-setup --script tools.sh
```

- The script runs as root in the build machine, a Debian 12. It gets no files, secrets or variables from your computer.
- It reaches public addresses only, so no package server in the local network.
- The user `agent` has to keep the number 1000, and `git`, `mergewarden` and the agent (`claude` or `opencode`) have to
  stay. Otherwise the command refuses the image.
- Afterwards the command removes all setuid and setgid rights.
- Leave no process running in the background. It can hold the build until that stops after 30 minutes.

Pass the script with every call, otherwise you get the image without the tools. When the script changes, the command builds
again and prints a new line.

The copy of the project holds nothing that Git ignores, so installed packages are missing too. Put them into the image,
or allow the hosts your package manager downloads from.

### An image of your own with Docker

If you would rather keep a `Dockerfile`, you need Docker for it and start from the image of `sandbox-setup`. Hand that
image to Docker first, with the name from the printed line:

```bash
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image save \
  -o mergewarden-sandbox.tar mergewarden-sandbox:0.3.0-0123456789ab
docker load -i mergewarden-sandbox.tar
```

```dockerfile
FROM mergewarden-sandbox:0.3.0-0123456789ab
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends nodejs npm \
 && rm -rf /var/lib/apt/lists/* \
 && find / -xdev -type f -perm /6000 -exec chmod a-s {} +
USER agent
```

Here too `agent` has to keep the number 1000. `tail` and `timeout` have to stay the ones of GNU coreutils that the image
brings. Build, save and load the image. The last line shows, under `Config`, the file
whose name is the checksum:

```bash
docker build --provenance=false -t app-sandbox:1 .
docker save -o app-sandbox.tar app-sandbox:1
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image load \
  -i app-sandbox.tar -t app-sandbox:1
tar -xOf app-sandbox.tar manifest.json
```

The configuration then gets `app-sandbox:1@sha256:` and this checksum.

### One image for the team

Two builds mostly have different checksums, but the project pins exactly one. So one person builds the image and puts it
into a registry, and the others pull it from there. The image fits only computers with the same type of processor: one
built on a Mac does not run on Linux on x86-64. So a team that uses both cannot share one `sandbox.image`.

Whoever builds needs [skopeo](https://github.com/containers/skopeo) for the upload, because `msb` cannot do that:

```bash
mergewarden sandbox-setup --script tools.sh
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image save \
  -o app-sandbox.tar mergewarden-sandbox:0.3.0-0123456789ab
skopeo login registry.example.com
skopeo copy docker-archive:app-sandbox.tar docker://registry.example.com/app-sandbox:1
```

If you built the image with Docker, take the archive of `docker save`. `msb image save` writes the configuration anew, which
can change the checksum of such an image.

Everyone then calls this command, first the person who built. It sets up `msb` as well and prints the line for the
configuration:

```bash
mergewarden sandbox-setup \
  --image registry.example.com/app-sandbox:1@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
```

After the `@` comes the checksum that `sandbox-setup` printed for the build, or the one from `manifest.json` for an image
from Docker. The registry shows another one, which does not fit here. When the checksum is wrong, the command removes the
pulled image again and stops. The registry must be reachable over HTTPS. `--image` and `--script` exclude each
other.

When another image is under the name already, the command first pulls the new one on trial into a second directory and
compares there. That costs a second download and, for a while, twice the space. With a wrong checksum the loaded image
stays as it is. The loaded image is lost only if the image from the second download does not fit or cannot be checked,
for example because it has changed in the registry in the meantime.

The image holds the MergeWarden of the person who built it. When the team moves to a new version, one
person builds again, uploads the image under a new tag and enters the new line. The others update MergeWarden and call
`sandbox-setup --image` with the new value.

### Log in to a private registry

`msb` puts a login into the keyring. It holds for the registry, whatever the `MSB_HOME`. On a new computer `msb` is
still missing. So call `sandbox-setup --image` first: it sets up `msb` and may then fail at the pull. Log in and repeat
the call:

```bash
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" \
  registry login -u USER registry.example.com
```

`msb` stores the password in the credential store of the system. Where there is none, on a server for example, `skopeo`
writes the login into a file, and `DOCKER_CONFIG` names its directory:

```bash
skopeo login --authfile "$HOME/.config/mergewarden/registry/config.json" registry.example.com
DOCKER_CONFIG="$HOME/.config/mergewarden/registry" mergewarden sandbox-setup \
  --image registry.example.com/app-sandbox:1@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
```

The password is in this file only in Base64, so it can be read. Use a token with read access only.

Do not use `~/.docker/config.json` for this if you use Docker: `skopeo` removes other settings from it. Without
`DOCKER_CONFIG`, `msb` reads a login that Docker stored there.

If `msb` already knows a login for the registry and cannot read the credential store, the call fails with `DOCKER_CONFIG`
too. The login with `msb registry login` was checked on Linux and on a Mac with invented data, the way through `skopeo`
on Linux.

### Configure the project

The settings are in `.mergewarden/config.json` and count as they are on the base branch:

```json
{
  "sandbox": {
    "required": true,
    "image": "mergewarden-sandbox:0.3.0-0123456789ab@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
    "hosts": ["registry.npmjs.org"],
    "memory_mib": 4096,
    "cpus": 2
  }
}
```

| Key | Meaning | Default |
| --- | --- | --- |
| `off` | Harnesses that run without the sandbox. Only `claude-code` is possible | empty |
| `required` | No exception: `off` next to it is an error, and a free command after `--` is refused | `false` |
| `image` | Name and checksum of the image for Claude Code, as `sandbox-setup` prints them | none, needed for Claude Code |
| `images` | Images of further harnesses by name, today `opencode` | empty |
| `hosts` | Further hosts by their full names, port 443 only. The host of the provider is added by itself | empty |
| `memory_mib` | Memory in MiB, at least 512 | 4096 |
| `cpus` | Processors | 2 |

If the sandbox does not work in a project, for instance because of Git LFS or on Windows, the project switches it off for
Claude Code:

```json
{
  "sandbox": {
    "off": ["claude-code"]
  }
}
```

Claude Code then runs with the rights of your user account, and every start says so. The setting applies to everyone who
works on the project; with `--sandbox` you still demand the sandbox for a single call. It takes effect only once it is on
the base branch and, as far as your clone knows it, on the default branch of `origin` as well. OpenCode cannot be exempted,
because it does not ask for permission and would have full access to your computer without the sandbox. Enter `off` only
when everyone involved has version 0.3.0 or newer: older versions refuse the key.

### Log in

This section applies to Claude Code; for OpenCode see [Providers and keys](#providers-and-keys).

Set `CLAUDE_CODE_OAUTH_TOKEN` to the token of `claude setup-token`, or set `ANTHROPIC_API_KEY`. The login of
`claude auth login` does not count in the sandbox. The value stays on the host: the guest holds a placeholder, which
`msb` replaces only on the way to `api.anthropic.com`.

The [terms of Anthropic](https://code.claude.com/docs/en/legal-and-compliance) apply to the subscription, here as read on
2026-12-26. The login with a subscription is meant for Claude Code and other applications of Anthropic, and you may sign
in to the unmodified Claude Code with it. Developers of other programs may not collect, store or intermediate such
credentials. In the sandbox MergeWarden inserts the token into the requests on your computer. The terms do not say
whether that counts as intermediating. The API key is the undisputed way.

### Check

`mergewarden --role human doctor` checks the computer and `msb`, and every configured image with its login as soon as
`sandbox.image` or `sandbox.images` is set. It starts no virtual machine.

Before a release with the sandbox, and whenever the sandbox backend changes, a human
escape test belongs to it; procedure and checks are under
Escape tests.

### MergeWarden from the source code

This section applies only if you have access to the source code. A MergeWarden you built yourself carries the number of a
release, and `sandbox-setup` would take the program of that release for the image or find no release. Build the image with
Docker from the commit that is checked out instead:

1. Run `mergewarden sandbox-setup` once. This installs `msb`, even if the call then fails for lack of a release. You do not
   need a line it prints here.
2. Build the image. The command prints the name and the checksum for `sandbox.image`.
3. Load the archive. After `-t` comes the name from step 2; it carries the version from `Cargo.toml`.

```bash
cargo xtask sandbox-image
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image load \
  -i target/sandbox-image/claude-code.tar -t mergewarden-sandbox:0.3.0
```

For OpenCode, build with `cargo xtask sandbox-image --harness opencode`. The archive is then
`target/sandbox-image/opencode.tar`, the image `mergewarden-sandbox-opencode`.

## A run

```bash
mergewarden agent 42 --role developer --non-interactive --time-limit 120 \
  --harness claude-code --budget 5
```

1. MergeWarden checks the settings, the login, the project, `msb` and the image. If something is missing, no agent
   starts, and none starts on the host instead.
2. The virtual machine starts and receives a clone of the project, including your uncommitted changes.
3. The agent works in the clone. Before every command to MergeWarden its files go to the host. The host checks them,
   takes them into the checkout and runs the command. Only the host writes the state of the run.
4. Tests, checks and mutations run in the sandbox, before `open-mr` the `pre-commit` of the project too
   ([Hooks and filters](#hooks-and-filters-of-the-project)). `open-mr` commits and pushes on the host, without starting
   hooks or filters.
5. At the end, also after the time limit or when you interrupt it with Ctrl+C, MergeWarden ends all processes of the
   agent, fetches the last state and ends the machine. A command that is still running then is cut off, and a file it is
   writing can be incomplete. A second Ctrl+C ends it at once. If the host does not take the last
   state, the output says so. When the handover fails at a size limit, for example, those changes are lost.

Commits of the agent stay in the sandbox, its files come to the host. When you and the agent edit the same file, the
command reports the conflict, and your version stays on the host for now. With its next command the agent's version
wins. Neither is lost: the other one is kept as a patch under `refused/` in the run directory, and MergeWarden names the
path at the end. `…-refused.patch` holds the refused state of the agent, `…-replaced.patch` your version that was
replaced. MergeWarden neither applies nor commits the patches. To take one over, commit the state of the checkout and
call `git apply --3way`. Files of the run record, `plan.md` for example, get no patch.

When writing into the checkout fails, for example because the disk is full, MergeWarden restores the state before. It
names a file it could not restore at the end of the run. Check that file before you go on.

In the mode `acceptEdits`, Claude Code runs only `mergewarden` and simple file commands such as `mkdir` and `mv` in the
sandbox too, and refuses other shell commands. That is a rule of Claude Code, not of the sandbox.

## OpenCode

OpenCode runs only in the sandbox. You choose the provider and the model. A run
needs a budget, a model and, if the provider asks for one, an API key:

```bash
mergewarden agent 42 --role developer --non-interactive --time-limit 120 \
  --harness opencode --model openrouter/deepseek/deepseek-v4.1-flash-1214 --budget 2
```

### Set up the image

OpenCode has an image of its own:

```bash
mergewarden sandbox-setup --harness opencode
```

The command prints the line for `sandbox.images.opencode`, which you enter on the base branch. `sandbox.image` stays the
image for Claude Code, and a project can name both. If the image of the chosen harness is missing, no agent starts.

```json
{
  "sandbox": {
    "images": {
      "opencode": "mergewarden-sandbox-opencode:0.3.0-0123456789ab@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  }
}
```

`--script` and `--image` work as they do for the image of Claude Code, each together with `--harness opencode`.

### Model and effort

A model is always named `<provider>/<model>`. You name it with `--model` or in the table `agents` of the project, best
under `by_harness.opencode`. The built-in models (`sonnet` and so on) do not apply to OpenCode. OpenCode gets an
effort only if `--effort` or `by_harness.opencode.effort` names one, because not every model has levels. Before the start
MergeWarden asks OpenCode in the VM about model, effort and price. It reports an unknown model after about 30 seconds.

### Providers and keys

Three providers are built in:

| Provider | Variable on your computer | Host |
| --- | --- | --- |
| `openrouter` | `OPENROUTER_API_KEY` | `openrouter.ai` |
| `anthropic` | `ANTHROPIC_API_KEY` | `api.anthropic.com` |
| `deepseek` | `DEEPSEEK_API_KEY` | `api.deepseek.com` |

Only a placeholder for the key of the chosen provider goes into the VM. `msb` puts in the real value only on the way to
that host. Only this host and those of `sandbox.hosts` are reachable. OpenCode never gets the Claude subscription
(`CLAUDE_CODE_OAUTH_TOKEN`). The code the agent reads goes to the provider.

Create a key of its own for MergeWarden and give it a limit at the provider. Only that limit reliably bounds what is
spent.

### A configuration file of your own

A configuration of OpenCode describes other providers. You name it with `--harness-config <file>` at every start:

```json
{
  "providers": {
    "acme": {
      "env": ["ACME_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "https://llm.acme.example/v1" },
      "models": { "coder-1": { "cost": { "input": 0.5, "output": 1.5 } } }
    }
  }
}
```

The model is then `acme/coder-1`. MergeWarden reads host and port from `baseURL` and the variable with the key from
`env`. The key is sent in the header `authorization`, with the interface of Anthropic in the header `x-api-key`. Without
`env` and without `apiKey` a provider of your own runs without a key. Prices are in US dollars per million tokens.

MergeWarden checks the file before anything starts:

- It lies outside the project, its worktrees and the run directory, is JSON and at most 1 MiB large. No field name
  appears twice.
- No key is in it in plain text. The name of a variable is allowed, in `env` or as `{env:NAME}`.
  `{env:NAME}` is allowed only as the whole value and only where a key goes: in `apiKey` and other settings for a login,
  in headers that carry a login (there also after `Bearer`, `Basic`, `Token` or `ApiKey`), and under `mcp`. Elsewhere,
  for example in `baseURL`, it is refused, as are other substitutions such as `{file:…}`.
- `package` names only packages that OpenCode brings (`@opencode/ai/…`).
- Nothing in it lifts the settings of MergeWarden: no keys of the old format (`provider`, `agent`, `mode`, `permission`,
  `tools`), in `agents` only rules with `deny`, nothing against the lock against training and OpenRouter not under another
  name.

The checked file is in the VM, and the agent can read it. No command that MergeWarden runs on your computer for the agent
gets the variables the file names. The exceptions are `PATH`, `HOME`, `USER`, `LOGNAME`, `SHELL`, `LANG`, `TMPDIR`,
`TERM` and `LC_*`: the commands always keep these variables.

### A model on this computer or in the local network

`baseURL` may name an address in the local network and a port of its own:

```json
{
  "providers": {
    "local": {
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "http://192.0.2.10:11434/v1" },
      "models": { "coder": { "cost": { "input": 0, "output": 0 } } }
    }
  }
}
```

The VM has a `localhost` of its own. A model on your computer therefore has to listen on the address of the computer in
the network, and `baseURL` names that one. HTTP works only without a key, and the code then crosses the network
unencrypted. The price 0 says that the access costs nothing and suppresses the warning.

If the name in `baseURL` leads to a private address, MergeWarden switches off the DNS protection of `msb` for this VM.
Only the allowed hosts stay reachable.

### LiteLLM

A gateway such as LiteLLM asks for a key and therefore for HTTPS, directly (`--ssl_certfile_path`) or behind a proxy:

```json
{
  "providers": {
    "litellm": {
      "env": ["LITELLM_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "https://litellm.example:4000/v1" },
      "discovery": { "format": "litellm" }
    }
  }
}
```

OpenCode reads models and prices from LiteLLM, and the model is named `litellm/<name in LiteLLM>`. If LiteLLM has a
certificate of a certificate authority of your own, name the certificate of that authority with `--harness-ca <file>`. It
counts only for the host of `baseURL` and lies outside the project like the configuration. The check of certificates
cannot be switched off. Set a budget on the key in LiteLLM (`max_budget`).

### Cost and budget

MergeWarden adds up the cost while the agent runs. When `--budget` is reached, the agent ends, the last state comes to the
host, and the outcome is the same as with Claude Code. With OpenRouter the amount is the one OpenRouter reports. Otherwise
OpenCode computes it from tokens and price, and it can differ from the invoice.

If you stored a key of your own for a provider at OpenRouter, the reported amount may leave out the price of that
provider; nobody has verified this. Then set a limit at that provider, because `--budget` may not take effect.

If neither OpenCode nor your file knows a price, MergeWarden warns once and starts anyway: `--budget` then does not limit
this run. If the provider reports amounts itself, those count, and the budget applies again. The time limit always
applies.

At the end model, tokens and amount are on `stderr` and in a line `agent.used` of the protocol. An unknown amount is named
unknown there and never stands as 0. MergeWarden asks OpenCode for the numbers; if a question fails, it asks once more.
After the end of the agent it waits at most 45 seconds for this, then it calls the numbers incomplete.

If the connection breaks in the middle of an answer, OpenCode tries again. The provider may bill the broken attempt too,
but its amount is missing. MergeWarden then calls the numbers incomplete. If the connection breaks while OpenCode
summarizes a long history, OpenCode does not report it, and the note is missing.

With an invalid key or used-up credit the run ends at once and shows the message of the provider. If your
key is in it, MergeWarden replaces it with `<REDACTED>`. If OpenCode produces nothing but failed attempts for five
minutes, with a lasting 429 or without a connection for example, MergeWarden ends it.

### Training

With OpenRouter, MergeWarden sends `data_collection: deny` with every request. OpenRouter then picks no providers that may
train on the input. Only the project can allow that, on the base branch:

```json
{ "openrouter": { "allow_training": true } }
```

No other provider has such a lock. Their terms apply.

### Limits of OpenCode

- **Denied tools.** In the guest OpenCode may do everything except `subagent`, `webfetch`, `websearch`, `question`,
  `skill`, `opencode_*`, `automation_*`, `classify`, `generate_image` and `generate_video`. Subagents, sessions of its
  own, scheduled tasks, classifying and generating images and videos ask models whose cost no step of the run counts.
  Claude Code gets no web search, page fetch or skills either, and nobody answers a question in this run. The experimental
  switches of OpenCode are off, even if your file sets them. `--permission-mode` applies only to Claude Code and is
  refused.
- **Files of the project have no effect,** neither `opencode.json` nor `AGENTS.md`, `CLAUDE.md` or plugins under
  `.opencode/`.
- **Plugins, MCP servers and tokens outside `providers`** in your file are not checked by MergeWarden. They run in the VM
  and can spend money nobody counts.
- **Budget and lock against training protect against mistakes.** The placeholder works for every process in the VM. An
  agent can ask the provider from the shell itself.
- **The budget stop takes effect a few steps late,** so a run can cost a little more.
- **A hanging attempt** ends only at the time limit.
- **No IPv6 addresses and no `localhost`** as the address of a provider, and no addresses in `127.0.0.0/8` or
  `169.254.0.0/16`.
- **The IP address of an allowed private name** is reachable on the allowed port too, but without the key.
- **Memory:** `memory_mib: 512` is too little for OpenCode, 1024 is enough.

## Hooks and filters of the project

For the agent, the host starts no programs of the Git configuration: no hooks, no `fsmonitor` and no filter, diff or
merge programs. What the agent wrote into the working tree never runs on your computer that way.

The sandbox runs the `pre-commit` instead:

1. **At the start:** when `core.hooksPath` of your checkout points to a directory in the project, `.husky/_` for example,
   the clone gets the same setting. Of the files git ignores directly in that directory, only those named like a git hook
   (`pre-commit` and so on) come along, plus `h`, `husky.sh` and `.gitignore`; together at most 4 MiB. When a symbolic
   link leads to the directory, the clone gets neither setting nor files. The agent can read what comes along.
2. **On `open-mr`:** before the state goes to the host, `git hook run pre-commit` runs in the clone. Everything that
   differs from the state of the host counts as staged, what the agent committed itself too. The index of the agent stays
   as it is. Without a change no hook runs.
3. **When the hook fails,** `open-mr` does not go to the host, no commit is made, and the answer holds the end of its
   output (at most 8 KiB).
4. **When the hook changes files,** by formatting them for example, the changes go to the host with the state.
   MergeWarden says so. When test and review no longer match the state then, `open-mr` refuses: run test and review again
   and call `open-mr` once more. The second time a formatter changes nothing.

What does not run that way:

- `commit-msg` and `prepare-commit-msg`, because the commit message is written on the host.
- Hooks under `.git/hooks`, so neither those of the tool `pre-commit`, which installs itself there. They belong to your
  checkout and do not go into the sandbox.
- Hooks outside the project, a global `core.hooksPath` for example.

A hook that needs tools the image lacks fails, and `open-mr` with it. Add them to the image with a
[setup script](#add-the-tools-of-the-project) then. The result of the hook is a statement of the guest, like every test
result; the pipeline is what counts.

## What does not work

- Projects with Git filters (Git LFS, for example) and submodules with content: the start refuses them and names the
  path.
- `mergewarden deps`: the package manager would run code of the project on the host.
- Projects whose packed Git history is larger than 512 MiB.
- States over 2 GiB or 200,000 files, a handover over 256 MiB and more than 4 GiB of new files per start of
  `mergewarden agent`. Build output belongs into `.gitignore`.
- `git log` beyond the end of a shallow clone: projects cloned with `--depth` need the full history in the sandbox
  (`git fetch --unshallow`).
- A run directory that is the top of the repository (`--state-file .`): the agent could change the record of the run
  there.
- Agents other than Claude Code and OpenCode. A free command after `--` runs without the sandbox.

## Limits

- **An allowed host is also a way out.** The agent can send everything it can read in the project there, to
  the provider of the model as well. List only what the project needs under `hosts`.
- **Test results are statements of the guest.** The agent can influence them. The pipeline is what counts.
- **The protection ends after the run.** The agent's files are in your checkout then. Whoever starts tests, scripts or
  Git hooks there, or opens the project in a development environment that runs tasks by itself, starts code of the
  agent without a sandbox. Look at the diff first.
  This also holds for MergeWarden commands that you start yourself, including through a tool such as the monitor:
  `open-mr` and `advance` commit in your checkout with its hooks and filters, and `close` can start the
  `reference-transaction` hook when it deletes the branch.
- **The settings apply to `mergewarden agent`.** Whoever calls `mergewarden broker start` and starts an agent
  themselves gets around them. MergeWarden reads them from the base branch of the call and from the default branch
  of `origin`. If the clone does not know that one (`git remote set-head origin --auto` records it), another base branch
  can switch the sandbox off for Claude Code or get around `required`.
- **The protection depends on `msb` and the virtualisation of the system.** A gap there is a gap in the sandbox.
- **The sandbox does not protect against programs under your own user account.** Such a program could swap `msb` or the
  image between check and start, but it could also change your checkout directly. The agent in the sandbox cannot reach
  these files.

## Duration

With a project of 5,000 files the start takes about four seconds. Every command to MergeWarden costs half a second to a
second more than on the host. The MergeWarden project measured this.
