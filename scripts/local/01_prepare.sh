#!/usr/bin/env bash
# [내 노트북 WSL] SSH 키를 만들고, CloudShell에 붙여 넣을 명령을 보여 준다. 비밀 키는 노트북 밖으로 나가지 않는다.
source "$(dirname "$0")/../lib.sh"
KEY="$HOME/.ssh/$PROJECT"
mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
[ -f "$KEY" ] || ssh-keygen -q -t ed25519 -N "" -C "$PROJECT" -f "$KEY" || stop "키를 만들지 못했습니다."
chmod 400 "$KEY"
ip="$(curl -fsS4 -m 10 https://checkip.amazonaws.com)" || stop "내 공인 IP를 확인하지 못했습니다."
echo "키 권한: $(stat -c '%a %n' "$KEY")"
echo; echo "아래 한 줄을 CloudShell에 붙여 넣으세요. (공개 키라서 붙여 넣어도 안전합니다)"; echo
echo "bash scripts/cloudshell/02_server.sh $ip '$(cut -d' ' -f1,2 "$KEY.pub")'"
