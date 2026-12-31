# 외부 접속 확인 (13.125.7.27)

실행 시각: 2026-12-31 13:47:26 UTC (한국 시간은 +9시간)

## GET http://13.125.7.27/health

```text
$ curl -sS -m 10 -i http://13.125.7.27/health
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)
Date: Thu, 31 Dec 2026 13:47:26 GMT
Content-Type: text/plain
Content-Length: 3
Connection: keep-alive

OK
```
✅ 외부에서 200

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/02_outside_134726.md)
