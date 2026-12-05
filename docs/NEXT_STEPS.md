# MindRush: status and next steps

Handoff note so any session can continue where the last one stopped.

## Status (5 Dec 2026)

| Milestone | State |
|---|---|
| M1 Foundation, design system | Merged |
| M2 Solo game | Merged |
| M3 Accounts, profile, settings (Firebase Auth + Firestore), web support | Merged |
| M4 Private rooms | **PR #5 open, needs rework (see below)** |
| M5 XP, coins, missions, leaderboard | Not started |
| M6 Release prep | Not started |

Firebase project: `mindrush-dev`, **Spark (free) plan**. Firestore, Anonymous and Google sign-in are set up, and rules are deployed.

## Decision: no paid plan

The owner will not upgrade to Blaze (it needs a card) and wants the game free. Cloud Functions therefore cannot be deployed. PR #5 currently runs rooms on Cloud Functions (`functions/`); it works only on the local emulator.

## Next task: rework M4 to host-authoritative rooms on Spark

Keep everything from PR #5 that is not server-specific: screens, `RemoteGameEngine` projection, `RoomSessionController`, tests and fakes. Replace the transport.

1. **New `FirestoreRoomsRepository`** (implements `RoomsRepository`) that writes Firestore directly, using client transactions:
   - `create`: generate a code; create `roomCodes/{code}`, `rooms/{id}` and `members/{uid}` in one transaction.
   - `join`: look up `roomCodes/{code}` (rules: readable by any signed-in user, `get` only, no `list`); add a member doc.
   - `setReady`, `leave`: own member doc only.
2. **Host runs the match** (a `HostDirector` active only on the host's device):
   - picks questions from the bundled bank (`AssetQuestionRepository`) and writes `questionIds` and option orders to the room, so a new host can take over;
   - drives phase changes (countdown → question → reveal → next/finished) with `stateVersion`-guarded transactions;
   - at reveal, reads `answers` for the round, computes points with `StandardScoring`, and writes `reveal` and member scores.
3. **Players** create `rooms/{id}/answers/{round}_{uid}` once. Rules enforce: own uid; room phase is `question` and `round` matches; `request.time <= deadline + grace`; create only (no update). The response time is the client's, clamped by the host.
4. **Host handover**: if the host leaves, or `hostLastSeen` (heartbeat every ~5 s) is older than ~15 s, the earliest-joined member claims host in a transaction.
5. **Rules rewrite** for rooms (who may write which fields, in which phase) and emulator rules tests for each.
6. **Keep `functions/`** in the repo, marked as optional: if Blaze is ever enabled, switch `AppServices` back to `FirebaseRoomsRepository`.
7. Update `docs/firebase-setup.md`: rooms work on the free plan; no deploy step besides rules.

Accepted trade-off: the host's device knows the answers (fine for private rooms among friends).

## After that

- **M5:** XP, levels, coins, daily reward, missions, weekly and all-time leaderboard. Without a server, client writes are limited by rules (per-match caps, allowed increments, rate limits); the leaderboard is not fully cheat-proof. Decide caps with the owner.
- **M6:** signed release build, app icon and store assets, privacy policy and terms pages, App Check, a separate production Firebase project, Firebase Hosting for the web build, and invite links that open a room directly.

## Costs to know

- Google Play developer account: 25 USD once.
- Apple App Store: 99 USD per year, and a Mac is needed.
- Web hosting on Firebase Hosting: free on Spark.
