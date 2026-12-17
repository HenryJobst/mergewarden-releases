# Product

> **English** · [Deutsch](PRODUCT.de.md)

<!-- impeccable:product-schema 1 -->

This file describes the website mergewarden.de (source in `site/`), including its section on
mergewarden-monitor. It describes the programs only as far as the website presents them.

## Platform

web

## Users

The site addresses three groups:

- Developers who work with a coding agent and do not want to trust it unchecked.
- Team leads and architects who bring agents into a team and answer for approvals, roles and evidence.
- Security and compliance people who take part in deciding whether a company or authority permits the use.

Developers are the ones who use the programs. The other two groups need the evidence in order to recommend or permit
that use.

## Product Purpose

The site is meant to convince visitors of the approach: checks and approvals sit outside the agent, in code it cannot
change. A visit succeeds when the person has understood why this is needed, what it does and where it stops. The
download is the next step, not the primary goal.

## Positioning

MergeWarden is a deterministic guard rail for AI-assisted development:

- Code without a model checks the plan, the tests, the findings and the gate before the merge; the same input gives
  the same result.
- Only people grant approvals, bound to the confirmed state.
- The agent holds no credentials for the Git host; a separate process talks to the host.
- Rules and configuration come from the base branch, not from the agent's working tree.

## Operating Context

Visitors arrive from the GitHub repository `HenryJobst/mergewarden-releases` or directly at mergewarden.de. They check
the claims against the documents in the repository (user guide, how it works, assessment against the state of the
field). The programs run locally or in the user's own CI, with GitHub or GitLab as the host.

## Capabilities and Constraints

- Static site without a build step or dependencies, served by GitHub Pages.
- Bilingual: English by default, German under `de/`. Every change is made in both languages.
- MergeWarden is not a sandbox. Today the agent runs through Claude Code. The site states the limits openly.
- Planned work is labelled as planned, without promises or dates.
- No hosted service: two programs (command line and MCP server) to download.
- License FSL-1.1-ALv2: not open source in the sense of the Open Source Definition, source code not included.
- Terms follow the glossary (`docs/glossary.md`).
- Decided on 2026-12-17: the pages are redesigned. DESIGN.md records the new look.

## Brand Commitments

- Names: MergeWarden, mergewarden-monitor, domain mergewarden.de. The license does not cover the name "MergeWarden".
- Voice: plain and evidenced. Every claim has its proof, limits are stated openly, no sales language.
- Look (chosen 2026-12-17): the category standard for developer tool sites, executed fully; quality bar: linear.app.

## Evidence on Hand

- Documentation in `docs/`, among it `how-it-works`, `landscape-assessment` and `development-effort`.
- Animated course of a run under `site/workflow-preview/` and `site/de/workflow-vorschau/`.
- Figures on the development effort, each with its date.
- There are no testimonials, case studies, reference customers or press; none are to be invented. The download counts
  include automated requests and do not show adoption.

## Product Principles

1. Explain why the check has to sit outside the agent before offering the download.
2. Every claim can be checked in the repository.
3. Limits are part of the argument and are not hidden.
4. The site describes only what the published release can do.
5. Developers can act; team leads and security find their evidence without installing the programs.
