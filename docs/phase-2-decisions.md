# Phase 2 decisions

The product and design questions that were open when Phase 2 was built, and what
the app does now. Each one can be changed. Where the design and the API did not
agree, the API won.

## Joining and accounts

- An invite works once, for seven days. A used or expired link says "Ask for a new link".
- Links open the app with `weekset://`. `https` links need a domain first.
- A trainer or manager who opens a client's invite is told that only a client can join.
- "Sessions left today" is not on Add client. The trainer sets the balance on the client's page after the client joined.
- Drafts belong to one person. Signing out with unsent work asks first, then deletes it. A session that the API ends keeps it.
- Manager and center registration stays hidden behind `SHOW_CENTER_ROLES`.

- Firebase signs people in, as in STRAOUR: email and password, Google, and Apple on an iPhone. The API stores no password.
- Somebody new from Google or Apple chooses a role before anything else. Their name is filled in.
- An invite never joins by itself. After Google the client still taps "Join".
- A password reset goes through Firebase's own web page. The app never says if an email has an account.
- When the API cannot check a sign-in, the app says "No connection" and keeps the person signed in.

## The week

- A client cannot ask for an hour that has already started.
- Trainers pick a cancel limit of 2, 6, 12, 24 or 48 hours.
- Saving weekly hours publishes them at once. "Close" on one hour closes only that date.
- Requests are listed under today's sessions, because they can be for any day.
- A cancelled session leaves Today and the week. A client still sees one that the trainer cancelled, on Home and in the week.
- A client reads the trainer's cancel rule above the balance, not only when they cancel.
- The rule can be "until the session starts". Then no cancel is late.
- A trainer can cancel a session that has started, for an hour that did not happen. It uses no session.
- When a client asks to move a session, the old hour stays booked until the trainer answers. The new hour is held too. One request at a time.
- A client can ask to move until the session starts, also after the cancel limit. The trainer decides, and moving uses no session.
- A client who asked before the cancel limit can cancel for free until the trainer answers. After a no, the normal rule counts.
- A move request ends when the old session or the new hour starts, whichever is first. The old session then stays.
- A trainer cannot set, skip or move a client's date for them. The API has no way to do it yet.

## Session log and solo day

- A log can be written once the session has started. It begins with the client's last log.
- Every change is kept on the phone first. Without a signal it is sent later.
- If the log changed elsewhere, the trainer chooses which one is right. Nothing is replaced silently.
- A solo day never uses a session. It is "Done" only when the client finishes the day, not after the first set.
- Plank counts seconds and farmer carry counts steps.

## Reminders and alerts

- Only clients get reminders from the phone. A trainer's reminder would show a client's name on a locked screen.
- The app asks about reminders once, after the first confirmed session.
- Push stays off until a build has the Firebase values.

## Managers

- When a trainer leaves, each of their clients gets a new trainer or has the sessions cancelled. The manager decides for each client.
- A trainer who covers a session reads the client's goal and limits only if the client says yes.
- "Ask again" for a client's answer is not in the app. The API does not support it.

## Language

- Bahasa Indonesia uses "kamu". Manager and center pages are in English.
- A crash report holds the error type and the place in the code, never the message.

## Before the pilot

These need the owner or a real phone.

- [ ] A domain for invite and password links, and hosting for the API
- [ ] A Firebase project with email, Google and Apple turned on. It also sends the password emails
- [ ] Apple and Google accounts, the signing key, and the iOS push entitlement
- [ ] Demo loops for the movements, with a licence or our own recording
- [ ] A trainer reads the Indonesian words and confirms the 12-hour limit
- [ ] The club manager approves the pilot
- [ ] A check on a real iPhone and Android phone: push, reminders, lost signal, VoiceOver and TalkBack.
      In the iOS simulator the screen reader positions were wrong after a page changed under another one.
