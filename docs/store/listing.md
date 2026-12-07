# Google Play listing

Paste these into Play Console → Grow → Store presence → Main store listing. Add Arabic as a second language with "Add translations".

Assets in this folder:

| Field | File |
|---|---|
| App icon (512×512) | `play-icon-512.png` |
| Feature graphic (1024×500) | `feature-graphic-en.png` / `feature-graphic-ar.png` |
| Phone screenshots (1080×1920) | `screenshots/en/*.png` / `screenshots/ar/*.png` |

To regenerate them after UI changes: `fvm flutter test tool/store_assets_test.dart --update-goldens` in `app/`.

## English (en-US)

**App name** (30 max)
```
MindRush: Trivia Challenge
```

**Short description** (80 max)
```
Fast trivia rounds, private rooms with friends, missions and weekly rankings.
```

**Full description**
```
Think fast. Answer faster.

MindRush is a quick-fire trivia game in English and Arabic. Every question is on the clock, so the faster you answer, the more points you score.

PLAY YOUR WAY
• Solo rounds: pick a category and difficulty and chase your best score.
• Private rooms: create a room, share the 6-letter code and play live with friends.

KEEP GROWING
• Earn XP and level up with every match.
• Daily reward and daily missions.
• Weekly and all-time leaderboards.

MAKE IT YOURS
• Spend the coins you earn on new avatars and animated frames.
• No real-money purchases and no ads.

BUILT FOR BOTH LANGUAGES
• Full Arabic and English support, with right-to-left layout.

Play as a guest in seconds, or sign in with Google to keep your progress on every device.
```

## Arabic (ar)

**App name**
```
MindRush: تحدّي المعلومات
```

**Short description**
```
جولات أسئلة سريعة، غرف خاصة مع أصحابك، مهام يومية وترتيب أسبوعي.
```

**Full description**
```
فكّر بسرعة، وجاوب أسرع.

MindRush لعبة أسئلة سريعة بالعربي والإنجليزي. كل سؤال عليه وقت، وكل ما جاوبت أسرع، أخذت نقاط أكثر.

العب بطريقتك
• جولات فردية: اختر الفئة والصعوبة وحاول تكسر رقمك.
• غرف خاصة: أنشئ غرفة، شارك الكود المكوّن من 6 أحرف، والعب مباشرة مع أصحابك.

تطوّر باستمرار
• اجمع نقاط الخبرة وارفع مستواك مع كل جولة.
• مكافأة يومية ومهام يومية.
• ترتيب أسبوعي وترتيب عام.

خلّيها على ذوقك
• اصرف الكوينز اللي تجمعها على أفاتارات وإطارات جديدة.
• بدون شراء بفلوس حقيقية وبدون إعلانات.

مصممة للغتين
• دعم كامل للعربية والإنجليزية مع واجهة من اليمين لليسار.

العب كضيف خلال ثوانٍ، أو سجّل بحساب Google لتحفظ تقدّمك على كل أجهزتك.
```

## Store settings

- **Category:** Game → Trivia
- **Tags:** Trivia, Quiz, Multiplayer, Casual
- **Contact email:** the support address (also in `app/lib/core/config/app_links.dart`)
- **Website:** `https://mindrush-dev.web.app`
- **Privacy policy URL:** `https://mindrush-dev.web.app/privacy.html`

## App content answers (Policy → App content)

| Section | Answer |
|---|---|
| Privacy policy | `https://mindrush-dev.web.app/privacy.html` |
| Ads | No, the app has no ads |
| App access | All functionality is available without special access (guest play) |
| Content rating | Fill the IARC questionnaire: category "Game", no violence, no sexual content, no gambling or simulated gambling, no real-money purchases. **Users can interact** = Yes (players see each other's nicknames in rooms and leaderboards; there is no chat). Expected rating: Everyone / PEGI 3 |
| Target audience | 13–15, 16–17, 18+ (not under 13). Not designed for children |
| News app | No |
| Government app | No |
| Financial features | None |
| Health | None |
| Account deletion | Yes. URL: `https://mindrush-dev.web.app/delete-account.html` |

## Data safety form

**Does your app collect or share user data?** Yes, it collects. Nothing is shared with third parties (Firebase is a service provider, which doesn't count as sharing).

**Is all data encrypted in transit?** Yes.

**Can users request deletion?** Yes (in app and via the delete-account page).

| Data type | Collected | Optional? | Purpose |
|---|---|---|---|
| Personal info → Name | Yes (Google sign-in name, nickname) | Optional (guest play) | App functionality, Account management |
| Personal info → Email address | Yes (Google sign-in only) | Optional | Account management |
| Personal info → User IDs | Yes (Firebase account ID) | Required | App functionality, Account management |
| App activity → App interactions | Yes (scores, rewards, missions, purchases with coins) | Required | App functionality |
| App activity → Other user-generated content | Yes (nickname, chosen avatar) | Required | App functionality |

Not collected: location, contacts, photos, files, financial info, health, messages, device IDs, web history, crash logs, diagnostics.
