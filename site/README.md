# Website

> **English** · [Deutsch](README.de.md)

Static site for mergewarden.de, derived from the template `workbench-website` (design, imprint and privacy notice
taken over, content new). English at `index.html`, German at `de/index.html`. The earlier addresses (`en/…`,
`impressum/`, `datenschutz/`, `workflow-vorschau/`) redirect. No build, no dependencies.

Served through GitHub Pages at `mergewarden.de`. The workflow `pages` deploys on every push to `site/**`.

## Start page

The typeface Inter is in `fonts/` (SIL Open Font License, see `fonts/LICENSE-Inter.txt`). The terminal output on the
start page comes from `scripts/demo-run.sh`; call and result are in the head of the script and in
`scripts/demo-run.txt`. Steps 1 and 4 are the exception: they come from a run with a real agent, which
`scripts/agent-run.sh` records in a GitHub repository of its own (result: `scripts/agent-run.txt`). When an output changes, update it in both language versions.

## Example project

`scripts/example-repo.sh` builds the public example repository and runs a real agent in it, for GitHub, GitLab or
Clara (`--host`). The steps `create`, `reset`, `run`, `approve-plan`, `continue`, `merge` and `clean` (clears everything a run left
behind, optionally the repository too) make it repeatable, for
example after a new release; call and options are in the head of the script. `all` does the whole example without a manual step; the script passes the gates of the role human, which
mergewarden treats like any other caller. The steps have run against GitHub, not against GitLab.

The start page links the issue and the pull request of the example. `reset` closes the old request and a new run opens a
new one with a higher number, so the link would go stale. After a release, run `clean --yes --delete-repo` and then
`all --yes`: the issue is `#1` and the pull request `#2` again. Check both links on the start page afterwards.

## Monitor

`monitor/` (English) and `de/monitor/` (German) describe mergewarden-monitor, whose programs are in the repository
`HenryJobst/mergewarden-monitor-releases`; `en/monitor/` redirects. The download links sit between
`<!-- download:start -->` and `<!-- download:end -->` and name the version; they are renewed with every release of the
monitor. The figures (AI cost, tests, coverage, downloads, each with a date) sit between
`<!-- effort:start -->` and `<!-- effort:end -->`. Until the first release they hold placeholders.
`test/monitor-pages.test.js` checks language pairs, markers, links and the sitemap.

## Animated flow

`workflow-preview/` and `de/workflow-vorschau/` show the flow of one run as a diagram. The data is in
`generated/workflow-daten.de.json` and `.en.json` and shows the target picture; steps marked ∗ are not built yet.
When one is built, its ∗ goes in both files and in the description on both pages. `abseits` takes a node out of the
automatic run. The data is kept by hand; a comparison with the manual belongs in the transfer pipeline (see the spec
in the private repository). The library under `vendor/` (Mermaid and mermaid-flow-player, MIT) is updated by
`scripts/vendor-mermaid-flow-player.sh`.
