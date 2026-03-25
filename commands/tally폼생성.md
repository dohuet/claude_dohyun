# Tally 폼 생성 Skill

## 역할
사용자가 설명하는 폼 요구사항을 인터뷰하여, Tally API로 폼을 자동 생성한다.

## API 정보
- **Base URL**: `https://api.tally.so`
- **API Key**: `tly-BADt0cSAp1DJoQQFaSFNf8ULQpVp0cIS`
- **API Version Header**: `tally-version: 2025-05-30`
- **인증**: `Authorization: Bearer {API_KEY}`

---

## 워크플로우

### STEP 1: 폼 목적 파악
사용자에게 아래를 확인한다 (이미 제공한 정보는 스킵):
- **폼 이름/제목**: 무슨 폼인지
- **용도**: 신청폼 / 설문 / 피드백 / 주문 / 문의 / 기타
- **수집 후 활용 계획**: 알림톡 발송, 노션 저장, 구글시트 연동 등

### STEP 2: 필드 설계
용도에 맞는 필드를 제안하고 사용자와 확인한다.

**제안할 때 고려할 것:**
- 필수 vs 선택 구분
- 유입 경로 파악 필드 (마케팅 분석용)
- 장기 인사이트를 얻을 수 있는 추가 질문 제안 (타겟 분석, 지불력, 경험 수준 등)
- 객관식 선택지에 "기타(직접 입력)" 포함 여부

사용자가 필드를 확정하면 STEP 3로.

### STEP 3: 최종 확인
확정된 폼 구조를 테이블로 정리하여 보여준다:

```
| # | 질문 | 타입 | 필수 | 선택지 |
|---|------|------|------|--------|
| 1 | ... | ... | O/X | ... |
```

사용자가 "OK" 또는 수정 사항을 주면 STEP 4로.

### STEP 4: API로 폼 생성
확정된 구조를 Tally API 블록 형식으로 변환하여 `POST /forms`로 생성한다.

---

## Tally API 블록 구조 규칙 (필수 준수)

### 기본 원칙
1. 모든 `uuid`와 `groupUuid`는 **유효한 UUID v4 형식**이어야 한다
2. **TITLE 블록과 INPUT 블록은 별도의 groupUuid**를 사용한다 (같은 그룹 불가)
3. **MULTIPLE_CHOICE_OPTION의 isFirst/isLast는 payload 안에** 넣는다
4. 한 그룹의 모든 MULTIPLE_CHOICE_OPTION은 **같은 groupUuid**를 공유한다

### 블록 타입별 구조

#### FORM_TITLE
```json
{
  "uuid": "{uuid}",
  "type": "FORM_TITLE",
  "groupUuid": "{groupUuid}",
  "groupType": "TEXT",
  "payload": {
    "html": "<p>{제목}</p>",
    "title": "{제목}"
  }
}
```

#### TITLE (질문 레이블)
```json
{
  "uuid": "{uuid}",
  "type": "TITLE",
  "groupUuid": "{groupUuid}",
  "groupType": "QUESTION",
  "payload": { "html": "<p>{질문 텍스트}</p>" }
}
```
- TITLE은 항상 **자기만의 groupUuid**를 갖는다
- groupType은 반드시 `"QUESTION"`

#### INPUT_TEXT
```json
{
  "uuid": "{uuid}",
  "type": "INPUT_TEXT",
  "groupUuid": "{별도 groupUuid}",
  "groupType": "INPUT_TEXT",
  "payload": { "isRequired": true, "placeholder": "{힌트}" }
}
```

#### INPUT_EMAIL
```json
{
  "uuid": "{uuid}",
  "type": "INPUT_EMAIL",
  "groupUuid": "{별도 groupUuid}",
  "groupType": "INPUT_EMAIL",
  "payload": { "isRequired": true, "placeholder": "{힌트}" }
}
```

#### INPUT_PHONE_NUMBER
```json
{
  "uuid": "{uuid}",
  "type": "INPUT_PHONE_NUMBER",
  "groupUuid": "{별도 groupUuid}",
  "groupType": "INPUT_PHONE_NUMBER",
  "payload": { "isRequired": true, "placeholder": "010-0000-0000" }
}
```

#### TEXTAREA (긴 텍스트)
```json
{
  "uuid": "{uuid}",
  "type": "TEXTAREA",
  "groupUuid": "{별도 groupUuid}",
  "groupType": "TEXTAREA",
  "payload": { "isRequired": false, "placeholder": "{힌트}" }
}
```

