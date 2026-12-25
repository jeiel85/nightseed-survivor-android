# Tasks

> 이 파일은 [docs/COMMERCIALIZATION_ANALYSIS.md](../docs/COMMERCIALIZATION_ANALYSIS.md)의
> Phase 1~4 로드맵을 작업 단위로 풀어 놓은 운영 목록입니다. 코드 상태를
> 기준으로 한 마지막 동기화는 v0.23.0 작업 시작 시점입니다.

## 2026-12-26 진행 (v0.38.0 — 완성도 수정)

점검 문서의 결함을 코드로 확인하고 고침. PR #8, 머지·태그·Play 업로드 전.

### fix: 이어하기 · 저장 · 클라우드
- [x] 이어하기: 무기 성장·진화, 캐릭터 패시브 상태, 대기 중인 레벨업, 보스 처치 여부 저장·복원
- [x] 저장 파일 원자적 쓰기 + `.bak` 복구 (`SaveFile.gd`)
- [x] 클라우드 스냅샷에 `stages_cleared`, 읽기 전 쓰기 금지, 이미 본 스냅샷으로 로컬을 되돌리지 않기
- [x] 결과 화면에서 종료해도 판 골드 유지, '시작' 전 저장된 판 경고
- [x] 레벨업 카드 중복 선택 방지, 일시정지·레벨업 겹침, `died` 중복, 스피드 러너 기준
- [x] 진동 설정 연결 (`Haptics.gd`, `VIBRATE` 권한), 크레딧 화면, 한국어 문구
- [x] `web_extras/privacy.html`, `play_store/listing.md`를 실제 빌드에 맞춤
- [x] `tests/verify_save_resume.gd`, `scripts/run_headless_tests.sh`, PR용 `tests.yml`
- [x] versionCode 42 → 43, versionName 0.37.0 → 0.38.0, CHANGELOG·릴리즈 노트 2종

### 남은 것
- [ ] Android export 확인 — PR에서는 빌드되지 않음. 머지 뒤 `main` 빌드에서 병합 매니페스트에 `android.permission.VIBRATE`가 들어갔는지 확인
- [ ] 기기 확인 (HISTORY.md 2026-12-26 "기기 확인 목록")
- [ ] Play Console: 데이터 보안 양식, '광고 포함' 선언, 개인정보처리방침 주소를 `play_store/listing.md`와 맞추기
- [ ] 제품 결정: 남은 무기 3종 진화, 업적 화면, 광고 유지 여부(유지하면 실제 광고 단위 ID·동의 화면), '부자' 업적 기준(500 골드)
- [ ] PR 머지 → 태그 push → Play 테스트 트랙 업로드

## 2026-12-25 진행 (v0.37.0 — Godot 4.7.2 · targetSdk 36 · 새 아이콘)

### build: Android 16 타깃 + 16 KB 페이지 대응
- [x] Godot 4.2.2 → 4.7.2 (CI, `godot/android/build/` 템플릿, `.build_version`)
- [x] 두 Android 프리셋 `target_sdk` 35 → 36
- [x] `class_name VirtualJoystick` → `TouchJoystick`
- [x] 런처 아이콘 교체 (`icon_192`, `icon_adaptive_fg`, `icon_adaptive_bg`)
- [x] versionCode 41 → 42, versionName 0.36.0 → 0.37.0
- [x] `CHANGELOG.md`, `docs/releases/v0.37.0.md`, `play_store/release_notes/v0.37.0.txt`
- [x] CI 빌드 + 산출물 점검 (targetSdkVersion 36, arm64 라이브러리 16 KB 정렬, 플러그인 포함)
- [ ] 실기기 확인 (HISTORY.md 2026-12-25 항목의 확인 목록)
- [ ] 로컬 4.7.2 에디터로 한 번 열어 생기는 `.uid` 파일과 `.import` 갱신분 커밋
- [ ] PR 머지 → 태그 push → Play 테스트 트랙 업로드
- [ ] Play Console·AdMob에 등록된 개인정보처리방침 주소를 `https://jeiel85.github.io/nightseed-survivor-android/privacy.html`로 변경 (옛 주소 `…/nightseed-survivor/privacy.html`은 404, 2026-12-26 재확인)

