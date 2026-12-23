# AI-SW3-2 · 내 웹사이트 공개하기

### 내가 만든 웹사이트를 인터넷에 올려 누구나 쓰게 하기

> VPC = Virtual Private Cloud, 클라우드 안에 울타리를 친 나만의 네트워크

AWS 서울 리전에 네트워크를 직접 만들고, 필요한 문만 열어 웹사이트를 공개합니다.

⏳ 실습 전입니다.

![구조도](docs/architecture.png)

## 외부 접속 검증

방식 B를 골랐습니다: `GET http://<퍼블릭IP>/health`가 200과 `OK`를 돌려줍니다.

| 항목 | 값 |
| --- | --- |
| 접속 주소 | ⏳ |
| 결과 | ⏳ |

## Docker 배포 (보너스)

| 항목 | 값 |
| --- | --- |
| 이미지 | `ai-sw3-2-web:1.0`<br>(`caddy:2.11.4`로 직접 만듦) |
| 실행 방식 | `docker run -d`,<br>서버가 다시 켜지면 자동 실행 |
| 포트 | 80 → 80, 443 → 443 |
| 결과 | ⏳ |

## 문서

| 문서 | 내용 |
| --- | --- |
| [실습 안내서](docs/SETUP.md) | 처음부터 따라 하는 순서 |
| [트러블슈팅](docs/troubleshooting.md) | 증상부터 재발 방지까지 |
| [정리 체크리스트](docs/cleanup-checklist.md) | 삭제 순서와 근거 |
| [IAM 정책](iam/ai-sw3-2-policy.json) | 서울 리전, t3.micro만 허용 |
