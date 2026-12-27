# Progress

## 2026-12-27 — 그림 · 전투 · 화면 전면 개편

### Status

PR #10. 버전은 올리지 않았고 머지·태그·Play 업로드 전. 내용은 HISTORY.md 2026-12-27.

### Next

- 기기 확인: 손맛, 프레임(막판 적 수), 음량, 레벨업 카드 글자 크기, 일시정지 버튼과 노치
- 스토어 스크린샷·피처 그래픽·소개 페이지 그림 교체 (아직 옛 그림)
- 다른 네 스테이지와 어려움·악몽의 봇 측정

## 2026-12-26 — v0.38.0 준비: 완성도 수정

### Status

완성도 점검의 결함(이어하기 복원, 클라우드 병합, 결과 골드, 레벨업 입력, 진동, 크레딧, 번역, 문서 정합)을 고치고 저장·이어하기 왕복 테스트를 추가했다. 버전 0.38.0 (43). PR #8, 머지·태그·Play 업로드 전.

### Completed

- 이어하기: 무기 성장 재생 복원, 캐릭터 패시브 상태, 대기 레벨업, 보스 재소환
- 저장: 원자적 쓰기 + `.bak`, 타입 검사. 클라우드: `stages_cleared`, 읽기 전 쓰기 금지, 새 스냅샷에서만 골드·선택
- 결과 진입 시 골드 반영, '시작' 전 확인 창, 레벨업 입력 잠금, 일시정지 겹침, 진동 연결(`VIBRATE`)
- 크레딧·번역·개인정보처리방침·스토어 등록정보 기록
- `tests/verify_save_resume.gd`, `scripts/run_headless_tests.sh`, PR용 `tests.yml`
- CI `Tests (headless)` run 51846640699 성공 (273개 검사, 스크립트 오류 0). Codex 리뷰 지적 3건 반영

### Next

- 머지 뒤 `main` 빌드에서 Android export와 병합 매니페스트의 `VIBRATE` 확인 (PR에서는 빌드되지 않았다)
- 기기 확인 (HISTORY.md 2026-12-26 "기기 확인 목록") — 여기서는 실행하지 않았다
- Play Console 데이터 보안·광고 선언·개인정보처리방침 주소를 `play_store/listing.md`와 맞추기
- 제품 결정: 남은 무기 진화, 업적 화면, 광고 유지 여부, '부자' 업적 기준

## 2026-12-25 — v0.37.0 준비: Godot 4.7.2 · targetSdk 36 · 16 KB · 새 런처 아이콘

### Status

Play가 API 36 미만 타깃 업데이트를 받지 않아 엔진을 4.2.2 → 4.7.2로 올렸다 (4.2.2 엔진 라이브러리는 4 KB 정렬이라 16 KB 요구도 못 맞춤). gradle 템플릿을 4.7.2 것으로 교체하고 PGS·AdMob 정적 연결과 R8 설정을 다시 넣었다. 런처 아이콘 교체, 버전 0.37.0 (42). PR #6, 머지·태그·Play 업로드 전.

### Completed

- CI: Godot 4.7.2, android-36 / build-tools 36.1.0, R8 mapping 경로 (`standardRelease`)
- `godot/android/build/` 4.7.2 템플릿 + 커스터마이즈 4곳, `target_sdk` 36, `class_name TouchJoystick`
- 런처 아이콘 3장 + 원본, README 죽은 링크, CHANGELOG, 릴리즈 노트 2종
- CI run 51735968836 성공. 산출물: targetSdkVersion 36, arm64 라이브러리 PT_LOAD 0x4000, `zipalign -c -P 16` 통과, 플러그인 클래스·meta-data 있음

### Next

- 실기기 확인 (HISTORY.md 2026-12-25 "기기 확인 목록") — 여기서는 실행하지 않았다
- 로컬 4.7.2 에디터로 열어 생기는 `.uid` / `.import` 커밋
- 머지 → 태그 → Play 테스트 트랙 업로드 (AAB + mapping.txt)
- Play Console·AdMob의 개인정보처리방침 주소(옛 저장소 이름, 404) 수정

## 2026-06-11 — v0.36.0 난이도 리워크와 화면 통일

### Status

봇 측정 하니스로 "자동사냥" 원인을 특정(circle-kiting + 상한 악용)하고 적 재배치로 차단. 난이도 수치 일괄 상향. UIKit 공용 크롬으로 하위 4개 화면 통일. 카드 텍스트 겹침(텍스처 거터 + PanelContainer 자식 강제 배치) 수정. v0.36.0 (vc41) 릴리즈.

### Next

- 실기 체감 난이도 검증 (과하면 EnemyBase 시간 스케일 계수 롤백)
- 레벨업 카드 등급 프레임 실기 확인 (이번에 처음 표시)

## 2026-06-11 — v0.35.0 전투 UI 폴리시와 앱 용량 다이어트

### Status

미연결 상태로 보관 중이던 AI 픽셀아트 UI 자산을 결과 화면·HUD·조이스틱·메인메뉴에 일괄 배선하고 (Phase UI-5 완료), 오버스펙 스토리/배경 PNG를 표시 크기 기준으로 다운스케일해 자산 13.4MB → 2.3MB. v0.35.0 (vc40) 릴리즈.

### Completed

- 결과 화면: 승리 트로피 배너 + 석판 패널 + 골드 강조 행 (`GameRoot.tscn` / `GameRoot.gd`)
- HUD 타이머/처치 아이콘, 조이스틱 텍스처, 메인메뉴 타이틀 장식 + 설정 기어
- 자산 다운스케일 (인장 256², 체인 1024×256, 배경 양자화) + `shop_warriors_might` 삭제
- `docs/ASSET_GUIDE.md` 현행화 (크기 규율 박제)
- `tests/verify_ui_wiring.gd` / `tests/screenshot_result_panel.gd` 검증 도구 추가
- v0.35.0 버전 bump + 릴리즈 노트 (GitHub/Play) + 태그 푸시

### Verification

- verify_ui_wiring headless ALL OK, 결과 화면 캡처 (승리/패배), 메인메뉴·인게임 윈도우 캡처

### Next

- Play Console internal testing에 v0.35.0 AAB + mapping.txt 업로드 (사용자)
- 폰 실기에서 조이스틱 텍스처·결과 화면·HUD 아이콘 확인
- `bg_battle_floor` 전투 바닥 적용 여부는 실기 가독성 보고 판단

## 2026-05-25 — v0.34.1 스토리 화면 스크롤 안정화

### Status

사용자 피드백에 따라 StoryUI 상세 장문 카드가 스크롤 가능한 화면임을 더 명확히 하고, 모바일 터치 드래그가 카드 내부 컨트롤에 막히지 않도록 입력 전달을 보강했다.

### Completed

- `StoryUI.gd`
  - `ScrollContainer` 가로 스크롤 비활성화
  - 세로 스크롤바 항상 표시
  - 카드 내부 읽기 전용 컨트롤에 `MOUSE_FILTER_PASS` 재귀 적용
- `godot/export_presets.cfg`
  - Android / Android AAB `versionCode` 38 → 39
  - Android / Android AAB `versionName` 0.34.0 → 0.34.1
- `CHANGELOG.md`, `HISTORY.md`, `.agent/tasks.md` 갱신
- `docs/releases/v0.34.1.md`, `play_store/release_notes/v0.34.1.txt` 작성

### Verification

- `Godot_v4.2.2-stable_win64_console.exe --headless --path godot --quit`
  - 스크립트 에러 없음
  - 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1 반환
- `Godot_v4.2.2-stable_win64_console.exe --headless --path godot res://scenes/ui/StoryUI.tscn --quit-after 5`
  - 스크립트 에러 없음
  - 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1 반환

### Next

- 커밋 / main push / 태그 v0.34.1 push
- GitHub Actions 성공 및 GitHub Release 산출물 확인
- 폰 실기에서 StoryUI 터치 드래그 스크롤 확인

## 2026-05-21 — v0.34.0 스토리 화면 폴리시 + 릴리즈

### Status

v0.33.0에서 본문 데이터를 연결한 StoryUI에 4가지 폴리시(잠금 안내 구체화 / 잠긴 섹션 제목 마스킹 / 본문 폰트 상향 / 상단 인장 가로 점프 탭)를 적용하고 v0.34.0으로 릴리즈했다. 사용자 보고: v0.32.0이 깔린 폰에서 본문이 안 보였던 건 빌드 차이였고 코드/데이터는 정상이었음을 확인.

### Completed

- StoryUI 4종 폴리시 — 2개 커밋
  - `b980d45 feat(story): 잠금 안내 구체화 + 섹션 제목 마스킹 + 본문 폰트 상향`
  - `924106e feat(story): 상단 스테이지 인장 가로 탭으로 챕터 점프`
- `godot/scripts/core/Localization.gd`에 `story_locked_prev_stage_fmt` 키 추가
- `godot/scenes/ui/StoryUI.tscn` 헤더와 ScrollContainer 사이에 `StageTabs` HBoxContainer 추가
- 릴리즈 정리
  - `godot/export_presets.cfg` versionCode 37 → 38, versionName 0.33.0 → 0.34.0
  - `CHANGELOG.md` v0.34.0 항목 추가
  - `docs/releases/v0.34.0.md` 작성
  - `play_store/release_notes/v0.34.0.txt` 작성 (KO 159자, EN 254자 — 500자 제한 통과)