## 2026-05-25 완료 (v0.34.1 — 스토리 화면 스크롤 안정화)

### fix: StoryUI 터치 스크롤 입력 보강
- [x] StoryUI 스크롤 구조 확인
- [x] 긴 카드 내부 읽기 전용 컨트롤의 터치 입력 전달 보강
- [x] 세로 스크롤바 항상 표시 / 가로 스크롤 비활성화
- [x] `export_presets.cfg` versionCode 38 → 39, versionName 0.34.0 → 0.34.1
- [x] `CHANGELOG.md`, `HISTORY.md`, `.agent/progress.md` 기록
- [x] `docs/releases/v0.34.1.md`, `play_store/release_notes/v0.34.1.txt` 작성
- [x] Godot headless 풀 프로젝트 / StoryUI 단독 로드 검증
- [ ] 커밋 / push / 태그 push
- [ ] GitHub Actions 성공 확인 및 Release 산출물 확인

## 2026-05-21 완료 (v0.34.0 — 스토리 화면 폴리시)

### feat: StoryUI 폴리시 + 점프 탭
- [x] 잠긴 스테이지 카드 안내를 이전 스테이지 이름 기반으로 교체
- [x] 잠긴 챕터 섹션 제목을 `???` 로 마스킹
- [x] 챕터 본문 폰트 20 → 22, 제목 22 → 23
- [x] 상단 5개 스테이지 인장 가로 탭 추가 (스크롤 점프)
- [x] `Localization.gd`에 `story_locked_prev_stage_fmt` 신규 키
- [x] Godot headless 단독/풀 프로젝트 로드 검증

### chore: v0.34.0 릴리즈 정리
- [x] `export_presets.cfg` versionCode 37 → 38, versionName 0.33.0 → 0.34.0
- [x] `CHANGELOG.md` v0.34.0 항목 추가
- [x] `docs/releases/v0.34.0.md` 작성
- [x] `play_store/release_notes/v0.34.0.txt` 작성 (KO 159 / EN 254자)
- [x] 로컬 AAB 빌드 + mapping.txt 복사
- [x] 바탕화면에 AAB / 노트 사본 배치
- [ ] 커밋 / push / 태그 push
- [ ] GitHub Actions 성공 확인 및 Release 산출물 확인

## 2026-05-19 완료 (v0.33.0 — 스토리 상세 장부 릴리즈)

### chore: v0.33.0 릴리즈 정리
- [x] `export_presets.cfg` versionCode 36 → 37, versionName 0.32.0 → 0.33.0
- [x] `CHANGELOG.md` Unreleased 항목을 v0.33.0으로 승격
- [x] `docs/releases/v0.33.0.md` 작성
- [x] `play_store/release_notes/v0.33.0.txt` 작성
- [x] 릴리즈 노트 길이 / JSON / diff 검증
- [x] 커밋 / push / 태그 push
- [x] GitHub Actions 성공 및 Release 산출물 확인

## 2026-05-19 완료 (스토리 한국어 문장 다듬기)

### docs: 스토리 상세 장부 한국어 문장 윤문
- [x] `story_chapters.json` 한국어 summary/body 문장 윤문
- [x] `story_dialogues.json`의 관련 짧은 자막 표현 보정
- [x] `STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md` 초안 문장 동기화
- [x] JSON 문법 검사 및 Godot headless 확인
- [x] `CHANGELOG.md`, `HISTORY.md`, `.agent/progress.md` 기록

## 2026-05-19 예정 (스토리 메뉴 상세 장부 분리)

### feat: 스토리 메뉴 상세 장부 데이터 분리
- [x] 현재 구조 확인 — 인게임 `StoryBanner`와 StoryUI가 `story_dialogues.json`의 짧은 대사를 함께 사용 중
- [x] 구현 계획 문서 작성: `docs/story/STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md`
- [x] 5개 스테이지 상세 스토리 초안 및 확장용 프롬프트 추가
- [x] `godot/data/story_chapters.json` 신규 추가
- [x] `Story.gd`에 상세 챕터 로드/조회 API 추가
- [x] StoryUI에서 인게임 자막 재표시 중심 구조를 상세 챕터 표시 구조로 변경
- [x] 해금 전/스테이지 해금/스테이지 클리어 조건별 표시 정책 구현
- [x] `Localization.gd`에 상세 스토리 섹션 UI 키 추가
- [x] `docs/story/README.md`, `docs/ARCHITECTURE.md`에 데이터 역할 반영
- [x] JSON 문법 검사 및 Godot headless 검증
- [x] `CHANGELOG.md`, `HISTORY.md`, `.agent/progress.md` 실제 구현 결과 갱신

