---
name: Weekset
description: The shared week between a trainer and a client, kept as the trainer's record.
colors:
  floor-charcoal: "#121417"
  bench-card: "#1C2128"
  chalk-line: "#2C323A"
  chalk-paper: "#F4F1EA"
  worn-muted: "#A39E93"
  signal-lime: "#C6F135"
  warning-clay: "#E7A48A"
typography:
  display:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "32px"
    fontWeight: 600
    lineHeight: 1.15
  headline-medium:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "28px"
    fontWeight: 600
    lineHeight: 1.2
  title-large:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "20px"
    fontWeight: 600
  title-card:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "18px"
    fontWeight: 600
  title-medium:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "16px"
    fontWeight: 600
  body-large:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.4
  body-medium:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.4
  label-small:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "13px"
    fontWeight: 600
  eyebrow:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "13px"
    fontWeight: 600
    letterSpacing: "1.4px"
  tab-label:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "11px"
    fontWeight: 600
rounded:
  radius: "12px"
  chip: "20px"
spacing:
  gap-xs: "4px"
  gap-sm: "8px"
  gap-md: "12px"
  card-padding: "16px"
  gutter: "24px"
  action-height: "48px"
components:
  button-primary:
    backgroundColor: "{colors.signal-lime}"
    textColor: "{colors.floor-charcoal}"
    typography: "{typography.title-medium}"
    rounded: "{rounded.radius}"
    height: "{spacing.action-height}"
    width: "100%"
  button-primary-disabled:
    backgroundColor: "{colors.chalk-line}"
    textColor: "{colors.worn-muted}"
  button-secondary:
    backgroundColor: "transparent"
    textColor: "{colors.chalk-paper}"
    typography: "{typography.title-medium}"
    height: "{spacing.action-height}"
    width: "100%"
  input:
    backgroundColor: "{colors.bench-card}"
    textColor: "{colors.chalk-paper}"
    typography: "{typography.body-large}"
    rounded: "{rounded.radius}"
    padding: "16px"
  card:
    backgroundColor: "{colors.bench-card}"
    textColor: "{colors.chalk-paper}"
    rounded: "{rounded.radius}"
    padding: "{spacing.card-padding}"
  status-chip:
    backgroundColor: "{colors.bench-card}"
    typography: "{typography.label-small}"
    rounded: "{rounded.chip}"
    padding: "6px 10px"
  tab-bar:
    backgroundColor: "{colors.floor-charcoal}"
    textColor: "{colors.worn-muted}"
    typography: "{typography.tab-label}"
    height: "64px"
  tab-bar-selected:
    textColor: "{colors.signal-lime}"
  option-row:
    backgroundColor: "{colors.bench-card}"
    textColor: "{colors.chalk-paper}"
    rounded: "{rounded.radius}"
    padding: "12px 16px"
---

# Design System: Weekset

## Overview

**Creative North Star: "The Training Log"**

Weekset looks like a coach's notebook left open on a dark gym floor. Each
page is one hour. The time is the headline, written large in chalk. Under it,
in a quieter hand, are who it's with and what happened. Everything else stays
out of the way. The PT writes this log between sets, often holding the phone
in one hand, so the system is built for reading at a glance and acting with
the thumb: a few sizes, one accent, and wide, honest touch targets.

The log is a record, not a storefront. Nothing in the system sells: no
class-catalog grids, studio photo cards, price chips, or star ratings. A row
shows an hour and a status, never a pitch. The palette is dark only, a single
charcoal room with no light theme to keep in step with it.

Restraint carries the voice. The UI uses the same plain, short sentences as
the app's text, set in the platform's own face. Lime is a single mark of
attention, like the one lit bar in the week mark. Surfaces are told apart by
tone and a hairline edge, not by shadow.

**Key Characteristics:**
- Dark only: charcoal floor, chalk-paper type, one lime accent.
- The hour is the largest text on any schedule row.
- Flat surfaces separated by tone and a 1px chalk line; no shadows.
- One 12px corner radius across cards, fields, buttons, and rows.
- System type (SF Pro / Roboto) at a small, fixed set of sizes.
- Status is always a word plus an icon, never color alone.

