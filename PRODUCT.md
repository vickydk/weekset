# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

One branded look on both Android and iOS (the dark gym theme), not per-OS
control sets. Each OS still gets its duties: safe-area and window insets,
system Back on Android and edge-swipe back on iOS, Reduce Motion / Remove
animations, and system text scaling.

## Users

Weekset serves a PT and their clients. A PT can start alone, in a workspace
they own, or belong to a fitness center with many PTs, where the center grants
roles. At one center a client has exactly one trainer.

- **PT (primary).** The trainer on the gym floor, between or right after
  sessions. Their job is to publish open hours, confirm or decline requests,
  and write the session record (note, sets, load) quickly. When roles
  conflict, design favors the PT's moment.
- **Client.** Checks their week, requests an open hour (once or repeated for
  eight weeks, skipping a date), reads their own session log, and follows a
  solo day the PT assigned.
- **Manager and center super admin.** Setup roles: branches, invites, people,
  assigning a PT to a client. Operational tools, used less often.

## Product Purpose

Weekset is the shared week between a trainer and a client, and first of all
the trainer's record of every session. Scheduling exists to produce that
record: each finished hour carries its note, sets, and load, which the client
can read but never edit. Success is a PT who logs every session without
friction and a client who can see what they did and what comes next.

## Positioning

Not a class marketplace or booking app. Weekset is the record a PT keeps of
one client's training, inside one center, with the week built around it.
Workout notes stay between the client and their trainer; the branch
timetable shows hours without the workout note.

## Operating Context

- Used on phones on the gym floor, often one-handed, between sets or
  sessions.
- A PT without a center registers and lands on Today. A client joins with an
  invite from their PT, a manager, or the center, and has no menu before that.
  Invites work once, for seven days.
- Notifications stay in the app (schedule updates open the session they
  belong to).
- A center can have several branches; a PT belongs to a branch.

## Capabilities and Constraints

- Phase 1: access (email and password, invites, roles), the shared week
  (open/closed hours, requests, fixed week), the session log, and the solo
  day (one of twelve movements, played as a silent loop).
- Three navigation shells: client, trainer, center. One theme.
- Flutter, Android and iOS only. No web or desktop.
- Later phases, out of scope now: payments, chat, body metrics, wearables, a
  second center.
- Terminology: PT, client, manager, center, branch, open hour, closed hour,
  request, fixed week, session, session log, note, sets, load, solo day,
  movement, invite code.

## Brand Commitments

- Name: Weekset.
- Visual tokens already committed: charcoal `#121417`, paper `#F4F1EA`, lime
  `#C6F135` (the one accent). Dark gym theme.
- Voice: plain, short, declarative sentences that state what happens
  ("Access stops at this center.", "The code works once, for seven days.").
  No exclamation, no hype.

## Evidence on Hand

- Shipped screens and copy in `lib/`, catalogued in Widgetbook
  (`lib/widgetbook.dart`).
- Product scope lives on the Weekset Notion page linked in `AGENTS.md`.
- "HARBOR CLUB" in the welcome screen is a placeholder center name, not a
  real customer. No testimonials, metrics, or real center data exist; do not
  invent them.

## Product Principles

1. The session record is the product; every flow should make logging it
   faster for the PT.
2. Private by default: notes stay between one client and one trainer.
3. Read-only where it should be: the client reads the record, never edits it.
4. Nothing appears before access is granted; locked states say why plainly.
5. Stay in phase: no feature from a later phase leaks into the current one.

## Accessibility & Inclusion

No formal standard has been set. The baseline below comes from the theme
and the platform duties above, not from a stated user need.

- Touch targets at least 48 dp / 44 pt; primary actions are 48 high.
- Text follows the system font scale; check layouts at large sizes.
- Honor reduced-motion settings on both OSes.