## 2026-05-19 진행 (스토리 화면 고대 장부 리디자인)

### Story Chronicle redesign
- [x] `D:\Project\story-design-guide\REDESIGN_GUIDE.md` 및 샘플 React 구현 확인
- [x] StoryUI를 "Ancient Ledger" 방향으로 재구성
  - 해금 카드: 양피지 배경, 금장 테두리, 챕터 라벨, 스테이지별 accent seal, 장식 구분선
  - 잠금 카드: desaturated slate 표면, 중앙 LOCKED 마크, 흐린 안내 문구
  - 배경: deep midnight charcoal + 촛불/금빛 radial glow + 미세 별/종이 입자
- [x] 외부 폰트/텍스처/웹 motion 의존성 없이 Godot 기본 Control/StyleBox로 구현
- [x] Godot headless StoryUI 로드 시도 — 스크립트 에러 없음, 종료 시 ObjectDB leak 경고로 exit code 1
- [x] `git diff --check` 통과
- [x] Story Chronicle 전용 생성 자산 목록/프롬프트를 `docs/ASSETS_TO_GENERATE.md`에 추가
- [x] `docs/UI_REDESIGN_SPEC.md`에 Story Chronicle 컴포넌트/화면 분해/다음 단계 추가
- [x] ST-P0 4종 생성 자산 배치: `ST-PANEL-01`, `ST-PANEL-02`, `ST-DIV-01`, `ST-LOCK-01`
- [x] 생성 자산 StoryUI texture fallback 적용
- [x] Godot import 파일 생성 확인
- [x] StoryUI 관련 변경만 남은 상태 확인 후 커밋/푸시 진행

## 2026-05-18 완료 (v0.28.0 — 스테이지 차별화 Phase 1)

### Stage A (계획서 `docs/STAGE_DIFFERENTIATION_PLAN.md`)
- [x] A1 — 5개 스테이지 bg 팔레트 hue 분리 (Forest/Frozen/Twilight/Inferno/Cursed)
- [x] A2 — stages.json schema에 `enemy_tint: [r,g,b,a]` 필드 추가
- [x] A3 — EnemySpawner setup() 캐싱 + register_enemy() modulate 적용 (splitterling 통일)
- [x] A5 — headless smoke + JSON sanity 검증
- [ ] A5 — 폰 실기 5스테이지 캡처 비교 (다음 빌드 후)
- [ ] A4 — 스테이지별 BGM 분기 (잔여, 다음 릴리즈 후보)

## 2026-05-17 완료 (v0.27.0 — 시그니처 패시브 + 난이도 재조정 + PGS/AdMob fix)

### Character signature passives (Phase Class-1)
- [x] CharacterPassive 추상 base + 5 서브클래스 (BladeDance/SoulEcho/FleeAndReload/RecklessFury/EmberRenewal)
- [x] WeaponBase `fired` + WeaponManager `weapon_fired` bubble
- [x] passive_damage_mult / passive_cooldown_mult 합성 레이어
- [x] Player.passive_xp_radius_bonus + _handle_pickups 적용
- [x] Characters.gd passive_id 필드 + Localization 10 키
- [x] CharacterSelect 카드 시그니처 표시

### Forest 난이도 재조정
- [x] Wave 0/1 spawn 완화
- [x] Wave 8/9/10 후반 압박 강화
- [x] EnemySpawner max_enemies 200 → 280

### PGS / AdMob native fix
- [x] AndroidManifest meta-data 정적 주입 (PGS APP_ID + AdMob APPLICATION_ID)
- [x] build.gradle에 plugin .aar 3개 + Maven deps 정적 선언
- [x] 로컬 headless APK build로 manifest meta + dex 클래스 검증

### 버그 fix
- [x] 무기 카드 중복 노출 3중 방어 (WeaponManager 순서, GameRoot guard, LevelUpUI dedup)
- [x] 결과 패널 영문 버튼 텍스트 잘림 (폰트 사이즈 축소 + clip_text/size_flags)

