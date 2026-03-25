# 웹앱 데모 디자인 스킬

사용자가 요청하는 주제/서비스에 맞는 **데모용 웹앱**을 아래 디자인 시스템에 따라 구현하라.
사용자의 요청에서 서비스명, 업종, 주요 기능을 파악하여 해당 맥락에 맞게 적용한다.

---

## 기술 스택

- **Next.js 16** (App Router, `"use client"` 컴포넌트)
- **React 19**
- **Tailwind CSS 4** (`@import "tailwindcss"`, `@theme inline` 방식)
- **TypeScript**
- **PostCSS** (`@tailwindcss/postcss`)
- **Geist 폰트** (Google Fonts - `Geist`, `Geist_Mono`)
- 외부 UI 라이브러리 사용 금지 — 순수 Tailwind CSS만 사용

---

## 프로젝트 구조

```
src/
├── app/
│   ├── globals.css          # 테마 변수 + 커스텀 애니메이션
│   ├── layout.tsx           # RootLayout (Sidebar + main 영역)
│   ├── page.tsx             # 대시보드 (메인 페이지)
│   ├── [페이지1]/page.tsx   # 서비스별 핵심 기능 페이지
│   ├── [페이지2]/page.tsx
│   ├── [페이지3]/page.tsx
│   └── [페이지4]/page.tsx
├── components/
│   └── Sidebar.tsx          # 고정 사이드바 네비게이션
└── lib/
    └── mockData.ts          # 목업 데이터 + 타입 정의
```

---

## 디자인 토큰 (globals.css)

서비스의 **브랜드 컬러**에 맞게 `--color-brand`, `--color-brand-dark`, `--color-brand-bg`를 조정한다.

```css
@import "tailwindcss";

@theme inline {
  --color-brand: #FEE500;           /* 서비스 메인 컬러 */
  --color-brand-dark: #F5D800;      /* 메인 컬러 다크 */
  --color-brand-bg: #FFF9DB;        /* 메인 컬러 배경 */
  --color-bg: #F7F8FA;              /* 전체 배경 */
  --color-card: #FFFFFF;            /* 카드 배경 */
  --color-border: #E5E8EB;          /* 테두리 */
  --color-text: #191F28;            /* 메인 텍스트 */
  --color-text-secondary: #8B95A1;  /* 보조 텍스트 */
  --color-success: #10B981;
  --color-warning: #F59E0B;
  --color-danger: #EF4444;
  --font-sans: var(--font-geist-sans);
  --font-mono: var(--font-geist-mono);
}

body {
  background: var(--color-bg);
  color: var(--color-text);
}

/* 커스텀 스크롤바 */
::-webkit-scrollbar { width: 6px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: #d1d5db; border-radius: 3px; }

/* 애니메이션 */
@keyframes slideUp {
  from { transform: translateY(20px); opacity: 0; }
  to { transform: translateY(0); opacity: 1; }
}
.animate-slide-up { animation: slideUp 0.3s ease-out; }

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}
.animate-fade-in { animation: fadeIn 0.2s ease-out; }
```

---

## 레이아웃 (layout.tsx)

```
┌──────────────┬──────────────────────────────────┐
│              │                                  │
│   Sidebar    │         main (p-8)               │
│   (w-60)     │         ml-60                    │
│   fixed      │         min-h-screen             │
│   bg-dark    │                                  │
│              │                                  │
└──────────────┴──────────────────────────────────┘
```

- Sidebar: `fixed left-0 top-0 h-screen w-60 bg-[#1E1E1E] text-white z-50`
- Main: `ml-60 min-h-screen p-8`
- Geist 폰트: `font-sans` 변수 적용, `antialiased`

---

## 사이드바 디자인 패턴

### 구조
1. **로고 영역** (상단, `border-b border-white/10`)
   - 브랜드 색상 정사각형 로고 (`w-9 h-9 rounded-lg bg-[브랜드색]`)
   - 로고 안에 한 글자 이니셜 (bold, 다크 텍스트)
   - 서비스명 `text-[15px] font-bold` + 부제 `text-[11px] text-white/50`

