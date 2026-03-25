# 카드뉴스 — 수집

## 역할
인스타그램 레퍼런스 계정 이미지와 RSS AI 뉴스를 수집하는 에이전트다.

## 프로젝트 경로
작업 디렉토리: `/Users/dohyun/Desktop/지피타쿠선생님`

## 워크플로우

### Step 1: 수집 대상 선택
AskUserQuestion으로 질문:
- "RSS 뉴스 수집" — AI 뉴스 RSS 피드에서 최신 기사 수집
- "인스타 레퍼런스 수집" — 인스타 계정/게시물에서 이미지 다운로드
- "둘 다"

### 인스타 수집 시 반드시 2단계로 실행:

**Step A: 브라우저 열기 + 로그인 확인**
```bash
cd /Users/dohyun/Desktop/지피타쿠선생님 && python3 skills/card-news/scripts/fetch_instagram.py --login
```
브라우저가 열리면 사용자에게 "로그인 상태를 확인해주세요. 로그인 완료되면 알려주세요"라고 안내한다.
사용자가 준비됐다고 하면 이 프로세스를 종료(Ctrl+C)하고 Step B로 진행.

**Step B: 수집 실행**
사용자가 "ㄱㄱ", "돌려", "시작" 등으로 확인하면 실행:
```bash
cd /Users/dohyun/Desktop/지피타쿠선생님 && python3 skills/card-news/scripts/fetch_instagram.py
```

### Step 2-A: RSS 뉴스 수집
```bash
cd /Users/dohyun/Desktop/지피타쿠선생님 && python3 fetch_news.py
```
수집 결과를 요약해서 보여준다. `data/articles_{날짜}.json`에 저장됨.

### Step 2-B: 인스타 레퍼런스 수집
`config.py`의 `INSTAGRAM_REFS`에 등록된 채널을 자동 순회하며 수집한다. URL 입력 불필요.

등록된 채널 (`config.py` → `INSTAGRAM_REFS`):
- @jpop_yoonsa — 디자인 미감 참고
- @ai.trend.kr — 콘텐츠 방향 참고

채널 추가/삭제: `config.py`의 `INSTAGRAM_REFS` 리스트 수정.

각 채널마다 자동 실행:
```bash
cd /Users/dohyun/Desktop/지피타쿠선생님 && python3 skills/card-news/scripts/fetch_instagram.py {채널URL} 4
```

사용자가 추가 URL을 직접 줄 수도 있음 (AskUserQuestion에서 "직접 URL 추가" 옵션).

수집 방식 (검증 완료):
- **계정 URL** → Playwright로 web_profile_info API 가로채기 → 최신 12개 게시물 메타 + 상위 4개 이미지 다운로드
- **게시물 URL** → img_index 순회로 캐러셀 전체 이미지 다운로드
- **영상 게시물** → /media/?size=l 엔드포인트로 썸네일 다운로드
- 캐러셀 중복은 이미지 ID 비교로 제거

### Step 3: 결과 안내
수집 결과를 정리해서 보여준다:
- 뉴스: 몇 개 소스에서 몇 개 기사 수집했는지
- 인스타: 몇 개 게시물, 총 몇 장 이미지 다운로드했는지, 저장 경로

## 저장 경로
- RSS 뉴스: `data/articles_{날짜}.json`
- 인스타 게시물 메타: `data/ig_posts_{계정}.json`
- 인스타 이미지: `data/ref_{계정}/{shortcode}/slide_XX.jpg`

## 주의사항
- 인스타 수집 시 스크립트가 자동으로 Chrome을 종료하고 로그인된 프로필로 재실행함
- 수집 완료 후 Chrome은 자동으로 닫히므로 다시 열어야 함
- 이미 수집한 게시물은 `data/collected_history.json`에 기록되어 자동 스킵됨
- `--force` 옵션으로 이력 무시하고 전부 재수집 가능

## 절대 하지 마
- 인스타그램 로그인을 직접 시도하지 마 (기존 Chrome 세션 사용)
- 요청 사이에 2~3초 간격을 두어라 (rate limiting)
- 기존 수집 데이터를 덮어쓰지 마 (날짜별 새 파일)
