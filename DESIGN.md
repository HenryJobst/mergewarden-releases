---
name: MergeWarden website
description: The category standard for developer tool sites, with refused commands as its proof.
colors:
  paper: "#ffffff"
  slate-ink: "#111827"
  slate-muted: "#4b5563"
  hairline: "#e5e7eb"
  paper-soft: "#f9fafb"
  action-blue: "#2563eb"
  action-blue-hover: "#1d4ed8"
  link-blue: "#1d4ed8"
  on-blue: "#ffffff"
  terminal: "#111827"
  terminal-text: "#e5e7eb"
  terminal-dim: "#9ca3af"
  terminal-command: "#ffffff"
  terminal-refused: "#fca5a5"
  terminal-passed: "#86efac"
  paper-dark: "#0b0f17"
  slate-ink-dark: "#f3f4f6"
  slate-muted-dark: "#a7b0be"
  hairline-dark: "#232b38"
  paper-soft-dark: "#111722"
  link-blue-dark: "#93c5fd"
  terminal-dark: "#151c2b"
  terminal-line-dark: "#34415a"
typography:
  display:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "clamp(2.25rem, 3.9vw, 3.25rem)"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.035em"
  headline:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "clamp(1.6rem, 3vw, 2.25rem)"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.025em"
  title:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "1.1rem"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.01em"
  lead:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "1.15rem"
    lineHeight: 1.6
  lede:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "1.1rem"
    lineHeight: 1.6
  body:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "1rem"
    lineHeight: 1.6
  detail:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "0.95rem"
    lineHeight: 1.6
  caption:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "0.85rem"
    lineHeight: 1.6
  code:
    fontFamily: "SF Mono, JetBrains Mono, Consolas, monospace"
    fontSize: "0.82rem"
    lineHeight: 1.7
rounded:
  focus: "4px"
  default: "8px"
spacing:
  xs: "0.5rem"
  sm: "0.75rem"
  md: "1rem"
  lg: "1.25rem"
  xl: "1.5rem"
  2xl: "2rem"
  3xl: "3rem"
  section-narrow: "3.5rem"
  section: "5rem"
components:
  button-primary:
    backgroundColor: "{colors.action-blue}"
    textColor: "{colors.on-blue}"
    rounded: "{rounded.default}"
    padding: "0.7rem 1.25rem"
  button-primary-hover:
    backgroundColor: "{colors.action-blue-hover}"
  button-secondary:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.slate-ink}"
    rounded: "{rounded.default}"
    padding: "0.7rem 1.25rem"
  button-secondary-hover:
    backgroundColor: "{colors.paper-soft}"
  terminal-panel:
    backgroundColor: "{colors.terminal}"
    textColor: "{colors.terminal-text}"
    typography: "{typography.code}"
    rounded: "{rounded.default}"
    padding: "1.1rem 1.25rem"
  fact-card:
    textColor: "{colors.slate-muted}"
    typography: "{typography.detail}"
    rounded: "{rounded.default}"
    padding: "1.25rem"
---

# Design System: MergeWarden website

> **English** · [Deutsch](DESIGN.de.md)

Describes the start page under `site/` (`site/index.html` and `site/de/index.html`). The other pages under `site/` (monitor, workflow preview, legal) still carry the previous monochrome look until they follow. It does not apply to the monitor dashboard.

## Overview

**Creative North Star: "Das Übliche" (category standard)**

The site is what developers expect from a good tool site, carried out completely: a headline with two actions, real terminal output beside it, hairline-bordered facts, then the explanation section by section. The quality bar is linear.app. No metaphor sits on top of it.

The proof is the material. Commands that were refused, tests that failed and the timeline that records both appear as dark terminal panels with real output. Everything around them stays quiet: white, slate ink and one blue.

**Key Characteristics:**

- White paper and slate ink, with a dark scheme that follows the system setting
- One blue for actions, links and focus
- Inter for text, served from the site itself; monospace for commands and output
- Dark terminal panels as the only filled surfaces
- Flat: hairline borders and 8px radii, no shadows

## Colors

A cool neutral palette with one accent. Every surface color has a dark value that is chosen through `prefers-color-scheme`.

### Primary
- **Action blue** (`action-blue`, `action-blue-hover`): fill of the primary button, focus outline, text selection and caret. The same values in both schemes, with `on-blue` text.
- **Link blue** (`link-blue`, `link-blue-dark`): text links.

### Neutral
- **Paper** (`paper`, `paper-dark`): page and navigation background.
- **Slate ink** (`slate-ink`, `slate-ink-dark`): headings, body text, the brand name, the secondary button.
- **Slate muted** (`slate-muted`, `slate-muted-dark`): leads, explanations, card text, navigation links, table heads, footer.
- **Hairline** (`hairline`, `hairline-dark`): borders of sections, cards, tables, list rows and the secondary button.
- **Soft paper** (`paper-soft`, `paper-soft-dark`): hover fill of the secondary button.