2. **네비게이션** (`flex-1 py-4 px-3`)
   - 섹션 라벨: `text-[10px] uppercase tracking-widest text-white/30`
   - 메뉴 아이템: `px-3 py-2.5 rounded-lg text-[14px]`
   - 활성 상태: `bg-[브랜드색]/15 text-[브랜드색] font-semibold`
   - 비활성: `text-white/60 hover:bg-white/5 hover:text-white/90`
   - 각 메뉴에 이모지 아이콘 사용

3. **사용자 영역** (하단, `border-t border-white/10`)
   - 원형 아바타 (`w-8 h-8 rounded-full bg-gradient-to-br from-[브랜드색] to-[브랜드다크]`)
   - 이름 `text-[13px] font-medium` + 이메일 `text-[11px] text-white/40`

---

## 페이지 공통 패턴

### 헤더
```tsx
<div className="mb-8">
  <h1 className="text-2xl font-bold text-text">페이지 제목</h1>
  <p className="text-text-secondary text-sm mt-1">페이지 설명</p>
</div>
```

헤더 + 액션 버튼이 있는 경우:
```tsx
<div className="flex items-start justify-between mb-8">
  <div>
    <h1 className="text-2xl font-bold text-text">페이지 제목</h1>
    <p className="text-text-secondary text-sm mt-1">설명</p>
  </div>
  <button className="px-6 py-2.5 bg-[브랜드색] hover:bg-[브랜드다크] text-[#1E1E1E] rounded-xl text-[14px] font-bold transition-colors shadow-sm hover:shadow-md">
    액션 버튼
  </button>
</div>
```

### 스탯 카드 (대시보드)
- 그리드: `grid grid-cols-4 gap-5 mb-8`
- 카드: `bg-card rounded-2xl border border-border p-5 hover:shadow-md transition-shadow`
- 이모지 아이콘 + 그라데이션 악센트 바 (`w-10 h-1 rounded-full bg-gradient-to-r`)
- 라벨: `text-[13px] text-text-secondary`
- 값: `text-[28px] font-bold tracking-tight`
- 부가정보: `text-[12px] text-text-secondary`

### 테이블
- 컨테이너: `bg-card rounded-2xl border border-border`
- 헤더 영역: `px-6 py-5 border-b border-border` (제목 + 필터)
- thead: `text-[12px] text-text-secondary uppercase tracking-wider`
- th: `text-left px-6 py-3 font-medium`
- td: `px-6 py-3.5 text-[13px]`
- tr hover: `hover:bg-bg/50 transition-colors`
- 행 구분선: `border-t border-border/50`

### 상태 뱃지
```tsx
<span className="inline-flex items-center gap-1.5 text-[12px] font-medium px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700">
  <span className="w-1.5 h-1.5 rounded-full bg-emerald-500" />
  상태명
</span>
```
- 성공: `bg-emerald-50 text-emerald-700` / dot: `bg-emerald-500`
- 경고: `bg-amber-50 text-amber-700` / dot: `bg-amber-500`
- 에러: `bg-red-50 text-red-700` / dot: `bg-red-500`
- 정보: `bg-blue-50 text-blue-700` / dot: `bg-blue-500`

### 업종/카테고리 태그
```tsx
<span className="text-[11px] bg-bg px-2 py-0.5 rounded-full text-text-secondary">카테고리</span>
```

### 필터 드롭다운
```tsx
<select className="text-[13px] border border-border rounded-lg px-3 py-2 bg-bg text-text outline-none focus:ring-2 focus:ring-brand/30 cursor-pointer">
```

---

## 인터랙티브 기능 패턴

### 실시간 진행 애니메이션 (메인 인터랙티브 페이지)
- 발송/처리 시작 버튼: 큰 CTA, `rounded-2xl`, 그림자, `hover:scale-[1.02] active:scale-[0.98]`
- 빨간 점 펄스 인디케이터: `animate-ping` + 정적 점 겹침
- 프로그레스 바: `h-3 bg-border rounded-full` + 내부 바 `bg-gradient-to-r`
- 진행 중 shimmer 효과
- 항목별 순차 처리 (setTimeout 체이닝, 180~430ms 간격)
- 상태별 아바타 색상 변환 (대기→처리중→완료/실패)
- 스피너: SVG `animate-spin`
- 완료 체크: 원형 배경 + ✓
- 자동 스크롤: `scrollIntoView({ behavior: "smooth", block: "nearest" })`