- 로컬 AAB 빌드 성공 (61,280,033 bytes, AndroidManifest에 0.34.0 확인)
- `build/nightseed-survivor-release.mapping.txt` (16,320,122 bytes) 복사
- 바탕화면 사본
  - `C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.34.0.aab`
  - `C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.34.0-release-notes.txt`

### Next

- 커밋 / main push / 태그 v0.34.0 push (자동 CI + GitHub Release)
- 폰 실기에서 새 잠금 안내, `???` 마스킹, 본문 폰트, 인장 탭 점프 동작 확인
- Play Console internal testing 트랙에 v0.34.0 AAB + mapping.txt 업로드 (v0.33.0 업로드 잔여분과 통합 가능)

## 2026-05-19 — v0.33.0 릴리즈 정리

### Status

StoryUI 상세 장부 데이터 연결과 한국어 문장 윤문을 새 배포 단위인 v0.33.0으로 정리했다. main push, 태그 push, GitHub Actions, GitHub Release 산출물 확인까지 완료했다.

### Completed

- `godot/export_presets.cfg`
  - Android / Android AAB `versionCode` 36 → 37
  - Android / Android AAB `versionName` 0.32.0 → 0.33.0
- `CHANGELOG.md`의 Unreleased 항목을 `v0.33.0 - 2026-05-19`로 승격
- `docs/releases/v0.33.0.md` 작성
- `play_store/release_notes/v0.33.0.txt` 작성
- `HISTORY.md`, `.agent/tasks.md` 릴리즈 진행 항목 추가
- Play Console 릴리즈 노트 길이 확인
  - KO 163자
  - EN 299자
- JSON parse 확인
  - `story_chapters.json`
  - `story_dialogues.json`
- `git diff --check` 통과
- Godot headless 기본 실행 / StoryUI 단독 로드 확인
  - 스크립트 에러 출력 없음
  - 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1 반환
- 커밋 / push
  - `6ea0336 chore: v0.33.0 릴리즈 정리`
  - `origin/main` push 완료
- 태그
  - `v0.33.0` 생성 및 `origin/v0.33.0` push 완료
- CI
  - main push `Build (Android + Windows + Linux + Web)` 성공
  - tag push `Build (Android + Windows + Linux + Web)` 성공
  - Pages deployment 성공
- GitHub Release
  - https://github.com/jeiel85/nightseed-survivor/releases/tag/v0.33.0
  - `nightseed-survivor-release.aab` 61,278,654 bytes
  - `nightseed-survivor-release.apk` 141,074,699 bytes
  - `nightseed-survivor-release.mapping.txt` 16,320,122 bytes
  - `nightseed-survivor.exe` 87,951,216 bytes
  - `nightseed-survivor.x86_64` 80,448,096 bytes

### Next

- Play Console internal testing에 v0.33.0 AAB와 mapping.txt 업로드
- 폰 실기에서 StoryUI 장문 스크롤과 한국어 가독성 확인

## 2026-05-19 — 스토리 한국어 문장 윤문

### Status

사용자 피드백에 따라 `story_chapters.json`의 한국어 상세 본문을 다시 읽고, 지나치게 짧거나 번역투처럼 보이는 문장을 자연스러운 한국어 서사 문장으로 다듬었다.

### Completed

- `잊힌 맹세/약속`처럼 압축되어 보이는 표현을 `잊혀진 맹세`, `지켜지지 못한 약속` 등으로 문맥에 맞춰 조정
- 단문으로 끊겨 있던 문장을 모바일에서 읽기 좋은 범위 안에서 연결
- Forest/Frozen/Twilight/Inferno/Cursed Tomb의 한국어 summary/body 전체를 가볍게 윤문
- `story_dialogues.json`의 Frozen Wastes 인트로와 반복 힌트 표현도 같은 톤으로 보정
- `docs/story/STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md`의 초안 문장도 실제 JSON과 맞춰 갱신

### Verification

- Python JSON parse: `story_chapters.json`, `story_dialogues.json` 통과
- `git diff --check` 통과
- `Godot_v4.2.2-stable_win64_console.exe --headless --path godot --quit` 실행: 스크립트 에러 출력 없음, 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1
- `StoryUI.tscn --quit-after 5` 단독 로드: 스크립트 에러 출력 없음, 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1

### Next

- 장문이 늘어난 카드의 폰 실기 스크롤 가독성 확인

## 2026-05-19 — 스토리 메뉴 상세 장부 데이터 연결

### Status

`docs/story/STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md`의 초안을 실제 런타임 데이터와 StoryUI에 연결했다. 인게임 자막은 `story_dialogues.json`에 남기고, 메인 메뉴 StoryUI는 신규 `story_chapters.json`의 상세 장부 본문을 우선 표시한다.

### Completed

- 상세 스토리 초안을 모바일에서 읽기 쉬운 단락으로 다듬고 한국어/영어 병기 JSON으로 옮김
  - `godot/data/story_chapters.json`
  - 5개 스테이지 `summary`, `stage_unlocked`, `stage_cleared`
  - Cursed Tomb `campaign_cleared` 후일담
- `Story.gd` 확장
  - `story_chapters.json` 로드
  - `get_stage_chapter(stage_id)`
  - `get_chapter_sections(stage_id)`
  - `stage_unlocked` / `stage_cleared` / `campaign_cleared` 조건 판정
- `StoryUI.gd` 변경
  - 카드 상단 요약 표시
  - 상세 장부 섹션 표시
  - 미클리어/캠페인 미클리어 섹션은 제목만 남기고 스포일러 문구 숨김
  - 기존 인게임 자막은 하단 `전투 기록` 섹션으로 축소 표시
- `Localization.gd`에 상세 스토리 섹션/잠금 안내 키 추가
- `docs/story/README.md`, `docs/ARCHITECTURE.md`에 `story_dialogues.json` / `story_chapters.json` / `story_terms.json` 역할 분리 반영
- `.agent/tasks.md` 체크리스트 갱신

### Verification

- Python JSON parse: `story_chapters.json`, `story_dialogues.json`, `story_terms.json` 통과
- `git diff --check` 통과
- `Godot_v4.2.2-stable_win64_console.exe --headless --path godot --quit` 실행: 스크립트 에러 출력 없음, 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1
- `StoryUI.tscn --quit-after 5` 단독 로드: 스크립트 에러 출력 없음, 종료 시 기존과 같은 ObjectDB leak 경고로 exit code 1

### Next

- 폰 실기에서 장문 StoryUI 스크롤, 카드 높이, 한글/영문 가독성 확인
- 필요 시 장문 본문을 더 짧은 섹션으로 추가 분할

## 2026-05-19 — 스토리 메뉴 상세 장부 분리 계획

### Status

사용자 제안에 따라 인게임 스토리 자막은 핵심 진행 요약으로 유지하고, 메인 메뉴 StoryUI에서는 더 상세한 스토리 본문을 읽는 구조로 분리하는 계획을 정리했다. 이번 세션에서는 코드 구현을 진행하지 않고 다음 세션용 구현 계획과 작업 항목만 추가했다.

### Completed

- 초기 스토리 기준 문서 재확인
  - `docs/story/STORY_FINAL_SPEC.md`
  - `docs/story/STORY_STAGE_DIALOGUE.md`
  - `docs/story/README.md`
- 현재 구현 구조 확인
  - `godot/data/story_dialogues.json`: 인게임 intro / boss_intro / clear 자막 데이터
  - `Story.gd`: 현재 언어 기준 대사 조회
  - `StoryUI.gd`: 해금된 스테이지의 동일 자막을 다시 표시
- 새 구현 계획 문서 추가
  - `docs/story/STORY_DETAIL_MENU_IMPLEMENTATION_PLAN.md`
- 5개 스테이지 상세 스토리 초안 추가
  - Forest of Echoes: Nightseed의 이름과 잃어버린 이름의 첫 암시
  - Frozen Wastes: 잊힌 맹세와 얼어붙은 약속
  - Twilight Sanctum: 봉인을 지킨 자이자 연 자라는 모순
  - Inferno Chasm: 태울 수 없는 씨앗과 봉인의 길
  - Cursed Tomb: 마지막 기사, 이름의 봉인, 후속 떡밥
- 향후 상세 본문 확장/번역용 작가 프롬프트 추가
- `.agent/tasks.md`에 다음 세션용 `feat: 스토리 메뉴 상세 장부 데이터 분리` 체크리스트 추가

### Next

- `godot/data/story_chapters.json` 추가
- `Story.gd` 상세 챕터 조회 API 추가
- StoryUI를 상세 장부 본문 중심으로 변경
- 해금/클리어 조건별 스포일러 제어 구현
- JSON 문법 검사 및 Godot headless 검증

## 2026-05-19 — 스토리 화면 고대 장부 리디자인

### Status

`D:\Project\story-design-guide`의 Story Chronicle redesign guide를 기준으로 StoryUI 1차 구현 완료. 기존 사용자 변경이 있는 파일은 보존하고 StoryUI 전용 화면/문서만 수정. Godot headless StoryUI 로드에서 스크립트 에러는 없었고, 종료 시 ObjectDB leak 경고로 exit code 1이 반환됨.