### Terminal
- **Terminal** (`terminal`, `terminal-dark`): panel background. In the dark scheme it gets a `terminal-line-dark` border so it stays apart from the page.
- **Terminal text** (`terminal-text`), **dim** (`terminal-dim`) for notes and omissions, **command** (`terminal-command`) for what was typed.
- **Refused** (`terminal-refused`) and **passed** (`terminal-passed`): the outcome lines of real output.

### Named Rules

**The One Blue Rule.** On the page itself, blue is the only hue, and it marks what can be acted on or has focus. Hierarchy comes from size, weight and muted ink.
**The Outcome Rule.** Red and green belong to terminal output, where the line's own words ("error:", "failed", "passed") already say the outcome. They never decorate headings, cards or buttons.

## Typography

**Text font:** Inter (400 to 700), two local `woff2` subsets, with the system sans stack as fallback. **Code font:** `SF Mono, JetBrains Mono, Consolas, monospace`, not shipped with the site.

### Hierarchy
- **Display** (700, `clamp(2.25rem, 3.9vw, 3.25rem)`, tight tracking): the one `h1`.
- **Headline** (`clamp(1.6rem, 3vw, 2.25rem)`): section headings.
- **Title** (1.1rem): step headings and other `h3`.
- **Lead** (1.15rem, muted, at most 36ch): the two sentences under the headline. **Lede** (1.1rem, muted): the opening of a section.
- **Body** (1rem, line height 1.6, at most 68ch) and **Detail** (0.95rem): cards, tables, buttons, navigation.
- **Caption** (0.85rem, muted): panel captions and column heads.
- **Code** (0.82rem, line height 1.7, tabular figures): terminal panels. Inline code is 0.88em.

### Named Rules

**The Sentence Rule.** Headings are sentences or plain phrases in normal case, balanced over their lines. A section starts with its heading, with nothing set above it.
**The Verbatim Rule.** Monospace marks what a program reads or prints: commands, output, role names. Running text is never monospace.

## Layout

One container, at most 1120px with 1.5rem side padding. Sections have 5rem above and below (3.5rem when narrow) and start with a hairline. The hero is a grid of 11 to 9 parts, text left and terminal right, 3rem apart, followed by three equal fact cards 1rem apart. Run steps put the explanation and its panel side by side in 5 to 7 parts. Lists and questions keep to a reading measure.

The single breakpoint is 820px: grids become one column, the navigation stops sticking and tables stack, each cell naming its column through `data-label`. The navigation and buttons wrap, and terminal lines wrap with a 2ch hanging indent, so nothing scrolls sideways.

## Elevation & Depth

The page is flat. The sticky navigation is opaque paper with a hairline below. Depth comes only from the contrast between the dark terminal panel and the page.

**The Flat Rule.** Separation is a 1px hairline or space. No shadows, gradients or blur.

## Shapes

One radius, 8px, for buttons, cards and terminal panels; the focus outline uses 4px. Borders are 1px. Small icons are drawn inline: the GitHub mark in the navigation and a rotated two-sided chevron on the questions.

## Components

### Buttons
Plain and compact. Padding 0.7rem 1.25rem, 8px radius, 1px border, 600 weight at 0.95rem, no underline. Primary is filled with action blue; secondary is transparent with a hairline border and fills with soft paper on hover. The fill changes over 0.15s. Focus is a 2px blue outline, 3px away, as on every focusable element.

### Terminal panel
The signature component. A `figure` holding a `pre` on the terminal color, 8px radius, 1.1rem by 1.25rem padding, each output line its own row. Commands are bold white, outcomes red or green, notes dim. A muted caption may sit below. The output is real and stays in English on the German page, marked with `lang="en"`. In the hero the rows rise into place once, 0.08s apart; with reduced motion they are simply there.

### Cards
1px hairline, 8px radius, 1.25rem padding, a bold ink line followed by muted text, no fill. Three in a row under the hero.

### Navigation
Sticky bar, at least 4rem high: brand name in bold ink on the left, muted text links and the GitHub mark (20px) on the right. Links turn ink on hover.

### Run steps
A numbered list separated by hairlines. Each step has a heading with its number, muted explanation and a terminal panel. Where a person has to decide, one bold ink sentence says so.

### Tables, lists, questions
Tables are hairline rows with muted column heads and bold row heads; role names are monospace. Questions are `details` elements between hairlines with the chevron at the right.

## Do's and Don'ts

### Do:

- **Do** give every new surface color a value for both schemes and switch with `prefers-color-scheme`.
- **Do** show proof as real program output in a terminal panel, and say in a caption how it was produced.
- **Do** make every change in the English and the German page.
- **Do** keep fonts and other assets on the site's own server.
- **Do** keep the `download` and `effort` markers, whose content the release pipeline writes.

### Don't:

- **Don't** add a second accent color to the page; red and green stay inside terminal panels.
- **Don't** add shadows, gradients or blur.
- **Don't** invent output, testimonials or figures to fill a panel or card.
- **Don't** add third-party requests, frameworks or a build step.
- **Don't** put a metaphor or themed decoration over the category standard.