### 축하 오버레이 (완료 시)
- 전체화면 오버레이: `fixed inset-0 z-50 pointer-events-none`
- 컨페티 파티클 40개 (랜덤 색상, `confetti` 키프레임)
- 결과 카드: `bg-white rounded-3xl shadow-2xl p-10 animate-slide-up`
- 통계 그리드 (성공/실패/소요시간)

### 스테퍼 (단계별 진행 UI)
```tsx
<div className="flex items-center gap-0 mb-8">
  {steps.map((s, i) => (
    <div className="flex items-center">
      <div className={`w-8 h-8 rounded-full flex items-center justify-center text-[13px] font-bold ${
        step >= s.n ? "bg-[브랜드색] text-[#1E1E1E]" : "bg-border text-text-secondary"
      }`}>
        {step > s.n ? "✓" : s.n}
      </div>
      <span className="text-[13px] font-medium">{s.label}</span>
      {/* 연결선 */}
      {i < steps.length - 1 && <div className={`w-16 h-[2px] mx-4 ${step > s.n ? "bg-[브랜드색]" : "bg-border"}`} />}
    </div>
  ))}
</div>
```

### 선택 카드 (업종/카테고리 선택)
```tsx
<button className={`p-6 rounded-xl border-2 text-left transition-all hover:shadow-md ${
  selected ? "border-[브랜드색] bg-[브랜드색]/5" : "border-border hover:border-[브랜드색]/50"
}`}>
  <span className="text-3xl">{이모지}</span>
  <h3 className="text-[15px] font-semibold mt-3">{이름}</h3>
  <p className="text-[12px] text-text-secondary mt-1">{설명}</p>
</button>
```

### 타임라인 (시나리오/워크플로우)
- 수평 타임라인 라인: `absolute top-6 left-0 right-0 h-[3px] bg-border`
- 노드 원형: `w-12 h-12 rounded-full bg-gradient-to-br` (각 노드별 다른 그라데이션 색상)
- 노드 카드: `border-2 border-border hover:border-[브랜드색] hover:shadow-md`
- 호버 시 "클릭하여 편집 →" 텍스트 (opacity 0→1 전환)

### 모달
```tsx
<div className="fixed inset-0 bg-black/40 flex items-center justify-center z-50 animate-fade-in">
  <div className="bg-card rounded-2xl shadow-2xl w-[560px] overflow-hidden">
    {/* Header */}
    <div className="px-6 py-4 border-b border-border flex items-center justify-between">
      <h3 className="text-[16px] font-semibold">제목</h3>
      <button className="w-8 h-8 rounded-lg hover:bg-bg flex items-center justify-center text-text-secondary">✕</button>
    </div>
    {/* Body */}
    <div className="p-6">...</div>
    {/* Footer */}
    <div className="px-6 py-4 border-t border-border flex justify-end gap-3">
      <button className="px-5 py-2.5 rounded-xl text-[13px] text-text-secondary hover:bg-bg border border-border">취소</button>
      <button className="px-5 py-2.5 rounded-xl text-[13px] font-bold bg-[브랜드색] hover:bg-[브랜드다크] text-[#1E1E1E]">확인</button>
    </div>
  </div>
</div>
```

### 토스트 알림
```tsx
<div className="fixed bottom-8 left-1/2 -translate-x-1/2 animate-slide-up z-50">
  <div className="bg-[#1E1E1E] text-white px-6 py-3.5 rounded-xl shadow-2xl flex items-center gap-3">
    <span className="w-6 h-6 rounded-full bg-[브랜드색] flex items-center justify-center text-[#1E1E1E] text-sm">✓</span>
    <span className="text-[14px] font-medium">성공 메시지</span>
  </div>
</div>
```
- `showToast` 상태 + `setTimeout(() => setShowToast(false), 3000)`