### Completed

- 디자인 가이드와 샘플 React 구현 확인
- StoryUI를 "Ancient Ledger" 톤으로 변경
  - deep midnight charcoal 배경 + 금빛 radial glow + 미세 입자
  - 해금 스테이지 카드: aged parchment, gold border, chapter label, stage accent seal, manuscript divider
  - 잠금 카드: desaturated slate, LOCKED 중앙 표식, faded 안내 문구
- 외부 폰트/텍스처/이미지 추가 없이 Godot 기본 `StyleBoxFlat`, `Label`, `ColorRect`로 구현
- Story Chronicle 전용 자산 프롬프트 보완
  - `docs/ASSETS_TO_GENERATE.md` §2.1에 `ST-PANEL-01`, `ST-PANEL-02`, `ST-DIV-01`, `ST-LOCK-01`, 스테이지 seal 5종 등 추가
  - `docs/UI_REDESIGN_SPEC.md`에 Story Chronicle 컴포넌트 카탈로그와 화면 분해 추가
  - 향후 투명 PNG 자산 생성 시 `transparent background with real alpha channel`, `no checkerboard background`, `no white or gray check pattern` 조건을 공통 접미사와 Story 전용 톤 앵커에 추가
  - 투명 배경 생성이 계속 실패할 때를 대비해 `#00FF00` 순수 녹색 크로마키 우회 프롬프트와 후처리 규칙을 추가
  - 자산 요청 시 표의 원본 크기를 `Target asset size: ... px`로 프롬프트에 명시하도록 추가하고, Story 자산 프롬프트들에 목표 크기를 직접 반영
- 사용자가 다운로드 폴더에 준비한 ST-P0 4종을 저장소에 배치
  - `godot/assets/sprites/ui/story/panel_story_parchment.9.png`
  - `godot/assets/sprites/ui/story/panel_story_locked.9.png`
  - `godot/assets/sprites/ui/story/divider_story_diamond.png`
  - `godot/assets/sprites/ui/story/icon_story_lock.png`
- 체크무늬 배경을 투명 처리하고, 목표 크기(192×224 / 512×32 / 96×96)로 nearest 리사이즈
- StoryUI에 `ResourceLoader.exists()` 기반 texture fallback 연결
  - 패널: `StyleBoxTexture`
  - divider: `TextureRect`
  - lock: `TextureRect` + 기존 LOCKED 라벨
- 재생성된 크로마키 배경 자산 4종을 다시 후처리
  - 강한 녹색 배경 threshold 제거
  - 잔여 olive/green spill 제거
  - 최종 검사: 4개 모두 corner alpha 0, chroma green leftover 0
- 다음 세션 인수인계 문서 작성
  - `docs/STORY_CHRONICLE_ASSET_HANDOFF.md`
  - 자산 경로, 후처리 기록, 현재 코드 연결 상태, 다음 세션 적용/검수 계획 정리

### Next

- 폰 실기에서 새 StoryUI 자산의 카드 늘림/가독성 확인
- 필요 시 `STORY_PANEL_MARGIN` 24px 조정
- 폰 실기에서 스토리 화면 스크롤/가독성 확인
- StoryUI 변경 커밋/푸시 후 GitHub Actions 상태 확인

## 2026-05-18 — v0.30.0 (스테이지 첫 클리어 자동 해금)

### Status

뱀파이어 서바이버 계열 장르 관습 반영. 첫 클리어 = 다음 스테이지 자동 해금 + 난이도별 일회성 보너스 골드 + 캠페인 완주 메시지. headless 컴파일 / JSON sanity / 글자수 통과, AAB 빌드 + Play Console internal testing 검증 대기.

### Completed

- AskUserQuestion 3건 — 자동 해금 비용 0, Cursed Tomb 보상 = 엔딩 메시지, 난이도 보상 = 골드 보너스만 (스킨/슬롯 부재로 축소)
- `stages.json` v9 — 5개 스테이지에 `next_stage` 필드 추가
- `GameData.stages_cleared` 영구 기록 + save/load/cloud merge (union) 통합 + 헬퍼 3개
- `Stages.get_next_stage` / `is_last_stage` 헬퍼
- `GameRoot._process_stage_clear_rewards()` + 결과창 통합 알림 (`_format_result_extras`)
- StageSelect 카드에 클리어 난이도 ★ 라벨
- Localization 4 키 (en/ko)
- v0.30.0 / versionCode 34 bump
- CHANGELOG / HISTORY / progress 갱신
- 릴리즈 노트 (`docs/releases/v0.30.0.md` + `play_store/release_notes/v0.30.0.txt`, KO 233 / EN 427)

### Next

- 로컬 AAB 빌드 → 바탕화면 복사 → 커밋 → push → 태그 push → CI 통과 확인
- 사용자가 Play Console internal testing 트랙에 v0.30.0 AAB 업로드 → 폰 실기에서 자동 해금 결과창 라인 / StageSelect ★ 마크 / Hard·Nightmare 보너스 골드 누적 검증

## 2026-05-18 — v0.29.1 패치 (PGS·AdMob 플러그인 ClassNotFoundException 수정)

### Status

v0.29.0 직후 사용자가 실기기 연결한 상태로 "여전히 순위표 동작 안 한다" 보고. logcat 직접 확인 후 v0.24.0 부터 누적된 진짜 원인(R8 가 서드파티 플러그인 namespace stripping) 발견 → v0.29.1 패치로 즉시 수정.

### Completed

- 실기기 (Galaxy S921N, Play Store 설치본 v0.28.0) 연결 → 앱 force-stop / 재시작 / logcat 캡처
- `GodotPluginRegistry: Unable to load Godot plugin GodotPlayGameServices/PoingGodotAdMob` ClassNotFoundException 두 건 확인
- proguard-rules.pro 에 `com.jacobibanez.plugin.android.godotplaygameservices.**` + `com.poingstudios.godot.admob.**` `-keep` 룰 추가
- v0.29.1 / code 33 bump
- mapping.txt 검증으로 두 클래스 원래 이름 보존 확인
- 릴리즈 노트 (`docs/releases/v0.29.1.md` + `play_store/release_notes/v0.29.1.txt`, KO 185 / EN 316)

### Next

- 사용자가 v0.29.1 AAB 를 Play Console internal testing 트랙에 업로드 → Play App Signing cert 로 재서명 → PGS / AdMob 실제 동작 검증
- 검증 항목: 메인 메뉴 "★ 순위표" 버튼 → sign-in 다이얼로그 → 점수 제출 → 광고 보상 (revive / double gold)

## 2026-05-18 — v0.29.0 릴리즈 (이어하기 + Android Back + PGS 클라우드)

### Status

GitHub Issues #1 (Android Back 으로 앱 종료) + #2 (게임 현황 저장) 를 한 릴리즈에 묶어 처리. 사용자 결정으로 분할 대신 v0.29.0 한 번에 세 갈래 모두 포함. headless 컴파일 통과, AAB 빌드/서명 검증 완료, 폰 실기 검증 대기.

### Completed

- `quit_on_go_back=false` 설정으로 Godot 기본 자동 종료 차단
- 모든 화면(GameRoot/MainMenu/StageSelect/CharacterSelect/ShopUI/CodexUI/StoryUI/CreditsUI) 에 `_notification(NOTIFICATION_WM_GO_BACK_REQUEST)` 핸들러 추가
- GameRoot 일시정지 메뉴(코드 구성, 다국어): 계속하기 / 메인 메뉴로
- MainMenu 종료 확인 다이얼로그 (AcceptDialog)
- `RunPersist` autoload: capture/commit/clear API + `user://run_save.json`
- GameRoot `_apply_resume()` — Player·WeaponManager·WaveManager·런 플래그 복원
- 저장 트리거: 일시정지 진입 / `NOTIFICATION_APPLICATION_PAUSED` / quit-to-menu
- 저장 삭제: 새 게임 / 사망 / 승리 / 결과 패널 버튼
- MainMenu "▶ 이어하기 (스테이지 · Lv.N · M:SS)" CTA — `RunPersist.has_save()` 시
- `CloudSave` autoload — PlayGamesSnapshotsClient 래핑, dirty/throttle/flush 패턴
- `GameData.apply_cloud_payload()` — gold = max, unlocks = union safe merge
- Localization 추가 키: pause/btn_resume/btn_quit_to_menu/pause_save_hint/quit_confirm_title/btn_quit_app/btn_cancel/btn_resume_run/resume_run_info_fmt/cloud_save_*
- 릴리즈 노트 (`docs/releases/v0.29.0.md` + `play_store/release_notes/v0.29.0.txt`, KO 239자 / EN 445자 모두 500자 내)
- version 0.29.0 / code 32 bump
- AAB 빌드 검증: 52.7MB · versionName 0.29.0 · META-INF/NIGHTSEE.SF 서명

### Next

