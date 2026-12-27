# Decisions

## 2026-12-27 — 광고 제거 구매

### Decision: 보상형 광고는 그대로 두고 광고 제거 1회 구매만 더한다

Reason:

- 사용자 승인(2026-12-27). 띠 광고와 전면 광고는 넣지 않는다.
- 구매자와 광고를 보는 사람의 하루 횟수를 같게 해, 구매가 힘을 파는 것이 되지 않게 한다.

### Decision: 결제 플러그인을 내려받지 않고 `android/build`에 작은 클래스를 둔다

Reason:

- 파는 것이 하나라 필요한 기능이 적고, 외부 플러그인은 Godot 버전을 올릴 때마다 맞춰야 한다.

## 2026-12-27 — 전면 개편

### Decision: 큰 기술도 버튼 없이 이동으로 쓴다

Reason:

- `AGENTS.md`와 `GAME_SPEC.md`가 공격 버튼을 두지 않고 한 손으로 하게 정했다.
- 달이 차면 고리를 보여 주고, 적을 고리 안으로 끌어들이면 터지게 했다. 언제 쓸지는 여전히 플레이어가 움직임으로 정한다.

### Decision: 도트 그림을 버리고 큰 원본을 밉맵으로 줄여 그린다

Reason:

- 카메라가 두 배로 확대하므로 32px 그림은 화면에서 거칠게 보인다.
- 1:1 스냅 규칙(`SpriteArt`)과 최근접 필터는 도트 그림 전용이라 함께 없앴다.

### Decision: 짧은 전투 효과는 노드가 아니라 기록으로 다룬다

Reason:

- 막판에는 1초에 열 마리 넘게 죽는다. 불꽃과 숫자마다 노드를 만들면 그것이 가장 비싸진다.

## 2026-12-26 — 완성도 수정 (v0.38.0)

### Decision: 이어하기는 무기 수치를 복사하지 않고 성장 과정을 재생해 복원한다

Reason:

- `upgrade()`/`evolve()`는 피해량·쿨다운 말고도 투사체 수, 궤도 반지름, 범위 같은 값을 함께 바꾼다. 저장에서 `base_damage`/`base_cooldown`만 옮기면 그 나머지가 빠진다(5레벨 진화 정령의 구가 구체 하나로 돌아옴).
- 무기마다 저장할 필드를 늘리는 대신 저장된 `level`·`evolved`로 같은 함수를 다시 부르면(`WeaponBase.restore_progress`) 무기가 늘어도 저장 형식이 그대로다. 진화한 무기는 강화 카드가 더 나오지 않으므로 재생 순서가 실제 순서와 같다.
- 화면의 적은 여전히 저장하지 않는다. 대신 보스가 나온 뒤 처치 전에 저장된 판은 보스를 다시 소환한다(체력 가득). 보스 체력까지 저장하는 것은 적 저장 전체를 여는 일이라 이번 범위 밖.

### Decision: 클라우드 저장은 "복원용"으로 두고, 골드·선택은 이 기기가 모르는 스냅샷에서만 받는다

Reason:

- 해금·업적·클리어 기록·강화 레벨은 늘기만 하므로 합집합/최댓값 병합이 항상 안전하다.
- 골드와 선택(캐릭터·스테이지·난이도)은 줄거나 바뀔 수 있다. 전에는 `max(로컬, 클라우드)`라서 상점에서 쓴 골드가 다음 실행 때 되살아났다. 이제 스냅샷의 `saved_at`이 이 기기가 마지막으로 쓰거나 병합한 시각(`cloud_seen_at`)보다 새로울 때만 받는다(재설치 복원, 다른 기기의 저장).
- 클라우드를 읽기 전에는 쓰지 않는다. 로그인이 늦게 끝나도 새로 설치한 기기의 빈 상태가 기존 스냅샷을 덮지 않게 하기 위해서다. 읽기가 실패하면 간격을 늘려 다시 시도한다.
- 두 기기를 번갈아 쓰는 실시간 동기화(기기별 골드 증감 합산)는 하지 않는다. 지금 요구는 재설치·기기 교체 복원이고, 그 이상은 서버 없는 구조에서 맞추기 어렵다. 개인정보처리방침과 릴리즈 노트에 이 범위를 적었다.
- PGS 충돌 콜백 경로는 같은 병합 함수를 쓰지만 기기에서 확인하지 못했다.

### Decision: 판 골드는 결과 화면에 들어갈 때 반영한다

Reason:

