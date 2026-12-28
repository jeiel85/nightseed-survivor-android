# Google Play Store Listing — 잔불의 밤 (Nightseed Survivor)

> 이 파일은 스토어 등록정보의 **저장소 쪽 기록**입니다 (한국어는 v0.39.0 기준, 2026-12-28).
> 실제 등록정보·데이터 보안 양식·콘텐츠 등급·광고 포함 여부는 Play Console에서 따로 고쳐야 반영됩니다.
> 이 파일을 고쳤다고 콘솔이 바뀌지 않습니다. 콘솔에는 한국어 등록정보만 있고, 2026-12-28에 아래 한국어 글과 같은 글을 올렸습니다. 영어 글은 v0.38.0 때의 초안이며 콘솔에 없습니다.

## App Identity

| Field | Value |
|---|---|
| App name | 잔불의 밤 |
| Package | com.nightseed.survivor |
| Category | Games → Action |
| Tags | Survival, Roguelite, Action, Casual |
| Content rating | Everyone 10+ (ESRB) / PEGI 7 / 12세 이상 (KO) |
| Pricing | Free, optional rewarded ads (AdMob), one IAP that removes them (`remove_ads`) |
| Google services | AdMob rewarded ads, Play Games (sign-in, leaderboards, cloud save) — Android build only |
| Min Android | 7.0 (API 24) — AdMob plugin requirement, see CLAUDE.md |
| Target Android | 16 (API 36) |
| Architectures | arm64-v8a + armeabi-v7a |
| Build format | **AAB** (Android App Bundle) — preferred by Play Store |

---

## Upload Asset (release build)

The AAB is built by CI, not locally. Pushing a `v*` tag runs `.github/workflows/android-build.yml`, which attaches these to the GitHub Release:

- `nightseed-survivor-release.aab` — upload this to Play Console
- `nightseed-survivor-release.mapping.txt` — R8 deobfuscation file, upload next to the AAB

Version numbers live in `godot/export_presets.cfg` (`version/name`, `version/code`) and `godot/project.godot` (`config/version`, shown on the credits screen).

- minSdkVersion `24`, targetSdkVersion `36`, arm64-v8a + armeabi-v7a
- Upload-key certificate SHA-256: `b818cf6a71c8d9dee7b83078e05ef88ef1632be93c6c4d71ef07023b00e97105`. The app uses Play App Signing, so the certificate users get is Google's (its SHA-1 is the one registered for the Play Games OAuth client — see CLAUDE.md).
- Permissions: the export preset itself only turns on `VIBRATE` (from v0.38.0). The Google Mobile Ads and Play Games libraries add their own — at least `INTERNET`, `ACCESS_NETWORK_STATE` and `com.google.android.gms.permission.AD_ID`. Read the full list from the built AAB (`aapt2 dump permissions` on the universal APK, or App bundle explorer in Play Console) before answering permission questions in the console.

---

## Korean (ko-KR) ★ Default

### Title (max 30)
```
잔불의 밤
```

### Short description (max 80)
```
5분 생존 액션. 영웅 5명 중 하나를 골라 몰려드는 밤의 군단을 버텨내세요.
```
(43자)

### Full description (max 4000)
```
5분 동안 몰려드는 밤의 군단을 버텨내는 생존 액션 게임입니다.

공격은 저절로 나갑니다. 움직임으로 적을 피하고, 레벨이 오를 때마다 카드를 골라 무기와 패시브를 키웁니다. 마지막 30초에 나타나는 보스까지 버텨내면 승리합니다.

■ 달의 폭발
적을 쓰러뜨리면 달이 찹니다. 달이 다 차면 주인공 둘레에 고리가 생기고, 적 여덟을 고리 안으로 끌어들이면 화면 전체를 치며 터집니다.

■ 무기 5종과 진화
달의 단검, 정령의 구, 화염 위습, 가시 고리, 별의 침. 다섯 무기 모두 정해진 패시브와 함께 키우면 더 강한 무기로 진화합니다.

■ 영웅 5명
방랑자, 정령의 수녀, 사냥꾼, 광전사, 화염술사. 시작 무기와 능력치, 고유 패시브가 다릅니다.

■ 보물 상자
정예와 보스가 떨어뜨립니다. 가진 무기와 패시브가 한꺼번에 1단계, 3단계 또는 5단계 오릅니다.

■ 스테이지 5곳, 난이도 3단계
메아리의 숲, 얼어붙은 황무지, 황혼의 성소, 화염의 협곡, 저주받은 무덤. 일반, 어려움, 악몽 난이도로 도전할 수 있습니다.

■ 판이 끝나도 남는 성장
모은 골드로 영구 강화 5종을 올립니다. 업적 10종을 달성하면 골드를 더 받습니다.

■ 한 손 조작
세로 화면입니다. 화면 어디든 누르면 그 자리에 조이스틱이 나타납니다. 중간에 나가도 이어서 할 수 있습니다.

■ 광고와 구매
무료 게임입니다. 광고는 결과 화면에서 부활이나 골드 2배를 직접 고를 때만 나오고, 보지 않아도 끝까지 할 수 있습니다. '광고 제거'를 한 번 구매하면 광고 없이 같은 보상을 받습니다. 이 보상은 구매 여부와 관계없이 하루 10번까지입니다.

인터넷 연결 없이도 할 수 있습니다. Google Play Games에 로그인하면 스테이지별 순위표와 클라우드 저장을 쓸 수 있습니다.
```

