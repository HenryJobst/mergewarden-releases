---
name: MergeWarden website
description: A plain, monochrome record of how a run is checked.
colors:
  paper: "#ffffff"
  ink: "#111111"
  muted-ink: "#666666"
  hairline: "#e4e4e4"
  ink-hover: "#333333"
  paper-hover: "#f3f3f3"
  paper-dark: "#121212"
  ink-dark: "#f2f2f2"
  muted-ink-dark: "#9a9a9a"
  hairline-dark: "#333333"
  ink-hover-dark: "#dddddd"
  paper-hover-dark: "#1e1e1e"
  trace-blue: "#2563eb"
  trace-blue-dark: "#60a5fa"
typography:
  headline:
    fontFamily: "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "2.1rem"
    fontWeight: 700
    lineHeight: 1.25
    letterSpacing: "-0.015em"
  title:
    fontFamily: "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "1.5rem"
    fontWeight: 700
    letterSpacing: "-0.01em"
  lead:
    fontFamily: "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "1.15rem"
    lineHeight: 1.6
  body:
    fontFamily: "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "1rem"
    lineHeight: 1.6
  detail:
    fontFamily: "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "0.95rem"
    lineHeight: 1.6
  label:
    fontFamily: "SF Mono, JetBrains Mono, Fira Code, Consolas, monospace"
    fontSize: "0.8rem"
    letterSpacing: "0.08em"
rounded:
  tag: "3px"
  control: "4px"
  panel: "6px"
spacing:
  xs: "0.5rem"
  sm: "0.75rem"
  md: "1.25rem"
  lg: "1.5rem"
  xl: "2rem"
  section: "4.5rem"
components:
  button-primary:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.paper}"
    rounded: "{rounded.control}"
    padding: "0.6rem 1.1rem"
  button-primary-hover:
    backgroundColor: "{colors.ink-hover}"
  button-secondary:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    padding: "0.6rem 1.1rem"
  button-secondary-hover:
    backgroundColor: "{colors.paper-hover}"
  card:
    rounded: "{rounded.panel}"
    padding: "1.25rem"
---

# Design System: MergeWarden website

> **English** · [Deutsch](DESIGN.de.md)

Describes the pages under `site/` as they are. It does not apply to the monitor dashboard.

## Overview

**Creative North Star: "The inspection record"**

The site reads like a well-kept inspection record. Steps are numbered, sections are labelled in monospace and separated by hairlines, and nothing is added for decoration. Type, spacing and order carry the argument, so a reader can check one claim after the other.

**Key Characteristics:**

- Black ink on white paper, inverted in the dark scheme
- One narrow text column (760px)
- System sans for text, monospace for labels and numbers
- Flat: borders, no shadows
- Color only marks the current step in the animated run

## Colors

Monochrome, in a light and a dark scheme that follow the system setting.

### Primary
- **Ink** (`ink`, dark `ink-dark`): text, headings, links, the primary button and the border of buttons.

### Neutral
- **Paper** (`paper`, `paper-dark`): page background. The sticky navigation uses it at 92 % opacity with a 6px blur.
- **Muted ink** (`muted-ink`, `muted-ink-dark`): lead paragraphs, explanations, navigation links, labels.
- **Hairline** (`hairline`, `hairline-dark`): section, table and card borders, resting link underline.
- **Hover** (`ink-hover`, `paper-hover` and their dark values): button hover only.

### Secondary
- **Trace blue** (`trace-blue`, `trace-blue-dark`): highlight in the animated run.

**The Ink Only Rule.** Pages use ink, muted ink, hairline and paper. Hierarchy comes from size, weight and muted ink, never from a new hue.
**The Trace Rule.** Blue belongs to the animated run, where it marks the node and path being shown. It appears nowhere else.

## Typography

**Body font:** the system sans stack. **Label font:** `SF Mono, JetBrains Mono, Fira Code, Consolas, monospace`. No web fonts.

### Hierarchy
- **Headline** (2.1rem, 1.7rem up to 560px): the page's `h1`, one short sentence per line.
- **Title** (1.5rem): section headings. Card and step headings are 0.98rem to 1.05rem.
- **Lead** (1.15rem, muted, at most 34rem): introduction under the headline.
- **Body** (1rem, line height 1.6) and **Detail** (0.95rem, muted): explanations, lists, cards.
- **Label** (0.8rem, uppercase, tracked): section labels. Evidence lines and step numbers are 0.82rem to 0.85rem without uppercase.

**The Label Rule.** Monospace marks record-like things: section labels, step numbers, evidence lines, tags and code. Running text is never monospace.

## Layout

One centred column: 760px for the start and monitor pages, 640px for imprint and privacy, 1100px for the animated run, whose diagram may grow to the window width. Side padding is 1.5rem. Sections have 4.5rem above and below (3rem up to 560px) and end with a hairline. The only breakpoint is 560px: card grids go from two columns to one, tables stack. Links and buttons wrap.

## Elevation & Depth

The pages are flat. The one layered element is the sticky navigation, set apart by its translucent paper, blur and hairline.

**The Flat Rule.** Separation is a 1px hairline or space. No shadows.

## Shapes

Small radii: 3px for tags, 4px for buttons, 6px for cards, code blocks and notes. Borders are 1px. Planned or pausing steps in the run diagram have a dashed border.

## Components

### Buttons
Quiet and rectangular. Padding 0.6rem 1.1rem, 1px ink border, 4px radius, 0.95rem, no underline. Primary is filled with ink, secondary is transparent. Hover changes the fill only.

### Links
Ink with a 3px offset underline in hairline color that turns ink on hover. Navigation links are muted, not underlined, and turn ink on hover.

### Cards
1px hairline, 6px radius, 1.25rem padding, heading then muted text. Used in a two-column grid for roles and attack cases; a countermeasure line returns to ink.

### Navigation
Sticky bar with the name on the left and wrapping text links with the GitHub icon (20px).

### Numbered steps
A monospace number in a 2.25rem column beside a heading and muted text, 1.75rem apart. The signature element of the record.

### Lists, tables, questions
Status lists open each item with a bold ink phrase. Tables use hairline rows and uppercase muted headers. Questions are `details` elements between hairlines with a monospace `+` or `-`.

## Do's and Don'ts

### Do:

- **Do** define both schemes for every new color token and switch with `prefers-color-scheme`.
- **Do** keep running text within the 760px column and lead paragraphs within 34rem.
- **Do** make every change in the English and the German page.
- **Do** override hard-coded SVG colors for the dark scheme, as `.arch-svg` does.

### Don't:

- **Don't** add shadows, gradients or a second accent color.
- **Don't** load web fonts, frameworks or a build step; the site has none.
- **Don't** use color alone to tell states apart; the run diagram uses dashed borders and fills.
