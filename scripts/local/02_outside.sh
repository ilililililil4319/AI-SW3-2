#!/usr/bin/env bash
# [내 노트북 WSL] 요구사항 5: 서버 밖에서 접속 확인.  사용법: bash scripts/local/02_outside.sh <공인 IP 또는 도메인>
source "$(dirname "$0")/../lib.sh"
HOST="${1:-}"; [[ "$HOST" =~ ^[A-Za-z0-9.-]+$ ]] || stop "공인 IP나 도메인을 뒤에 적으세요."
start_log "02_outside_$(date +%H%M%S)" "외부 접속 확인 ($HOST)"
if [[ "$HOST" =~ ^[0-9.]+$ ]]; then S=http; else S=https; fi
section "GET $S://$HOST/health"
run "curl -sS -m 10 -i $S://$HOST/health" || stop "응답이 없습니다. 시간 초과(28)면 보안 그룹이나 경로, 연결 거부(7)면 웹 서버를 의심하세요."
[ "$(curl -s -m 10 -o /dev/null -w '%{http_code}' "$S://$HOST/health")" = 200 ] || stop "200이 아닙니다."
if [ "$S" = https ]; then
  section "인증서"
  run "curl -sSv -m 10 -o /dev/null https://$HOST/ 2>&1 | grep -E 'subject:|issuer:|expire date:|SSL certificate verify'"
fi
say "✅ 외부에서 200"
finish
