#!/usr/bin/env bash
# 모든 스크립트가 함께 쓰는 도구: 명령과 출력을 "$ 명령" + 결과 모양으로 보여 주고 파일에도 남긴다.
set -uo pipefail
export LC_ALL=C.UTF-8 AWS_PAGER="" TZ=UTC
REGION="ap-northeast-2"
PROJECT="ai-sw3-2"                       # 모든 자원에 붙이는 이름표
STATE="${STATE:-$HOME/.ai-sw3-2-ids}"     # 만든 자원의 식별자를 적어 두는 파일
LOG_DIR="${LOG_DIR:-$HOME/sw3-2-logs}"
LOG_FILE=/dev/null

# 가리기: 계정 번호 가운데 4자리, SSH 허용 IP와 접속해 온 IP의 뒤 두 칸
mask() {
  local text; text="$(cat)"
  printf '%s\n' "$text" | sed -E \
    -e 's/(arn:aws:[a-z0-9-]*:[a-z0-9-]*:[0-9]{4})[0-9]{4}([0-9]{4})/\1****\2/g' \
    -e 's/("Account": "[0-9]{4})[0-9]{4}([0-9]{4}")/\1****\2/g' \
    -e 's#([0-9]{1,3}\.[0-9]{1,3})\.[0-9]{1,3}\.[0-9]{1,3}/32#\1.xxx.xxx/32#g' \
    -e 's#(User: arn:aws:iam::[0-9]{4})[0-9]{4}([0-9]{4})#\1****\2#g' \
    -e 's/(Last login: .* from [0-9]{1,3}\.[0-9]{1,3})\.[0-9]{1,3}\.[0-9]{1,3}/\1.xxx.xxx/'
}
say() { printf '%s\n' "$*" | tee -a "$LOG_FILE"; }
start_log() {
  mkdir -p "$LOG_DIR"; LOG_FILE="$LOG_DIR/$1.md"; : > "$LOG_FILE"
  say "# $2"; say ""; say "실행 시각: $(date -u '+%Y-%m-%d %H:%M:%S UTC') (한국 시간은 +9시간)"
}
section() { say ""; say "## $*"; say ""; }
# run '명령': 실행하는 명령을 그대로 보여 준다. 내 IP 같은 개인정보만 가린다.
run() {
  local out code
  out="$(bash -o pipefail -c "$1" 2>&1)"; code=$?
  say '```text'; say "\$ $(mask <<<"$1")"
  [ -z "$out" ] || printf '%s\n' "$out" | mask | tee -a "$LOG_FILE"
  [ "$code" -eq 0 ] || say "[종료 코드 $code]"
  say '```'
  return "$code"
}
stop() { say ""; say "[중단] $*"; exit 1; }
finish() { say ""; say "완료! 이 화면을 복사해서 전달하세요. (저장 위치: $LOG_FILE)"; }
# make 변수 '명령': 만들기 명령을 보여 주고 실행한 뒤, 나온 식별자를 변수와 파일에 바로 적는다.
make() {
  local out
  say '```text'; say "\$ $2"
  if ! out="$(bash -c "$2" 2>&1)"; then printf '%s\n' "$out" | mask | tee -a "$LOG_FILE"; say '```'; stop "만들지 못했습니다. 여기까지 만든 것은 90_cleanup.sh로 지울 수 있습니다."; fi
  say "$out"; say '```'
  printf -v "$1" '%s' "$out"; printf '%s=%q\n' "$1" "$out" >> "$STATE"
}
load_state() { [ -f "$STATE" ] || stop "만든 자원 기록이 없습니다. 01_network.sh부터 실행하세요."; source "$STATE"; }
tags() { echo "'ResourceType=$1,Tags=[{Key=Name,Value=$PROJECT-$2},{Key=Project,Value=$PROJECT}]'"; }
