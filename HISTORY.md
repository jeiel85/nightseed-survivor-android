# HISTORY.md

## 2026-12-28 (모든 화면을 새 모습으로, v0.42.0)

- 날짜: 2026-12-28
- 작업: 사용자 승인("ㄱㄱ")에 따라 메인 화면 뒤의 화면도 같은 스타일로 바꾸고 아이콘·스토어 이미지를 교체한 뒤 정식 출시하기로 함.
- 변경: 화면 공통 바탕 `MenuPage.gd`, 단추 세 종류(`ButtonStyles.solid/surface/plain`), 색과 판(`UIKit.gd`). 선택·상점·설정·크레딧·스토리를 이 위에 다시 씀. `CodexUI`는 항목이 셋뿐이고 개발용 표현 메모가 보여서 없애고 스토리로 합침.
- 테스트 변경: `verify_ui_wiring.gd`에서 지운 스토리 그림 네 장을 뺌. `screenshot_gallery.gd`에 잠긴 캐릭터 화면을 더함.

## 2026-12-28 (메인 화면을 새로, v0.41.0)

- 날짜: 2026-12-28
- 작업: 사용자가 메인 화면이 조잡하고 AI 티가 난다고 해서 전부 버리고 다시 만듦. 정식 출시는 이 화면이 들어간 뒤로 미룸.
- 변경: `MainMenu.tscn`·`MainMenu.gd` 새 구성, `TitleCamp.gd`와 셰이더 둘(`campfire_light`, `low_flame`), 큰 캐릭터 그림 다섯 장과 모닥불, 송명 글꼴. 언어·크레딧은 `SettingsUI.gd`로 옮김.
- 테스트 변경: `verify_ui_wiring.gd`는 없어진 로고·불티 노드 대신 새 화면의 노드와 그림을 확인. `screenshot_gallery.gd`에 이어하기가 있는 태블릿·긴 폰 화면과 확인 창을 더함.

## 2026-12-28 (실제 광고로 전환, v0.40.0)

- 날짜: 2026-12-28
- 작업: 사용자 승인에 따라 AdMob에 앱과 보상형 광고 단위를 만들고 실제 ID를 넣음. 유럽 규정 동의 메시지("동의하지 않음" 포함)를 만듦. Play 정식 출시용 버전.
- 변경: `config.gd`·`AndroidManifest.xml` 앱 ID, `AdManager.gd` 광고 단위, 개인정보처리방침, `ADMOB_SETUP.md`, 버전 45.
- 주의: AdMob 앱은 "스토어에 없음"으로 등록함. 정식 출시 뒤 스토어를 연결해야 Google이 앱을 심사하고 광고 제한을 푼다.

## 2026-12-27 (광고 제거 구매, v0.39.0)

- 날짜: 2026-12-27
- 작업: 사용자 승인에 따라 광고 제거 1회 구매와 유럽 광고 동의 창을 넣음. 광고는 전처럼 고를 수 있는 보상형뿐이고 ID는 Google 시험용. PR #11.
- 변경: `StorePlugin.java`(Google Play 결제와 UMP), `Shop.gd`(autoload), `AdManager.gd`(동의 뒤에 시작, 구매자는 광고 없이 보상, 하루 10번), `SettingsUI.gd`, 결과 화면 버튼 문구, `verify_shop.gd`, 개인정보처리방침·스토어 문구·`ADMOB_SETUP.md`.
- 발견: `ADMOB_SETUP.md`가 앱 ID를 `config.gd`에서만 바꾸라고 했지만, 실제 빌드에 들어가는 값은 `src/main/AndroidManifest.xml`이라 문서를 고침.
- 결과: 헤드리스 검사와 화면 확인. 실제 구매는 상품 등록 전이라 확인하지 못함.

## 2026-12-27 (그림 · 전투 · 화면 전면 개편, v0.39.0)

- 날짜: 2026-12-27
- 작업: 옛 도트 그림과 밋밋한 전투를 상용 게임 수준으로 다시 만듦. PR #10. 이후 사용자 승인으로 v0.39.0(versionCode 44)에 담아 GitHub와 Play 비공개 테스트에 냄.
- 한 일:
  - 그림: 캐릭터 5, 적 9, 투사체 5, 줍는 것, 바닥 5, 아이콘, 로고 2, 타이틀을 Codex 이미지 생성으로 새로 그림. 프롬프트 원문 `docs/prompts/survivor_v2/`. 크기·필터 규칙은 `docs/ASSET_GUIDE.md`.
  - 전투 효과: `BattleFx.gd` 하나가 불꽃·고리·폭발·피해 숫자·화면 흔들림을 기록으로 들고 두 층에 그림(효과마다 노드를 만들지 않음).
  - 규칙: 치명타, 밀쳐내기, 무기 다섯 종 진화, 진화 재료 안내, 다시 뽑기, 보물 상자, 떨어지는 물건, 무리 습격, 달의 폭발.
  - 화면: HUD, 레벨업, 결과, 메인 메뉴, 선택·상점·설정, 일시정지 버튼. 본문 글꼴 Pretendard.
  - 소리: `scripts/synthesize_audio.py`로 합성한 음악 3, 효과음 14.
- 지운 것: `DeathBurst`, `Starfield`, `MenuBackdrop`, `CharacterShowcase`, `SoundFx`, 옛 바닥 타일과 9-slice 패널, 쓰이지 않던 UI 그림.
- 테스트 변경: `verify_sprite_art.gd`는 "32px 그림이 1:1로 찍힌다"를 확인하던 것이라 새 기준(원본이 보이는 크기보다 작지 않다)으로 다시 씀. `verify_ui_wiring.gd`는 지운 노드·그림을 새 것으로 바꿈. `verify_save_resume.gd`에 상자·진화·달의 폭발과 새 저장 항목을 더함.
- 저장 데이터: `run_flags`에 `chests_opened`, `rerolls_left`, `moon_charge`, `moon_uses` 추가. 없으면 기본값.
- 의존성·권한·광고 변경: 없음.
- PR #10 Codex 리뷰 2건: ① 필살기 버튼이 "공격 버튼 없이 이동 중심" 원칙과 충돌 → 버튼을 없애고 이동으로 쓰게 바꿈(수정). ② 다시 뽑기 버튼이 화면 밖 → 레벨업 카드를 줄여 한 화면에 넣음(수정).
- 결과: CI 헤드리스 검사, 봇 모의전, 소프트웨어 렌더링 화면 확인. **실기기에서는 실행하지 않음.** Android export도 PR에서는 만들지 않음.

## 2026-12-26 (v0.38.0 준비 — 완성도 수정: 이어하기 · 저장 · 클라우드 · 진동 · 문서 정합)

- 날짜: 2026-12-26
- 작업: 2026-12-25 완성도 점검에서 나온 결함을 코드로 하나씩 확인한 뒤 고침. 새 콘텐츠·밸런스·엔진 변경 없음. 버전 0.37.0 (42) → 0.38.0 (43). PR #8로 올렸고 머지·태그·Play 업로드는 하지 않음.
- 고친 것 (결정 배경과 저장 데이터 기록은 `.agent/decisions.md` 2026-12-26):
  - 이어하기: 복원 뒤 `add_xp(0)` 재평가로 공짜 레벨업이 뜨던 것 → 받지 않은 레벨업 수(`pending_level_ups`)만 저장·복원. 무기는 저장된 레벨·진화를 `upgrade()`/`evolve()` 재생으로 복원(`WeaponBase.restore_progress`). 캐릭터 패시브 상태(`CharacterPassive.get_state/apply_state`) 저장. 보스 처치 여부(`boss_defeated`)를 저장해 처치 전이면 보스를 다시 소환(`WaveManager.restore_state`).
  - 저장: `SaveFile.gd` — 임시 파일 → `.bak` → 교체, 읽기 실패 시 `.bak` 복구. `GameData.load_data` 타입 검사.
  - 클라우드: 스냅샷에 `stages_cleared`. 읽기 전 쓰기 금지(로그인 지연 시 재시도). 골드·선택은 이 기기가 모르는 스냅샷(`saved_at > cloud_seen_at`)에서만 받음.
  - 골드: 결과 화면 진입 때 차액만 반영(`_commit_run_results`, 여러 번 불려도 같음). 2배 보상·부활 뒤에도 차액만. 저장된 판을 버릴 때도 그 판의 골드 반영(`RunPersist.discard_and_bank_gold`).
  - 메인 메뉴: 저장된 판이 있으면 '시작' 전에 확인 창(있던 문자열 `resume_run_discard` 사용). 언어를 바꾸면 이어하기 버튼 문구도 갱신.
  - 레벨업: 카드가 뜬 직후 180 ms와 선택 처리 중에는 입력을 받지 않음(터치와 에뮬레이트된 마우스 이벤트가 둘 다 들어와 두 번 골라질 수 있는 구조였음). 일시정지 메뉴와 겹치지 않게 함.
  - 진동: `Haptics.gd` — 피격 40 ms, 레벨업 60 ms, 보스 경고 220 ms. 설정 토글이 꺼져 있으면 울리지 않음. Android 프리셋에 `permissions/vibrate=true`.
  - 그 밖: `EnemyBase` 사망 가드, 스피드 러너 기준 126 → 180초, 진화 무기·패시브 수치·캐릭터 능력치·시작 무기 이름 번역, 불씨 정령 설명, 크레딧 화면.
  - 문서: `godot/web_extras/privacy.html`, `play_store/listing.md`.
- 점검 문서와 다르게 처리한 것:
  - 12번 '부자' 업적 기준(한 판 500 골드)은 밸런스 수치라 손대지 않음. 실측 뒤 정할 일.
  - 진화 무기 '영원의 후광'은 이미 공개된 스토어 문구에 맞춰 '영원의 헤일로'로 둠.
- 변경 파일:
  - 새 파일: `godot/scripts/core/SaveFile.gd`, `godot/scripts/core/Haptics.gd`, `godot/tests/verify_save_resume.gd`, `scripts/run_headless_tests.sh`, `.github/workflows/tests.yml`, `docs/releases/v0.38.0.md`, `play_store/release_notes/v0.38.0.txt`
  - `godot/scripts/core/` — `GameRoot.gd`, `GameData.gd`, `CloudSave.gd`, `RunPersist.gd`, `WaveManager.gd`, `Localization.gd`, `Evolutions.gd`, `Characters.gd`
  - `godot/scripts/enemies/` (`EnemyBase.gd`, `EnemySpawner.gd`), `godot/scripts/player/` (`Player.gd`, `passives/*.gd`), `godot/scripts/weapons/WeaponBase.gd`
  - `godot/scripts/ui/` — `LevelUpUI.gd`, `MainMenu.gd`, `CreditsUI.gd`, `CharacterSelect.gd`, `StoryUI.gd`, `SettingsUI.gd`, `godot/scenes/ui/CreditsUI.tscn`
  - `godot/tests/sim_afk_run.gd`, `.github/workflows/android-build.yml`, `godot/export_presets.cfg`, `godot/project.godot`
  - `godot/web_extras/privacy.html`, `play_store/listing.md`, `README.md`, `CHANGELOG.md`, `.agent/decisions.md`, `.agent/tasks.md`, `.agent/progress.md`, `HISTORY.md`
- 의존성 변경: 없음. Android 권한 `android.permission.VIBRATE` 추가.
- 검증 (CI만. 로컬 Godot은 돌리지 않음 — 작업 PC 여유 램 2 GB 미만):
  - CI `Tests (headless)` run 51845794932 (커밋 `d6b009d`) 성공: 에디터 임포트 2회, 스모크(메인 메뉴 120프레임 + GameRoot 600프레임), `verify_save_resume` 268개 검사 ALL OK, `verify_ui_wiring` ALL OK, `sim_afk_run`(normal, 8배속, 방치) 결과 줄 출력, 오류 필터에 걸린 줄 0.
  - 그 앞 run 51845573777은 실패 — 버전 커밋 전이라 `application/config/version`이 비어 있어 새 테스트의 버전 일치 검사 3개가 실패한 것(나머지 265개 통과). 버전 커밋 뒤 통과.
  - PR #8의 Codex 자동 리뷰(`c3f4869` 기준) 지적 3건: ① `application/config/version` 없음 → 이미 `d6b009d`에서 추가(수정). ② 깨진 원본이 정상 `.bak`을 덮는 저장 순서 → `3d30dca`에서 수정, 테스트 5개 추가. ③ HISTORY·CHANGELOG·progress 미기록 → `d966c16`에서 기록(수정).
  - 리뷰 반영 뒤 run 51846640699 (커밋 `3d30dca`) 성공: `verify_save_resume` 273개 검사 ALL OK, 나머지 같음.
  - 빌드 워크플로(`android-build.yml`)는 PR 트리거가 없고 수동 실행도 하지 않음 → **APK/AAB/Windows/Linux/Web export는 이 변경으로 만들어 보지 않음.** 병합 매니페스트의 `VIBRATE` 권한도 미확인.
