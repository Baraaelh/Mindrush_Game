# MindRush: status and next steps

Handoff note so any session can continue where the last one stopped.

## Status (7 Dec 2026)

| Milestone | State |
|---|---|
| M1 Foundation, design system | Merged |
| M2 Solo game | Merged |
| M3 Accounts, profile, settings (Firebase Auth + Firestore), web support | Merged |
| M4 Private rooms (free plan, Firestore only) | Merged |
| M5 XP, coins, missions, leaderboard | Merged |
| Coin shop (avatars, frames) | Merged |
| Host handover when the host disappears | Merged |
| Music and sound effects | In review: `feat/audio` |
| M6 Release prep (Play) | In progress: `m6/play-release` |

Firebase project: `mindrush-dev`, **Spark (free) plan**. Firestore, Anonymous and Google sign-in are set up, and rules are deployed.

## Decision: no paid plan (done)

The owner will not upgrade to Blaze, so rooms run on Firestore alone (`FirestoreRoomsRepository`, `RoomLogic`) with strict rules. `functions/` is kept as an optional Blaze variant.

M5 is merged and deployed (rules + weekly index).

Host handover (fixed): every member sends a presence heartbeat (`lastSeen`) every 20 s. A player silent for more than 90 s is removed by the host; a silent host is removed by the earliest member still active, who becomes host. The rules check the 90 s against server time (`staleMember`, `validHostChange`).

## M5 design notes

- Every reward is one transaction: an immutable `users/{uid}/rewards/{rewardId}` doc, the user update (`lastRewardId` points at it) and, for matches, `leaderboard/{uid}`. Rules check the amounts against the reward doc, so a claim can't be repeated or inflated.
- Reward ids: room `r_{roomId}_{matchNo}`, solo `m_{nonce}`, daily `d_{day}`, mission `q_{day}_{missionId}`. Days are UTC; weeks start Monday.
- Caps (in `RewardRules` and the rules, keep them in sync): 20 correct per match, score <= 150 per correct, 2000 match XP per day, one match reward per 20 s.
- Room results are checked against the room doc. Solo results can't be verified without a server, so they rely on the caps. The leaderboard is not fully cheat-proof.
- Leaderboard: one doc per player with `score` (all-time) and `week` + `weekScore`; the weekly query needs the composite index in `firebase/firestore.indexes.json`.

## Shop design notes

- 6 free avatars, plus 6 avatars and 6 frames bought with coins (300 to 1,500). The catalog is `Cosmetics` in the app; prices are mirrored in `shopPrices()` in the rules, and a test checks that they match.
- A purchase is one transaction on `users/{uid}`: it appends the item id (`avatar:crown`, `frame:gold`) to `unlocked` and takes its exact price off `coins`. Equipping is a normal profile edit; the rules allow only owned avatars and frames (`avatarKey`, `frameKey`).
- The leaderboard entry must show the profile's own avatar and frame.
- Open the shop from the coin pill (Home, Profile, Missions) or by tapping the avatar on Profile.

## M6 Play release

Done on `m6/play-release`: release signing from `android/key.properties`, INTERNET permission, app name, launcher icons and splash, store icon/feature graphic/screenshots (`app/tool/store_assets_test.dart`), hosted privacy/terms/delete-account pages (`app/web/*.html`, `firebase.json` hosting), in-app links (`AppLinks`), store texts and Data safety answers (`docs/store/listing.md`). The owner's steps are in `docs/play-release.md`.

Support email: `braalhdad701@gmail.com`. Android package: `com.baraaalhaddad.mindrush` (app created in Play Console). Still open: Play account, upload key, SHA-1s in Firebase, closed test.

## Audio notes

- All music and effects are original, synthesized by `app/tool/audio/generate_audio.py` (numpy only). Edit and rerun it to change a sound; output goes to `app/assets/audio/` (WAV, so music loops are gapless on every platform).
- `AudioController` (in `lib/core/audio/`) decides what plays: effects only when *Sound effects* is on, the menu loop or the game loop (`/game`, `/room/game`) when *Music* is on (on by default), nothing while the app is in the background. It retries music after the first tap on the web (autoplay rule).
- Effects: tap (buttons, room answers), correct / wrong / timeout (from `AnswerResolved`), 3-2-1 + go, ticks in the last 5 s, finish fanfare on results screens, coin and level up on claims, purchase in the shop.
- `AudioPlayersBackend` plays through the `audioplayers` package; tests use `SilentAudioBackend`.

## After that

- App Check, a separate production Firebase project, and invite links that open a room directly.

## Costs to know

- Google Play developer account: 25 USD once.
- Apple App Store: 99 USD per year, and a Mac is needed.
- Web hosting on Firebase Hosting: free on Spark.