## Colors

A single dark room: three charcoal tones for depth, two chalk tones for type,
and two signal colors that each mean one thing.

### Primary
- **Signal Lime** (#C6F135): The one accent. Primary button fill, focused
  field border, cursor, the selected tab, the Confirmed status, the word
  "Current" in a switcher, and the lit bar in the week mark. Text on lime is
  always Floor Charcoal.

### Secondary
- **Warning Clay** (#E7A48A): Error and refusal only: field error borders,
  the theme's `error` role, and the Declined status. Never decorative.

### Neutral
- **Floor Charcoal** (#121417): Scaffold background, tab bar, text on lime,
  the week mark's tile.
- **Bench Card** (#1C2128): Every raised surface: cards, inputs, chips,
  option rows, empty states.
- **Chalk Line** (#2C323A): 1px borders on every card, field, and chip; the
  disabled button fill.
- **Chalk Paper** (#F4F1EA): Primary text, headlines, the hour, secondary
  button labels, the Completed status.
- **Worn Muted** (#A39E93): Supporting text, field labels and hints,
  unselected tabs, eyebrows, the Requested and Cancelled statuses.

### Named Rules

**The One Lit Bar Rule.** A screen has one lime focal point, the way the week
mark has one lit bar. If two lime elements fight for attention, one of them is
wrong.

**The Warm Chalk Rule.** Type is Chalk Paper, never pure white. Muted type is
the warm Worn Muted, never a cool gray.

## Typography

**UI Font:** The platform system face (SF Pro on iOS, Roboto on Android). No
brand face is bundled. Character comes from weight and size, not from the
family.

Every emphasized role uses weight 600; body text uses the regular weight.
There is no bold (700) and no light weight in the system.

### Hierarchy
- **Display** (600, 32px, 1.15): The welcome headline and the bare app name.
  Once per screen at most.
- **Headline Medium** (600, 28px, 1.2): Screen titles ("Log in", "Account
  ready") and, most importantly, **the hour** on every schedule row, timetable
  row, and home session.
- **Title Large** (600, 20px): The center name in the context header.
- **Title Card** (600, 18px): Empty-state titles.
- **Title Medium** (600, 16px): Card primary lines, option titles, and all
  button labels.
- **Body Large** (400, 16px, 1.4): Lead paragraphs under a title, and field
  input text.
- **Body Medium** (400, 14px, 1.4): Supporting lines, branch names, field
  labels. Worn Muted.
- **Label Small** (600, 13px): Status chip labels, the "Current" marker,
  footnotes.
- **Eyebrow** (600, 13px, 1.2–1.4px tracking): The center name above a
  welcome or paused headline. Worn Muted. The only tracked text.
- **Tab Label** (600, 11px): Bottom tab labels. The floor; nothing smaller.

### Named Rules

**The Hour Is the Headline Rule.** On any row that represents a slot of
time, the time is set at Headline Medium (28px) and is the largest text on
the row. The person, branch, or status sits under it or beside it, smaller.

## Layout

- **Gutter:** 24px on both sides of every screen. Full-screen flows (welcome,
  locked, suspended) push the content down with a 48–72px top inset and pin
  their actions to the bottom with a spacer.
- **Card padding:** 16px inside cards; 24px inside empty states.
- **Rhythm:** 4px between a time and its subtitle, 8px between stacked rows
  and between a label and its field, 12px between a headline and its lead
  paragraph.
- **Actions:** Full-width, 48px tall, stacked: the primary button above the
  secondary.
- **Navigation:** A 64px bottom tab bar on a Floor Charcoal surface, inside
  the bottom safe area. Three role shells (client, trainer, center) share it.
- **Phones only:** No tablet or wide layout exists yet; everything is a
  single column.

## Elevation & Depth

Flat. There are no shadows anywhere in the system. Depth comes from tone:
Bench Card sits on Floor Charcoal, and a 1px Chalk Line border marks every
surface edge.

**Shadow Vocabulary:** none.

### Named Rules

**The Chalk Edge Rule.** A surface is lifted by a 1px Chalk Line border and
one step of tone, never by a drop shadow or a glow.

## Shapes

- **One radius (12px)** for cards, inputs, buttons, option rows, and empty
  states. Ink ripples clip to the same 12px.
- **Pill (20px)** only for status chips.
- **The week mark** is a rounded tile (22% of its size) holding seven
  rounded bars of different heights; the fourth bar is lime. It is the app
  icon and the splash.
- Borders are always 1px.

## Components

### Buttons
Primary is a lime slab; secondary is just a word.
- **Primary:** Signal Lime fill, Floor Charcoal label (600, 16px), 12px
  radius, full width, 48px tall. Disabled turns Chalk Line with a Worn Muted
  label. One per screen.
- **Secondary:** No fill or border, Chalk Paper label (600, 16px), full
  width, 48px tall. For sign out, create account, and the way back.

### Inputs
A labeled card field.
- A Worn Muted label (Body Medium) sits 8px above the field. The hint is an
  example, never the label.
- Bench Card fill, 1px Chalk Line border, 12px radius, 16px padding, Chalk
  Paper text at 16px, lime cursor.
- Focus: the border turns Signal Lime. Error: the border turns Warning Clay.

### Cards (Session Card)
One hour on the shared week.
- Bench Card on a 1px Chalk Line, 12px radius, 16px padding, full-row ripple.
- Left: the time (Title Medium in the compact card, Headline Medium on
  schedule rows) over a Worn Muted subtitle. Right: a status chip.

### Status Chips
The status is a word and an icon, both in the status color, on a Bench Card
pill with a Chalk Line edge (6px × 10px padding, 16px icon, 6px gap).
- Requested: schedule icon, Worn Muted.
- Confirmed: check-circle outline, Signal Lime.
- Declined: block, Warning Clay.
- Cancelled: close, Worn Muted.
- Completed: task-alt, Chalk Paper.

### Navigation (Tab Bar)
Floor Charcoal, 64px, equal-width tabs, icon over an 11px label. The selected
tab is lime in both icon and label; the others are Worn Muted. No indicator
pill and no top border.

### Option Row (Switcher)
A full-width Bench Card row (at least 56px tall, 12px × 16px padding, 8px
apart) with a title, optional subtitle, and the word **Current** in lime on
the selected row. Used for switching between centers and branches.

### Empty State
A quiet card: Bench Card, Chalk Line, 24px padding, a Title Card heading and
a Worn Muted sentence saying what will appear and when.

### Context Header
The center name (Title Large) with the branch under it (Body Medium, Worn
Muted) when the role belongs to a branch.

### Week Mark (signature)
Seven days as seven bars on a charcoal tile, one of them lime. The app's only
mark, used for the icon and the splash.

## Do's and Don'ts

### Do:
- **Do** set the hour at 28px / 600 Chalk Paper on every row that represents
  a slot of time.
- **Do** keep one Signal Lime (#C6F135) focal point per screen, with Floor
  Charcoal (#121417) text on it.
- **Do** separate surfaces with Bench Card (#1C2128) and a 1px Chalk Line
  (#2C323A) border.
- **Do** give every action at least 48px of height, full width at the bottom
  of the screen.
- **Do** show status with a word and an icon together.
- **Do** use the 24px gutter and the single 12px radius.

### Don't:
- **Don't** build a booking marketplace: no class-catalog grids, studio photo
  cards, price chips, or star ratings.
- **Don't** add a light theme or a light surface; the app is dark only.
- **Don't** use drop shadows, glows, or gradients to lift a surface.
- **Don't** use pure white or cool gray type; use Chalk Paper (#F4F1EA) and
  Worn Muted (#A39E93).
- **Don't** use Warning Clay (#E7A48A) for anything but errors and declines.
- **Don't** set text below 11px or use weights other than 400 and 600.