- 폰 실기 테스트:
  - 전투 중 Back → 일시정지 메뉴 확인 (계속 / 메인 메뉴)
  - 메인 메뉴 Back → 종료 다이얼로그 확인
  - 전투 중 홈 버튼 → 다시 진입 → 메인 메뉴 "이어하기" CTA 확인
  - 이어하기 누르면 정확한 위치/HP/레벨/무기로 복원되는지 확인
  - PGS 로그인 상태에서 골드 획득 → 앱 강제 종료 → 재진입 시 메인 메뉴에서 클라우드 머지 적용 여부 확인
- Play Console "Saved games" 활성화 확인 (Game services → 이번 빌드 업로드 후 확인)

## 2026-05-18 — v0.28.1 패치 (정령의 구 CD 표시 / 레벨업 카드 오버플로 수정)

### Status

v0.28.0 직후 사용자 인게임 캡처로 레벨업 카드에서 "정령의 구" CD 가 `4575.54초 → 4026.48` 같은 비현실적인 값으로 표시되고 텍스트가 카드 폭 밖으로 튀어나오는 버그 발견. 같은 날 v0.28.1 패치 릴리즈.

### Completed

- 근본 원인 파악
  - `SpiritOrb.base_cooldown = 9999.0` 은 `WeaponBase._process` 가 절대 발화하지 않게 하는 sentinel — 실제 데미지는 `DAMAGE_INTERVAL = 0.35` 별도 타이머로 처리
  - 그러나 `LevelUpUI._generate_options()` 의 "up:" 카드 stats 표기는 모든 무기 공통으로 `w.base_cooldown × w.cooldown_multiplier` 를 그대로 출력 → 9999 sentinel 이 노출되어 4000초+ 숫자 + 카드 폭 오버플로
- `WeaponBase` 에 `get_display_cooldown()` / `get_display_next_cooldown()` 가상 메서드 추가
- `SpiritOrb` 가 두 메서드 override (DAMAGE_INTERVAL 기반)
- `LevelUpUI._generate_options()` 가 새 메서드를 사용하도록 교체
- `LevelUpUI.tscn` Card1/2/3 의 `Stats` Label 모두 `autowrap_mode = 3` 추가 (안전망)
- 릴리즈 노트 작성 (`docs/releases/v0.28.1.md` + `play_store/release_notes/v0.28.1.txt`)
- version 0.28.1 / code 31 bump

## 2026-05-18 — v0.28.0 릴리즈 (스테이지 차별화 Phase 1 — 팔레트 + 적 톤)

### Status

v0.27.0 직후 사용자 피드백 "두번째 스테이지인데 배경이 똑같다" 대응. `docs/STAGE_DIFFERENTIATION_PLAN.md` Stage A(코드만, 자산 추가 X)를 한 세션에서 완료 + v0.28.0으로 묶어 태그 푸시까지 진행. 폰 실기 검증 대기.

### Completed

- 5개 스테이지 bg 팔레트 hue 명확히 분리 (`godot/data/stages.json` schema v7→v8)
  - Forest 녹, Frozen Wastes 청, Twilight Sanctum 보라+orange torch, Inferno Chasm 주홍, Cursed Tomb 자홍
- `enemy_tint: [r,g,b,a]` 필드 신규 + EnemySpawner 적용
  - `EnemySpawner.setup()`에서 stage tint 캐싱
  - `register_enemy()` 경로에서 `enemy.modulate` 적용 → Splitter splitterling 자식들도 통일
  - Forest `[1,1,1,1]` 일 때 modulate 호출 스킵
- 릴리즈 노트 작성 (`docs/releases/v0.28.0.md` + `play_store/release_notes/v0.28.0.txt`)
- version 0.28.0 / code 30 bump
- 태그 v0.28.0 푸시 → CI 자동 빌드 진행 중

### Verification

- 로컬 headless GameRoot smoke 클린 (push_error 없음)
- JSON 파싱 sanity: 5개 스테이지 모두 enemy_tint 필드 + 새 void 색 확인
- Play Store 노트 길이 KO 247자 / EN 372자 (500자 제한 안)

### Not Yet Done

- 폰 실기 검증 (다음 빌드 떨어진 후)
  - 5개 스테이지 시작 화면 캡처 → 옆에 두고 한눈에 구분되는지 확인
  - 피격 white-flash와 modulate 곱셈 상호작용 — 어색하면 다음 패치
  - 보스/미니보스 tint 적용이 정체성에 어색한지

### Follow-ups (계획서 Stage A 잔여 / Stage B)

- A4 — 스테이지별 BGM 분기 (절차 합성, 자산 0)
- B1 — 스테이지 고유 파티클 (눈송이/영혼/잿가루/안개), 자산 필요
- B2 — enemy sprite hue-shift shader (자산 0 대안)
- B3/B4 — decor texture variant / ground tile texture variant (자산 큼)

## 2026-05-17 — v0.27.0 릴리즈 (시그니처 패시브 + 난이도 재조정 + PGS/AdMob fix)

### Status

v0.26.0 직후 한 세션에서 후속 폴리시 + 신규 콘텐츠 묶음을 v0.27.0으로 묶어 태그 푸시까지 완료. CI 빌드 진행 중이며 폰 실기 검증 대기.

### Completed

- 캐릭터별 자동 발동 시그니처 패시브 5종 구현 (BladeDance / SoulEcho / FleeAndReload / RecklessFury / EmberRenewal)
  - `godot/scripts/player/passives/` 신규 6개 파일
  - WeaponBase `fired` 신호 + WeaponManager `weapon_fired` bubble
  - `passive_damage_mult / passive_cooldown_mult` 합성 레이어
  - `Player.passive_xp_radius_bonus` 필드 (SoulEcho 전용)
  - Characters.gd `passive_id/name_key/desc_key` 필드 + Localization 10개 키
  - CharacterSelect 카드에 시그니처 이름·효과 2줄 표시
- Forest 스테이지 난이도 재조정
  - Wave 0/1 spawn 완화 (1.3s→1.8s, 20s→35s)
  - Wave 8/9/10 후반 압박 강화 (count +1, interval 0.65→0.50)
  - `max_enemies` 200 → 280
- v0.26.0 Known Issue 해결
  - PGS / AdMob 미동작 — AndroidManifest meta-data 정적 주입 + plugin .aar/Maven deps 정적 선언 (fallback 안전망)
  - Pyromancer FireWisp 의심 — 정상 동작 확인 후 close (오진)
- 무기 카드 중복 노출 3중 방어
- 결과 패널 영문 버튼 텍스트 잘림 fix
- 릴리즈 노트 (docs/releases + play_store/release_notes) 작성
- version 0.27.0 / code 29 bump
- 태그 v0.27.0 푸시 → CI 자동 빌드 진행 중

### Verification

- 로컬 headless editor import + GameRoot smoke 클린
- 로컬 headless APK build로 dexdump (PGS 클래스 485) + aapt2 dump xmltree (meta-data 7) 확인
- 로컬 AAB build + 서명/dex 검증
- CI in_progress (main push + tag push 두 runs)

### Not Yet Done

- 폰 실기 검증 (다음 빌드 떨어진 후)
  - PGS 로그인 + 리더보드 점수 제출 정상 여부
  - AdMob 보상형 광고 재생 정상 여부
  - 캐릭터별 패시브 체감 (특히 Pyromancer EmberRenewal 회복, Berserker Reckless Fury 스택)
  - Forest 초반/후반 난이도 곡선

### Follow-ups

- Ranged enemy 추가 (난이도 곡선 후속 단계, 후반 "가만히 두기" 패턴 차단)
- 패시브 시각 피드백 (스택 인디케이터 UI)
- LevelUp 카드 tooltip에 현재 활성 패시브 표시

## 2026-05-17 — GitHub README / 저장소 메타데이터 최신화

### Status

GitHub 첫 화면에서 보이는 README와 저장소 설명/토픽을 현재 제품 상태에 맞춰 정리했다. 한국어 공개명은 `잔불의 밤`, 영문 프로젝트명은 `Nightseed Survivor`로 유지했다.

### Completed

- README를 v0.26 기준으로 재작성
  - 현재 구현 상태, 캐릭터/무기/스테이지 요약, 알려진 이슈, 로컬 실행/빌드, CI/릴리즈, 주요 문서, 라이선스 정리
  - 이전 `밤의 씨앗: 서바이버` 제목을 `잔불의 밤 (Nightseed Survivor)`로 정정
  - PGS/AdMob native 누락과 Pyromancer Fire Wisp 의심 이슈를 명시
- GitHub repository description, homepage, topics 갱신

### Verification

- `gh repo view`로 기존 description/homepage/topics 확인
- README diff 정적 리뷰
- `git diff --check` 통과
- `godot --headless --path godot --quit` 실행 시도 — 로컬 PATH에서 `godot` 실행 파일을 찾을 수 없어 미실행

### Not Yet Done

- push 후 GitHub Actions 문서 변경 빌드 상태 확인 필요

## 2026-05-17 — README / GitHub Pages 소개 이미지 적용

### Status

사용자가 다운로드 폴더에 준비한 도트 일러스트 2장을 저장소에 반영했다. README 상단 배너와 GitHub Pages 소개 페이지 히어로/공유 이미지가 각각 별도 파일을 사용한다.

### Completed