### 릴리즈
- [x] docs/releases/v0.27.0.md + play_store/release_notes/v0.27.0.txt
- [x] version_code 28 → 29, version_name 0.26.0 → 0.27.0
- [x] 태그 v0.27.0 push → CI 자동 빌드 + GitHub Release 생성
- [x] CHANGELOG.md, HISTORY.md, .agent/progress.md 갱신

## 2026-05-17 완료 (README / GitHub Pages 소개 이미지 적용)

- [x] `Downloads/readme.png`를 README 상단 배너 이미지로 추가
- [x] `Downloads/pages.png`를 GitHub Pages 소개 페이지 히어로/공유 이미지로 추가
- [x] GitHub Actions Pages 배포 자산 복사 목록에 `pages.png` 추가

## 2026-05-17 완료 (GitHub README / 저장소 메타데이터 최신화)

- [x] README 제목을 한국어 공개명 `잔불의 밤` + 영문 `Nightseed Survivor`로 정리
- [x] README 현재 상태, 콘텐츠 구성, 알려진 이슈, 빌드/릴리즈 설명을 v0.26 기준으로 재작성
- [x] GitHub repository description, homepage, topics 최신화

## v0.26.0 완료 (LevelUp 픽셀아트 + Galmuri 폰트 + 다국어 layout)

### LevelUp Phase UI-4
- [x] panel_card_dark.9 + rarity 글로우 4색 통합
- [x] NinePatchRect.draw_center=false + self_modulate WHITE
- [x] 글로우 자산 채도 기반 알파 처리
- [x] SELECT navy outline + 폰트 사이즈 ~1.3배

### 픽셀아트 폰트
- [x] Galmuri 11 ttf 다운로드 + 전역 default font

### 다국어 layout 안전화
- [x] VBox 가운데 정렬 + 폭 720
- [x] stretch_aspect=expand + clear_color navy
- [x] size_flags + clip_text 일괄
- [x] 영문 fit fix (BtnPlay/StatusLabel/NextGoal 폰트 + 텍스트 단축)

### Known Issues → v0.26.1
- [ ] PGS / AdMob native (.aar) 빌드 누락 fix (GUI 에디터 export)
- [ ] Pyromancer FireWisp 공격 미작동 진단 (logcat)

## v0.25.1 완료 (한국어 게임 제목 정리)

- [x] `config/name_localized` 추가 — 한국어 폰 "잔불의 밤", 그 외 "Nightseed Survivor"
- [x] `branding/index.html` 한국어 표기 10곳 + "7분"→"5분" 4곳 일괄 정리
- [x] AAB 빌드 + 바탕화면 복사 + release 노트

### v0.25.2 또는 v0.26.0 → 다음 release 차단 해제 필요
- [ ] PGS / AdMob native (.aar) 빌드 누락 fix — Godot GUI 에디터로 export

## v0.25.0 완료 (메인 메뉴 픽셀아트 리워크)

### 메인 메뉴 시각 전면 리워크
- [x] BG-04 5명 영웅 일러 배경 + 메뉴 UI 안 겹치게 130 px shift
- [x] 픽셀아트 타이틀 로고 KO "잔불의 밤" / EN "NIGHTSEED SURVIVOR" 자동 스왑
- [x] 9-slice 마진 버그 수정 (96/140/36 → 16/24/12 px 텍스처 픽셀 기준)
- [x] 메뉴 버튼 3줄 × 2 재배치
- [x] 영문 라벨 정리 (HEROES, ★ RANK, DIFF=난이도이름만)
- [x] 아이콘 alignment center + h_separation
- [x] TopRightRow 좌하단 코너로 이동
- [x] 자산 31장 후처리 자동화 파이프라인 (crop / alpha padding / flood-fill / outline)

### Known Issue → v0.25.1
- [ ] PGS / AdMob native (.aar) 빌드 누락 fix — Godot 4.2 헤드리스 export quirk

## v0.23.0 완료

### 폰트 대확대 — 모바일 가독성 최종 보정
- [x] 메인 메뉴 폰트 ~1.7배 (PLAY 48→76, 1차/2차 22→36, 타이틀 58→76)
- [x] HUD 폰트 ~1.7배 (시간 34→56, 스탯 20→34, HP 18→28)
- [x] 컨테이너 높이 동시 조정 (잘림 방지)

