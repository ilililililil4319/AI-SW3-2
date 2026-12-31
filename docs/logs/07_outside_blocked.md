# 외부 접속 확인 (13.125.7.27)

실행 시각: 2026-12-31 13:39:08 UTC (한국 시간은 +9시간)

## GET http://13.125.7.27/health

```text
$ curl -sS -m 10 -i http://13.125.7.27/health
curl: (28) Connection timed out after 10002 milliseconds
[종료 코드 28]
```

[중단] 응답이 없습니다. 시간 초과(28)면 보안 그룹이나 경로, 연결 거부(7)면 웹 서버를 의심하세요.
