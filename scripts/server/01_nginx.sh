#!/usr/bin/env bash
# [서버 안] 요구사항 1, 2: 바깥 통신 확인, Nginx 설치와 실행
source "$(dirname "$0")/../lib.sh"
WEB="$(cd "$(dirname "$0")/../../web" && pwd)"
start_log 01_nginx "바깥 통신과 Nginx"
section "서버에서 인터넷으로 나가기"
run "curl -sS -m 10 -o /dev/null -w '%{http_code}\n' https://example.com" || stop "바깥으로 나가지 못합니다. 라우팅 표를 확인하세요."
section "Nginx 설치"
run 'sudo apt-get -o DPkg::Lock::Timeout=300 -qq update' || stop "패키지 목록을 받지 못했습니다."
run 'sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq -y install nginx > /dev/null && nginx -v' || stop "설치 실패"
section "페이지와 설정 놓기"
run "sudo install -m 644 $WEB/index.html /var/www/html/index.html" || stop "페이지 복사 실패"
run "sudo install -m 644 $WEB/nginx.conf /etc/nginx/sites-available/default && sudo nginx -t" || stop "설정 오류"
run 'sudo systemctl enable nginx && sudo systemctl restart nginx' || stop "Nginx 실행 실패"
section "확인"
run 'systemctl is-active nginx'
run 'curl -sSi http://localhost/health' || stop "응답이 없습니다."
[ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost)" = 200 ] || stop "200이 아닙니다."
say "✅ 서버 안에서 200"
finish
