#!/bin/sh
# 《금단의 반상: 오목의 숲》 → GitHub Pages 배포
# 사용 전제: Nerser12/forbidden-board 저장소가 존재하고, Pickle GitHub 앱이 그 저장소에 접근 가능해야 함.
set -e
REPO="Nerser12/forbidden-board"
cd "$(dirname "$0")"

# 1) 원격 연결 및 푸시
if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "https://github.com/$REPO.git"
else
  git remote add origin "https://github.com/$REPO.git"
fi
git push -u origin main

# 2) GitHub Pages 활성화 (main 브랜치 / 루트)
if ! gh api "repos/$REPO/pages" >/dev/null 2>&1; then
  gh api -X POST "repos/$REPO/pages" \
    -f 'source[branch]=main' -f 'source[path]=/' -f build_type=legacy || \
  gh api -X POST "repos/$REPO/pages" -F build_type=legacy -f 'source[branch]=main' -f 'source[path]=/'
fi

# 3) 빌드 상태 확인 (최대 60초)
i=0
while [ "$i" -lt 12 ]; do
  gh api "repos/$REPO/pages" --jq '.status, .html_url' 2>/dev/null || true
  code=$(curl -s -o /dev/null -m 10 -w '%{http_code}' "https://nerser12.github.io/forbidden-board/")
  echo "live: HTTP $code"
  [ "$code" = "200" ] && exit 0
  i=$((i+1)); sleep 5
done
exit 1