---

## English (en-US)

### Title
```
Nightseed Survivor
```

### Short description
```
5-minute survival action. Carve through endless night hordes with 5 heroes.
```
(75 chars)

### Full description
```
🌙 NIGHTSEED SURVIVOR

Survive five minutes. The horde never stops.

Auto-firing weapons cut down swarms from every direction. Pick your fate from level-up cards, fuse builds, and outlast the boss that arrives for the final 30 seconds. Die, level up your meta, come back stronger.

■ Features

▶ 5 Heroes
Vagrant, Spirit Sister, Hunter, Berserker, Pyromancer. Each starts with a different weapon, stat profile and signature passive.

▶ 5 Weapons + Evolutions
Moon Dagger, Spirit Orb, Fire Wisp, Thorn Ring, Star Needle. Pair the right passive at max level to unlock evolved weapons: Crescent Storm, Eternal Halo.

▶ 8 Enemy Types + Mini-Bosses + Final Boss
Slime, bat, knight, hound, dasher (telegraphed rushes), caster (ranged projectiles), splitter and the smaller copies it spawns on death. A mini-boss appears every minute, the final boss in the last 30 seconds.

▶ 5 Stages
Forest of Echoes, Frozen Wastes, Twilight Sanctum, Inferno Chasm, Cursed Tomb (5 min 30 s).

▶ 3 Difficulties
Normal / Hard / Nightmare — scaling enemy HP, damage, and rewards. Enemies progressively scale with time.

▶ Meta Progression + Achievements
Spend gold on 5 permanent passives. Unlock 10 achievements for bonus rewards.

▶ Mobile-First
Portrait orientation, dynamic floating virtual joystick — touch anywhere on screen to summon it at your finger. One-handed play.

▶ Continue, Leaderboards, Cloud Save
Leave mid-run and pick it up later. Sign in to Google Play Games for per-stage leaderboards and cloud save.

■ Free, No Forced Ads

Plays offline. The only ads are rewarded ads you choose on the result screen (revive, double gold) — the game can be finished without watching any. A single purchase gives the same rewards without ads.

■ Asset Credits

Art: made with OpenAI Codex image generation
Fonts: Pretendard, Galmuri 11 (SIL OFL)
Audio: Procedurally generated (zero external assets)
Engine: Godot Engine 4.7 (MIT)

Source: github.com/jeiel85/nightseed-survivor-android
```

---

## Required Asset Checklist

| Asset | Spec | File | Status |
|---|---|---|---|
| App icon (high-res) | 512×512 PNG | `icon_512.png` | ✅ |
| Feature graphic | 1024×500 PNG/JPEG | `feature_graphic_1024x500.png` | ✅ |
| Phone screenshots ×6 | 1080×1920 (9:16 portrait) | `screenshot_1..6_*.png` | ✅ |
| Privacy policy URL | hosted URL | `https://jeiel85.github.io/nightseed-survivor-android/privacy.html` | ✅ (콘솔에 등록된 주소가 옛 주소인지 확인) |
| App bundle (AAB) | signed release .aab | GitHub Release의 `nightseed-survivor-release.aab` | 태그마다 CI가 생성 |
| Promo video | YouTube URL | — | optional |
| 7-inch tablet screenshots | min 1024px short edge | — | optional |
| 10-inch tablet screenshots | min 1080px short edge | — | optional |

---

## Privacy Policy URL (required)

```
https://jeiel85.github.io/nightseed-survivor-android/privacy.html
```

Source: `godot/web_extras/privacy.html`, copied to the GitHub Pages root (and `/live/`) by CI on every main push.

The address used before the repository was renamed — `https://jeiel85.github.io/nightseed-survivor/privacy.html` — returns 404. If Play Console or the AdMob console still has it, replace it there.

---

## Data Safety Form — what the build does

The form is the account owner's declaration, so the answers are filled in by hand in Play Console. This section records what the Android build really contains, as the basis for those answers. Guidance: [Data safety help](https://support.google.com/googleplay/android-developer/answer/10787469), [Google Mobile Ads SDK data disclosure](https://developers.google.com/admob/android/privacy/play-data-disclosure).

### Does the app collect or share user data? → **Yes**

The game's own code sends nothing to the developer (there is no developer server). The two Google SDKs in the Android build do transmit data, and data handled by SDKs counts for this form.

