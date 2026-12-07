# MindRush: status and next steps

Handoff note so any session can continue where the last one stopped.

## Status (7 Dec 2026)

| Milestone | State |
|---|---|
| M1 Foundation, design system | Merged |
| M2 Solo game | Merged |
| M3 Accounts, profile, settings (Firebase Auth + Firestore), web support | Merged |
| M4 Private rooms (free plan, Firestore only) | Merged |
| M5 XP, coins, missions, leaderboard | PR open (branch `m5/progression`) |
| M6 Release prep | Not started |

Firebase project: `mindrush-dev`, **Spark (free) plan**. Firestore, Anonymous and Google sign-in are set up, and rules are deployed.

## Decision: no paid plan (done)

The owner will not upgrade to Blaze, so rooms run on Firestore alone (`FirestoreRoomsRepository`, `RoomLogic`) with strict rules. `functions/` is kept as an optional Blaze variant.

Remaining for M5: deploy rules and indexes (`firebase deploy --only firestore`), test claims on a device, then merge the M5 PR.

Known gap: if the host closes the app, the others can play the current match to the end (any member advances), but nobody can start a rematch. A later fix: let the earliest member claim host when the host's member doc is gone or stale.

## M5 design notes

- Every reward is one transaction: an immutable `users/{uid}/rewards/{rewardId}` doc, the user update (`lastRewardId` points at it) and, for matches, `leaderboard/{uid}`. Rules check the amounts against the reward doc, so a claim can't be repeated or inflated.
- Reward ids: room `r_{roomId}_{matchNo}`, solo `m_{nonce}`, daily `d_{day}`, mission `q_{day}_{missionId}`. Days are UTC; weeks start Monday.
- Caps (in `RewardRules` and the rules, keep them in sync): 20 correct per match, score <= 150 per correct, 2000 match XP per day, one match reward per 20 s.
- Room results are checked against the room doc. Solo results can't be verified without a server, so they rely on the caps. The leaderboard is not fully cheat-proof.
- Leaderboard: one doc per player with `score` (all-time) and `week` + `weekScore`; the weekly query needs the composite index in `firebase/firestore.indexes.json`.

## After that

- Coin shop (cosmetics such as avatars and frames) so coins have a use.
- Host claim when the host leaves a room.
- **M6:** signed release build, app icon and store assets, privacy policy and terms pages, App Check, a separate production Firebase project, Firebase Hosting for the web build, and invite links that open a room directly.

## Costs to know

- Google Play developer account: 25 USD once.
- Apple App Store: 99 USD per year, and a Mac is needed.
- Web hosting on Firebase Hosting: free on Spark.