- 전에는 결과 화면의 버튼을 눌러야 반영돼서, 결과 화면에서 앱을 닫으면 그 판의 골드가 사라졌다.
- `_banked_gold`에 이미 반영한 양을 적어 두고 차액만 더한다. 2배 보상·부활 뒤 재사망처럼 같은 판에서 여러 번 불려도 중복되지 않고, 이어하기 저장(`run_flags.banked_gold`)에도 실어 복원 뒤 다시 더하지 않는다.
- 저장된 판을 메뉴에서 버릴 때도 아직 반영되지 않은 골드를 더한다. 경고 문구에 그 사실을 적는다.

### Decision: 진동 토글은 제거하지 않고 연결한다 (`VIBRATE` 권한 추가)

Reason:

- 연결이 작다: `Input.vibrate_handheld` 호출 세 곳과 프리셋 권한 한 줄. 토글과 저장값은 이미 있었다.
- AGENTS.md §9의 "새 권한 추가"에 해당한다. 2026-12-26 작업 지시가 "작으면 연결, 아니면 토글 제거"로 범위를 정했고, PR 머지가 승인 지점이다. `VIBRATE`는 설치 때 묻지 않는 일반 권한이고 데이터 접근이 없다.

### Decision: PR에서는 헤드리스 테스트만 돌리고 빌드 워크플로는 수동 실행하지 않는다

Reason:

- `android-build.yml`은 `main` push에서 Pages 배포까지 하는 릴리즈 경로다. 이번 작업 지시가 릴리즈 워크플로 실행을 금했다.
- 대신 export 없는 `tests.yml`을 PR 트리거로 추가했다. 값: Android export(새 권한 포함)는 머지 뒤 `main` 빌드에서 처음 확인된다.

### 저장 데이터 변경 기록 (AGENTS.md §12)

`user://save_data.json` (메타 진행)

```text
변경 전 구조: gold, permanent_upgrades, unlocked_*, achievements, stages_cleared, selected_*, difficulty, 언어·음량·진동 설정. 파일에 직접 덮어씀.
변경 후 구조: 위 키 그대로 + cloud_seen_at(float, 기기 로컬). 쓰기는 save_data.json.tmp → 기존 파일을 save_data.json.bak으로(읽을 수 있는 파일일 때만, 깨진 파일은 정상 .bak을 덮지 않고 버림) → 교체.
마이그레이션 방법: 없음. 키 이름·경로·의미는 그대로이고 cloud_seen_at이 없으면 0으로 읽는다(= 다음 클라우드 스냅샷을 새 소식으로 취급, 이전 버전과 같은 골드 max 병합이 한 번 일어남).
실패 시 동작: 본 파일이 없거나 JSON이 아니면 .bak을 읽고 본 파일로 되살린다. 둘 다 못 읽으면 기본값으로 시작한다(이전과 같음). 타입이 다른 값은 기본값으로 대체한다.
롤백 가능 여부: 가능. 이전 버전은 모르는 키(cloud_seen_at)를 무시하고 .bak/.tmp 파일을 읽지 않는다.
검증 방법: tests/verify_save_resume.gd의 save-file·meta-save 구간(왕복, 깨진 본 파일 + .bak 복구, 잘못된 타입). 기기에서 빌드 42 → 43 덮어 설치는 미확인.
```

`user://run_save.json` (이어하기)

```text
변경 전 구조: schema, saved_at, stage, character, difficulty, player, weapons[{name, level, evolved, …}], passives, weapon_manager, wave_elapsed, survival_time, run_flags.
변경 후 구조: 위 그대로 + character_passive(dict), boss_defeated(bool), pending_level_ups(int), run_flags.banked_gold(int). schema 번호는 올리지 않음(추가 키만 있고 전부 선택).
마이그레이션 방법: 없음. 없는 키는 기본값(패시브 초기 상태, 보스 미처치, 대기 레벨업 0, 반영 골드 0)으로 읽는다.
실패 시 동작: 섹션이 dict가 아니거나 무기 목록을 못 읽으면 캐릭터의 시작 무기로 이어 한다. 파일 자체를 못 읽으면 이어하기 버튼이 나오지 않는다(이전과 같음).
롤백 가능 여부: 가능. 이전 버전은 추가 키를 읽지 않는다. 단 이전 버전으로 이어 하면 이번에 고친 결함(공짜 레벨업 등)이 다시 나타난다.
검증 방법: tests/verify_save_resume.gd의 run round-trip·run rules 구간(캡처 → 디스크 → 새 GameRoot에 적용 → 비교, 이전 형식 저장 읽기).
```

