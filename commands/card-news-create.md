# 카드뉴스 생성 커맨드

> 주제와 콘텐츠 타입을 받아서 캐러셀 카드뉴스를 완성하는 커맨드.

## 사용법

```
/card-news-create [주제] --type [타입]
```

## 인자

- `주제`: 카드뉴스 주제 (자유 텍스트)
- `--type`: 콘텐츠 타입 (아래 중 택 1)
  - `info_list` — 정보 나열형 (앱/도구 총정리, 저장 유도)
  - `prompt_template` — 프롬프트/템플릿형 (프롬프트 N개 소개, 댓글 유도)
  - `story_essay` — 스토리/에세이형 (깊이 있는 서사, 감정 몰입)
  - `news_issue` — 뉴스/이슈형 (최신 뉴스 카드뉴스화)
  - `essay_list_hybrid` — 에세이+리스트 하이브리드형 (번호 리스트 + 에세이 톤)

타입 미지정 시 주제에 맞게 자동 추천합니다.

## 실행 단계

### Step 1: 데이터 로드

아래 파일들을 Read로 읽으세요:
1. `data/content_types.json` — 콘텐츠 타입 정의 + 게시물 분석 결과
2. `data/layout_diagrams.json` — 타입별 ASCII 레이아웃 다이어그램
3. `data/ref_analysis.json` — 레퍼런스 이미지 분석 데이터 (색상/타이포/무드)

### Step 2: 콘텐츠 타입 결정

사용자가 `--type`을 지정했으면 해당 타입 사용.
미지정이면 `content_types.json`의 type별 description과 주제를 비교하여 가장 적합한 타입을 추천하고 사용자에게 확인.

### Step 3: 대본 생성

`content_types.json`에서 해당 타입의 `flow`를 참조하여 대본(JSON)을 생성합니다.

**중요: 레퍼런스의 실제 대본 구조를 따라야 합니다.**

- `info_list`: 커버(후킹 타이틀 + 아이콘 미리보기) → 본문(카테고리별 9개 아이템 그리드)
- `prompt_template`: 커버 → CTA 미리보기(댓글 유도) → 프롬프트 N개(영문박스+한글설명)
- `story_essay`: 커버(인물사진) → 도입 → 서사 본문(에세이체, 볼드 강조) → 브랜드 엔딩
- `news_issue`: 커버(비주얼+헤드라인) → 본문(이모지+번호+제목+설명) → CTA
- `essay_list_hybrid`: 커버 → 번호별 본문(N. 소제목 + 에세이 본문) → 도트바

대본 JSON을 `data/card_content.json`에 저장합니다.

### Step 4: 배경 이미지 생성 (Gemini)

커버 슬라이드와 사진이 필요한 슬라이드만 Gemini API로 배경 이미지를 생성합니다.

**규칙:**
- 모델: `gemini-3.1-flash-image-preview`
- **텍스트 절대 포함하지 않음** (NO TEXT 규칙)
- 하단 35%는 텍스트 오버레이용 여백으로 비워둠
- `ref_analysis.json`에서 해당 채널의 color_palette, mood를 프롬프트에 반영

배경 이미지를 `output/{slug}/bg_*.png`에 저장합니다.

### Step 5: HTML 렌더링 (Playwright)

`layout_diagrams.json`에서 해당 타입의 ASCII 다이어그램을 읽고, 각 슬라이드를 HTML/CSS로 변환합니다.

**규칙:**
- 배경: Step 4에서 생성한 이미지를 base64로 삽입 (배경 필요한 슬라이드만)
- 텍스트: 전부 HTML/CSS로 렌더링 (한글 완벽)
- 폰트: `-apple-system, "Apple SD Gothic Neo"` (시스템 기본)
- 크기: 1080x1350px (4:5 세로형)
- 스타일: `ref_analysis.json`의 color_palette, typography 참조

각 슬라이드를 Playwright로 스크린샷 → `output/{slug}/slide_NN.png`

### Step 6: 결과 확인

생성된 슬라이드를 Read로 열어서 사용자에게 보여줍니다.
문제가 있으면 수정하고 다시 렌더링합니다.

## 핵심 원칙

1. **분석 데이터 반드시 활용**: ref_analysis.json, content_types.json, layout_diagrams.json을 읽고 반영
2. **레퍼런스 구조 준수**: 내 맘대로 "3장+CTA" 구조 만들지 말고 content_types.json의 flow를 따름
3. **이미지 = Gemini (텍스트 없이)**, **텍스트 = HTML/CSS + Playwright**
4. **ASCII 다이어그램이 설계도**: layout_diagrams.json의 요소 배치를 HTML에 충실히 반영