- `docs/images/readme.png` 신규 추가
- README 상단 빌드 배지 아래에 소개 배너 추가
- `branding/assets/pages.png` 신규 추가
- `branding/index.html` 히어로 배경, Open Graph, Twitter 이미지를 `assets/pages.png`로 변경
- GitHub Actions Pages 배포 단계에서 `branding/assets/pages.png`를 배포 루트 `assets/pages.png`로 복사하도록 추가

### Verification

- 이미지 원본 크기 확인: 1672×941
- 정적 파일 경로 확인
- `godot --headless --path godot --quit` 실행 시도 — 로컬 PATH에서 `godot` 실행 파일을 찾을 수 없어 미실행

### Not Yet Done

- GitHub Pages 실제 배포 결과 확인은 push 후 GitHub Actions에서 확인 필요

## 2026-05-16 — v0.26.0 릴리즈 (LevelUp 픽셀아트 + Galmuri 폰트 + 다국어 layout)

### Status

LevelUp 카드 P1 자산 (panel_card_dark + rarity 글로우 4색) 통합 + Galmuri 11 픽셀 폰트 + 메인 메뉴 다국어 layout 안전화 완료. 한국어/영문 모두 폰 검증 통과.

### Completed

- LevelUp 카드: panel_card_dark.9 (StyleBoxTexture) + NinePatchRect 글로우 overlay (rarity별, draw_center=false, self_modulate WHITE)
- 글로우 4장 (blue/green/purple/gold) 채도 기반 알파 처리 — 무채색 영역 모두 알파 0
- SELECT 버튼 navy outline 6px
- Galmuri 11 ttf 다운로드 + project 전역 default font
- 메인 메뉴 VBox 가운데 정렬 + 폭 720
- stretch_aspect=expand + clear_color navy
- size_flags + clip_text 일괄 명시
- 영문 fit fix: BtnPlay 60, StatusLabel 24, NextGoalLabel 22, 영문 텍스트 단축
- versionCode 28 / versionName 0.26.0
- AAB 빌드 + 바탕화면 복사 완료

### Verification

- 폰 실기 검증: 메인 메뉴 (KO + EN 모두), LevelUp 카드 panel + glow
- AAB 매니페스트 versionName "0.26.0" 확인

### Known Issues → v0.26.1

- PGS / AdMob native (.aar) 빌드 누락 (Godot 4.2 헤드리스 export quirk). GUI 에디터로 export 필요
- **Pyromancer FireWisp 공격 미작동 의심** — 사용자 보고. 코드 review로 명확 원인 못 찾음. logcat 진단 필요

## 2026-05-16 — v0.25.1 릴리즈 (한국어 게임 제목 정리)

### Status

v0.25.0 픽셀아트 타이틀 로고가 "잔불의 밤"으로 바뀐 뒤 남아있던 옛 한국어 표기를 일괄 정리. 안드로이드 앱 이름은 `name_localized`로 영문/한국어 분리. 게임 로직/자산 변화 없음.

### Completed

- `godot/project.godot` — `config/name` "Nightseed Survivor" 기본, `config/name_localized` `{ko: "잔불의 밤", en: "Nightseed Survivor"}` 추가
- `branding/index.html` — 한국어 게임 제목 10곳 + "7분"→"5분" 4곳 일괄 정정
- 버전 번호 갱신 (27 / 0.25.1) + 헤드리스 AAB 빌드 + R8 서명
- 노트 작성 (KO 271 / EN 402, 500자 이내)
- 바탕화면 복사

### PGS Native Fix — 헤드리스로 불가 확정

- 검증 시도:
  - `godot --headless --editor --quit-after 1800` (30초) 사전 띄움 → 효과 없음
  - `godot --headless -v --export-release` verbose → plugin 로드 로그 0건
  - APK 확인: `lib/`에 PGS .so 없음, `classes.dex`에 `play-games-services` 클래스 0개
- 결론: Godot 4.2의 헤드리스 `--export-release`는 EditorPlugin(AndroidExportPlugin)을 활성화하지 못함. **GUI 에디터에서 직접 export**만이 안정적
- 다음 release(v0.25.2 또는 v0.26.0)에서 사용자 직접 GUI 에디터 빌드 진행 예정

## 2026-05-16 — v0.25.0 릴리즈 (메인 메뉴 픽셀아트 리워크)

### Status

ChatGPT(GPT-4o) 픽셀아트 자산 31장으로 메인 메뉴를 시각 전면 리워크. 5명 영웅 일러 배경, KO/EN 픽셀아트 타이틀 로고, 9-slice 텍스처 패널, 6개 네비 아이콘, 3줄×2 버튼 레이아웃까지 적용. 폰 실기 검증 통과. PGS 누락은 Known Issue로 다음 release에 fix.

### Completed

- 자산 31장 후처리 파이프라인 정착: 흰 가장자리 crop / target ratio alpha padding / 외곽 흰→알파 flood-fill / 1 px navy outline. 기존 P0 12장 + P1 17장 + P2 2장 모두 같은 파이프라인 통과
- BG-04 5명 영웅 일러 (`bg_menu_hero_lineup.png`) — 메뉴 UI와 안 겹치도록 자산 자체 130 px 위로 shift, 빈 하단 dark navy padding
- 픽셀아트 타이틀 로고 — `title_ko.png` "잔불의 밤" / `title_en.png` "NIGHTSEED SURVIVOR", `Localization.current_lang` 보고 자동 스왑
- 9-slice 마진 버그 수정 — `STONE_NINE_MARGIN` 96→16, `AMBER_NINE_L_R` 140→24, `AMBER_NINE_T_B` 36→12 (텍스처 픽셀 기준으로 정정)
- 메뉴 버튼 3줄×2 재배치 — `MainMenu.tscn` PrimaryRow/SecondaryRow/TertiaryRow + `MainMenu.gd` @onready path 갱신
- 영문 라벨 정리 — HEROES / ★ RANK / DIFF=난이도이름만, 폰트 36→32, `clip_text=true`
- 아이콘 alignment — `expand_icon=false` + `alignment=CENTER` + icon_max_width=44 + h_separation=12 + 살짝 lift modulate
- TopRightRow 좌하단 코너로 이동 (타이틀과 안 겹침)
- v0.25.0 노트 (docs/releases + play_store/release_notes 다국어, KO 325 / EN 491 둘 다 500자 이내)
- 로컬 APK + AAB 빌드 + R8 서명 통과 (versionCode 26)
- 바탕화면 복사 완료

### Verification

- 헤드리스 부트 — 스크립트 에러 0
- AAB 매니페스트 versionName "0.25.0" 확인
- 폰 실기 검증 — 메인 메뉴 시각 전체 OK (KO/EN 모두)

### Known Issue → 다음 release

- **★ RANK 버튼 무반응** — APK/AAB 안에 PGS native (.aar) 누락. `lib/`에 godot 엔진 .so만, `classes.dex`에 `play-games-services` 클래스 0개. Godot 4.2 헤드리스 `--export-release`가 EditorPlugin(AndroidExportPlugin)을 활성화 못 하는 quirk. v0.24.0도 같은 상태였을 가능성 (당시 폰 미검증). 옵션:
  - A. GUI 에디터에서 직접 export (가장 안전)
  - B. 헤드리스에 `--editor` 충분히 띄워 plugin pre-register 시도
  - C. Godot 4.3+ 업그레이드 (해당 quirk fix됨, 그러나 다른 호환 이슈 가능)
- AdMob native도 같은 이유로 누락 (현재는 테스트 ID 단계라 영향 작음)

### Not Yet Done (다음 release/세션)

- PGS / AdMob native fix (위 옵션 중 선택)
- Phase UI-4 LevelUp 카드 자산 코드 통합
- BG-04 캐릭터가 PLAY 버튼 바로 위에 살짝 닿음 — 시각 미세 조정 가능

## 2026-05-15 — P1/P2 UI 자산 생성 자동화

### Status

`docs/ASSETS_TO_GENERATE.md`의 P1/P2 누락 자산만 생성하는 스크립트를 추가했다. 실제 OpenAI API 호출은 키 인증 이후 billing hard limit에 막혀 중단됐다.

### Completed

- `scripts/generate_missing_ui_assets.py` 신규
  - 기본 모델 `gpt-image-2`
  - `OPENAI_API_KEY`를 프로세스 환경 변수 또는 Windows 사용자 환경 변수에서 읽음
  - P0 ID는 항상 제외
  - 이미 존재하는 파일은 덮어쓰지 않음
  - 생성 이미지를 표의 원본 크기로 nearest-neighbor 리사이즈
  - `--dry-run`으로 생성 대상만 확인 가능
- `docs/ASSETS_TO_GENERATE.md`에 자동 생성 실행 방법 추가
- dry-run 확인: 누락 P1/P2 20개 대상, 기존 P0 및 BG-02/BG-03 제외

### Not Yet Done

- OpenAI API 실제 생성 — `billing_hard_limit_reached`로 중단
- 생성된 PNG의 Godot import 및 headless 검증

## 2026-05-15 — 메인 메뉴 Phase UI-3 (AI 자산 1차 통합)

### Status

ChatGPT(GPT-4o)로 생성한 P0 자산 10개 + BG-02/03 보너스 2개를 메인 메뉴에 1차 통합. 로컬 빌드 불가 환경이라 코드만 푸시하고 빌드/실기 검증은 다음 세션(빌드 가능 PC)에 위임.

