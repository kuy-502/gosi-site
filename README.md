# 검정고시 기출 출제

과목·유형별로 기출문제를 풀고(정답·해설), 무작위 문제집(PDF)을 만들고, 랭킹을 보는 정적 웹사이트입니다.
문제 데이터는 이 저장소의 `data/*.json`, `images/` 폴더에 들어 있고, **로그인과 랭킹만 Supabase**를 씁니다.

## 1. Supabase 설정 (한 번만)
1. https://supabase.com 에서 새 프로젝트 생성
2. **SQL Editor**에 `supabase.sql` 내용을 붙여넣고 Run
3. **Authentication → Providers → Email**: `Confirm email`을 끄면 가입 즉시 로그인됩니다 (켜 두면 메일 인증 필요)
4. **Project Settings → API**에서 `Project URL`과 `anon public` 키를 복사
5. `config.js`에 붙여넣기 (`ADMIN_EMAIL`에는 관리자로 쓸 가입 이메일)

> anon 키는 공개되어도 안전합니다. 랭킹 쓰기는 `add_score` 함수로만 가능하고 로그인한 사용자 본인 것만 올라갑니다.

## 2. GitHub Pages 배포
저장소에 올린 뒤 **Settings → Pages → Branch: main / (root)** 를 선택하면 `https://<아이디>.github.io/<저장소>/` 로 열립니다.

## 3. 문제 추가
관리자 이메일로 로그인 → 과목 선택 화면의 **문제 추가** → 문제지·정답표 PDF 선택 → 유형/정답 확인 → **ZIP 내려받기**.
압축을 풀어 저장소의 `data/`, `images/`에 덮어쓰고 커밋하면 반영됩니다. (관리자 메뉴는 화면 표시용이며, 실제 변경은 저장소 쓰기 권한이 있어야 가능합니다.)

## 구조
- `index.html` 앱 전체 · `config.js` 설정 · `supabase.sql` DB 설정
- `data/{math,society,korean,english,science,history,ethics,pe}.json` 문제·정답·유형·해설
- `images/<과목>/…jpg` 문제 이미지

## 로컬 확인
`python3 -m http.server` 후 http://localhost:8000 (파일을 직접 열면 데이터 로딩이 막힙니다)
