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
    letterSpacing: "0.4px"
  tab-label:
    fontFamily: "system-ui (SF Pro on iOS, Roboto on Android)"
    fontSize: "13px"
    fontWeight: 600
rounded:
  radius: "12px"
  chip: "20px"
  choice: "24px"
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
    backgroundColor: "{colors.bench-card}"
    textColor: "{colors.chalk-paper}"
    typography: "{typography.title-medium}"
    rounded: "{rounded.radius}"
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
  status-chip-confirmed:
    backgroundColor: "{colors.signal-lime}"
    textColor: "{colors.floor-charcoal}"
  choice-pill:
    backgroundColor: "{colors.bench-card}"
    textColor: "{colors.chalk-paper}"
    rounded: "{rounded.choice}"
  choice-pill-selected:
    backgroundColor: "{colors.signal-lime}"
    textColor: "{colors.floor-charcoal}"
  tab-bar:
    backgroundColor: "{colors.floor-charcoal}"
    textColor: "{colors.worn-muted}"
    typography: "{typography.tab-label}"
    padding: "14px 0"
  tab-bar-selected:
    textColor: "{colors.chalk-paper}"
  option-row:
    backgroundColor: "{colors.bench-card}"
    textColor: "{colors.chalk-paper}"
    rounded: "{rounded.radius}"
    padding: "16px"
---

# Design System: Weekset

## Overview

**Creative North Star: "The Training Log"**

Weekset looks like a coach's notebook left open on a dark gym floor. Each
page is one hour. The time is the headline, written large in chalk. Under it,
in a quieter hand, are who it's with and what happened. Everything else stays
out of the way. The trainer writes this log between sets, often holding the
phone in one hand, so the system is built for reading at a glance and acting
with the thumb: a few sizes, one accent, and wide, honest touch targets.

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
- Session status is always a word plus an icon, never color alone.

## Colors

A single dark room: three charcoal tones for depth, two chalk tones for type,
and two signal colors that each mean one thing.

