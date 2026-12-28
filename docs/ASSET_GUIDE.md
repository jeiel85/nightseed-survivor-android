# ASSET_GUIDE

2026-12-27 전면 개편 뒤의 기준이다. 도트 그림 시절의 기록은 [ASSET_INVENTORY.md](ASSET_INVENTORY.md)와 [SPRITE_REGEN_32PX.md](SPRITE_REGEN_32PX.md)에 남아 있다.

## 1. 지금 쓰는 그림

| 범주 | 파일 | 원본 크기 | 화면에 보이는 폭(논리 px) |
|---|---|---|---|
| 캐릭터 5 | `char_*.png` | 높이 220 | 46 (선택 화면은 더 큼) |
| 적 9 | `enemy_*.png` | 200 (기사·미니보스 280, 보스 460) | `16 × body_size ÷ 7 × 1.45` |
| 투사체 5 | `proj_*.png` | 96~228, 오른쪽을 향함 | 무기 스크립트마다 지정 |
| 줍는 것 | `pickup_*.png`, `ui/icon_reward/*` | 144~176 | 26~66 |
| 바닥 5 | `ground_<스테이지>.webp` | 1024², 이어 붙는 무늬 | `stages.json`의 `bg.ground` |
| 장식 2 | `decor_*.png` | 176 | `BackgroundTiler.gd` |
| 무기·패시브 아이콘 10 | `icon_*`, `shop_*` | 176 | 38~108 |
| UI 아이콘 | `ui/icon_*` | 144 | 28~95 |
| 메인 화면 | `title/hero_*.png`, `title/campfire.png` | 높이 441~487, 폭 640 | 300, 폭 330 × 화면 배율 (`TitleCamp.gd`) |
| 스토리 화면 | `ui/story/*` | — | `StoryUI.gd` (2026-05 그림 그대로) |

- 출처: `ui/story/*`와 `ui/panel/banner_stage_clear.png`를 뺀 전부가 Codex(OpenAI) 이미지 생성이다. 프롬프트 원문은 [prompts/survivor_v2/](prompts/survivor_v2/)에 있다.
- 폰트: 본문은 Pretendard, 없는 글자만 Galmuri 11 (`assets/fonts/ui_font.tres`). 메인 화면의 제목·버튼은 송명 (`title_font.tres`). 모두 SIL OFL.
- 소리: `scripts/synthesize_audio.py`로 합성한 `assets/audio/*.ogg` 17개, 외부 음원 없음.

## 2. 크기와 불러오기

- 원본은 카메라 2배 확대에서 보이는 크기 이상, 그 두세 배 이하로 둔다. 모자라면 흐려지고(`tests/verify_sprite_art.gd`가 잡는다), 넘치면 APK와 메모리만 늘어난다. 이어 붙는 바닥과 전체 화면 그림은 예외다.
- 배율은 `SpriteArt.scale_for(texture, 보일 폭)`로 정한다. 숫자 배율을 직접 쓰지 않는다.
- 필터는 프로젝트 기본값(선형 + 밉맵)을 쓴다. 새 그림의 `.import`에 `mipmaps/generate=true`가 있어야 작게 그릴 때 자글거리지 않는다.
- 그림을 바꿀 때 `CollisionShape2D`와 `body_size`는 건드리지 않는다. 맞는 범위는 그림이 아니라 `body_size`가 정한다.

## 3. 코드로 그리는 것

| 무엇 | 어디서 |
|---|---|
| 불꽃·고리·폭발·피해 숫자·화면 흔들림 | `scripts/fx/BattleFx.gd` |
| 그림자·후광 | `BattleFx.glow_sprite()` |
| 카드·버튼·막대 | `UIKit.gd`, `ButtonStyles.gd`, `HUD.gd` |
| 조이스틱, 필살기 버튼 | `VirtualJoystick.gd`, `MoonBurst.gd` |

짧은 효과마다 노드를 만들지 않는다. 막판에 가장 비싼 것이 그것이었다.

## 4. 확인

- `tests/verify_ui_wiring.gd` — 씬의 노드 경로와 그림 로드
- `tests/verify_sprite_art.gd` — 원본이 보이는 크기보다 작지 않은지
- `tests/screenshot_gallery.gd` — 메뉴·전투 5스테이지·상자·레벨업·결과를 `screens/`에 저장. CI의 `screens` 아티팩트로도 받는다.

## 5. 하지 않는 것

- 다른 게임의 그림이나 UI를 베끼지 않는다.
- 출처나 사용 권한이 불분명한 그림을 넣지 않는다.
- 언어가 들어간 그림은 로고 두 장뿐이다. 나머지 글자는 모두 `Label`로 쓴다.
