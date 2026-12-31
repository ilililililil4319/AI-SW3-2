# 외부 접속 확인 (haha-aisw32.duckdns.org)

실행 시각: 2026-12-31 13:57:55 UTC (한국 시간은 +9시간)

## GET https://haha-aisw32.duckdns.org/health

```text
$ curl -sS -m 10 -i https://haha-aisw32.duckdns.org/health
HTTP/2 200 
alt-svc: h3=":443"; ma=2592000
content-type: text/plain; charset=utf-8
server: Caddy
content-length: 2
date: Thu, 31 Dec 2026 13:57:55 GMT

OK
```

## 인증서

```text
$ curl -sSv -m 10 -o /dev/null https://haha-aisw32.duckdns.org/ 2>&1 | grep -E 'subject:|issuer:|expire date:|SSL certificate verify'
*   subject: CN=haha-aisw32.duckdns.org
*   expire date: Mar 31 12:57:19 2027 GMT
*   issuer: C=US; O=Let's Encrypt; CN=YE2
```
✅ 외부에서 200

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/02_outside_135755.md)