### Primary
- **Signal Lime** (#C6F135): The one accent. As a fill: the primary button,
  the Confirmed chip, and the selected day or choice. As a small mark: the
  eyebrow, the dot under the open tab, text links, a short word such as
  "Selected" or "New", the focused field border, the cursor, and the lit bar
  in the week mark. Text on lime is always Floor Charcoal.

### Secondary
- **Warning Clay** (#E7A48A): Something went wrong, was refused, or ends:
  errors, the Declined, Late cancel and No-show statuses, "Paused" and "Not
  saved", and a link that removes or ends something. Never decorative.

### Neutral
- **Floor Charcoal** (#121417): Page background, tab bar, text on lime,
  the week mark's tile.
- **Bench Card** (#1C2128): Every raised surface: cards, inputs, chips,
  the second button, option rows, empty states.
- **Chalk Line** (#2C323A): 1px borders on every card, field, and chip; the
  disabled button fill.
- **Chalk Paper** (#F4F1EA): Primary text, headlines, the hour, second
  button labels, the open tab, the Completed status.
- **Worn Muted** (#A39E93): Supporting text, field labels and hints,
  unselected tabs, section labels, the Requested and Cancelled statuses.

### Named Rules

**The One Lit Bar Rule.** A screen has one lime action, the way the week mark
has one lit bar. The second action is a card, never lime. Other lime stays
small or marks a state. If two lime elements fight for attention, one of them
is wrong.

**The Warm Chalk Rule.** Type is Chalk Paper, never pure white. Muted type is
the warm Worn Muted, never a cool gray.

## Typography

**UI Font:** The platform system face (SF Pro on iOS, Roboto on Android). No
brand face is bundled. Character comes from weight and size, not from the
family.

Every emphasized role uses weight 600; body text uses the regular weight.
There is no bold (700) and no light weight in the system.

### Hierarchy
- **Headline Medium** (600, 28px, 1.2): Screen titles ("Log in", "Account
  ready") and, most importantly, **the hour** on every schedule row, timetable
  row, and home session.
- **Title Large** (600, 20px): A load or a change that leads a row, where
  there is no hour.
- **Title Card** (600, 18px): Empty-state titles.
- **Title Medium** (600, 16px): Card primary lines, option titles, and all
  button labels.
- **Body Large** (400, 16px, 1.4): Lead paragraphs under a title, and field
  input text.
- **Body Medium** (400, 14px, 1.4): Supporting lines, branch names, field
  labels. Worn Muted.
- **Label Small** (600, 13px): Status chip labels, section labels, and the
  short word at the end of a row.
- **Eyebrow** (600, 13px, 0.4px tracking): The line above a page title, in
  capitals: the center, or what the page belongs to. Signal Lime. The only
  tracked text.
- **Tab Label** (600, 13px): Bottom tab labels.

Two sizes sit outside the scale: 15px in a choice pill, and 11px for the
weekday in the day picker. 11px is the floor; nothing smaller.

### Named Rules

**The Hour Is the Headline Rule.** On any row that represents a slot of
time, the time is set at Headline Medium (28px) and is the largest text on
the row. The person, branch, or status sits under it or beside it, smaller.

## Layout

- **Gutter:** 24px on both sides of every screen. Content starts at the top and
  scrolls; the actions stay pinned at the bottom, in the thumb zone.
- **Card padding:** 16px inside cards; 24px inside empty states.
- **Rhythm:** 8px between stacked rows, between a label and its field, and
  between the eyebrow, the title and its lead paragraph. 12px between the hour
  and the text beside it. 16px between the page header and the first row.
- **Actions:** Full-width, 48px tall, stacked: the primary button above the
  second action.
- **Navigation:** A bottom tab bar on a Floor Charcoal surface, inside the
  bottom safe area. Three role shells (client, trainer, center) share it.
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
- **Pill** for status chips (20px), and for the day picker and choice pills
  (24px).
- **The week mark** is a rounded tile (22% of its size) holding seven
  rounded bars of different heights; the fourth bar is lime. It is the app
  icon, and it shows while the app restores a session.
- Borders are always 1px.

## Components

### Buttons
Primary is a lime slab; the second action is a card; a smaller choice is a word.
- **Primary:** Signal Lime fill, Floor Charcoal label (600, 16px), 12px
  radius, full width, 48px tall. Disabled turns Chalk Line with a Worn Muted
  label. One per screen.
- **Second action:** Bench Card fill, 1px Chalk Line border, Chalk Paper label
  (600, 16px), 12px radius, full width, 48px tall. Never lime.
- **Text link:** No fill or border, a Signal Lime label (600, 16px), 48px
  tall, aligned to the start. For a way back or a smaller choice. Warning Clay
  when it ends something.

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
- Left: the hour (Headline Medium). Beside it: the person (Title Medium) over
  a Worn Muted line. Right: a status chip.
- With large text or on a narrow phone, the three sit under each other.

### Status Chips
The status is a word and an icon in one color, on a Bench Card pill with a
Chalk Line edge (6px × 10px padding, 16px icon, 6px gap). Confirmed is the one
filled chip.
- Requested: schedule icon, Worn Muted.
- Confirmed: check-circle outline, Floor Charcoal on a Signal Lime fill.
- Coming (the client said yes): check-circle outline, Signal Lime.
- Declined: block, Warning Clay.
- Cancelled: close, Worn Muted.
- Late cancel: timer-off, Warning Clay.
- No-show: person-off, Warning Clay.
- Completed: task-alt, Chalk Paper.
- Cover (another trainer has the session): swap, Worn Muted.

### Navigation (Tab Bar)
Floor Charcoal with a 1px Chalk Line on top. Equal-width tabs, each a 13px
label and no icon. The open tab has a Chalk Paper label with a 6px lime dot
under it; the others are Worn Muted.

### Day Picker and Choice Pills
Bench Card pills, 24px radius, at least 48px wide and tall. The selected one is
filled Signal Lime with Floor Charcoal text.

### Option Row (Switcher)
A full-width Bench Card row (at least 56px tall, 16px padding, 8px apart) with
a title and an optional subtitle. The selected row has a Signal Lime border and
the word **Selected** in lime. Used for switching between centers and branches,
and for settings.

### Empty State
A quiet card: Bench Card, Chalk Line, 24px padding, a Title Card heading and
a Worn Muted sentence saying what will appear and when.

### Page Header
An eyebrow, the title (Headline Medium), and one Worn Muted sentence when it is
needed. For a trainer or a manager the eyebrow names the center and the branch.

### Week Mark (signature)
Seven days as seven bars on a charcoal tile, one of them lime. The app's only
mark, used for the icon and while the app restores a session.

## Do's and Don'ts

### Do:
- **Do** set the hour at 28px / 600 Chalk Paper on every row that represents
  a slot of time.
- **Do** keep one Signal Lime (#C6F135) action per screen, with Floor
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
- **Don't** use Warning Clay (#E7A48A) for anything but errors, refusals, and
  what ends or was missed.
- **Don't** set text below 11px or use weights other than 400 and 600.
