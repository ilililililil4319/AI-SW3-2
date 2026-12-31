# Docker 컨테이너로 배포

실행 시각: 2026-12-31 13:49:54 UTC (한국 시간은 +9시간)

## Docker 설치

```text
$ sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq -y install docker.io > /dev/null
```
```text
$ sudo docker --version
Docker version 29.1.3, build 29.1.3-0ubuntu3~24.04.2
```

## 80번을 쓰던 Nginx 끄기 (한 문은 한 프로그램만 쓸 수 있음)

```text
$ sudo systemctl disable --now nginx 2>&1 | tail -1
Removed "/etc/systemd/system/multi-user.target.wants/nginx.service".
```

## 이미지 만들고 실행

```text
$ sudo docker build -q -t ai-sw3-2-web:1.0 /home/ubuntu/AI-SW3-2/web
DEPRECATED: The legacy builder is deprecated and will be removed in a future release.
            Install the buildx component to build images with BuildKit:
            https://docs.docker.com/go/buildx/

sha256:af4d22110ba9695b0693742837cdee73983d336311160f23a414b5bb8bcdcc56
```
```text
$ sudo docker run -d --name web --restart unless-stopped -p 80:80 -p 443:443 -v caddy_data:/data ai-sw3-2-web:1.0
667955c81364142d4741516dbea36323e029247bb98c066fac013adf119d31d5
```

## 확인

```text
$ sudo docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
NAMES     IMAGE              STATUS                  PORTS
web       ai-sw3-2-web:1.0   Up Less than a second   0.0.0.0:80->80/tcp, [::]:80->80/tcp, 0.0.0.0:443->443/tcp, [::]:443->443/tcp, 443/udp, 2019/tcp
```
```text
$ curl -sSi http://localhost/health
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Server: Caddy
Date: Thu, 31 Dec 2026 13:50:13 GMT
Content-Length: 2

OK
```

완료! 이 화면을 복사해서 전달하세요. (저장 위치: /home/ubuntu/sw3-2-logs/02_docker.md)