### Completed

- 자산 12장 배치 — `godot/assets/sprites/ui/{bg,panel,icon_top,icon_nav}/`
- 디자인 스펙 2장 — `docs/UI_REDESIGN_SPEC.md`, `docs/ASSETS_TO_GENERATE.md` (ChatGPT 워크플로우 반영)
- `ButtonStyles.gd` 확장 — `apply_stone_texture(Button, accent)`, `apply_amber_texture(Button)` + 9-slice margin 상수 + 텍스처 누락 시 기존 `apply_stone`/`apply` 자동 fallback
- `MainMenu.tscn` — `BackgroundImage` (TextureRect) 추가, 기존 절차 `MenuBackdrop`은 fallback용으로 visible=false, `GoldCoinIcon` (TextureRect) GoldRow에 추가
- `MainMenu.gd` — `_apply_background()` / `_apply_button_icons()` 추가, `_apply_button_styles()` 텍스처 기반으로 전환 (Language/Credits만 flat 보조 유지), 모든 텍스처 로드는 `ResourceLoader.exists()` 가드

### Not Yet Done — 다음 세션(빌드 가능 PC)에서

- `.import` 파일 자동 생성 (Godot 에디터 첫 실행) → 커밋
- `godot --headless --path godot --quit` 헤드리스 검증
- 로컬 Android AAB 빌드 + 실기 확인 (메인 메뉴 새 배경/버튼/아이콘 렌더)
- 9-slice margin 96/140/36 px가 실제 렌더에서 의도대로 나오는지 시각 검수 (어긋나면 `ButtonStyles.gd`의 `STONE_NINE_MARGIN`/`AMBER_NINE_L_R`/`AMBER_NINE_T_B` 조정)
- Play Console 비공개 트랙 업로드 (검증 후)
- 통과 시 P4 진입: LevelUp → Results → CharSelect → Shop → BattleHUD 순차 적용

## 2026-05-15 — v0.24.0 릴리즈 준비

### Status

v0.23.0 이후 누적된 작업 4건(UI 비주얼 리워크 1차 + AdMob SDK 통합 + 문서 정리 + 밸런스 보정)을 v0.24.0 한 릴리즈로 묶음. 사용자가 폰에서 비주얼을 직접 확인한 뒤 태그 푸시 여부를 결정.

### Completed

- 버전 번호 갱신
  - `godot/export_presets.cfg` versionCode 24→25, versionName 0.23.0→0.24.0 (preset.0 + preset.4 동시)
  - `min_sdk` 21→24 (Poing AdMob aar가 minSdk 24 요구 — Android 5.x/6.x 단말 제외)
- 릴리즈 노트 작성
  - `docs/releases/v0.24.0.md` — GitHub Release 본문 (한국어 마크다운)
  - `play_store/release_notes/v0.24.0.txt` — Play Console 다국어 (KO 430자 / EN 445자, 500자 이내)
- CHANGELOG.md — 누적 Unreleased 4섹션 → v0.24.0 한 섹션으로 통합
- 로컬 AAB 빌드 + R8 키 서명 — `build/nightseed-survivor-release.aab` + mapping.txt
- 바탕화면 복사 (`C:\Users\jeiel\OneDrive\바탕 화면\nightseed-survivor-v0.24.0.aab/.txt`)
- main 브랜치 커밋 + push

### Not Yet Done

- 폰 실기 검증 — 메인 메뉴 비주얼 리워크 / AdMob 테스트 광고 재생 / minSdk 24 호환성 확인
- 태그 푸시 — 사용자 확인 후 진행 (`git tag -a v0.24.0 -m "..."` && `git push origin v0.24.0`)
- 사용자 확인 OK 이후: Play Console 비공개 트랙 업로드 + mapping.txt deobfuscation 업로드

## 2026-05-15 — 메인 메뉴 Nightseed 비주얼 리워크 1차 (Phase UI-1 + UI-2)

### Status

`docs/UI_ART_DIRECTION_ROADMAP.md` §4.1·§5의 방침대로 새 이미지 애셋을 추가하지 않고 ButtonStyles 확장 + 절차 배경 + 기존 캐릭터 스프라이트 기반 쇼케이스로 1차 리워크를 진행했다. PLAY 버튼은 달빛 CTA, 1차 행은 강조색 석판, 2차 행/코너는 조용한 석판으로 시각 위계가 정리됐다.

### Completed

- `ButtonStyles.gd` 확장
  - `MOON_PRIMARY`/`MOON_TEXT`/`MOON_BORDER` 상수 (창백한 달빛 CTA용)
  - `STONE_PRIMARY`/`STONE_SECONDARY`/`STONE_TEXT`/`STONE_BORDER` 상수
  - `apply_moon(button)` — 달빛 배경 + 짙은 남색 텍스트 + 외곽 글로우 (shadow_size 8)
  - `apply_stone(button, accent)` — 어두운 청회색 패널 + 강조색 상단 룬 라인 (border_top 3, 나머지 2)
  - `apply_stone_secondary(button, accent)` — 더 어두운 패널 + 얇은 프레임
  - 기존 `apply(button, base)` 함수는 다른 화면(레벨업/결과 등) 호환을 위해 유지
- `scripts/ui/MenuBackdrop.gd` 신규 — 절차 야경 배경 (이미지 0)
  - 깊은 남색 → 숲 녹색 32단 수직 그라데이션
  - 상단 영역에 별 80개 (deterministic seed)
  - 우상단 달 + 6단 푸른 헤일로
  - 지평선 근처 안개 가로 띠 14장 (sin 기반 알파)
  - 뒤쪽 옅은 트리 라인 + 앞쪽 진한 트리 라인 (사각형 삼각형 polygon)
  - 지평선 아래 검은 흙 + 달빛 라인
  - 반딧불 16개 (작은 글로우 + 점)
- `scripts/ui/CharacterShowcase.gd` 신규
  - GameData.selected_character 기준으로 `Characters.DATA[key].sprite` 로드 → TextureRect (`stretch_mode = KEEP_ASPECT_CENTERED`, NEAREST 필터)
  - 후광 6단 외곽 + 5단 코어 + 봉인 링 2줄 + 발판 그림자 ellipse
  - 스프라이트 누락/로드 실패 시 둥근 머리 + 사다리꼴 몸통 fallback silhouette
  - `refresh()`를 외부에서 호출하면 캐릭터 변경 후 즉시 갱신
- `MainMenu.tscn` 노드 추가/연결
  - `MenuBackdrop` (anchor full rect, mouse_filter=IGNORE) — 가장 뒷 레이어
  - `CharacterShowcase` (360×180, screen y=480~660, anchor=0.5) — StatusCard와 BtnPlay 사이 Spacer 영역
  - Portrait 96×96 (16×16 스프라이트 6× 업스케일), NameLabel 36px (하단 코너)
- `MainMenu.gd` 갱신
  - `_apply_title_styles()` — 타이틀/부제에 짙은 남색 외곽선 추가
  - `_apply_button_styles()` — PLAY → apply_moon, 1차 행 → apply_stone, 2차 행 + 코너 → apply_stone_secondary
  - `_apply_status_card_style()` — 카드 톤 더 어둡게, 상단 룬 라인, 모서리 12→6
  - `_refresh()` 끝에 `character_showcase.refresh()` 호출 (난이도 사이클/언어 변경 시도 갱신)
- 문서 갱신
  - CHANGELOG.md Unreleased 섹션 추가
  - HISTORY.md 항목 추가
  - .agent/tasks.md Phase UI-1/UI-2 체크 + 후속 항목 분리

### Verification

- `godot --headless --path godot --quit` 통과 (GDScript 파싱 에러 0)
- 2-pass 에디터 임포트(`--editor --quit-after 30` × 2)로 `CharacterShowcase`/`MenuBackdrop` 글로벌 클래스 캐시 등록 — 이후 MainMenu.gd의 `@onready var character_showcase: CharacterShowcase` 타입 인식 OK
- `godot --headless --path godot --quit-after 30` (autoload 포함 부트 + MainMenu 30프레임) 통과 — 스크립트 에러 0, ObjectDB leak 경고만 (headless `--quit-after`에서 흔히 보이는 비치명)
- 720x1280 / 540x960 디자인 좌표 정적 확인:
  - VBox children 누적: Title 0–184 → 196 Subtitle 196–248 → 260 StatusCard 260–400 → 412 Spacer(flex 2.0) 412–580 → 592 BtnPlay 592–788 → 800 PrimaryRow 800–928 → 940 SecondaryRow 940–1060 → 1072 BottomSpacer(flex 1.0) 1072–1156
  - 스크린 좌표(+80): StatusCard 끝 y=480, BtnPlay 시작 y=672, 그 사이 Spacer 영역 y=492~660
  - CharacterShowcase y=480~660: StatusCard와 BtnPlay 어디와도 겹치지 않음
  - Halo center y=70 (showcase local), radius 61 → halo top=9, bottom=131. 모두 showcase 내부 또는 알파 0.18 이하의 외곽 헤일로만 미세 bleed (시각적 손상 없음)

### Not Yet Done