- 결과: 헤드리스 검증 통과. **기기에서 실행해 본 적은 없음.**
- 후속 작업 (기기 확인 목록):
  - 덮어 설치: 빌드 42 위에 43 → 골드·강화·업적·해금·설정·이어하기 저장 유지. `save_data.json.bak` 생성.
  - 이어하기: 무기 2개 이상(하나는 진화)·패시브 몇 개를 올린 판을 일시정지로 저장 → 앱 종료 → 이어하기. 무기 레벨·진화 효과·패시브·HP·XP·시간이 같은지, 레벨업 카드가 저절로 뜨지 않는지. 캐릭터 5종의 고유 패시브(중첩·쿨다운)가 이어지는지.
  - 레벨업 카드가 떠 있을 때 앱 종료 → 이어하면 카드가 다시 뜨는지(받지 않은 만큼만).
  - 보스 등장 뒤 저장 → 이어하면 보스가 다시 나오고 판이 끝나는지. 저주받은 무덤(5분 30초)도.
  - 레벨업 카드를 한 번 탭 → 한 장만 골라지는지(연속 레벨업 포함). 카드가 떠 있을 때 홈 → 복귀 시 일시정지 메뉴가 겹치지 않는지.
  - 결과 화면에서 버튼을 누르지 않고 앱 종료 → 다시 켜면 골드가 올라 있는지. 2배 보상 광고 뒤, 부활 뒤 다시 죽었을 때 골드가 두 번 더해지지 않는지.
  - 저장된 판이 있을 때 '시작' → 확인 창, 취소 시 저장 유지, 확인 시 골드 적립 후 새 판.
  - 진동: 피격·레벨업·보스 경고에서 울리고 설정을 끄면 안 울리는지. 설치된 앱 권한에 진동이 있는지.
  - 크레딧: 버전 0.38.0 표시, 개인정보처리방침 링크가 브라우저로 열리는지. 한국어에서 진화 카드·캐릭터 능력치 줄이 잘리지 않는지.
  - 클라우드: 진행한 기기에서 앱 삭제 → 재설치 → 로그인 뒤 골드·강화·해금·업적·클리어 표시가 돌아오는지. 상점에서 골드를 쓴 직후 앱을 다시 켜도 골드가 되살아나지 않는지. 비행기 모드로 시작했다가 연결해도 빈 상태가 올라가지 않는지.
  - Play Games 로그인·리더보드 제출, 보상형 광고(테스트 광고) 재생.

## 2026-12-25 (v0.37.0 준비 — Godot 4.7.2 · targetSdk 36 · 16 KB 페이지 · 새 런처 아이콘)