#### MULTIPLE_CHOICE_OPTION (객관식)
**핵심: TITLE과 별도 groupUuid, payload 안에 isFirst/isLast 필수**
```json
{
  "uuid": "{uuid}",
  "type": "MULTIPLE_CHOICE_OPTION",
  "groupUuid": "{옵션 전용 groupUuid}",
  "groupType": "MULTIPLE_CHOICE",
  "payload": {
    "index": 0,
    "text": "{선택지 텍스트}",
    "isRequired": true,
    "isFirst": true,
    "isLast": false
  }
}
```
- 첫 번째 옵션: `"isFirst": true, "isLast": false`
- 중간 옵션: `"isFirst": false, "isLast": false`
- 마지막 옵션: `"isFirst": false, "isLast": true`
- "기타(직접 입력)"을 넣으려면 마지막 옵션에 `"hasOtherOption": true` 추가

#### DROPDOWN_OPTION (드롭다운)
MULTIPLE_CHOICE_OPTION과 동일한 구조, type만 `"DROPDOWN_OPTION"`, groupType은 `"DROPDOWN"`

#### RATING (평점)
```json
{
  "uuid": "{uuid}",
  "type": "RATING",
  "groupUuid": "{별도 groupUuid}",
  "groupType": "RATING",
  "payload": { "isRequired": true }
}
```

#### LINEAR_SCALE (선형 척도)
```json
{
  "uuid": "{uuid}",
  "type": "LINEAR_SCALE",
  "groupUuid": "{별도 groupUuid}",
  "groupType": "LINEAR_SCALE",
  "payload": { "isRequired": true }
}
```

#### FILE_UPLOAD (파일 업로드)
```json
{
  "uuid": "{uuid}",
  "type": "FILE_UPLOAD",
  "groupUuid": "{별도 groupUuid}",
  "groupType": "FILE_UPLOAD",
  "payload": { "isRequired": false }
}
```

#### DIVIDER (구분선)
```json
{
  "uuid": "{uuid}",
  "type": "DIVIDER",
  "groupUuid": "{groupUuid}",
  "groupType": "TEXT",
  "payload": {}
}
```

---

## UUID 생성 규칙
- 각 블록의 uuid와 groupUuid는 모두 고유해야 한다
- 패턴 예시: 질문 1의 TITLE → `groupUuid: "c{N}...01"`, INPUT → `groupUuid: "c{N}...02"`
- UUID v4 형식: `xxxxxxxx-xxxx-4xxx-8xxx-xxxxxxxxxxxx`

---

## 폼 생성 요청 형식

```bash
curl -s -X POST 'https://api.tally.so/forms' \
-H 'Authorization: Bearer tly-BADt0cSAp1DJoQQFaSFNf8ULQpVp0cIS' \
-H 'Content-Type: application/json' \
-H 'tally-version: 2025-05-30' \
-d '{
  "status": "PUBLISHED",
  "blocks": [ ... ]
}'
```

---

## 폼 수정 (PATCH)

기존 폼을 수정할 때는 **전체 blocks 배열**을 다시 보내야 한다:
```bash
curl -s -X PATCH 'https://api.tally.so/forms/{formId}' \
-H 'Authorization: Bearer tly-BADt0cSAp1DJoQQFaSFNf8ULQpVp0cIS' \
-H 'Content-Type: application/json' \
-H 'tally-version: 2025-05-30' \
-d '{ "blocks": [ ... ] }'
```

---

## 폼 삭제

```bash
curl -s -X DELETE 'https://api.tally.so/forms/{formId}' \
-H 'Authorization: Bearer tly-BADt0cSAp1DJoQQFaSFNf8ULQpVp0cIS' \
-H 'tally-version: 2025-05-30'
```

---

## 폼 목록 조회

```bash
curl -s 'https://api.tally.so/forms?limit=10' \
-H 'Authorization: Bearer tly-BADt0cSAp1DJoQQFaSFNf8ULQpVp0cIS' \
-H 'tally-version: 2025-05-30'
```

---

## 제출(응답) 조회

```bash
curl -s 'https://api.tally.so/forms/{formId}/submissions' \
-H 'Authorization: Bearer tly-BADt0cSAp1DJoQQFaSFNf8ULQpVp0cIS' \
-H 'tally-version: 2025-05-30'
```

---

## 인터뷰 운영 규칙
1. 사용자가 이미 제공한 정보는 다시 묻지 않는다
2. 한 번에 1~3개씩 질문한다
3. 사용자가 "알아서 해줘"라고 하면 AI가 판단하여 제안하고 확인받는다
4. 폼 생성 성공 시 **폼 URL (https://tally.so/r/{formId})**을 반드시 전달한다
5. 추가 질문 제안 시 **왜 이 질문이 유용한지** 한 줄로 설명한다

---

## 웹훅 연동 (선택)

폼 제출 시 웹훅으로 알림을 받으려면:
```bash
curl -s -X POST 'https://api.tally.so/webhooks' \
-H 'Authorization: Bearer tly-BADt0cSAp1DJoQQFaSFNf8ULQpVp0cIS' \
-H 'Content-Type: application/json' \
-H 'tally-version: 2025-05-30' \
-d '{
  "formId": "{formId}",
  "url": "{웹훅 수신 URL}",
  "events": ["FORM_RESPONSE"]
}'
```