## v0.22.0 완료

### 폰트 / HUD 폴리시 (외부 리뷰 2차)
- [x] 메인 메뉴 / HUD / 레벨업 폰트 전반 +4 (외부 리뷰 "글씨가 너무 작아서 안보여" 대응)
- [x] HUD top bar 112→140px, Lv/Kills/Gold 아이콘 셀 + 하단 경계선 + HP 라벨 외곽선
- [x] 레벨업 카드 아이콘 70→96px + 무기 컬러 self_modulate (XP 픽업과 시각 구분)
- [x] 스토리 화면 신규 — StoryUI (해금 상태별 대사 표시, 코덱스 진입점 유지)

## v0.21.0 완료

### 모바일 레이아웃 수정 (v0.20.0 폰 검증 후)
- [x] 메인 메뉴 하단 빈 공간 제거 (Spacer EXPAND + BottomSpacer)
- [x] 레벨업 카드 자연 높이 + 중앙 클러스터링
- [x] HUD HP/XP 바 그룹화 (간격 조이고 XP 스타일박스)

## v0.20.0 완료

### UI 폴리시 — 외부 리뷰 반영
- [x] 메인 메뉴 푸터(Language/Credits)를 상단 우측 코너 작은 행으로 이동
- [x] 인게임 HUD HP 바 동적 색상 (초록 / 호박 / 빨강+펄스)
- [x] 레벨업 카드 탭 시각 피드백 (scale 0.96 → 1.0)

## v0.19.0 완료

### Phase 1 잔여 — 제품감 정리 마무리
- [x] 스테이지별 배경 톤 정리 (`stages.json` bg 블록 → BackgroundTiler.apply_tone)
- [x] `.agent/tasks.md` 실제 구현 상태로 재정리

### Phase 2 — 전투 체감 강화
- [x] Fire Wisp 타깃팅을 적 밀집도 기반으로 변경
- [x] Star Needle 방향성 개선 (이동 방향 + 밀집 방향, 넓은 부채꼴)
- [x] 돌진/캐스터/스플리터 텔레그래프 강화
- [x] 미니보스 패턴 1개 추가 (방사형 충격파)
- [x] 보스전 마지막 구간(HP 30% 이하) 격노 연출

### 상용화 인프라
- [x] Play Games Services 활성화 — App ID + 리더보드 6종 실제 ID 주입
- [x] AdMob 보상형 광고 SDK 통합 — Poing Studios 플러그인 v4.3.1 + 백엔드 v4.2.0 배치, AdManager 새 API로 재작성, Google 공식 테스트 광고 ID로 ENABLED=true. 사용자 실제 ID 수급 시 `config.gd`/`AdManager.gd` 두 상수 교체로 라이브 전환

---

## 완료된 큰 흐름 (요약)

- **v0.1~0.5** Playable Prototype + Combat Loop + Growth Loop + UI/Audio
- **v0.6~0.10** 무기 5종 + 진화 + 스테이지 5종 + 난이도 3단 + 상점/메타 강화
- **v0.11~0.15** 적 다양화 (Dasher/Caster/Splitter/MiniBoss) + 업적 + Codex + Story Banner
- **v0.16** Play Games Services 코드 wiring (ID는 placeholder)
- **v0.17** 5분 페이스 압축 + 모바일 가독성·노치 대응
- **v0.18** Phase 1 1차 — 메뉴/HUD/레벨업/결과 화면 가독성 정리

세부 항목은 git log + [docs/releases/](../docs/releases/) 참고. 본 목록은
**현재 작업 중 + 즉시 다음 후보**만 유지합니다.

---

## Phase 3+ 후보 (대기열)

### UI 아트 디렉션 / 제품감 고도화
- [x] `docs/UI_ART_DIRECTION_ROADMAP.md` 기준 공통 UI 키트 1차 정리 (Phase UI-1)
  - `ButtonStyles.gd`에 Moon CTA (`apply_moon`) + Stone primary (`apply_stone`) + Stone secondary (`apply_stone_secondary`) 추가, 코너 반경 ≤6 / 테두리 2~3
