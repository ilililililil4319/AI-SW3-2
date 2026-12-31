# 바깥 통신과 Nginx

실행 시각: 2026-12-31 13:26:40 UTC (한국 시간은 +9시간)

## 서버에서 인터넷으로 나가기

```text
$ curl -sS -m 10 -o /dev/null -w '%{http_code}\n' https://example.com
200
```

## Nginx 설치

```text
$ sudo apt-get -o DPkg::Lock::Timeout=300 -qq update
```
```text
$ sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq -y install nginx > /dev/null && nginx -v
nginx version: nginx/1.24.0 (Ubuntu)
```

## 페이지와 설정 놓기

```text
$ sudo install -m 644 /home/ubuntu/AI-SW3-2/web/index.html /var/www/html/index.html
```
```text
$ sudo install -m 644 /home/ubuntu/AI-SW3-2/web/nginx.conf /etc/nginx/sites-available/default && sudo nginx -t
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```
```text
$ sudo systemctl enable nginx && sudo systemctl restart nginx
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
```

## 확인

```text
$ systemctl is-active nginx
active
```
```text
$ curl -sSi http://localhost/health
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)
Date: Thu, 31 Dec 2026 13:27:03 GMT
Content-Type: text/plain
Content-Length: 3
Connection: keep-alive

OK
```
✅ 서버 안에서 200

완료! 이 화면을 복사해서 전달하세요. (저장 위치: /home/ubuntu/sw3-2-logs/01_nginx.md)
