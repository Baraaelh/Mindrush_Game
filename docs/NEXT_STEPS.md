# MindRush: status and next steps

Handoff note so any session can continue where the last one stopped.

## Status (5 Dec 2026)

| Milestone | State |
|---|---|
| M1 Foundation, design system | Merged |
| M2 Solo game | Merged |
| M3 Accounts, profile, settings (Firebase Auth + Firestore), web support | Merged |
| M4 Private rooms (free plan, Firestore only) | PR #5 open, ready for review and device testing |
| M5 XP, coins, missions, leaderboard | Not started |
| M6 Release prep | Not started |

Firebase project: `mindrush-dev`, **Spark (free) plan**. Firestore, Anonymous and Google sign-in are set up, and rules are deployed.

## Decision: no paid plan (done)

The owner will not upgrade to Blaze, so rooms run on Firestore alone (`FirestoreRoomsRepository`, `RoomLogic`) with strict rules. `functions/` is kept as an optional Blaze variant.

Remaining for M4: deploy the rules (`firebase deploy --only firestore:rules`), then test with two real devices. Then merge PR #5.

Known gap: if the host closes the app, the others can play the current match to the end (any member advances), but nobody can start a rematch. A later fix: let the earliest member claim host when the host's member doc is gone or stale.

## After that

- **M5:** XP, levels, coins, daily reward, missions, weekly and all-time leaderboard. Without a server, client writes are limited by rules (per-match caps, allowed increments, rate limits); the leaderboard is not fully cheat-proof. Decide caps with the owner.
- **M6:** signed release build, app icon and store assets, privacy policy and terms pages, App Check, a separate production Firebase project, Firebase Hosting for the web build, and invite links that open a room directly.

## Costs to know

- Google Play developer account: 25 USD once.
- Apple App Store: 99 USD per year, and a Mac is needed.
- Web hosting on Firebase Hosting: free on Spark.