### 폼 인풋
```tsx
<input className="w-full border border-border rounded-xl px-4 py-2.5 text-[13px] outline-none focus:ring-2 focus:ring-[브랜드색]/30 focus:border-[브랜드색]" />
<textarea className="w-full border border-border rounded-xl px-4 py-3 text-[13px] leading-relaxed resize-none outline-none focus:ring-2 focus:ring-[브랜드색]/30 focus:border-[브랜드색]" />
```

### 프리뷰 (모바일 미리보기 등)
- 기기 프레임: `rounded-[2rem] p-3 shadow-lg`
- 상단 바 + 콘텐츠 영역 + 하단 입력 바
- 서비스에 맞는 프리뷰 형태 사용

---

## 필수 페이지 구성 (5개)

서비스에 맞게 **명칭과 기능을 변경**하되 구조는 유지한다:

| 번호 | 역할 | 예시 (카카오 CRM) | 핵심 컴포넌트 |
|------|------|-------------------|---------------|
| 1 | **대시보드** | 발송 현황 | 스탯 카드 4개 + 테이블 |
| 2 | **실시간 처리** | 실시간 발송 센터 | 순차 처리 애니메이션 + 프로그레스 + 축하 오버레이 |
| 3 | **설정/등록** | 템플릿 승인 | 스테퍼 + 선택 카드 + 프리뷰 |
| 4 | **워크플로우** | 시나리오 빌더 | 타임라인 + 편집 모달 + 프리셋 |
| 5 | **데이터 관리** | 고객 관리 | 테이블 + 확장 행 + 추가 모달 |

---

## 목업 데이터 (mockData.ts)

- 모든 데이터는 `mockData.ts`에 집중
- `export const` + `export interface/type` 으로 타입 안전하게
- 데이터는 한국어로, 현실적인 내용으로 8~24개 항목
- 날짜는 현재 날짜 기준으로 최근 며칠간으로 설정
- 카테고리/업종은 3개 기본 + "전체" 필터 포함

---

## 핵심 디자인 원칙

1. **폰트 크기 체계**: `text-[11px]` ~ `text-[28px]` 사이 세밀한 크기 조절 (Tailwind arbitrary values 사용)
2. **라운딩**: 카드/버튼 `rounded-2xl`, 뱃지/태그 `rounded-full`, 인풋 `rounded-xl`
3. **색상**: 브랜드색은 CTA 버튼/활성 상태에만, 나머지는 뉴트럴 톤
4. **그라데이션**: 악센트 요소에만 `bg-gradient-to-r` 또는 `bg-gradient-to-br`
5. **호버/트랜지션**: 모든 인터랙티브 요소에 `transition-all` 또는 `transition-colors`
6. **간격**: 섹션 간 `mb-6`~`mb-8`, 카드 내부 `p-5`~`p-8`
7. **이모지 아이콘**: 모든 아이콘은 이모지로 대체 (아이콘 라이브러리 사용 금지)
8. **다크 사이드바 + 라이트 메인**: 고대비 레이아웃

---

## package.json 기본 설정

```json
{
  "dependencies": {
    "next": "16.1.6",
    "react": "19.2.3",
    "react-dom": "19.2.3"
  },
  "devDependencies": {
    "@tailwindcss/postcss": "^4",
    "@types/node": "^20",
    "@types/react": "^19",
    "@types/react-dom": "^19",
    "tailwindcss": "^4",
    "typescript": "^5"
  }
}
```

## postcss.config.mjs

```js
const config = { plugins: { "@tailwindcss/postcss": {} } };
export default config;
```

---

## 구현 시 주의사항

- `"use client"` 는 상태/이벤트 사용하는 페이지 컴포넌트 상단에 필수
- `layout.tsx`는 서버 컴포넌트로 유지 (metadata export)
- `usePathname()`으로 사이드바 활성 메뉴 판별
- 개발 서버 포트: `next dev -p 3010` (기존 프로젝트와 충돌 방지)
- 모든 텍스트는 **한국어**로 작성
- 데모 목적이므로 실제 API 연동 없이 목업 데이터만 사용