| Source | What leaves the device | When |
|---|---|---|
| Google Mobile Ads SDK (AdMob, `play-services-ads`) | Advertising ID and other device identifiers, IP address (can be used to estimate approximate location), ad interactions, diagnostics — see Google's disclosure page for the exact data types and purposes | From app start (the SDK initializes and preloads a rewarded ad), and when a rewarded ad is shown |
| Play Games Services (`play-services-games-v2`) | Play Games sign-in (player identity), leaderboard scores, the cloud-save snapshot (gold, upgrades, unlocks, clear records, achievements, selection) | Only while the player is signed in to Play Games |

- Encrypted in transit: yes (both SDKs use HTTPS).
- Account creation inside the app: no (Play Games sign-in is the player's existing Google account).
- Deletion: local save is removed by clearing app data or uninstalling; Play Games data is deleted by the player in the Play Games app settings.
- The consent form (UMP) is asked for before the ads SDK starts. The EU message itself has to be created in AdMob before real ad unit IDs are used (docs/ADMOB_SETUP.md).
- The purchase is handled by Google Play; the app stores only whether it was bought.

### Not collected

Name, email, contacts, photos, files, microphone, camera, precise location, messages, health, financial information, web history.

---

## Content Rating Questionnaire — submitted answers

IARC questionnaire submitted in Play Console on 2026-12-28:

| Question | Answer |
|---|---|
| Violence | Yes: unrealistic fantasy violence against human-looking enemies (casters, knights, an archer), monsters and animals (boar, bat) |
| Blood | Small, rare stains on a sword and a shield; no gore |
| Fear | Scary elements, often (dark, menacing tone); no horror |
| Sexual content | None |
| Profanity | None |
| Drugs / alcohol | None |
| Gambling | None |
| Location data | No (the app requests no location permission) |
| User-generated content | No |
| User-to-user interaction | No (leaderboards show scores only) |
| Personal information sharing | No |
| Digital purchases | Yes (one purchase that removes ads) |
| Unrestricted internet access | No (no browser; only Google's ad and Play Games services) |

**Rating received: Everyone 10+ (ESRB) / PEGI 7 / 12세 이상 (KO).** Australia PG, Brazil 14, Taiwan 15+, Indonesia 15+, Saudi Arabia 12.

Submit the questionnaire again when enemies, blood, fear or purchases change.

---

## Distribution Settings

- **Countries/regions**: All available
- **Pricing**: Free
- **Contains ads**: **Yes** (rewarded ads)
- **Target audience**: decide in Play Console. If the audience includes children, the Families policy applies to the ads SDK configuration — not set up in this build.
- **App availability**: Open testing / Production after review

---

## Submission Checklist (Play Console)

### 1. App setup (one-time)
- [ ] Create new app in Play Console
- [ ] App name: `잔불의 밤`
- [ ] Default language: Korean (ko-KR)
- [ ] App or game: Game
- [ ] Free or paid: Free

### 2. Store listing (Main store listing)
- [ ] App name + short/full description (copy from sections above)
- [ ] App icon → `play_store/icon_512.png`
- [ ] Feature graphic → `play_store/feature_graphic_1024x500.png`
- [ ] Phone screenshots → `play_store/screenshot_1..6_*.png`
- [ ] Privacy policy → `https://jeiel85.github.io/nightseed-survivor-android/privacy.html`
- [ ] App category: Action
- [ ] Tags: Survival, Roguelite, Casual
- [ ] Contact email + (optional) website

### 3. App content (required before publish)
- [ ] **Privacy policy URL** (above)
- [ ] **App access**: Game is fully accessible, no login required (Play Games sign-in is optional)
- [ ] **Ads**: Yes
- [ ] **Content rating**: Complete IARC questionnaire (answers above) → Everyone 10+ / 12세 이상 (KO)
- [ ] **Target audience and content**: Age 13+ (including younger ages brings the Families policy into play for the ads SDK)
- [ ] **News app**: No
- [ ] **COVID-19 contact tracing**: No
- [ ] **Data safety**: declare the AdMob and Play Games data described above
- [ ] **Government apps**: No
- [ ] **Financial features**: No
- [ ] **Health**: No

### 4. Pricing and distribution
- [ ] Free
- [ ] Countries: all
- [ ] Contains ads: Yes

### 5. Release
- [ ] Create **Internal testing** track first
- [ ] Upload AAB: `nightseed-survivor-release.aab` from the GitHub Release of the tag, plus `nightseed-survivor-release.mapping.txt`
- [ ] Release notes: paste `play_store/release_notes/vX.Y.Z.txt`
- [ ] Submit for review

### 6. After approval
- [ ] Promote internal → closed/open testing if desired
- [ ] Or directly to production
- [ ] First review typically 1-3 days for new apps

---

## Notes

- Play App Signing recommended (Google manages signing key, the local keystore becomes the upload key). When enabling, the in-app cert fingerprint changes to the Google-managed one — register both in OAuth providers (e.g., PGS) if you use them.
- Once published, Play Store can be updated by simply pushing a new `v*` tag — CI builds the AAB and you upload to a new release in Play Console.