- 폰 실기 검증 — 다음 AAB 빌드에서 가독성/겹침 최종 확인
- 실제 필요한 추가 애셋 목록 최종 산출 (메뉴 배경 일러스트 / 캐릭터 큰 portrait / 9-slice / 출정·상점·도감·설정·업적 아이콘)
- Phase UI-3 portrait 도입, Phase UI-4 레벨업 카드, Phase UI-5 결과 화면, Phase UI-6 하위 화면 톤 통일

## 2026-05-15 — 다음 UI 리워크 착수 판단 기록

### Status

메인 메뉴 Nightseed 비주얼 리워크는 새 이미지 애셋 제작보다 공통 UI 키트와 메인 메뉴 구조 개선을 먼저 진행하기로 정리했다.

### Completed

- `docs/UI_ART_DIRECTION_ROADMAP.md`에 다음 세션 착수 판단 추가
- `ButtonStyles.gd` Moon/Stone 스타일 → 메인 메뉴 버튼 위계 → 절차 배경 → 기존 스프라이트 기반 CharacterShowcase 순서로 진행하도록 정리
- 1차 리워크 후 필요한 배경, portrait, 9-slice, 아이콘 애셋 후보를 다시 산출하는 흐름으로 기록

### Not Yet Done

- 실제 UI 스타일/씬 구현
- 메인 메뉴 720x1280, 540x960 레이아웃 검증
- 추가 이미지 애셋 필요 여부 최종 확정

## 2026-05-15 — AdMob 보상형 광고 SDK 통합 (테스트 ID 단계)

### Status

비공개 테스트 트랙이라 AdMob 콘솔 앱 검색이 안 잡히는 상태. 사용자 실제 ID
없이 SDK 통합 + 빌드 검증 가능한 데까지 모두 진행 (옵션 A). 실제 ID는
Play Console 공개 트랙 출시 후 두 상수만 교체.

### Completed

- Poing Studios godot-admob-plugin v4.3.1 + godot-admob-android v4.2.0
  (Godot 4.2 호환 백엔드) 다운로드 및 배치
  - 메인 플러그인: `godot/addons/admob/` (csharp/sample/donate/docs 폴더는 제거)
  - Android 백엔드 ads/ .aar 4개: `godot/addons/admob/android/bin/ads/libs/`
  - 다른 mediation (adcolony/meta/vungle)은 config에서 비활성, 백엔드 .aar
    포함 안 함
- `project.godot` [editor_plugins]에 `res://addons/admob/plugin.cfg` 활성화
- `godot/addons/admob/admob.gd` 외부 플러그인 원본 수정:
  - iOS exporter 등록 제거 (Godot 4.3+ 전용 GDScript 패턴이라 4.2 파싱 실패)
  - AdMob Manager 에디터 메뉴 제거 (메뉴 진입 시 iOS 백엔드 zip을 GitHub에서
    자동 다운로드)
- `godot/addons/admob/internal/exporters/ios/`에 `.gdignore` (4.2 파싱 스킵)
- `godot/scripts/core/AdManager.gd` 전면 재작성 — 외부 시그널/메서드
  인터페이스(`rewarded_granted`/`rewarded_dismissed`/`rewarded_failed`,
  `is_supported`/`is_rewarded_ready`/`show_rewarded(tag)`) 유지하여 GameRoot
  호출부 변경 없음. 내부 구현은 `MobileAds.initialize()` →
  `RewardedAdLoader` + 콜백 람다 + `OnUserEarnedRewardListener`
- `godot/android/build/proguard-rules.pro`에 Google Mobile Ads keep 룰 추가
- `docs/ADMOB_SETUP.md` 새 SDK API에 맞게 전면 재작성 — 실제 ID 수급 후
  교체할 두 상수 경로 명시
- Godot 4.2.2 헤드리스 에디터 임포트 통과: GDScript 파싱 에러 0, 글로벌
  클래스 캐시 2-pass 후 모든 플러그인 클래스 인식

### Not Yet Done

- AAB 빌드 검증 — Gradle이 `com.google.android.gms:play-services-ads:24.9.0`
  처음 다운로드, R8 stripping이 새 .aar 의존성을 깨지 않는지 확인
- 비공개 테스트 트랙 업로드 + 폰에서 부활/골드 2배 CTA 표시·재생·보상 적용
- 사용자 AdMob 콘솔 등록(공개 트랙 출시 이후) → 실제 ID로 두 상수 교체

## 2026-05-15 — UI 아트 디렉션 로드맵 작성

### Status

사용자 피드백: 현재 UI는 가독성은 좋아졌지만, 메인 화면 배경/캐릭터/세계관 표현이 부족하고 네모 버튼 중심이라 모바일 게임 완성도 측면에서 아쉬움이 있음.

### Completed

- `docs/UI_ART_DIRECTION_ROADMAP.md` 추가
- Nightseed UI 디자인 철학 정리: 밤, 달빛, 기억, 봉인, 숲, 위험
- 공통 UI 키트, 메인 메뉴 비주얼 리워크, 캐릭터 쇼케이스, 레벨업 카드, 결과 화면, 하위 화면 톤 맞추기 순서로 작업 단계 정의
- 다음 세션에서 바로 시작 가능한 `feat(ui): 메인 메뉴 Nightseed 비주얼 리워크 1차` 체크리스트 작성
- `docs/ROADMAP.md`, `.agent/tasks.md`에 UI Art Direction 마일스톤/대기열 연결

### Not Yet Done

- 실제 UI 구현은 다음 세션에서 진행
- 배경 이미지/캐릭터 portrait 실제 리소스 선정

## 2026-05-15 — 기준 문서 정리 + UI/Normal 완화

### Status

빌드 환경이 아닌 작업 환경에서 소스/문서만 수정. Godot 실행 검증은 다음 빌드 가능한 작업 루프에서 이어받는 전제로 생략.

### Completed

- 10분 MVP 기준으로 남아 있던 `GAME_SPEC`, `ROADMAP`, PGS 설정 문서를 현재 5분 러닝타임 기준으로 정리
- `.agent/tasks.md`의 PGS App ID/리더보드 ID 대기 항목을 실제 완료 상태로 갱신
- 스토리 자막 위치를 v0.23 HUD 아래로 이동하고 자막 폰트를 확대
- 메인 메뉴 우상단 Language/Credits 버튼을 최상단에서 내려 안전 여백 확보
- 레벨업 카드 폰트 확대: 제목/이름/레벨/수치/설명/태그/선택 버튼 전반
- Normal 피해 배율 1.0→0.9, Forest of Echoes 중후반 웨이브 간격 완화

### Not Yet Done

- Godot headless / export 검증 (현재 환경에서는 빌드하지 않기로 함)
- 폰 실기 확인: 스토리 자막 HUD 비겹침, 레벨업 카드 가독성, Normal 첫 스테이지 체감

## 2026-05-14 — v0.23.0 폰트 대확대

### Status

v0.22의 +4 폭이 모바일에서 여전히 "답답하다"는 피드백. 메인 메뉴와 HUD의 모든 폰트를 ~1.7배 수준으로 재조정. 컨테이너 높이도 함께 키워 잘림 방지.

### Completed

- 메인 메뉴 폰트 일괄: 타이틀 58→76, PLAY 48→76, 1차/2차 버튼 22→36, 부제 24→36, 골드 30→46, 상태 20→30, 코너 17→24
- 메인 메뉴 컨테이너 높이: Title 110→184, StatusCard 96→140, BtnPlay 136→196, PrimaryRow 88→128, SecondaryRow 80→120
- HUD 폰트 일괄: 시간 34→56, 스탯 20→34, HP 라벨 18→28
- HUD 아이콘 26→40, HP 바 두께 28→42, top bar 140→210
- HP 라벨 외곽선 4→5, 알파 0.75→0.85

### Not Yet Done

- 실기 검증 — 이번 v0.23.0이 충분히 보이는지 폰에서 확인
- 레벨업 카드는 v0.22에서 충분히 크다고 판단, 손대지 않음 (피드백 들어오면 재조정)

## 2026-05-14 — v0.22.0 폰트/HUD/스토리 메뉴

### Status

v0.21.0 폰 빌드 후 사용자 피드백 4건 일괄 대응. 외부 리뷰의 "UI overhaul"이 사실 폰트 사이즈 얘기였음이 확인됨.

### Completed

- 폰트 전반 +4: 메인 메뉴 PLAY 44→48, 1차/2차 18→22, 코너 13→17, HUD 시간 30→34, 스탯 16→20, 레벨업 타이틀 32→36, 무기명 24→28, desc 15→19 등
- HUD: top bar 112→140px, Lv/Kills/Gold 아이콘 셀 (pickup_xp/icon_moon_dagger/pickup_gold, 26×26 tint), 하단 2px 슬레이트 경계선, HP 라벨 외곽선
- 레벨업 카드: 최소 높이 320→380, 아이콘 70→96, 무기 컬러 self_modulate로 XP 픽업과 시각 구분
- StoryUI 신규: 스테이지별 intro/boss_intro/clear 대사 표시, 미해금은 🔒 + 안내, 우상단 용어집 → 버튼
- 메인 메뉴 btn_codex 라우트 → StoryUI, 라벨 키 btn_story로 변경
- Localization 9개 키 추가 (스토리 화면 + 백버튼)

### Not Yet Done

