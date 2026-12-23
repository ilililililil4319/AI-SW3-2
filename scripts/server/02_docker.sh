#!/usr/bin/env bash
# [서버 안] 보너스 1, 2: 같은 페이지를 Docker 컨테이너로.  도메인을 적으면 HTTPS까지 켠다.
#   bash scripts/server/02_docker.sh                      → HTTP만
#   bash scripts/server/02_docker.sh 내이름.duckdns.org   → HTTPS
source "$(dirname "$0")/../lib.sh"
WEB="$(cd "$(dirname "$0")/../../web" && pwd)"; DOMAIN="${1:-}"
[[ -z "$DOMAIN" || "$DOMAIN" =~ ^[a-z0-9-]+(\.[a-z0-9-]+)+$ ]] || stop "도메인은 소문자로, https:// 없이 적으세요."
start_log "02_docker${DOMAIN:+_https}" "Docker 컨테이너로 배포"
if [ -n "$DOMAIN" ]; then
  section "도메인이 이 서버를 가리키는지"
  T="$(curl -fsS -m 5 -X PUT http://169.254.169.254/latest/api/token -H 'X-aws-ec2-metadata-token-ttl-seconds: 60')"
  me="$(curl -fsS -m 5 -H "X-aws-ec2-metadata-token: $T" http://169.254.169.254/latest/meta-data/public-ipv4)"
  run "getent ahostsv4 $DOMAIN | awk '{print \$1}' | sort -u"
  # 틀린 채로 인증서를 계속 신청하면 Let's Encrypt 횟수 제한에 걸리므로 먼저 멈춘다.
  [ "$(getent ahostsv4 "$DOMAIN" | awk '{print $1}' | sort -u)" = "$me" ] || stop "$DOMAIN 이 이 서버($me)를 가리키지 않습니다. DuckDNS에서 IP를 고치세요."
  say "✅ $DOMAIN → $me"
fi
section "Docker 설치"
command -v docker > /dev/null || run 'sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq -y install docker.io > /dev/null' || stop "설치 실패"
run 'sudo docker --version'
section "80번을 쓰던 Nginx 끄기 (한 문은 한 프로그램만 쓸 수 있음)"
run 'sudo systemctl disable --now nginx 2>&1 | tail -1'
section "이미지 만들고 실행"
run "sudo docker build -q -t ai-sw3-2-web:1.0 $WEB" || stop "이미지 만들기 실패"
sudo docker rm -f web > /dev/null 2>&1
run "sudo docker run -d --name web --restart unless-stopped -p 80:80 -p 443:443 -v caddy_data:/data ${DOMAIN:+-e DOMAIN=$DOMAIN }ai-sw3-2-web:1.0" || stop "실행 실패"
section "확인"
for _ in $(seq 20); do curl -fs -o /dev/null http://localhost/health && break; sleep 1; done
run "sudo docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'"
run 'curl -sSi http://localhost/health' || stop "컨테이너가 응답하지 않습니다. sudo docker logs web 을 확인하세요."
if [ -n "$DOMAIN" ]; then
  say ""; say "인증서를 기다립니다. (최대 2분)"
  for _ in $(seq 24); do curl -fs -m 5 -o /dev/null "https://$DOMAIN/health" && break; sleep 5; done
  run "curl -sSi https://$DOMAIN/health" || { run "sudo docker logs web 2>&1 | grep -i error | tail -5"; stop "아직 HTTPS가 되지 않습니다."; }
  say "✅ HTTPS 200"
fi
finish
