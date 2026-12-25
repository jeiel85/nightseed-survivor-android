# Decisions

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