- 날짜: 2026-12-25
- 작업: Google Play가 받는 업데이트 조건(API 36 타깃, 64비트 16 KB 페이지)을 맞추려고 엔진을 Godot 4.2.2 → 4.7.2로 올림. 런처 아이콘을 새 그림으로 교체. 버전 0.36.0 (41) → 0.37.0 (42). PR #6으로 올렸고 머지·태그·Play 업로드는 하지 않음.
- 근거 (선택 이유 전체는 `.agent/decisions.md` 2026-12-25):
  - Play 타깃 API 요구: https://support.google.com/googleplay/android-developer/answer/11926878 (업데이트는 API 36 이상, 연장 기한 2026-11-01). 16 KB: https://developer.android.com/guide/practices/page-sizes (NDK r28 이상이 기본 16 KB 정렬, AGP 8.5.1 이상이 비압축 `.so`를 16 KB로 zip 정렬).
  - v0.36.0 AAB(Play 빌드 41, 4.2.2) 실측: arm64 `libgodot_android.so`·`libc++_shared.so`의 PT_LOAD 정렬 0x1000 — 4.2.2에 남아서는 16 KB 불가.
  - Godot 쪽: 16 KB 지원은 4.5(godotengine/godot#106358, NDK r28b), API 36 타깃 템플릿은 4.6.3 / 4.7.x / 4.8(#113761), API 36에서 뒤로 가기가 깨지는 문제 수정(#117653)도 그 버전들에 들어 있음. 4.7.2 템플릿: compileSdk/targetSdk 36, AGP 8.6.1, Gradle 8.11.1, NDK r29로 빌드된 라이브러리.
  - 정정: 아래 2026-11-04 항목의 "Godot 4.5+에는 엔진 내장 `VirtualJoystick`"은 4.7+가 맞다 (4.6.3까지는 클래스 문서가 없고 4.7부터 있음).
- 애셋 교체 (AI 생성, ASSET_GUIDE §7 기록):
  - 도구: Codex CLI `codex exec` + 이미지 생성 (2026-12-25 Play 정체 앱 점검 작업에서 생성). 원본 1024px는 `play_store/launcher_icon_1024.png`.
  - 프롬프트 요지: "1024x1024 full-bleed, 단색 바탕 #1A1433, 글자·테두리·그림자 없음. 정면을 보는 두건 쓴 픽셀아트 젊은 영웅이 한 손에 빛나는 주황 잔불 씨앗을 들고 있고 어깨 뒤에 창백한 초승달. 피사체는 캔버스 가운데 60% 안. 굵고 단순한 형태, 48px로 줄여도 읽히게. 인디고·달빛 크림·잔불 주황·강철 회색 팔레트의 또렷한 레트로 픽셀아트."
  - 이유: 기존 아이콘은 16px 방랑자 스프라이트 확대본이라 2026-11 스프라이트 리프레시 뒤의 화풍과 맞지 않았음.
  - 가공: 원본의 피사체를 감싸는 원을 적응형 아이콘 안전 영역(레이어의 0.275 반지름)에 맞춰 0.81배로 줄이고 나머지는 바탕색 `#170E31`로 채운 레이어 → `icon_adaptive_fg.png`(432), 같은 색 단색 → `icon_adaptive_bg.png`(432), 레이어의 가운데 72/108 → `icon_192.png`.
- 변경 파일:
  - `.github/workflows/android-build.yml` — `GODOT_VERSION` 4.7.2-stable, `platforms;android-36` / `build-tools;36.1.0`, `editor_settings-4.7.tres`, 템플릿 libs 경로를 버전 변수로, R8 mapping 경로 `standardRelease`
  - `godot/android/.build_version`, `godot/android/build/**` — 4.7.2 `android_source.zip`(libs 제외)으로 교체. 다시 넣은 것: `build.gradle`(PGS·AdMob `.aar` 정적 연결, release `minifyEnabled`), `src/main/AndroidManifest.xml`(PGS·AdMob meta-data, cutout 속성), `proguard-rules.pro`, `res/values/game_services_ids.xml`. 추적에서 뺀 것: export가 매번 다시 쓰는 `src/release/AndroidManifest.xml`, `res/mipmap*`, 4.2 템플릿의 splash 리소스
  - `.gitignore` — 4.7 템플릿 구조의 생성물 경로
  - `godot/export_presets.cfg` — 두 Android 프리셋 `target_sdk` 35→36, vc 41→42, 0.36.0→0.37.0
  - `godot/project.godot` (`config/features` 4.7), `godot/scripts/ui/VirtualJoystick.gd` (`class_name TouchJoystick`)
  - `godot/assets/icons/icon_192.png`, `icon_adaptive_fg.png`, `icon_adaptive_bg.png`, `play_store/launcher_icon_1024.png`, `docs/ASSET_INVENTORY.md`
  - `README.md`, `docs/releases/README.md` (죽은 웹 링크), `CLAUDE.md` (빌드 메모), `CHANGELOG.md`, `docs/releases/v0.37.0.md`, `play_store/release_notes/v0.37.0.txt`, `.agent/decisions.md`, `.agent/tasks.md`, `.agent/progress.md`, `HISTORY.md`
- 의존성 변경: Godot 엔진 4.2.2 → 4.7.2, AGP 8.2.0 → 8.6.1, Gradle 8.2 → 8.11.1, Kotlin 1.9.20 → 2.1.21, compileSdk 35 → 36, `androidx.core:core-splashscreen` 1.0.1·`androidx.documentfile` 1.1.0 추가(템플릿), `androidx.fragment` 1.6.2 → 1.8.6. PGS·AdMob 플러그인과 `play-services-games-v2:21.0.0`·`play-services-ads:24.9.0`·`gson:2.11.0`은 그대로.
- 검증 (CI만. 로컬 Godot/Gradle/에뮬레이터는 돌리지 않음 — 작업 PC 여유 램 2 GB 미만):
  - CI: 워크플로에 `pull_request` 트리거가 없어 PR 브랜치에서 `workflow_dispatch`로 실행. run 51735968836 (커밋 `ed8f6a5`) 전 단계 성공 — 4.7.2 에디터 임포트 2회, 헤드리스 스모크(메인 메뉴 120프레임 + GameRoot 600프레임, 실패 필터는 손대지 않음) 통과, APK·AAB·Windows·Linux·Web export 성공, APK 서명 검증(v2, 인증서 SHA-256 `b818cf6a…7105`로 이전과 같음), R8 `mapping.txt` 192,757줄 수집. 기록 커밋 `f32bbd4`(문서만 변경)에서 다시 돌린 run 51737240339도 전 단계 성공.
  - PR #6의 Codex 자동 리뷰(`ed8f6a5` 기준): 지적 0건.
  - 산출물 점검 (`_artifacts`에 내려받아 확인): APK `aapt2 dump badging` — versionCode 42 / versionName 0.37.0 / minSdkVersion 24 / **targetSdkVersion 36** / compileSdk 36. arm64 `libgodot_android.so`·`libc++_shared.so` PT_LOAD 정렬 **0x4000**, APK 안에서 비압축·16384 배수 오프셋, `zipalign -c -P 16 -v 4` "Verification successful". AAB도 같은 라이브러리(0x4000)이고 `BundleConfig.pb`의 비압축 네이티브 라이브러리 정렬이 16K(v0.36.0은 미지정). 32비트(armeabi-v7a) 라이브러리는 4 KB 그대로 — 16 KB 요구는 64비트 기기 대상.
  - 병합된 매니페스트: PGS `APP_ID`·AdMob `APPLICATION_ID` meta-data, 플러그인 등록(`org.godotengine.plugin.v2.GodotPlayGameServices`, `PoingGodotAdMob*`), 세로 고정, `appCategory=game`. dex에 PGS·AdMob 플러그인 클래스와 Play Games·Mobile Ads SDK 클래스 있음. 권한 목록은 v0.36.0 AAB와 같음. 런처 아이콘(`mipmap/icon*`)과 스플래시 아이콘이 새 그림.
  - 플러그인 `.aar` 정적 대조: 두 플러그인이 참조하는 엔진 클래스·메서드가 4.7.2 `godot-lib`에 모두 있음 (미해결 참조 0).
  - 크기: AAB 53.5 MB → 65.6 MB, APK 133 MB → 162 MB (엔진 라이브러리가 커짐: arm64 `libgodot_android.so` 57.7 MB → 71.1 MB).
- 결과: 빌드와 정적 점검은 통과. **기기에서 실행해 본 적은 없음** — 릴리즈 전에 아래 확인이 필요.
- 후속 작업 (기기 확인 목록):
  - 업데이트 설치: Play 빌드 41 위에 42를 덮어 설치 → 골드·영구 강화·업적·해금·설정·이어하기 저장이 유지되는지.
  - 실행: 런처 아이콘(원형·둥근 사각 마스크), 실행 스플래시(새 아이콘 + 바탕색) → 메인 메뉴.
  - 뒤로 가기: 메인 메뉴, 캐릭터·스테이지 선택, 상점, 설정, 스토리, 도감, 크레딧, 전투 중, 레벨업 카드 표시 중 — Android 16 제스처 내비게이션과 3버튼 모두.
  - 화면: 세로 고정·몰입 모드, 노치/펀치홀 기기의 HUD 안전 영역(4.2 템플릿 테마에 있던 `shortEdges`가 4.7 템플릿 테마에는 없음), 태블릿·폴더블에서 방향·크기.
  - 전투 한 판 완주: 터치 조이스틱(멀티터치), 무기 5종·진화, 픽업 글로우 원과 조이스틱 fallback 원의 선 굵기(4.7에서 안티에일리어싱 선이 조금 가늘어짐), 레벨업·결과 화면, 프레임.
  - 글자: Galmuri 렌더링·윤곽선, 잘림, 숫자 표기에 `.0`이 붙는 곳이 없는지, 한국어/영어 전환.
  - 소리: 절차 생성 효과음·BGM, 볼륨, 백그라운드 갔다 오기.
  - Play Games: 로그인, 리더보드 열기·점수 제출, 클라우드 저장. AdMob: 보상형 광고 로드·시청·보상(테스트 ID).
  - 16 KB 기기: 16 KB 시스템 이미지 에뮬레이터나 개발자 옵션 "16KB 페이지 크기로 부팅" 기기에서 실행 (`adb shell getconf PAGE_SIZE` = 16384).
  - 웹·PC: main에 머지되면 GitHub Pages `/live/`도 4.7.2 빌드로 바뀜 — 브라우저에서 부팅과 한 판, Windows/Linux 실행 파일 부팅.
- 후속 작업 (그 밖):
  - 로컬 4.7.2 에디터로 프로젝트를 한 번 열면 스크립트 `.uid` 파일과 `.import` 갱신분이 생긴다 → 커밋.
  - Play Console·AdMob에 등록된 개인정보처리방침 주소 `https://jeiel85.github.io/nightseed-survivor/privacy.html`이 저장소 이름 변경 뒤 404다 (살아 있는 주소: `https://jeiel85.github.io/nightseed-survivor-android/privacy.html`). 콘솔 쪽 수정 필요. `branding/index.html`의 canonical·og 주소, `play_store/listing.md`의 기록도 옛 주소.
  - 스토어 아이콘(`play_store/icon_512.png`, 소개 페이지에도 쓰임)과 PC 아이콘(`icons/icon.png`)은 옛 그림 — 런처 아이콘과 맞출지 결정.
  - README의 keystore 경로 예시(`secrets\release.keystore`)와 `play_store/listing.md`(v0.15.0 시점 기록)는 낡았다.

## 2026-11-04 (미릴리즈 — 그래픽 리프레시: Codex로 32px 스프라이트 교체)

- 날짜: 2026-11-04
- 작업: 게임 내 그래픽 애셋 재조사 → 전투 스프라이트를 Kenney 16px에서 32px급으로 다시 그리기로 결정 → 코드 쪽 크기 규칙 준비 → Codex CLI 이미지 생성으로 41장 생성·후처리·반영.
- 애셋 교체 (AI 생성, ASSET_GUIDE §7 기록):
  - 도구: Codex CLI 0.162.1 `codex exec` + `image_generation`. 프롬프트 원문은 `scripts/codex_generate_sprites.py` (`TEMPLATES` × `ASSETS`), 시행착오는 `docs/SPRITE_REGEN_32PX.md` §3.
  - 교체 36장: 캐릭터 5, 적 9, 무기 아이콘 5, 패시브 아이콘 5, 픽업 2, 바닥 타일 3, 데코 2, HUD/보상 아이콘 5(가짜 투명 배경 문제 해소). 신규 5장: `proj_moon_dagger` / `proj_star_needle` / `proj_thorn` / `proj_spirit_orb` / `proj_enemy` (+ `.import`).
  - 이유: 16px 원본 6배 확대로 뭉개짐, Kenney 타일 재사용으로 의미 불일치(금화=나무통, 패시브=물약 등), 투사체 방향 오류.
  - `pixelize_sprite.py` 보강: 최빈색 축소(`--resample mode`, 기본) — Codex는 64px급 격자로 그려서 면적 평균으론 뭉개짐. 닫힌 구멍 안의 배경색 제거(새장·고리).
- 버그 수정: `BackgroundTiler` 좌우 반전이 음수 폭 소스 영역으로 텍스처 바깥을 샘플링해 마지막 세로줄이 가로 줄무늬로 번지던 문제 → 캔버스 변환으로 반전. 무늬 없는 Kenney 타일에서는 안 보였다.
- 변경 파일:
  - `docs/ASSET_INVENTORY.md` 신규 — 파일별 표시 크기·사용처·확인된 문제 (가짜 투명 배경 7개, 16px 6배 확대, 의미 불일치)
  - `docs/SPRITE_REGEN_32PX.md` 신규 — 캔버스 크기·공통 스타일 블록·애셋별 프롬프트 40종
  - `scripts/pixelize_sprite.py` 신규 — AI 생성본 → 네이티브 픽셀아트 (배경 flood fill, 체크무늬 거부, BOX 축소, 알파 이진화, 팔레트 제한, 타일 이음매 점수)
  - `godot/scripts/core/SpriteArt.gd` 신규 + Player/EnemyBase/XPGem/GoldCoin/Projectile/MoonDagger/StarNeedle/ThornRing/SpiritOrb/EnemyProjectile/BackgroundTiler/LevelUpUI — "표시 px" 기준 배율, 16px는 기존 배율 유지, 큰 텍스처는 ±15% 안이면 1:1 스냅, 투사체 전용 파일 fallback, 레벨업 틴트는 16px 아이콘에만
  - `godot/tests/verify_sprite_art.gd` 신규, `scripts/codex_generate_sprites.py` 신규, `docs/ASSET_GUIDE.md`, `README.md`·`CLAUDE.md`(자산 라이선스), `.gitignore`(`/art/`)
- 검증 (로컬엔 Godot 4.7.2만 있어 작업 트리 복사본에서 실행, CI는 4.2.2): `verify_sprite_art`·`verify_ui_wiring` 통과, 캐릭터 5종 × (16px 원본 / 32px 모의 / 실제 새 애셋) 전투 시뮬레이션 15회 스크립트 오류 0, 전투·캐릭터 선택·상점·스테이지 화면 전후 스크린샷 확인. CI(4.2.2) 빌드 + 헤드리스 스모크 성공. 에뮬레이터(`nightseed-phone-api36`, API 36 x86_64, ARM64 번역)에 CI 릴리즈 APK 설치 → 메뉴·전투·레벨업 카드(틴트 없는 새 아이콘)·가상 조이스틱(흰 박스 없음)·정령의 구 확인, 게임 쪽 오류/크래시/ANR 없음. (처음엔 Windows가 TCP 5533–5732를 예약해 에뮬레이터가 못 떴고, 사용자가 winnat 재시작으로 해제.)
- 참고: Godot 4.5+에는 엔진 내장 `VirtualJoystick` 클래스가 있어 `scripts/ui/VirtualJoystick.gd`의 `class_name`이 파싱 오류를 낸다. 엔진을 올릴 때 이름 변경 필요.

## 2026-06-11 (v0.36.0 — 난이도 리워크와 화면 통일)

- 날짜: 2026-06-11
- 작업: 난이도 리워크(봇 측정 기반) + 하위 화면 UI 통일(UIKit) + 카드 텍스트 겹침 수정 → v0.36.0 릴리즈.
- 변경 파일:
  - `godot/scripts/enemies/EnemySpawner.gd` — 적 재배치 스윕 (circle-kiting 차단)
  - `godot/scripts/core/Difficulty.gd`, `godot/scripts/enemies/EnemyBase.gd`, `godot/scripts/player/Player.gd`, `godot/scripts/weapons/WeaponBase.gd` — 난이도 수치
  - `godot/scripts/ui/UIKit.gd` 신규 + Shop/CharacterSelect/StageSelect/SettingsUI 적용
  - `godot/scripts/ui/LevelUpUI.gd` — 글로우 미렌더 버그 수정 + draw 시그널 방식 통일
  - `godot/assets/sprites/ui/panel/panel_card_dark.9.png` — 투명 거터 크롭 (128×160→96×160)
  - `godot/tests/sim_afk_run.gd`, `godot/tests/screenshot_scene.gd` 신규
  - `docs/BALANCE.md` §12, `godot/export_presets.cfg` (vc 40→41, 0.35.0→0.36.0)
  - `CHANGELOG.md`, `docs/releases/v0.36.0.md`, `play_store/release_notes/v0.36.0.txt`, `.agent/progress.md`, `HISTORY.md`
- 검증:
  - 봇 측정 (Normal): 단순 도주 봇 — 리워크 전 상한 악용 시 사실상 무한 생존 → 후 73s 사망. Hard 57s.
  - `tests/verify_ui_wiring.gd` ALL OK, 시뮬 런 스크립트 에러 0.
  - 상점/캐릭터/스테이지/설정 720p 캡처로 테마 통일·겹침 해소 확인.
- 후속 작업:
  - 실기 플레이로 숙련자 체감 난이도 검증 — 과하면 EnemyBase 시간 스케일 계수부터 롤백.
  - 레벨업 카드 등급 프레임 실기 확인 (이번에 처음 표시됨).

## 2026-06-11 (v0.35.0 — 전투 UI 폴리시와 앱 용량 다이어트)

- 날짜: 2026-06-11
- 작업: 미연결 보관 중이던 AI 픽셀아트 UI 자산 일괄 배선 (Phase UI-5 완료) + 오버스펙 PNG 다운스케일 (13.4MB → 2.3MB) + v0.35.0 릴리즈.
- 변경 파일:
  - `godot/scenes/main/GameRoot.tscn`, `godot/scripts/core/GameRoot.gd` — 결과 화면 (승리 배너/석판 패널/골드 강조 행)
  - `godot/scenes/main/HUD.tscn`, `godot/scripts/ui/HUD.gd` — 타이머/처치 아이콘
  - `godot/scripts/ui/VirtualJoystick.gd` — 달빛 링/썸 텍스처 + fallback
  - `godot/scenes/ui/MainMenu.tscn`, `godot/scripts/ui/MainMenu.gd` — 타이틀 장식, 설정 기어
  - `godot/assets/sprites/ui/story/*`, `ui/bg/*` — 다운스케일/양자화 (인장·책 256², 체인 1024×256)
  - `godot/assets/sprites/shop_warriors_might.png` 삭제 (미참조 레거시)
  - `godot/tests/verify_ui_wiring.gd`, `godot/tests/screenshot_result_panel.gd` 신규
  - `scripts/export-play-store-release.ps1` 신규 (500자 검증 박제 포함 export 파이프라인)
  - `docs/ASSET_GUIDE.md` 현행화, `godot/export_presets.cfg` (vc 39→40, 0.34.1→0.35.0)
  - `CHANGELOG.md`, `docs/releases/v0.35.0.md`, `play_store/release_notes/v0.35.0.txt`, `.agent/progress.md`, `HISTORY.md`
- 검증:
  - `tests/verify_ui_wiring.gd` headless ALL OK (씬 로드 + @onready 노드 경로 + 텍스처 로드).
  - `tests/screenshot_result_panel.gd`로 승리/패배 결과 화면 강제 표시 캡처 확인 (메타 진행 미커밋 경로).
  - 메인메뉴/인게임 HUD 윈도우 캡처로 아이콘 표시 확인. 다운스케일 자산 시각 품질 열화 없음.
  - 에디터 2-pass import 수행. 종료 시 기존과 같은 Game Services Error 7 / ObjectDB leak 경고로 exit code 1 (알려진 quirk).
- 결과:
  - UI 로드맵 Phase UI-1~5 완료 상태. 남은 항목은 UI-6 (하위 화면 톤 맞추기) 일부와 `bg_battle_floor` 적용 판단.
- 후속 작업:
  - Play Console internal testing에 v0.35.0 AAB + mapping.txt 업로드 후 폰 실기 확인.

## 2026-05-25 (v0.34.1 — 스토리 화면 스크롤 안정화)

- 날짜: 2026-05-25
- 작업: StoryUI 상세 장문 카드가 모바일에서 자연스럽게 스크롤되도록 입력 전달과 스크롤 표시 정책을 보강.
- 변경 파일:
  - `godot/scripts/ui/StoryUI.gd`
  - `godot/export_presets.cfg`
  - `CHANGELOG.md`
  - `docs/releases/v0.34.1.md`
  - `play_store/release_notes/v0.34.1.txt`
  - `.agent/tasks.md`
  - `.agent/progress.md`
  - `HISTORY.md`
- 구현:
  - StoryUI `ScrollContainer`의 가로 스크롤을 비활성화하고 세로 스크롤바를 항상 표시.
  - 스토리 카드 내부의 읽기 전용 컨트롤이 터치 입력을 독점하지 않고 스크롤 컨테이너까지 전달되도록 재귀 설정 추가.
  - Android / Android AAB preset `versionCode` 38 → 39.
  - Android / Android AAB preset `versionName` 0.34.0 → 0.34.1.
- 검증:
  - Godot headless 풀 프로젝트 로드에서 스크립트 에러 없음. 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1 반환.
  - StoryUI 단독 로드에서 스크립트 에러 없음. 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1 반환.
- 결과:
  - 장문 스토리 화면에서 터치 드래그 가능성이 높아지고, 사용자에게 스크롤 가능한 화면임을 명확히 알림.
- 후속 작업:
  - v0.34.1 CI 산출물 또는 Play Console 업로드본으로 폰 실기에서 StoryUI 드래그 스크롤 확인.

## 2026-05-21 (v0.34.0 — 스토리 화면 폴리시)

- 날짜: 2026-05-21
- 작업: v0.33.0에서 연결한 StoryUI 상세 장부의 잠금 안내·스포일러 처리·가독성을 폰 사용 흐름에 맞춰 다듬고, 상단에 스테이지 인장 가로 탭(점프 기능)을 추가.
- 변경 파일:
  - `godot/export_presets.cfg`
  - `godot/scripts/core/Localization.gd`
  - `godot/scripts/ui/StoryUI.gd`
  - `godot/scenes/ui/StoryUI.tscn`
  - `CHANGELOG.md`
  - `docs/releases/v0.34.0.md`
  - `play_store/release_notes/v0.34.0.txt`
  - `HISTORY.md`
- 구현:
  - Android / Android AAB preset `versionCode` 37 → 38.
  - Android / Android AAB preset `versionName` 0.33.0 → 0.34.0.
  - 잠긴 스테이지 카드 안내를 이전 스테이지 이름 기반으로 교체 (`「메아리의 숲」 클리어 후 해금됩니다.`).
  - 잠긴 챕터 섹션의 제목을 `???` 로 마스킹.
  - 챕터 섹션 본문 폰트 20 → 22, 제목 22 → 23.
  - 헤더 아래에 5개 스테이지 인장 가로 탭 추가. 클릭 시 `ScrollContainer.ensure_control_visible`로 해당 카드로 점프.
  - `Localization.gd`에 `story_locked_prev_stage_fmt` 신규 키 추가.

## 2026-05-19 (v0.33.0 — 스토리 상세 장부와 한국어 문장 윤문)

- 날짜: 2026-05-19
- 작업: v0.32.0 이후 추가된 StoryUI 상세 장부 데이터 연결과 한국어 문장 윤문을 v0.33.0으로 정리.
- 변경 파일:
  - `godot/export_presets.cfg`
  - `CHANGELOG.md`
  - `docs/releases/v0.33.0.md`
  - `play_store/release_notes/v0.33.0.txt`
  - `HISTORY.md`
- 구현:
  - Android / Android AAB preset `versionCode` 36 → 37.
  - Android / Android AAB preset `versionName` 0.32.0 → 0.33.0.
  - v0.33.0 GitHub Release 노트와 Play Console 다국어 릴리즈 노트 추가.
  - CHANGELOG의 Unreleased 항목을 v0.33.0 릴리즈 섹션으로 승격.
- 검증:
  - 릴리즈 노트 정적 검토.
  - Play Console 릴리즈 노트 KO 163자 / EN 299자, 500자 제한 내 확인.
  - Python JSON parse: `story_chapters.json`, `story_dialogues.json` 통과.
  - `git diff --check` 통과.
  - Godot headless 기본 실행 및 StoryUI 단독 로드에서 스크립트 에러 출력 없음. 단, 기존과 동일하게 종료 시 ObjectDB leak 경고로 exit code 1 반환.
  - main push `Build (Android + Windows + Linux + Web)` 성공.
  - tag push `Build (Android + Windows + Linux + Web)` 성공.
  - Pages deployment 성공.
  - GitHub Release `v0.33.0` 생성 확인.
  - Release 산출물 확인:
    - `nightseed-survivor-release.aab` 61,278,654 bytes
    - `nightseed-survivor-release.apk` 141,074,699 bytes
    - `nightseed-survivor-release.mapping.txt` 16,320,122 bytes
    - `nightseed-survivor.exe` 87,951,216 bytes
    - `nightseed-survivor.x86_64` 80,448,096 bytes
- 결과:
  - 스토리 상세 장부 기능과 한국어 문장 윤문을 v0.33.0 새 버전으로 배포 완료.
- 후속 작업:
  - Play Console internal testing에 v0.33.0 AAB와 mapping.txt 업로드.
  - 폰 실기에서 StoryUI 장문 스크롤과 한국어 가독성 확인.

## 2026-05-19 (스토리 한국어 문장 윤문)

- 날짜: 2026-05-19
- 작업: 사용자 피드백에 따라 상세 스토리의 한국어 문장이 너무 간결하거나 어색하게 끊기는 부분을 자연스럽게 다듬음.
- 변경 파일:
  - `godot/data/story_chapters.json`
  - `godot/data/story_dialogues.json`
  - `docs/story/STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md`
  - `.agent/tasks.md`
  - `.agent/progress.md`
  - `HISTORY.md`
  - `CHANGELOG.md`
- 구현:
  - `잊힌 맹세/약속`처럼 압축적으로 보이는 표현을 문맥에 따라 `잊혀진 맹세`, `지켜지지 못한 약속` 등으로 조정.
  - 단문으로 끊겨 보이던 문장을 더 자연스러운 한국어 서사 흐름으로 연결.
  - StoryUI용 상세 본문과 계획 문서의 초안을 같은 문장으로 동기화.
- 검증:
  - Python JSON parse: `story_chapters.json`, `story_dialogues.json` 통과.
  - `git diff --check` 통과.
  - Godot headless 기본 실행 및 StoryUI 단독 로드에서 스크립트 에러 출력 없음. 단, 기존 StoryUI 검증 기록과 동일하게 종료 시 ObjectDB leak 경고로 exit code 1 반환.
- 결과:
  - StoryUI에서 읽히는 한국어 상세 본문이 이전보다 덜 번역투이고 문맥 연결이 부드러워짐.
- 후속 작업:
  - 폰 실기에서 늘어난 문장 길이에 따른 카드 스크롤/가독성 확인.

## 2026-05-19 (스토리 메뉴 상세 장부 데이터 연결)

- 날짜: 2026-05-19
- 작업: `docs/story/STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md`의 상세 스토리 초안을 실제 StoryUI용 데이터로 분리하고 런타임 조회를 연결.
- 변경 파일:
  - `godot/data/story_chapters.json`
  - `godot/scripts/core/Story.gd`
  - `godot/scripts/ui/StoryUI.gd`
  - `godot/scripts/core/Localization.gd`
  - `docs/story/README.md`
  - `docs/ARCHITECTURE.md`
  - `.agent/tasks.md`
  - `.agent/progress.md`
  - `HISTORY.md`
  - `CHANGELOG.md`
- 구현:
  - `story_dialogues.json`는 인게임 `StoryBanner`용 짧은 진행 자막으로 유지.
  - 신규 `story_chapters.json`에 5개 스테이지 상세 장부 본문을 한국어/영어 병기로 추가.
  - `Story.gd`에 상세 챕터 로드, 현 언어 조회, `stage_unlocked` / `stage_cleared` / `campaign_cleared` 공개 조건 판정 추가.
  - StoryUI는 해금 스테이지 카드에서 요약 → 상세 장부 → 전투 기록 순서로 표시.
  - 미클리어/캠페인 미클리어 섹션은 제목과 잠금 안내만 표시해 스포일러를 숨김.
- 검증:
  - Python JSON parse: `story_chapters.json`, `story_dialogues.json`, `story_terms.json` 통과.
  - `git diff --check` 통과.
  - Godot headless 기본 실행 및 StoryUI 단독 로드에서 스크립트 에러 출력 없음. 단, 기존 StoryUI 검증 기록과 동일하게 종료 시 ObjectDB leak 경고로 exit code 1 반환.
- 결과:
  - 인게임 자막과 메인 메뉴 상세 스토리의 데이터 역할이 분리됨.
  - StoryUI가 단순 자막 다시 보기에서 스테이지별 상세 장부 화면으로 확장됨.
- 후속 작업:
  - 폰 실기에서 장문 스크롤, 카드 높이, 한국어/영어 가독성 확인.

## 2026-05-19 (v0.32.0 — 스토리 화면 자산 리뉴얼)

- 날짜: 2026-05-19
- 작업: v0.31.0 직후 사용자가 다운로드 폴더에 준비한 Story Chronicle ST-P1 자산 10종을 적용해 StoryUI를 한 단계 더 다듬음. v0.32.0으로 묶어 푸시.
- 핵심 변경:
  - 절차적 `_draw()` 배경을 `bg_story_chamber.png` 텍스처로 교체 + 35% 디밍
  - 헤더 단순화: 책 아이콘(96×96) + 가운데 정렬 "스토리" 타이틀 + 골드 underline. 우측에 invisible 96×96 spacer로 좌우 대칭 가운데 정렬 보정
  - 스테이지 카드 우측 텍스트 글리프 → 텍스처 인장 (`seal_forest/frozen_wastes/twilight_sanctum/inferno_chasm/cursed_tomb.png`)
  - 잠금 카드 body 위·아래에 `chain_story_locked.png` 가로 띠
  - 푸터 "메뉴로 / 용어집" 버튼을 `btn_story_wood.png` 9-slice 나무판으로 교체. 텍스처 2172×724 → 543×181 다운스케일로 작은 버튼(280×72)에서도 9-slice 마진이 컨테이너보다 작도록 조정
- 자산 처리:
  - 9개 PNG가 RGB(녹색 크로마 키)였음. PIL + numpy로 greenness 150~220 ramp + despill, 임계 보수적으로 잡아 forest seal interior dark green 보존
  - `frame_story_gold.png`는 portrait 1161×1355 비율이라 landscape 헤더에서 9-slice 가운데 골드 라인이 doubled로 stretch되어 어색 → 자산만 보존, 코드 참조 없이 v0.33+ 챕터 인트로 용도로 예약
- 결정:
  - 헤더 frame을 추가했다가 9-slice 깨짐 확인 후 단순 plaque로 후퇴. 사용자가 "그대로 가자"로 확인
  - 타이틀 가운데 정렬 보정 시 좌측 BookIcon 옆에 EXPAND_FILL Title 라벨이 우측으로 쏠리는 문제 → 우측에 같은 크기 invisible spacer 추가
  - 푸터 버튼이 텍스처 미렌더링 → 9-slice 마진 합이 버튼 세로 < 마진 합인 경우 Godot이 스킵하는 동작 확인 후 텍스처 다운스케일
- 검증:
  - Godot 4.2.2 headless `--editor --quit-after`로 14개 `.import` 생성 + 스크립트/임포트 에러 0
  - 데스크탑 600×1066 캡처 + win32gui ForegroundWindow + PIL ImageGrab로 헤더/카드 중간/잠금 카드/푸터 4 영역 시각 검증
  - 폰 실기 검증은 다음 세션 또는 사용자 직접
- 후속 작업:
  - `frame_story_gold.png`를 사용할 챕터 인트로/잠금 카드 outer 장식 (v0.33 후보)
  - Codex 화면도 같은 "고대 장부" 톤으로 정렬 (선택)

## 2026-05-19 (스토리 메뉴 상세 장부 분리 계획)

- 날짜: 2026-05-19
- 작업: 인게임 스토리 자막은 핵심 요약으로 유지하고, StoryUI에서는 별도 상세 챕터를 읽는 구조로 분리하는 다음 세션용 구현 계획 및 상세 스토리 초안 작성.
- 변경 파일:
  - `docs/story/STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md`
  - `.agent/tasks.md`
  - `.agent/progress.md`
- 검증:
  - 문서 작업만 수행. Godot 실행 검증은 해당 없음.
- 결과:
  - `story_dialogues.json`는 인게임 요약 자막용으로 유지하고, 신규 `story_chapters.json`를 StoryUI 상세 장부용으로 추가하는 방향을 확정 계획으로 기록.
  - 5개 스테이지 상세 스토리 초안과 향후 본문 확장/번역용 작가 프롬프트를 계획 문서에 추가.
- 후속 작업:
  - `story_chapters.json` 추가, `Story.gd` 조회 API 확장, StoryUI 상세 챕터 표시 구현.

## 2026-05-19 (스토리 화면 고대 장부 리디자인)

- 날짜: 2026-05-19
- 작업: 사용자가 준비한 `D:\Project\story-design-guide`의 Story Chronicle redesign guide를 읽고, StoryUI를 "Ancient Ledger" 방향으로 1차 리디자인.
- 변경 파일:
  - `godot/scripts/ui/StoryUI.gd`
  - `godot/scenes/ui/StoryUI.tscn`
  - `.agent/tasks.md`
  - `.agent/progress.md`
  - `HISTORY.md`
  - `CHANGELOG.md`
- 구현:
  - StoryUI 배경을 deep midnight charcoal + 금빛 radial glow + 미세 입자 느낌의 절차 draw로 변경.
  - 해금 스테이지 카드를 aged parchment 표면, 금장 테두리, 챕터 라벨, 스테이지별 accent seal, 중앙 장식 구분선으로 재구성.
  - 잠금 스테이지 카드는 desaturated slate 표면과 중앙 LOCKED 표식으로 명확히 분리.
  - 외부 웹 폰트/텍스처/React motion 의존성은 추가하지 않고 Godot 기본 `StyleBoxFlat`/Control 조합으로 구현.
  - `docs/ASSETS_TO_GENERATE.md`에 Story Chronicle 전용 생성 자산과 ChatGPT 요청 프롬프트를 추가.
  - `docs/UI_REDESIGN_SPEC.md`에 Story Chronicle 컴포넌트 카탈로그, 화면 분해, ST-P0 생성 후 적용 단계를 보완.
  - 사용자가 다운로드 폴더에 준비한 ST-P0 자산 4종을 `godot/assets/sprites/ui/story/`에 배치.
  - 생성 PNG의 체크무늬/크로마키 배경을 투명 처리하고 목표 크기로 nearest 리사이즈.
  - 크로마키 재생성본 4종은 threshold로 녹색 배경을 제거한 뒤, 잔여 olive/green spill까지 추가 제거.
  - StoryUI에 `ResourceLoader.exists()` 기반 texture fallback 적용.
    - `panel_story_parchment.9.png` / `panel_story_locked.9.png` → `StyleBoxTexture`
    - `divider_story_diamond.png` → 섹션 구분 `TextureRect`
    - `icon_story_lock.png` → 잠금 카드 중앙 아이콘
  - 다음 세션 인수인계용 `docs/STORY_CHRONICLE_ASSET_HANDOFF.md` 작성.
- 검증:
  - `C:\Users\jeiel\bin\Godot_v4.2.2-stable_win64_console.exe --headless --path godot res://scenes/ui/StoryUI.tscn --quit-after 5` 실행. 스크립트 에러는 없었으나 headless 종료 시 ObjectDB leak 경고로 exit code 1 반환.
  - `C:\Users\jeiel\bin\Godot_v4.2.2-stable_win64_console.exe --headless --path godot --import` 실행. story PNG `.import` 파일 생성 확인. 다만 Game Services 설정 로드 Error 7로 exit code 1 반환.
  - 최종 자산 검사: 4개 PNG 모두 corner alpha 0, chroma green leftover 0.
  - `git diff --check` 통과.
- 결과: 스토리 메뉴가 단순 리스트에서 물성 있는 필사본/장부 느낌의 카드 UI로 전환됨.
- 후속 작업: 폰 실기에서 카드 9-slice margin, 스크롤, 한글/영문 가독성 확인.

## 2026-05-18 (v0.30.0 — 스테이지 첫 클리어 자동 해금)

- 날짜: 2026-05-18
- 작업: 사용자 피드백 "보통 스테이지는 클리어하면 자동으로 다음 스테이지로 진행되는 거잖아?" 반영. 뱀파이어 서바이버 계열 장르 관습대로 첫 클리어 = 다음 스테이지 자동 해금 흐름을 신규 도입.
- 결정 (사용자 답변, AskUserQuestion):
  1. 자동 해금된 스테이지 골드 비용: **0 (완전 무료)**
  2. Cursed Tomb 마지막 클리어 보상: **결과창에 ★ 엔딩 메시지만** (별도 컨텐츠 X — MVP 정책 유지)
  3. 난이도 보상 범위: 처음 "스킨/슬롯/골드 보너스"로 답했으나 스킨/슬롯 시스템 부재 확인 후 **골드 보너스만** 으로 축소. 스킨/슬롯은 후속 패치 (v0.31.0+) 로
- 구현:
  - `stages.json` 각 스테이지에 `next_stage` 필드 (forest→frozen_wastes→twilight_sanctum→inferno_chasm→cursed_tomb→"")
  - `GameData.stages_cleared` Dictionary 추가 — `{stage_id: ["normal","hard","nightmare"]}` save/load/cloud merge (union) 통합
  - `GameData.mark_stage_cleared` / `is_stage_cleared` / `auto_unlock_stage` 헬퍼
  - `Stages.get_next_stage` / `is_last_stage` 헬퍼
  - `GameRoot._process_stage_clear_rewards()` — 첫 클리어 시 다음 스테이지 자동 해금 + Hard +500 / Nightmare +1000 일회성 골드 + Cursed Tomb 첫 클리어 시 캠페인 완주 플래그
  - `_format_result_extras()` 가 4가지 라인 (완주 메시지 / 스테이지 해금 / 첫 클리어 보너스 / 신규 업적) 을 통합 표시
  - StageSelect 카드에 클리어한 난이도 ★ 라벨 추가
  - Localization 4개 키 (result_stage_unlocked_fmt / result_first_clear_bonus_fmt / result_campaign_finished / stage_cleared_fmt)
- 검증: headless editor import 2-pass 통과, JSON sanity (5 stages chain forest→…→cursed_tomb→"") 통과, KO 233 / EN 427 글자 (둘 다 500 미만)
- 다음: 폰 실기에서 첫 클리어 시 자동 해금 결과창 라인 + StageSelect 클리어 마크 + Hard/Nightmare 보너스 골드 누적 검증

## 2026-05-18 (v0.29.1 — PGS·AdMob 플러그인 ClassNotFoundException 수정)

- 날짜: 2026-05-18
- 작업: v0.29.0 직후 사용자가 "여전히 순위표 동작 안 한다"고 보고. 실기기 (Galaxy S921N, Play Store 설치본 v0.28.0) 연결 후 logcat 으로 직접 진단.
- 발견: **v0.24.0 minifyEnabled 활성화 이후 모든 빌드**에서 PGS / AdMob 플러그인이 silently 안 동작하고 있었음.
  ```
  W/GodotPluginRegistry: Unable to load Godot plugin GodotPlayGameServices
    java.lang.ClassNotFoundException: com.jacobibanez.plugin.android.godotplaygameservices.GodotAndroidPlugin
  W/GodotPluginRegistry: Unable to load Godot plugin PoingGodotAdMob
    java.lang.ClassNotFoundException: com.poingstudios.godot.admob.ads.PoingGodotAdMob
  ```
  `proguard-rules.pro` 가 `com.godot.plugin.**` / `org.godotengine.plugin.**` 만 keep 했지만 실제 플러그인은 서드파티 namespace (`com.jacobibanez.**`, `com.poingstudios.**`) 에 있어 R8 이 stripping.
- 수정: 두 namespace 명시적 `-keep` 룰 추가. mapping.txt 로 두 클래스 모두 원래 이름 보존 확인 (난독화 X).
- 결정:
  - 패치 수준 (v0.29.0 → v0.29.1) — proguard-rules.pro 한 줄 추가 수준의 정밀 fix, 기능 변경 없음
  - 로컬 install 은 cert mismatch 로 sign-in 자체가 안 되므로 logcat 으로 "ClassNotFoundException 사라짐" 만 확인 가능. 완전 검증은 Play Store internal testing 트랙에서
  - mapping.txt 로 fix 적용 확정 후 바로 릴리즈
- 다음: 폰 실기 검증은 사용자가 Play Console internal testing 에 이번 AAB 업로드 후 진행

## 2026-05-18 (v0.29.0 — 이어하기 + Android Back + 클라우드 백업)

- 날짜: 2026-05-18
- 작업: v0.28.1 직후 사용자가 GitHub 이슈 2건([#1](https://github.com/jeiel85/nightseed-survivor/issues/1) Android Back 으로 앱 종료 / [#2](https://github.com/jeiel85/nightseed-survivor/issues/2) 게임 현황 저장) 를 가리킴. 사용자가 세 갈래(인게임 일시정지/Back · 런 이어하기 · PGS 클라우드)를 한 릴리즈에 묶기로 결정 → v0.29.0 minor 으로 작업·검증.
- 핵심 변경:
  - `project.godot` `application/config/quit_on_go_back=false` — Godot 기본 자동 종료 차단
  - 모든 화면이 `_notification(NOTIFICATION_WM_GO_BACK_REQUEST)` 핸들러 가짐. GameRoot 는 일시정지 메뉴, MainMenu 는 종료 확인, 서브 메뉴는 기존 `_on_back_pressed()` 호출
  - `RunPersist` autoload (`user://run_save.json`) — Player·WeaponManager·WaveManager·GameRoot 런 플래그를 capture/commit/clear. 일시정지 진입 / 앱 백그라운드 / quit-to-menu 시점에 저장, 사망·승리·새 게임 시작·결과 패널 버튼에서 삭제
  - `CloudSave` autoload — PlayGamesSnapshotsClient 래핑. `GameData.save_data()` 호출마다 dirty 플래그, 10초 throttle 업로드, MainMenu 진입 시 1회 load + safe merge (gold = max, unlocks = union)
  - `MainMenu` 상단에 "▶ 이어하기 (스테이지 · Lv.N · M:SS)" CTA — `RunPersist.has_save()` 일 때만 표시. `_on_resume_pressed()` 가 GameData 의 stage/character/difficulty 를 저장된 값으로 핀 후 GameRoot 진입
- 결정:
  - 분할 vs 묶음: 사용자가 "어차피 머지가 복잡해지니 한 번에" 선택. 한 릴리즈에 세 갈래 모두 포함
  - 적·투사체·픽업 미저장: WaveManager 가 `_elapsed` 만으로 자연스럽게 재구성되므로 별도 직렬화 불필요 — 이어하기 직후 짧은 정적 구간만 발생
  - 캐릭터 시그니처 패시브 내부 카운터(스택, 발사 카운트, 힐 cadence)는 리셋: 직렬화 비용 대비 체감 손실 작음. Known limitation 로 명시
  - 클라우드 충돌 자동 머지(union/max)만 구현. 수동 선택 UI 는 다음 릴리즈
  - Play Console "Saved games" 활성화 확인 필요 — 비활성이면 클라우드 부분 자동 비활성, 로컬 저장만 동작 (가드 있음)
- 검증:
  - Headless editor 컴파일 통과 (parse error 0, warning 0)
  - 인게임 폰 테스트는 사용자가 수행

## 2026-05-18 (v0.28.1 — 정령의 구 CD 표시 버그 + 레벨업 카드 오버플로 수정)

- 날짜: 2026-05-18
- 작업: v0.28.0 직후 사용자 인게임 캡처로 레벨업 카드의 "정령의 구" CD 텍스트가 `4575.54초 → 4026.48` 식으로 비현실적인 값이 나오고 화면 밖으로 튀어나오는 것을 발견. 같은 날 v0.28.1 패치로 수정.
- 핵심 변경:
  - `WeaponBase` 에 `get_display_cooldown()` / `get_display_next_cooldown()` 가상 메서드 추가. 기본 구현은 기존과 동일.
  - `SpiritOrb` 가 두 메서드 override — `DAMAGE_INTERVAL × cooldown_multiplier` 반환, 업그레이드는 발사 간격을 바꾸지 않으므로 next == current
  - `LevelUpUI._generate_options()` 가 `w.base_cooldown` 직접 곱셈 대신 새 메서드 호출하도록 교체
  - `LevelUpUI.tscn` Card1/Card2/Card3 의 `Stats` Label 모두 `autowrap_mode = 3` (WORD_SMART) 추가 — 안전망
- 결정:
  - 패치 수준(v0.28.0 → v0.28.1) — 코드 4파일·씬 1파일 한정의 표시 버그 수정. 기능 추가 없음.
  - 다른 무기는 모두 정상적인 `base_cooldown` 값(0.75~3.5)을 가지므로 영향 없음. SpiritOrb만 9999 sentinel을 쓰고 있어 단독 케이스.
  - 표면 증상은 텍스트 오버플로지만 근본 원인은 잘못된 숫자 → 양쪽 다 고침 (잘못된 숫자 자체를 못 만들게 + 만약 만들어져도 카드 밖으로 안 튀어나가게)

## 2026-05-18 (v0.28.0 — 스테이지 차별화 Phase 1, 팔레트 + 적 톤)

- 날짜: 2026-05-18
- 작업: v0.27.0 직후 사용자 피드백 "두번째 스테이지인데 배경이 똑같다" 대응. `docs/STAGE_DIFFERENTIATION_PLAN.md`의 Stage A(코드만, 자산 추가 없음)를 완료해 v0.28.0으로 릴리즈.
- 핵심 변경:
  - 5개 스테이지(`stages.json`) bg 팔레트 hue 명확히 분리 — 보이드/타일/펩블/decor/torch_glow 모두 한 hue로 통일성 유지하면서 채도/명도 차이 확대
    - Forest 녹, Frozen Wastes 청, Twilight Sanctum 보라+orange torch, Inferno Chasm 주홍, Cursed Tomb 자홍
  - `enemy_tint: [r,g,b,a]` 필드 신규 — 적의 modulate에 곱해질 색
  - `EnemySpawner.setup()`에서 stage tint 캐싱, `register_enemy()`에서 modulate 적용 (Splitter splitterling 자식들도 통일)
  - Forest는 `[1,1,1,1]` (base)로 두고, 나머지 4스테이지에 각자 hue tint
- 결정:
  - 버전 폭은 v0.28.0 minor — Stage A는 게임 분위기가 명확히 바뀌는 시각 리워크라 patch보다 minor가 자연스러움
  - 피격 white-flash와의 곱셈 상호작용은 우선 그대로 둠 → 폰 검증 후 어색하면 다음 패치
  - DeathBurst burst_color는 enemy.modulate 영향 안 받음 → 별도 fix 없이 유지
  - 보스/미니보스도 tint 입음 — 다음 단계에서 정체성 보존 여부 재검토
- 다음 후보 (계획서):
  - A4 — 스테이지별 BGM 분기 (절차 합성)
  - B1 — 스테이지 고유 파티클 (눈송이/영혼/잿가루/안개) — 자산 필요
  - B2 — enemy sprite hue-shift shader (자산 추가 없는 대안)

## 2026-05-17 (v0.27.0 — 시그니처 패시브 + 난이도 재조정 + PGS/AdMob fix)

- 날짜: 2026-05-17
- 작업: 한 세션에서 v0.26.0 후속 폴리시 + 신규 콘텐츠 묶음을 v0.27.0으로 릴리즈.
- 핵심 변경:
  - 캐릭터별 자동 발동 시그니처 패시브 5종 (BladeDance / SoulEcho / FleeAndReload / RecklessFury / EmberRenewal)
  - Forest 스테이지 난이도 재조정 — 초반 spawn 완화, 후반 압박 강화, max_enemies 200→280
  - v0.26.0 Known Issue "리더보드/광고 미동작" 해결 — 진단 정정 후 AndroidManifest meta-data 정적 주입 + plugin .aar/Maven deps 정적 선언으로 fallback 안전망
  - 무기 카드 중복 노출 버그 3중 방어
  - 결과 패널 영문 버튼 텍스트 잘림 fix
  - v0.26.0 "Pyromancer 공격 미작동 의심" Known Issue를 오진으로 close (FireWisp는 base attack 그 자체로 정상)
- 변경 파일 핵심:
  - `godot/scripts/player/passives/` 신규 6개 (base + 5 subclass)
  - `godot/scripts/weapons/WeaponBase.gd`, `WeaponManager.gd` — fired/weapon_fired 신호 + passive multiplier 합성
  - `godot/scripts/player/Player.gd` — passive 인스턴스화 + passive_xp_radius_bonus
  - `godot/scripts/core/Characters.gd`, `Localization.gd`, `godot/scripts/ui/CharacterSelect.gd`
  - `godot/data/stages.json` — Forest 곡선 재조정
  - `godot/scripts/enemies/EnemySpawner.gd`, `godot/scenes/main/GameRoot.tscn` — max_enemies 280
  - `godot/android/build/AndroidManifest.xml`, `build.gradle` — PGS/AdMob 정적 주입
  - `godot/scenes/main/GameRoot.tscn` — 결과 패널 버튼 폰트/clip_text
  - `godot/export_presets.cfg` — v0.27.0 / code 29
  - `docs/releases/v0.27.0.md`, `play_store/release_notes/v0.27.0.txt`, CHANGELOG.md
- 검증:
  - 로컬 headless editor import + GameRoot smoke 클린
  - 로컬 headless APK build → dexdump로 PGS 클래스 485개 + aapt2 dump xmltree로 manifest meta-data 7개 확인
  - 로컬 AAB build + 서명/dex 검증
- 결과:
  - main에 a8389ed까지 푸시, 태그 v0.27.0 푸시 → CI 4 플랫폼 빌드 + Web Pages 자동 배포 + GitHub Release 자동 생성 진행 중
- 후속 작업:
  - 폰 실기 검증 — PGS 로그인 + 리더보드 + AdMob 보상형 광고 + 캐릭터별 패시브 체감 + Forest 난이도 곡선
  - 다음 후보: ranged enemy 추가, 패시브 시각 피드백 (스택 인디케이터), LevelUp tooltip에 현재 패시브 표시

## 2026-05-17 (GitHub README / 저장소 메타데이터 최신화)

- 날짜: 2026-05-17
- 작업: GitHub 첫 화면에 표시되는 README와 저장소 description/topics를 현재 v0.26 상태에 맞춰 재정리.
- 변경 파일:
  - README.md
  - .agent/tasks.md
  - .agent/progress.md
  - CHANGELOG.md
- 검증:
  - `gh repo view`로 기존 GitHub description/homepage/topics 확인
  - README diff 정적 리뷰
  - `git diff --check` 통과
  - `godot --headless --path godot --quit` 실행 시도 — 로컬 PATH에서 `godot` 실행 파일을 찾을 수 없어 미실행
- 결과:
  - README 제목을 `잔불의 밤 (Nightseed Survivor)`로 정리
  - 현재 구현 상태, 콘텐츠 구성, 알려진 이슈, 로컬 실행/빌드, CI/릴리즈, 주요 문서를 최신 기준으로 정리
  - GitHub 저장소 설명과 토픽을 최신 프로젝트 상태에 맞춰 갱신
- 후속 작업:
  - push 후 GitHub Actions 상태 확인

## 2026-05-17 (README / GitHub Pages 소개 이미지 적용)

- 날짜: 2026-05-17
- 작업: 사용자가 다운로드 폴더에 준비한 도트 일러스트 2장을 README 상단 배너와 GitHub Pages 소개 페이지 히어로/공유 이미지로 적용.
- 변경 파일:
  - README.md
  - docs/images/readme.png
  - branding/index.html
  - branding/assets/pages.png
  - .github/workflows/android-build.yml
  - .agent/tasks.md
  - .agent/progress.md
  - CHANGELOG.md
- 검증:
  - 이미지 원본 크기 1672×941 확인
  - 정적 경로 및 GitHub Actions 배포 복사 경로 확인
  - `godot --headless --path godot --quit` 실행 시도 — 로컬 PATH에서 `godot` 실행 파일을 찾을 수 없어 미실행
- 결과:
  - README는 `docs/images/readme.png`를 상단에서 표시
  - GitHub Pages 소개 페이지는 `assets/pages.png`를 히어로 배경과 공유 카드 이미지로 사용
- 후속 작업:
  - push 후 GitHub Actions Pages 배포 결과 확인

## 2026-05-16 (v0.26.0 릴리즈 — LevelUp 픽셀아트 + Galmuri 폰트 + 다국어 layout)

- 날짜: 2026-05-16
- 작업: LevelUp 카드에 picture 자산 (panel_card_dark + rarity 글로우 4색) 통합, Pretendard → Galmuri 11 픽셀 폰트 일괄 교체, 메인 메뉴 다국어(영문/한국어) 모두 안전 fit 보정. PGS native 미해결 + Pyromancer 공격 버그 의심은 known issue로 명시.
- 변경 파일:
  - godot/export_presets.cfg (versionCode 27→28, versionName 0.25.1→0.26.0)
  - godot/scripts/ui/LevelUpUI.gd (panel + glow overlay 적용, SELECT outline)
  - godot/scenes/ui/LevelUpUI.tscn (폰트 사이즈 + 카드 높이 + 아이콘 사이즈)
  - godot/scripts/ui/MainMenu.gd, godot/scenes/ui/MainMenu.tscn (VBox 가운데 정렬, size_flags 명시)
  - godot/scripts/core/Localization.gd (영문 menu_next_goal 단축)
  - godot/project.godot (gui/theme/custom_font = Galmuri11, stretch_aspect=expand, clear_color navy)
  - godot/assets/fonts/Galmuri11.ttf (신규 5.1MB, OFL)
  - godot/assets/sprites/ui/panel/frame_card_glow_{blue,green,purple,gold}.9.png (채도 기반 알파 처리)
  - CHANGELOG.md, docs/releases/v0.26.0.md, play_store/release_notes/v0.26.0.txt
- 검증:
  - 폰 실기 검증 — 메인 메뉴 (한국어 + 영문 둘 다 fit), LevelUp 카드 (panel + glow + SELECT outline)
  - AAB 매니페스트 versionName "0.26.0" 확인
  - 로컬 AAB 빌드 + R8 서명 통과
- Known Issues:
  - PGS 리더보드 / AdMob 광고 native (.aar) 빌드 누락 — Godot 4.2 헤드리스 export quirk. GUI 에디터 빌드 필요. v0.26.1+ 예정
  - **Pyromancer 캐릭터 공격 미작동 의심** — 사용자 보고. FireWisp 코드 review로는 명확한 원인 못 찾음. v0.26.1에서 logcat 진단 + fix 예정
- 산출물:
  - C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.26.0.aab
  - C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.26.0-release-notes.txt
  - D:\Project\nightseed-survivor\build\nightseed-survivor-release.aab
  - D:\Project\nightseed-survivor\build\nightseed-survivor-release.mapping.txt

## 2026-05-16 (v0.25.1 릴리즈 — 한국어 게임 제목 정리)

- 날짜: 2026-05-16
- 작업: v0.25.0 픽셀아트 타이틀 로고가 "잔불의 밤"으로 바뀌었지만 안드로이드 앱 이름, 브랜딩 페이지에 옛 "밤의 씨앗: 서바이버" 표기가 남아있던 것을 일괄 정리. 영문은 "Nightseed Survivor" 유지. 게임 로직/자산 변화 없음.
- 변경 파일:
  - godot/project.godot (`config/name` + `config/name_localized` 추가)
  - godot/export_presets.cfg (versionCode 26→27, versionName 0.25.0→0.25.1)
  - branding/index.html (한국어 제목 10곳 + "7분"→"5분" 4곳)
  - CHANGELOG.md, docs/releases/v0.25.1.md, play_store/release_notes/v0.25.1.txt
- 검증:
  - AAB 매니페스트 versionName "0.25.1" 확인
  - 로컬 AAB 빌드 + R8 서명 통과
- Known Issue (계속):
  - ★ RANK / AdMob native (.aar) 빌드 누락 (Godot 4.2 헤드리스 export quirk). GUI 에디터 빌드 필요. v0.25.2 또는 v0.26.0에서 fix 예정
- 산출물:
  - C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.25.1.aab
  - C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.25.1-release-notes.txt
  - D:\Project\nightseed-survivor\build\nightseed-survivor-release.aab
  - D:\Project\nightseed-survivor\build\nightseed-survivor-release.mapping.txt

## 2026-05-16 (v0.25.0 릴리즈 준비 — 메인 메뉴 픽셀아트 리워크)

- 날짜: 2026-05-16
- 작업: ChatGPT(GPT-4o) 픽셀아트 자산 31장 + 5명 영웅 일러 배경 + 한국어/영어 픽셀아트 타이틀 로고로 메인 메뉴 시각 전면 리워크. 메뉴 버튼 3줄×2 재배치. 자산 후처리 자동화 파이프라인(흰 가장자리 crop / alpha padding / flood-fill / outline) 정착.
- 변경 파일:
  - godot/export_presets.cfg (versionCode 25→26, versionName 0.24.0→0.25.0)
  - godot/scenes/ui/MainMenu.tscn (TitleLabel→TitleImage, 3줄×2 행, TopRightRow 좌하단)
  - godot/scripts/ui/MainMenu.gd (BG hero-lineup 우선, title texture KO/EN 자동 스왑, icon alignment center)
  - godot/scripts/ui/ButtonStyles.gd (9-slice 마진 96/140/36 → 16/24/12 px 수정)
  - godot/scripts/core/Localization.gd (HEROES, ★ RANK, DIFF=난이도 이름만)
  - godot/assets/sprites/ui/ (P0/P1/P2 자산 31장 후처리)
  - godot/assets/sprites/ui/bg/bg_menu_hero_lineup.png (BG-04, 신규, 130 px 위로 shift)
  - godot/assets/logo/title_ko.png, title_en.png (LG-02/03, 신규)
  - CHANGELOG.md, docs/releases/v0.25.0.md, play_store/release_notes/v0.25.0.txt
  - docs/ASSETS_TO_GENERATE.md §1.1 (BG-04 캐릭터 영역 가운데 띠 구도 규칙)
- 검증:
  - 자산 31장 .import 자동 생성 + 헤드리스 부트 OK
  - 로컬 APK + AAB 빌드 + R8 서명 통과
  - 폰 실기 검증 — 메인 메뉴 시각 전체 OK (KO/EN 둘 다)
- Known Issue:
  - ★ RANK 버튼 클릭 시 PGS 리더보드 안 열림. APK/AAB에 PGS native (.aar) 누락. Godot 4.2 헤드리스 export가 EditorPlugin(AndroidExportPlugin)을 활성화하지 못하는 quirk. v0.24.0도 같은 상태였을 것 (당시 폰 미검증). v0.25.1 또는 v0.26.0에서 GUI 에디터 빌드로 fix 예정
- 산출물:
  - C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.25.0.aab
  - C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.25.0-release-notes.txt
  - D:\Project\nightseed-survivor\build\nightseed-survivor-release.aab
  - D:\Project\nightseed-survivor\build\nightseed-survivor-release.mapping.txt

## 2026-05-15 (P1/P2 UI 자산 생성 자동화)

- 날짜: 2026-05-15
- 작업: `docs/ASSETS_TO_GENERATE.md` 기준으로 기존 P0 자산을 보호하고, 없는 P1/P2 자산만 OpenAI Images API로 생성하는 자동화 스크립트 추가.
- 변경 파일:
  - scripts/generate_missing_ui_assets.py (신규)
  - docs/ASSETS_TO_GENERATE.md
  - CHANGELOG.md, HISTORY.md, .agent/progress.md, .agent/tasks.md
- 검증:
  - `python scripts\generate_missing_ui_assets.py --dry-run` 통과 — 누락 P1/P2 20개 확인, P0 및 기존 BG-02/BG-03 제외 확인
  - 실제 API 호출 시 `billing_hard_limit_reached`로 OpenAI 요청 중단. 자산 PNG는 생성되지 않음
- 결과:
  - 결제 한도 해제 후 같은 스크립트로 누락 자산 생성 재시도 가능
- 후속 작업:
  - OpenAI billing hard limit 해제 후 `python scripts\generate_missing_ui_assets.py` 재실행
  - 생성 완료 후 Godot import 및 headless 검증

## 2026-05-15 (v0.24.0 릴리즈 준비 — UI 리워크 1차 + AdMob SDK)

- 날짜: 2026-05-15
- 작업: v0.23.0 이후 누적된 UI 비주얼 리워크 1차 + AdMob 보상형 SDK 통합 + 문서·밸런스 정리를 v0.24.0으로 묶음. export_presets.cfg versionCode 24→25, versionName 0.23.0→0.24.0. minSdkVersion 21→24 (AdMob aar 요구로 인한 강제 상승, Android 5.x~6.x 단말 제외).
- 변경 파일:
  - godot/export_presets.cfg (versionCode/Name + min_sdk 24)
  - CHANGELOG.md (Unreleased × 4 → v0.24.0 통합)
  - docs/releases/v0.24.0.md (신규, GitHub Release 본문)
  - play_store/release_notes/v0.24.0.txt (신규, 다국어 KO/EN, 500자 이하)
  - HISTORY.md, .agent/progress.md, .agent/tasks.md
  - build/nightseed-survivor-release.aab (산출물)
  - build/nightseed-survivor-release.mapping.txt (R8 deobfuscation)
- 검증:
  - 로컬 AAB 빌드 + 키스토어 서명 (nightseed alias) 통과
  - mapping.txt 생성 확인
  - 폰 실기 검증은 사용자 직접 (이번 릴리즈가 비주얼 확인용)
- 결과:
  - 폰 설치 가능한 AAB + 다국어 노트가 바탕화면에 준비됨
  - 태그 푸시는 사용자 폰 검증 후 결정하도록 보류
- 후속 작업:
  - 사용자 폰에서 UI 확인 → OK면 태그 푸시(`git tag -a v0.24.0 && git push origin v0.24.0`) → CI 자동 GitHub Release
  - 추가 애셋 필요 여부 결정
  - Phase UI-3 이후 진행

## 2026-05-15 (메인 메뉴 Nightseed 비주얼 리워크 1차)

- 날짜: 2026-05-15
- 작업: docs/UI_ART_DIRECTION_ROADMAP.md §4.1·§5 기준으로 Phase UI-1 공통 버튼 키트 + Phase UI-2 메인 메뉴 1차 리워크를 함께 진행. 신규 이미지 애셋 없이 ButtonStyles 확장 + 절차 배경 + 기존 캐릭터 스프라이트 기반 쇼케이스로 구현.
- 변경 파일:
  - godot/scripts/ui/ButtonStyles.gd (Moon/Stone 스타일 추가)
  - godot/scripts/ui/MenuBackdrop.gd (신규)
  - godot/scripts/ui/CharacterShowcase.gd (신규)
  - godot/scenes/ui/MainMenu.tscn (MenuBackdrop / CharacterShowcase 노드 추가, 새 스타일 연결)
  - godot/scripts/ui/MainMenu.gd (타이틀 외곽선, 새 버튼 스타일, 쇼케이스 갱신)
  - CHANGELOG.md, .agent/tasks.md, .agent/progress.md, HISTORY.md
- 검증:
  - `godot --headless --path godot --quit` 통과 (GDScript 파싱 에러 0)
  - 2-pass 에디터 임포트로 `CharacterShowcase`/`MenuBackdrop` 글로벌 클래스 캐시 등록 확인
  - `godot --headless --path godot --quit-after 30` 부트 + MainMenu 30프레임 실행 — 스크립트 에러 0
  - 720x1280 / 540x960 디자인 좌표에서 CharacterShowcase 사각형(360×180, y=480~660)이 StatusCard(y≤480)·BtnPlay(y≥672)와 겹치지 않음을 좌표 정적 확인
- 결과:
  - 메인 메뉴가 단색 ColorRect + 사각 버튼 모음에서 "달빛 밤숲 앞에 선 캐릭터 + Moon CTA + Stone 보조 메뉴" 구성으로 전환
  - 새 일러스트/리소스 추가 없음 — 모두 절차 묘사 + 기존 16×16 스프라이트
- 후속 작업:
  - 폰 실기 빌드(AAB)에서 가독성/겹침 최종 확인
  - 1차 리워크 후 실제 필요한 애셋(메뉴 배경 일러스트, 캐릭터 큰 portrait, 9-slice, 출정/상점/도감/설정/업적 아이콘) 목록을 다음 세션에서 산출
  - Phase UI-3 캐릭터 쇼케이스 고도화 (큰 portrait 도입), Phase UI-4 레벨업 카드 리워크

## 2026-05-15 (다음 UI 리워크 착수 판단)

- 날짜: 2026-05-15
- 작업: 다음 세션에서 메인 메뉴 Nightseed 비주얼 리워크를 바로 시작할 수 있도록 착수 순서와 애셋 판단 기록
- 변경 파일:
  - docs/UI_ART_DIRECTION_ROADMAP.md
  - .agent/tasks.md
  - .agent/progress.md
  - CHANGELOG.md
- 검증:
  - 문서 변경만 수행하여 Godot 실행/빌드 검증은 생략
- 결과:
  - 이미지 애셋 선제작이 아니라 공통 UI 키트와 메인 메뉴 구조 개선부터 진행하도록 기록 완료
- 후속 작업:
  - `ButtonStyles.gd` Moon/Stone 스타일 추가 후 메인 메뉴 Nightseed 비주얼 리워크 1차 진행

## 2026-05-15 (AdMob 보상형 광고 SDK 통합 — 테스트 광고 ID로)

- 날짜: 2026-05-15
- 작업: 사용자 AdMob ID 수급 전 단계에서 가능한 모든 통합 작업 진행. SDK + 플러그인 배치, AdManager 새 API로 재작성, 에디터 임포트 검증까지 완료. 실제 ID 교체는 사용자가 Play Console에서 공개 트랙으로 전환 후 AdMob 콘솔에 앱 등록할 때.
- 변경 파일:
  - godot/addons/admob/ (신규, 전체)
  - godot/scripts/core/AdManager.gd
  - godot/project.godot (editor_plugins)
  - godot/android/build/proguard-rules.pro
  - docs/ADMOB_SETUP.md
  - CHANGELOG.md, .agent/tasks.md, .agent/progress.md
- 검증:
  - Godot 4.2.2 헤드리스 에디터 임포트 통과 (GDScript 파싱 에러 0)
  - 글로벌 클래스 캐시 2-pass 후 `MobileAds`, `RewardedAdLoader`, `RewardedAd`, `AdRequest`, `OnInitializationCompleteListener`, `OnUserEarnedRewardListener`, `RewardedAdLoadCallback`, `FullScreenContentCallback`, `LoadAdError`, `AdError`, `RewardedItem` 인식
- 후속 작업:
  - 비공개 테스트 트랙용 AAB 빌드 + 폰 검증 — 부활/골드 2배 CTA 표시, 광고 재생, 보상 적용 확인
  - 사용자 AdMob 콘솔 등록 (공개 트랙 출시 후) → 실제 App ID와 광고 단위 ID 수급 → `config.gd`, `AdManager.gd` 두 상수 교체

## 2026-05-15 (UI 아트 디렉션 로드맵 작성)

- 날짜: 2026-05-15
- 작업: 현재 UI의 제품감/아트 방향 부족 문제를 해결하기 위한 단계별 작업 계획서 작성
- 변경 파일:
  - docs/UI_ART_DIRECTION_ROADMAP.md
  - docs/ROADMAP.md
  - .agent/tasks.md
  - .agent/progress.md
  - CHANGELOG.md
- 검증:
  - 문서 변경만 수행하여 Godot 실행/빌드 검증은 생략
- 결과:
  - Nightseed UI 디자인 철학과 메인 메뉴/레벨업/결과 화면 리워크 단계를 다음 세션에서 바로 작업 가능한 수준으로 정리
- 후속 작업:
  - `feat(ui): 메인 메뉴 Nightseed 비주얼 리워크 1차` 착수

## 2026-05-15 (기준 문서 정리 + UI/Normal 완화)

- 날짜: 2026-05-15
- 작업: 현재 실제 구현 상태에 맞춰 5분 러닝타임 기준을 문서에 반영하고, 모바일 UI 피드백 3건 및 Normal 첫 스테이지 난이도 완화 반영
- 변경 파일:
  - AGENTS.md, README.md
  - docs/GAME_SPEC.md, docs/BALANCE.md, docs/ROADMAP.md, docs/COMMERCIALIZATION_ANALYSIS.md, docs/PLAY_GAMES_SERVICES_SETUP.md
  - .agent/tasks.md, .agent/progress.md
  - godot/scenes/ui/StoryBanner.tscn, godot/scenes/ui/MainMenu.tscn, godot/scenes/ui/LevelUpUI.tscn
  - godot/scripts/core/Difficulty.gd
  - godot/data/stages.json
  - CHANGELOG.md
- 검증:
  - 빌드 환경이 아니므로 Godot 실행/빌드는 생략
  - `stages.json`, `story_dialogues.json`, `story_terms.json` 문법 확인
  - 주요 문자열 및 변경 diff 정적 리뷰
- 결과:
  - 10분 기준으로 남아 있던 현재 문서를 5분/5분 30초 기준으로 정리
  - 스토리 자막이 HUD 아래로 내려가고, 우상단 메뉴 버튼 여백 및 레벨업 카드 폰트 가독성 개선
  - Normal 피해량과 Forest 웨이브 밀도를 낮춰 첫 스테이지 체감을 조금 느슨하게 조정
- 후속 작업:
  - 다음 빌드 가능 환경에서 Godot headless, Android 산출물, 실기 UI/난이도 확인

## 2026-05-14 (v0.23.0: 폰트 대확대 — 모바일 가독성 최종 보정)

- 날짜: 2026-05-14
- 작업: v0.22의 +4 폭이 여전히 "답답하다"는 피드백. 메인 메뉴 / HUD 폰트 ~1.7배로 재조정
- 변경 파일:
  - godot/scenes/ui/MainMenu.tscn (모든 폰트 + 컨테이너 높이 일괄)
  - godot/scenes/main/HUD.tscn (모든 폰트 + 아이콘 + 바 두께 + top bar 높이)
  - godot/scripts/ui/HUD.gd (TOP_BAR_BASE_HEIGHT 140 → 210)
  - godot/export_presets.cfg (0.22.0 → 0.23.0, code 23 → 24)
  - CHANGELOG.md, docs/releases/v0.23.0.md, play_store/release_notes/v0.23.0.txt
- 검증:
  - `godot --headless` MainMenu / HUD 씬 로드 에러 없음
- 결과:
  - PLAY 48→76, 시간 34→56, 스탯 20→34, HP 18→28 등 대확대
  - 컨테이너 높이도 같이 키워서 폰트 잘림 없음
  - 레벨업 카드는 v0.22에서 충분히 크다고 판단, 손대지 않음
- 후속 작업:
  - 폰 실기 검증 (이번엔 폰트 충분히 보이는지)

## 2026-05-14 (v0.22.0: 폰트 가독성 + HUD 아이콘 + 스토리 메뉴)

- 날짜: 2026-05-14
- 작업: v0.21.0 폰 빌드 후 사용자 피드백 4건 일괄 대응 — 폰트 너무 작음, HUD 밋밋함, Spirit Orb 아이콘이 XP 픽업과 동일, 스토리 다시 읽기 메뉴 부재
- 변경 파일:
  - godot/scenes/ui/MainMenu.tscn (폰트 +4 일괄)
  - godot/scenes/main/HUD.tscn (top bar 112→140, 폰트 +4, Lv/Kills/Gold 아이콘 셀 추가, 하단 슬레이트 경계선, HP 라벨 외곽선)
  - godot/scripts/ui/HUD.gd (TOP_BAR_BASE_HEIGHT 112→140, 라벨 노드 경로 갱신)
  - godot/scenes/ui/LevelUpUI.tscn (카드 high 320→380, 아이콘 70→96, 헤더 32→40, 폰트 +4)
  - godot/scripts/ui/LevelUpUI.gd (아이콘 self_modulate 무기 컬러 tint)
  - godot/scenes/ui/StoryUI.tscn + godot/scripts/ui/StoryUI.gd (신규 — 스토리 다시 읽기 화면)
  - godot/scripts/ui/MainMenu.gd (btn_codex 라우트 → StoryUI, 라벨 키 btn_story)
  - godot/scripts/core/Localization.gd (9개 키 추가)
  - godot/export_presets.cfg (0.21.0 → 0.22.0, code 22 → 23)
  - CHANGELOG.md, docs/releases/v0.22.0.md, play_store/release_notes/v0.22.0.txt
- 검증:
  - `godot --headless` MainMenu / HUD / LevelUpUI / StoryUI 네 씬 로드 에러 없음
- 결과:
  - 모바일에서 글씨 가독성 회복
  - HUD가 텍스트 일색에서 아이콘+경계선 있는 정보 패널로
  - 레벨업 카드 아이콘이 픽업과 시각 구분 (컬러 tint + 큰 사이즈 + 카드 보더)
  - 새 스토리 메뉴로 잠금/해금 별 대사 다시 보기 가능
- 후속 작업:
  - 폰 실기 검증 (v0.22.0 AAB Play Console 업로드 후)
  - 추후 무기 스프라이트 셋 자체 교체 (Kenney 외 후보 탐색 필요)

## 2026-05-14 (v0.21.0: 모바일 레이아웃 수정 — 빈 공간 메우기)

- 날짜: 2026-05-14
- 작업: v0.20.0 빌드를 폰에서 돌려본 뒤 발견한 모바일 레이아웃 결함 3개 수정. 게임플레이는 손대지 않음
- 변경 파일:
  - godot/scenes/ui/MainMenu.tscn (Spacer EXPAND + BottomSpacer 추가)
  - godot/scenes/ui/LevelUpUI.tscn (카드 size_flags_vertical=3 제거, custom_minimum_size 296→320, VBox alignment=1)
  - godot/scenes/main/HUD.tscn (XP 바 위치 96→94, 높이 12→16)
  - godot/scripts/ui/HUD.gd (`_init_xp_bar_style` 추가 — XP 바 파란 fill + 어두운 배경)
  - godot/export_presets.cfg (version 0.20.0 → 0.21.0, versionCode 21 → 22)
  - CHANGELOG.md, docs/releases/v0.21.0.md, play_store/release_notes/v0.21.0.txt
- 검증:
  - `godot --headless` MainMenu / LevelUpUI / HUD 씬 로드 에러 없음
  - 실기 체감 검증: 사용자 폰에서 v0.21.0 빌드로 재확인 예정
- 결과:
  - 메인 메뉴: 액션 블록이 화면 중앙 아래(엄지 위치)로 이동, 하단 빈 공간 사라짐
  - 레벨업 카드: 자연 높이로 클러스터링, 카드 안쪽 빈 공간 사라짐
  - HUD: HP/XP 두 바가 한 정보 단위로 보임
- 후속 작업:
  - v0.21.0 AAB Play Console 업로드 + PGS 실기 검증

## 2026-05-14 (v0.20.0: UI 폴리시 — 외부 리뷰 반영)

- 날짜: 2026-05-14
- 작업: 비공개 테스트 첫 외부 리뷰("UI 좀 손봤으면")에 대응한 짧은 UI 디테일 폴리시
- 변경 파일:
  - godot/scenes/ui/MainMenu.tscn, godot/scripts/ui/MainMenu.gd (Language/Credits를 상단 우측 코너로 이동, 푸터 행 제거)
  - godot/scripts/ui/HUD.gd (HP 바 채움 색 동적 변경 + 30% 이하 알파 펄스)
  - godot/scripts/ui/LevelUpUI.gd (카드 탭 시 scale 0.96 → 1.0 시각 피드백)
  - godot/export_presets.cfg (version 0.19.0 → 0.20.0, versionCode 20 → 21)
  - CHANGELOG.md, docs/releases/v0.20.0.md, play_store/release_notes/v0.20.0.txt
- 검증:
  - `godot --headless` MainMenu / HUD / LevelUpUI 씬 로드 에러 없음
  - 실기 체감 검증은 GitHub Actions 산출물 / 폰 빌드로 확인 예정
- 결과:
  - 메인 메뉴 첫 화면 버튼 9개 → 7개(PLAY + 6) + 코너 미니 2개로 시각 밀도 감소
  - HP 위험 상태가 색·펄스로 즉시 알아챌 수 있게 됨
  - 레벨업 카드 탭이 "진짜 눌렸나" 의심되지 않게 됨
- 후속 작업:
  - 폰에서 실기 검증
  - 추가 리뷰가 더 구체적으로 들어오면 2차 패스(카드 배경 그라데이션, 메뉴 분위기 배경)

## 2026-05-14 (Phase 1: 제품감 정리)

- 날짜: 2026-05-14
- 작업: 상용화 분석 Phase 1 — 메인 메뉴/HUD/레벨업 카드/결과 화면 가독성과 정보 위계 개선
- 변경 파일:
  - godot/scenes/ui/MainMenu.tscn, godot/scripts/ui/MainMenu.gd (정보 카드 + 1차/2차 행 분리, 다음 강화 힌트)
  - godot/scenes/main/HUD.tscn, godot/scripts/ui/HUD.gd (상단 영역 168→112px 축소, Time 강조)
  - godot/scenes/ui/LevelUpUI.tscn, godot/scripts/ui/LevelUpUI.gd (태그 + 현재 레벨 + 실제 수치 변화 + 역할 칩)
  - godot/scenes/main/GameRoot.tscn, godot/scripts/core/GameRoot.gd (결과 화면 배경 톤·타이틀 팝·골드 카운트업·다음 강화 힌트)
  - godot/scripts/core/Localization.gd (메뉴/레벨업/결과 화면용 신규 키)
  - CHANGELOG.md, .agent/tasks.md, .agent/progress.md (이력 갱신)
- 검증:
  - `godot --headless --path godot --quit` 통과 (스크립트 파싱 OK)
  - `godot --headless --path godot --editor --quit-after 400` 1회 import 성공
  - 인게임 실기 검증은 GitHub Actions의 export·릴리즈 단계에서 진행
- 결과:
  - 첫 화면(메인 메뉴)에서 1차 행동(시작/캐릭터/스테이지/난이도)이 시각적으로 분리됨
  - HUD 상단 점유 면적 약 33% 축소
  - 레벨업 카드가 "DMG +25%" 같은 일반 문구 대신 무기별 실제 수치 변화와 역할 태그를 표시
  - 결과 화면에 골드 카운트업, 다음 강화까지 남은 골드, 신규 업적 강조 추가
- 후속 작업:
  - Phase 2 전투 체감 (무기별 실제 레벨업 설명, Fire Wisp 타깃팅 등)
  - 스테이지별 배경 톤 정리
  - 저장 데이터 schema_version 도입 여부 결정

## 2026-05-14

- 날짜: 2026-05-14
- 작업: 상용화 개선 분석 보고서 작성
- 변경 파일:
  - docs/COMMERCIALIZATION_ANALYSIS.md (신규)
  - .agent/tasks.md (수정)
  - .agent/progress.md (수정)
  - CHANGELOG.md (수정)
- 검증:
  - 저장소 문서, 실제 Godot 스크립트/씬/데이터, 스토어 스크린샷 확인
  - Google Play Games Level Up, Google Play 광고 정책, PGS 통계, GameRefinery 2026년 4월 시장 리뷰, Survivors-like 장르 개요 확인
  - 문서 변경만 수행하여 Godot headless 실행은 생략
- 결과:
  - 디자인 리워크, 전투 체감, 데이터화, 성능, 저장/플랫폼 QA, 출시 패키징 우선순위를 정리한 보고서 추가 완료
- 후속 작업:
  - 메인 메뉴/HUD/레벨업/결과 화면 Product Polish 착수
  - 저장 데이터 schema_version 도입 여부 결정 및 마이그레이션 계획 작성

## 2026-05-13

- 날짜: 2026-05-13
- 작업: Nightseed 런타임 스토리 연결 (StoryBanner + CodexUI)
- 변경 파일:
  - godot/data/story_dialogues.json (신규)
  - godot/scripts/core/Story.gd (신규 autoload)
  - godot/scripts/ui/StoryBanner.gd (신규)
  - godot/scenes/ui/StoryBanner.tscn (신규)
  - godot/scripts/ui/CodexUI.gd (신규)
  - godot/scenes/ui/CodexUI.tscn (신규)
  - godot/project.godot (Story autoload 등록)
  - godot/scripts/core/WaveManager.gd (`boss_spawned` 시그널 추가)
  - godot/scripts/core/GameRoot.gd (스테이지 인트로/보스 등장/승리 자막 연결)
  - godot/scenes/main/GameRoot.tscn (StoryBanner 노드, Result 부제 라벨 추가)
  - godot/scripts/ui/MainMenu.gd (CODEX 버튼 연결)
  - godot/scenes/ui/MainMenu.tscn (CODEX 버튼 추가)
  - godot/scripts/core/Localization.gd (codex_*, boss_warning, result_fragment_recovered 등 키 추가)
  - .agent/tasks.md, .agent/progress.md, .agent/decisions.md, CHANGELOG.md (수정)
- 검증:
  - `godot/data/story_dialogues.json` JSON 문법 검사 통과
  - 정적 코드 리뷰로 노드 경로/시그널/Localization 키 일치 확인
  - 로컬 환경에서 `godot` 실행 파일이 PATH에 없어 Godot headless 검증은 미실행 — Godot 설치 환경에서 한 판 플레이 검증 필요
- 결과:
  - 게임 시작 시 스테이지 인트로, 보스 등장 시 경고 + 보스 대사, 승리 시 클리어 대사가 비차단 자막으로 흐름
  - 메인 메뉴 → CODEX 진입 가능, KO/EN 토글 동기화
- 후속 작업:
  - 반복 플레이 시 인트로를 반복 힌트로 대체하는 분기
  - 용어 잠금/해금 (스테이지 클리어 시 추가 용어 노출)

## 2026-05-13

- 날짜: 2026-05-13
- 작업: Nightseed 스토리 기반 문서화 및 스테이지 문구 반영
- 변경 파일:
  - docs/story/README.md (신규)
  - docs/story/STORY_FINAL_SPEC.md (신규)
  - docs/story/STORY_NIGHTSEED_LORE.md (신규)
  - docs/story/STORY_STAGE_DIALOGUE.md (신규)
  - docs/story/STORY_UI_COPY.md (신규)
  - docs/story/source/nightseed-lore-story-update/ (원본 설계서 이동)
  - godot/data/story_terms.json (신규)
  - godot/data/stages.json (수정)
  - godot/scripts/core/Localization.gd (수정)
  - docs/GAME_SPEC.md (수정)
  - docs/ARCHITECTURE.md (수정)
  - docs/ROADMAP.md (수정)
  - .agent/tasks.md (수정)
  - .agent/progress.md (수정)
  - .agent/decisions.md (수정)
  - CHANGELOG.md (수정)
- 검증:
  - `godot/data/stages.json`, `godot/data/story_terms.json` JSON 문법 검사 통과
  - `godot --headless --path godot --quit` 실행 시도
  - 로컬 환경에서 `godot` 실행 파일을 찾을 수 없어 Godot headless 검증은 미실행
- 결과:
  - 스토리 기준 문서와 기반 데이터 추가 완료. 런타임 실행 검증은 CI 또는 Godot 설치 환경에서 확인 필요.
- 후속 작업:
  - 런타임 스토리 이벤트 UI 구현

## 2026-05-13

- 날짜: 2026-05-13
- 작업: GitHub Pages 배포 구조 개편 및 브랜딩 페이지 적용
- 변경 파일:
  - branding/index.html (신규)
  - .github/workflows/android-build.yml (수정)
- 검증:
  - 브랜딩 페이지 HTML 생성 확인
  - GitHub Actions 워크플로우 로직 수정 확인 (루트: 브랜딩, /live: 게임)
- 결과:
  - 성공. 이제 `main` 브랜치 푸시 시 새로운 구조로 자동 배포됨.
- 후속 작업:
  - 브랜딩 페이지 디자인 고도화 (필요시)

## 2026-05-07

- 날짜: 2026-05-07
- 작업: Milestone 1 Playable Prototype 구현 (Godot 프로젝트 초기화 및 기본 생존 루프)
- 변경 파일:
  - godot/project.godot
  - godot/scenes/main/GameRoot.tscn
  - godot/scenes/main/HUD.tscn
  - godot/scenes/player/Player.tscn
  - godot/scenes/enemies/EnemyBase.tscn
  - godot/scripts/core/GameRoot.gd
  - godot/scripts/player/Player.gd
  - godot/scripts/enemies/EnemyBase.gd
  - godot/scripts/enemies/EnemySpawner.gd
  - godot/scripts/ui/HUD.gd
  - .agent/tasks.md
  - .agent/progress.md
  - .agent/decisions.md
  - CHANGELOG.md
  - HISTORY.md
- 검증:
  - `godot --headless --path godot --quit` 실행 시도
  - CI는 로컬 푸시 후 GitHub Actions 확인 예정
- 결과:
  - 플레이어 이동, 적 스폰/추적, 접촉 데미지, HP/HUD, 게임오버 루프 구현 완료
- 후속 작업:
  - Milestone 2(자동 무기/전투 루프) 구현

## 2026-05-06

- 작업: Nightseed Survivor 최종 설계 묶음 작성
- 변경 파일:
  - README.md
  - AGENTS.md
  - CHANGELOG.md
  - HISTORY.md
  - docs/GAME_SPEC.md
  - docs/IMPROVEMENT_STRATEGY.md
  - docs/ASSET_GUIDE.md
  - docs/ARCHITECTURE.md
  - docs/ROADMAP.md
  - docs/BALANCE.md
  - docs/RELEASE_CHECKLIST.md
  - .agent/tasks.md
  - .agent/progress.md
  - .agent/decisions.md
  - prompts/FIRST_AGENT_PROMPT.md
- 검증:
  - 문서 구조 생성 확인
  - 실제 Godot 프로젝트 생성 및 실행 검증은 아직 수행하지 않음
- 결과:
  - 성공
- 후속 작업:
  - GitHub 저장소 생성
  - 문서 묶음 업로드
  - Godot 프로젝트 초기화
  - Milestone 1: Playable Prototype 구현 시작