Play Games 스냅샷 `nightseed_meta`

```text
변경 전 구조: schema 1, saved_at, gold, permanent_upgrades, unlocked_characters, unlocked_stages, achievements, selected_*, difficulty.
변경 후 구조: 위 그대로 + stages_cleared. schema 1 유지.
마이그레이션 방법: 없음. stages_cleared가 없는 옛 스냅샷은 로컬 기록을 그대로 둔다. 다음 저장 때 포함돼 올라간다.
실패 시 동작: 스냅샷을 열지 못하면 읽기 완료로 치지 않아 쓰기가 막힌 채 재시도한다. 열렸는데 내용이 비었거나 JSON이 아니면 병합할 것이 없는 것으로 보고, 로컬 상태가 다음 저장 때 올라간다.
롤백 가능 여부: 가능. 이전 버전은 stages_cleared를 무시한다.
검증 방법: tests/verify_save_resume.gd의 cloud-merge·cloud-gate 구간. 실제 Play Games 왕복은 기기에서만 가능하고 미확인.
```

## 2026-12-25 — Godot 4.7.2 업그레이드 (Android targetSdk 36 · 16 KB 페이지)

### Decision: 엔진을 Godot 4.2.2 → 4.7.2로 올린다

Reason:

- Google Play는 2026-11-01부터 API 36 미만을 타깃으로 한 업데이트를 받지 않고(https://support.google.com/googleplay/android-developer/answer/11926878), API 35 이상 타깃 앱에 64비트 16 KB 페이지 지원을 요구한다(https://developer.android.com/guide/practices/page-sizes).
- 4.2.2로 만든 v0.36.0 AAB(Play 빌드 41)를 실측하면 `libgodot_android.so`·`libc++_shared.so`(arm64)의 PT_LOAD 정렬이 0x1000(4 KB)이다. 엔진 라이브러리는 미리 빌드돼 오므로 4.2.2에 남아서는 16 KB를 맞출 수 없다. Godot의 16 KB 지원은 NDK r28b로 올린 4.5부터다(godotengine/godot#106358).
- 4.2.2에서 `target_sdk`만 36으로 올리는 것은 "테스트되지 않음" 경고가 붙는 조합이고, API 36에서 `onBackPressed`가 불리지 않아 엔진의 뒤로 가기 가로채기가 깨진다(godotengine/godot#117653). 이 게임은 모든 화면이 `NOTIFICATION_WM_GO_BACK_REQUEST`로 뒤로 가기를 처리한다.
- API 36을 타깃으로 하는 공식 템플릿(compileSdk 36, 뒤로 가기 수정 포함)은 4.6.3 / 4.7.x / 4.8이다(godotengine/godot#113761).

### Decision: 4.6.3이나 4.8이 아니라 4.7.2

Reason:

- 소유자 PC에 설치된 에디터·export 템플릿이 4.7.2라서 CI와 로컬이 같은 버전이 된다. 지금까지는 CI 4.2.2 / 로컬 4.7.2로 갈려 있었다.
- 2026-11-04 그래픽 리프레시 때 이미 4.7.2에서 검증 스크립트와 전투 시뮬레이션을 스크립트 오류 0으로 돌린 적이 있다.
- 4.6.3은 조건을 채우는 가장 낮은 버전이고 내장 `VirtualJoystick` 충돌도 없지만, CI와 로컬이 계속 갈린다. 4.8은 2026-12-10에 나온 지 2주라 패치 릴리즈가 없다.
- 4.7.2로 가는 값: `class_name VirtualJoystick` → `TouchJoystick`, 4.7의 선 그리기 변경(안티에일리어싱 깃털 제거로 선이 조금 가늘어짐).

### Decision: PGS·AdMob `.aar` 정적 연결은 4.7.2 템플릿에도 그대로 둔다

Reason:

- 4.2에서 헤드리스 export 훅이 빠져 네이티브 플러그인이 누락된 적이 있어(v0.25~v0.29) CI 빌드가 훅에 기대지 않게 한 구성이다. 훅이 함께 불려도 같은 파일·같은 좌표라 중복되지 않는다.
- 두 플러그인의 `.aar`가 참조하는 엔진 클래스·메서드(`GodotPlugin`, `SignalInfo`, `Dictionary`, `Godot.getActivity`)는 4.7.2 `godot-lib`에 모두 있다(클래스 파일 대조). 실제 동작은 기기에서 확인해야 한다.

Note: AGENTS.md §9의 "대규모 기술 스택 변경"에 해당한다. Play 업데이트가 막힌 상태를 풀라는 2026-12-25 작업 지시에 따른 것이고, PR 머지가 승인 지점이다.

## 2026-05-13 — 런타임 스토리 연결

### Decision: 런타임 대사는 `StoryBanner` 비차단 자막 1종으로 통일

Reason:

- MVP의 "복잡한 컷신 제외" 원칙을 깨지 않으면서도 보스 등장과 클리어 같은 결정적 순간에 세계관을 노출할 수 있음.
- 모달 다이얼로그·풀스크린 컷신은 한 판 시간(약 7분) 흐름을 끊고 한 손 플레이 경험을 해침.
- 동일한 큐(StoryBanner)에 모든 대사를 흘려보내므로, 사운드/이펙트와 충돌하는 새 UI 레이어를 더 만들 필요가 없음.

### Decision: 스토리 데이터는 `data/story_dialogues.json` + `Story` autoload로 분리

Reason:

- 대사 문구를 GDScript 안에 하드코딩하면 번역·QA 사이클이 무겁다. JSON에 두면 비개발자도 안전하게 수정 가능.
- `Localization` autoload는 UI 골격용 키만 다루고, 스토리 대사는 별도 채널(Story)로 두어 책임을 나눔.
- 향후 스테이지/캐릭터별 추가 대사, 반복 힌트, 도감 잠금/해금을 같은 파일에서 확장하기 좋음.

## 2026-05-13

### Decision: 스토리 기반 작업은 `docs/story/`를 정식 기준으로 사용

Reason:

- 기존 저장소에는 `STORY_FINAL_SPEC.md`와 대사 통합 문서가 없어 패치 파일을 그대로 적용할 대상이 없음.
- 원본 패치 묶음은 출처 자료로 보존하고, 실제 개발 기준은 `docs/story/`의 정식 문서로 분리하는 편이 이후 구현과 검증에 명확함.
- MVP의 복잡한 컷신 제외 원칙을 유지하면서도 스테이지 설명과 짧은 UI 문구로 세계관을 반영할 수 있음.

### Decision: `story_terms.json`은 런타임 연결 전 기반 데이터로 추가

Reason:

- 향후 용어집, 도감, 툴팁 UI를 만들 때 문서 내용을 코드에 다시 하드코딩하지 않기 위함.
- 현재 단계에서는 저장 데이터 구조를 바꾸지 않으므로 마이그레이션 위험이 없음.

## 2026-05-06

### Decision: Use `nightseed-survivor` as repository name

Reason:

- The name clearly communicates the survivor-like genre.
- `Nightseed` provides a distinctive project identity.
- The repository name is short, readable, and suitable for GitHub.

### Decision: Use `Nightseed Survivor` as project/game name

Reason:

- The name fits the dark fantasy direction.
- It is suitable for a small 2D survival action game.
- It can remain as the store-facing title unless a naming conflict is later found.

### Decision: Use `NIGHTSEED` as project codename

Reason:

- Short and easy to reference in documentation.
- Distinct from the user-facing game name.

### Decision: Use Godot 4 and GDScript

Reason:

- Godot is suitable for 2D games.
- GDScript is fast for iteration.
- Scene-based workflows are friendly to agentic coding.

### Decision: Start with placeholder graphics

Reason:

- Final art assets are not available.
- Core gameplay can be validated without final art.
- Logic and visual nodes will be separated to make later asset replacement easier.

### Decision: Do not add online, ads, login, analytics, or IAP in MVP

Reason:

- MVP should validate the core game loop first.
- These features add policy, privacy, build, and maintenance complexity.

## 2026-05-07

### Decision: Milestone 1은 플러그인 없이 Godot 기본 기능으로 구현

Reason:

- 요구된 기능(이동, 추적 AI, 스폰, HUD, 게임오버)은 엔진 기본 노드와 GDScript로 충분히 구현 가능함.
- 외부 의존성을 추가하지 않으면 초기 안정성과 유지보수성이 높음.
- AGENTS.md 의존성 최소화 원칙과 일치함.

### Decision: Placeholder 시각은 `Visual` 하위 Polygon2D로 고정

Reason:

- 로직 노드와 시각 노드 분리를 구조적으로 강제할 수 있음.
- 이후 실제 Sprite2D/애니메이션으로 교체 시 충돌/이동 로직 영향을 줄일 수 있음.