- 실기 검증 (v0.22.0 AAB 폰 설치 후)
- 무기 스프라이트 셋 자체 교체 (현재는 색만 다른 같은 물약 — 컬러 tint로 우회)

## 2026-05-14 — v0.21.0 모바일 레이아웃 수정

### Status

v0.20.0 빌드를 폰에서 돌려본 뒤 사용자가 발견한 결함 3개 수정. 키 큰 폰에서 콘텐츠가 화면 일부에만 몰리고 나머지가 검은 공간으로 남던 컨테이너 레이아웃 결함.

### Completed

- 메인 메뉴 — 기존 6px Spacer를 size_flags_vertical=3 + stretch_ratio=2.0로 변경, SecondaryRow 뒤에 stretch_ratio=1.0 BottomSpacer 추가. 액션 블록이 화면 2:1 비율로 중앙 아래에 자리잡음
- 레벨업 카드 — size_flags_vertical=3 제거, custom_minimum_size 296→320, VBox alignment=1 (CENTER). 카드 안쪽 빈 공간 사라지고 세 카드가 중앙에 클러스터링
- 인게임 HUD — XP 바 위치 96→94, 높이 12→16, 파란 fill + 어두운 배경 스타일박스 추가 (`_init_xp_bar_style`). HP/XP가 한 정보 단위로 묶여 보임
- `godot --headless` 세 씬 로드 에러 없음

### Not Yet Done

- 실기 검증 (v0.21.0 AAB 폰 설치 후 확인)
- AdMob SDK 통합 (ID 수급 후)

## 2026-05-14 — v0.20.0 UI 폴리시 (외부 리뷰 반영)

### Status

비공개 테스트 첫 외부 리뷰("UI 좀 손봤으면")에 대응한 짧은 폴리시 라운드. 게임플레이는 건드리지 않고, 사용자가 가장 자주 보는 메인 메뉴 / 인게임 HUD / 레벨업 카드 세 화면의 디테일만 다듬었다.

### Completed

- 메인 메뉴 — 푸터 행(Language/Credits) 제거, 상단 우측 코너의 작은 행으로 이동 (`MainMenu.tscn`, `MainMenu.gd`). Language 라벨도 "Language: English" → "English"로 단축
- 인게임 HUD — HP 바 채움 색을 잔여 비율에 따라 동적 변경 (초록 / 호박 / 빨강+펄스), ProgressBar fill·background 스타일박스 직접 오버라이드 (`HUD.gd`)
- 레벨업 카드 — 카드 탭 시 scale 0.96 → 1.0 트윈으로 시각 피드백 추가, 터치/마우스 양쪽 (`LevelUpUI.gd`)
- `godot --headless` MainMenu / HUD / LevelUpUI 씬 로드 에러 없음

### Not Yet Done

- 실기 체감 검증 (폰 빌드 / GitHub Actions 산출물)
- AdMob SDK 통합 (v0.19.0 인프라만 들어감, ID 수급 후)
- 추후 외부 리뷰가 더 구체적으로 들어오면 카드 배경 그라데이션 / 메뉴 분위기 배경 등 2차 패스 후보

## 2026-05-14 — Phase 1 제품감 정리

### Status

상용화 분석 보고서의 Phase 1: 제품감 정리 작업을 메뉴/HUD/레벨업/결과 4개 영역 모두에 적용했다. 기능을 늘리지 않고 기존 화면들의 정보 위계와 가독성을 다듬는 1차 리워크.

### Completed

- 메인 메뉴 정보 구조 재배치 — PLAY 단일 강조, 1차 행(캐릭터/스테이지/난이도) · 2차 행(상점/용어집/순위표) · 푸터(언어/크레딧)
- 메인 메뉴 — 골드 카드에 다음 강화까지 남은 골드 또는 "★ 강화 가능" 힌트 표시
- 인게임 HUD — 상단 영역 168→112px, 생존 시간 상단 중앙 강조, HP/XP/스탯 폰트 가독성 정리
- 레벨업 카드 — 신규/강화/진화 태그, 현재→다음 레벨, 무기별 실제 DMG/CD 변화 수치, 역할 칩 표시
- 결과 화면 — 승리/패배 배경 톤, 타이틀 팝 애니메이션, 획득 골드 카운트업, 다음 강화 힌트, 신규 업적 강조
- Localization 신규 키 약 25개 추가 (KO/EN)
- `godot --headless --quit` + editor import 통과 확인

### Not Yet Done

- Phase 2 전투 체감 (무기별 실제 레벨업 설명, Fire Wisp 타깃팅, Star Needle 방향성, 텔레그래프 강화)
- 스테이지별 배경 톤 정리
- 저장 데이터 `schema_version` 도입 마이그레이션 계획
- 무기/패시브/캐릭터/적 데이터 파일 분리

## 2026-05-14 — 상용화 개선 분석 보고서

### Status

현재 구현, 문서, 스토어 자산, 최신 플랫폼/시장 참고 자료를 기준으로 상용화 전 개선 방향을 정리했다.

### Completed

- `docs/COMMERCIALIZATION_ANALYSIS.md` 추가
- 디자인, 게임 디자인, 기술 구조, 저장 데이터, 플랫폼 기능, QA, 출시 패키징 관점의 개선 우선순위 정리
- 실제 구현 상태에 맞춰 `.agent/tasks.md`의 전투 루프 완료 항목 일부 갱신
- 다음 우선순위를 Product Polish로 정리

### Not Yet Done

- 보고서 기반 실제 UI/아트 리워크
- 저장 데이터 `schema_version` 도입 마이그레이션 계획
- 무기/패시브/캐릭터/적 데이터 파일 분리

## 2026-05-13 — 런타임 스토리 연결

### Status

Nightseed 스토리 런타임 UI 1차 연결 완료. 스테이지 인트로 / 보스 경고 / 보스 인트로 / 클리어 자막이 게임 화면 위로 비차단으로 흘러간다.

### Completed

- `data/story_dialogues.json` 추가 (스피커, 스테이지별 인트로/보스 인트로/클리어, 반복 힌트)
- `Story.gd` autoload 추가 (대사/용어를 현재 언어 기준으로 제공)
- `StoryBanner` UI 추가 — 비차단 자막 큐 (페이드 인/홀드/페이드 아웃, 일시정지 중에도 동작)
- `GameRoot`에 스테이지 시작·보스 등장·승리 시 자막 연결
- 승리 화면 부제 "기억의 조각을 되찾았습니다." 추가
- `CodexUI` 용어집 화면 추가 — 메인 메뉴에 진입 버튼 추가
- Localization 키 추가: `boss_warning`, `result_fragment_recovered`, `codex_*`

### Not Yet Done

- 같은 스테이지를 두 번째 이상 플레이할 때 인트로를 반복 힌트로 대체하는 분기
- 보스 등장과 동시에 발생하는 사운드/배너 큐의 시퀀싱 다듬기
- 용어 잠금/해금 (스테이지 클리어 시 추가 용어 등장) 로직

## 2026-05-13

### Status

Nightseed 스토리 기반 문서화 및 스테이지 문구 반영 완료.

### Completed

- `docs/story/` 정식 스토리 문서 폴더 추가
- Nightseed 용어 정의, 단계별 대사 공개 기준, UI 카피 기준 정리
- 원본 스토리 설계서 패키지를 `docs/story/source/nightseed-lore-story-update/`로 이동
- 향후 용어집/도감 UI 기반 데이터 `godot/data/story_terms.json` 추가
- 스테이지 선택 설명 문구를 Nightseed 세계관 기준으로 갱신

### Not Yet Done

- 플레이 중 대사/스토리 이벤트 UI 구현
- 용어집 또는 도감 UI 구현
- 보스 경고/클리어 보조 문구의 런타임 연결

## 2026-05-13

### Status

GitHub Pages 배포 구조 개편 완료.

### Completed

- 브랜딩 페이지용 HTML/CSS 작성 (`branding/index.html`)
- GitHub Actions 워크플로우(`android-build.yml`) 수정
- 루트(`/`) 배포 디렉토리에 브랜딩 페이지 및 자산 배치 로직 추가
- 게임 실행 경로를 `/live/` 폴더로 이동하여 웹 플레이 환경 분리
- `play_store` 자산을 브랜딩 페이지에서 사용하도록 복사 자동화

## 2026-05-07

### Status

Milestone 1 Playable Prototype 구현 완료.

### Completed

- Godot 4 프로젝트 구조(`godot/`) 초기화
- `project.godot` 생성 및 입력 액션(WASD/화살표) 설정
- 메인 게임 씬(`GameRoot.tscn`) 생성
- 플레이어 이동/체력/피격 무적 처리 구현
- 플레이어 추적 적(`EnemyBase`) 및 접촉 데미지 구현
- 플레이어 주변 스폰 방식의 `EnemySpawner` 구현
- 카메라 추적 구성
- HUD(HP/생존 시간) 구현
- HP 0 시 게임오버 및 재시작 버튼 구현

### Not Yet Done

- 무기 자동 공격 루프(Milestone 2)
- 적 HP/사망 및 처치 카운트
- 경험치/레벨업 시스템
- 영구 강화/저장 시스템
- Android export 검증
- GitHub Actions 워크플로우 구축 및 검증