- [x] 메인 메뉴 Nightseed 비주얼 리워크 1차 (Phase UI-2)
  - `MenuBackdrop.gd` 절차 배경 (수직 그라데이션 + 별 + 달빛 헤일로 + 안개 + 트리 실루엣 + 반딧불)
  - `CharacterShowcase.gd` + 노드 — 현재 캐릭터 스프라이트(16×16) 6× 업스케일 + 후광/봉인 링 + 이름 라벨, 스프라이트 누락 시 silhouette fallback
  - PLAY 달빛 CTA / 1차 행 강조 석판 / 2차 행 + 코너 조용한 석판으로 위계 재정리
- [x] 1차 리워크 후 실제 추가 애셋 필요성 산출 — `docs/UI_REDESIGN_SPEC.md` + `docs/ASSETS_TO_GENERATE.md`로 확정 (6화면 × 30여 자산, 우선순위 P0/P1/P2)
- [x] Phase UI-3 메인 메뉴 1차 자산 통합 — BG-01/PN-01/PN-03/IC-TOP-01,02/IC-NAV-01~06 (총 10장 P0) + BG-02/BG-03 보너스 2장. `ButtonStyles.apply_stone_texture`/`apply_amber_texture` 추가, `MainMenu.tscn`에 `BackgroundImage`+`GoldCoinIcon` 노드, 모든 텍스처는 `ResourceLoader.exists()` 가드로 fallback.
- [x] P1/P2 누락 자산 생성 자동화 — `scripts/generate_missing_ui_assets.py` 추가. P0 보호/기존 파일 skip/dry-run 확인 완료. 실제 생성은 OpenAI `billing_hard_limit_reached` 해제 후 재시도 필요.
- [ ] **다음 세션(빌드 가능 PC)에서**: `.import` 자동 생성 커밋 → 헤드리스 검증 → 로컬 AAB 빌드 → 폰 실기 검증 → 9-slice margin(96/140/36) 시각 검수 후 필요시 조정 → 통과시 Play Console 비공개 트랙 업로드
- [ ] P4: 나머지 5화면 자산 통합 — LevelUp → Results → CharSelect → Shop → BattleHUD (P3 폰 검증 통과 후 진입)
- [ ] Phase UI-3 캐릭터 쇼케이스 고도화 (Characters.DATA에 `portrait` 키 추가 + 실제 큰 이미지 도입)
- [ ] Phase UI-4 레벨업 카드 보상 카드 스타일 리워크
- [ ] Phase UI-5 결과 화면 승패/보상 연출 리워크
- [ ] Phase UI-6 캐릭터/스테이지/상점 화면 톤 통일

### 데이터/성능 기반화
- [ ] 무기/패시브/캐릭터/적 수치 데이터화 (`weapons.json` 등으로 분리)
- [ ] 저장 데이터 `schema_version` 도입 및 마이그레이션 계획
- [ ] 투사체/XP 보석/골드 object pool
- [ ] 적 탐색 캐시 (`get_nodes_in_group` 매 프레임 호출 제거)
- [ ] QA용 로컬 run summary 저장
- [ ] Android 실기기 성능 체크리스트

### 출시 패키징 (Phase 4)
- [ ] 스토어 스크린샷 / 피처 그래픽 / 아이콘 최종화
- [ ] 개인정보 처리방침 갱신
- [ ] PGS 로그인 실패·오프라인 모드 QA
- [ ] GitHub Actions 산출물 검증 자동화 강화

### 미해결 외부 의존
- [x] PGS App ID + 리더보드 6개 ID 수급 → `LeaderboardManager.LEADERBOARD_IDS`
      및 `res/values/game_services_ids.xml` 반영 완료
- [ ] AdMob 실제 앱 ID + 보상형 광고 단위 ID 수급 → `addons/admob/android/config.gd`의
      `APPLICATION_ID`와 `scripts/core/AdManager.gd`의 `REWARDED_UNIT_ID` 교체.
      현재는 Google 공식 테스트 ID로 SDK 통합/빌드 검증 가능 상태.
      **전제: Play Console 공개 트랙 출시 후 AdMob 콘솔 검색에서 앱이 잡힘.**
- [ ] iOS 빌드 (Mac + Apple Dev 계정 필요, 보류)
