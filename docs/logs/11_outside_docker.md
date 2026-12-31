# 외부 접속 확인 (13.125.7.27)

실행 시각: 2026-12-31 13:51:56 UTC (한국 시간은 +9시간)

## GET http://13.125.7.27/health

```text
$ curl -sS -m 10 -i http://13.125.7.27/health
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Server: Caddy
Date: Thu, 31 Dec 2026 13:51:56 GMT
Content-Length: 2

OK
```
✅ 외부에서 200

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/02_outside_135156.md)
