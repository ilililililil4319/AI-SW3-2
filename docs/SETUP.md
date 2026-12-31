# 실습 안내서 (순서대로 따라 하기)

AI-SW3-1의 자원을 모두 지운 뒤 시작합니다. 3~8단계는 같은 와이파이에서 이어서 합니다.

## 0. 요금 플랜과 크레딧 확인 (루트로 로그인)

콘솔 왼쪽 아래의 CloudShell을 열고 실행합니다. 조회만 하는 명령입니다.

```bash
aws freetier get-account-plan-state --region us-east-1 --query '{plan:accountPlanType,status:accountPlanStatus,credit:accountPlanRemainingCredits,until:accountPlanExpirationDate}'
```

`plan`이 `FREE`면 무료 플랜입니다. `credit`은 남은 크레딧, `until`은 무료 플랜이 끝나는 때입니다.

📸 `plan.png`: 검은 창만 찍습니다. 계정 번호는 넣지 않습니다.

## 1. 권한 바꾸기 (루트로 로그인)

1. IAM → 정책 → 정책 생성 → JSON에 [ai-sw3-2-policy.json](../iam/ai-sw3-2-policy.json) 내용을 붙여 넣고 이름을 `ai-sw3-2-policy`로 저장합니다.
2. IAM → 사용자 → `sw3-user`에서 `ai-sw3-2-policy`를 붙인 뒤, AI-SW3-1 때 붙인 정책 4개를 체크하고 권한 정책 상자의 삭제를 누릅니다. 사용자 삭제가 아니라 정책을 떼는 버튼입니다. `ai-sw3-2-policy` 하나만 남아야 합니다.
3. 루트에서 로그아웃하고 `sw3-user`로 로그인합니다. 리전은 서울입니다.

## 2. 권한 확인 (CloudShell)

```bash
git clone https://github.com/ilililililil4319/AI-SW3-2.git
```

```bash
cd AI-SW3-2
```

```bash
bash scripts/cloudshell/00_iam_check.sh
```

결과 파일은 CloudShell 오른쪽 위 Actions → Download file에서 `/home/cloudshell-user/sw3-2-logs/00_iam_check.md`를 적어 받습니다. 다음 단계의 로그도 같은 방법으로 받습니다.

## 3. 네트워크 만들기 (CloudShell)

```bash
bash scripts/cloudshell/01_network.sh
```

## 4. 서버 만들기 (노트북 → CloudShell)

노트북 WSL에서 실행하면 CloudShell에 넣을 한 줄이 나옵니다. 그 줄을 CloudShell에 붙여 넣습니다.

```bash
mkdir -p ~/codyssey/본과정 && cd ~/codyssey/본과정 && git clone https://github.com/ilililililil4319/AI-SW3-2.git
```

```bash
cd ~/codyssey/본과정/AI-SW3-2 && bash scripts/local/01_prepare.sh
```

여기부터 비용이 나갑니다. (한 시간에 약 0.02달러)

## 5. 서버에 접속해 Nginx 실행 (노트북 → 서버)

```bash
ssh -i ~/.ssh/ai-sw3-2 ubuntu@<공인IP>
```

```bash
git clone https://github.com/ilililililil4319/AI-SW3-2.git
```

```bash
cd AI-SW3-2 && bash scripts/server/01_nginx.sh
```

## 6. 밖에서 접속 (노트북)

VSCode에서 새 터미널을 하나 더 엽니다.

```bash
cd ~/codyssey/본과정/AI-SW3-2 && bash scripts/local/02_outside.sh <공인IP>
```

📸 브라우저 주소창에 `http://<공인IP>/health`를 넣고 주소창까지 찍습니다: `health-nginx.png`

## 7. 트러블슈팅 실습

1. CloudShell에서 문을 닫습니다.

```bash
bash scripts/cloudshell/03_block_http.sh close
```

2. 노트북에서 `02_outside.sh`를 다시 실행하면 시간 초과가 납니다.
3. 서버 안에서는 되는지 봅니다.

```bash
curl -i http://localhost/health
```

4. CloudShell에서 다시 열고, 노트북에서 200을 확인합니다.

```bash
bash scripts/cloudshell/03_block_http.sh open
```

## 8. 보너스: Docker와 HTTPS

1. https://www.duckdns.org 에 로그인해 이름을 하나 만들고 current ip에 서버의 공인 IP를 넣습니다. 화면의 token은 비밀번호와 같으니 캡처하지 않습니다.
2. 서버에서 먼저 HTTP만으로 실행합니다.

```bash
bash scripts/server/02_docker.sh
```

3. 도메인을 붙여 다시 실행합니다.

```bash
bash scripts/server/02_docker.sh <내이름>.duckdns.org
```

4. 노트북에서 확인합니다.

```bash
bash scripts/local/02_outside.sh <내이름>.duckdns.org
```

📸 `docker-ps.png`: 서버에서 `sudo docker ps`, Up이 보이게

📸 `https.png`: 브라우저에서 `https://<내이름>.duckdns.org`, 자물쇠와 주소창이 보이게

## 9. 정리 (CloudShell)

먼저 지우기 전 자원 목록을 남깁니다.

```bash
bash scripts/cloudshell/04_inventory.sh
```

서버의 기록은 서버와 함께 사라지므로 노트북으로 옮깁니다. (노트북에서 실행)

```bash
scp -i ~/.ssh/ai-sw3-2 -r ubuntu@<공인IP>:sw3-2-logs ~/server-logs
```

캡처와 로그를 모두 옮긴 뒤 실행합니다. `delete`를 입력해야 지워집니다.

```bash
bash scripts/cloudshell/90_cleanup.sh
```

노트북의 키도 지웁니다.

```bash
rm -f ~/.ssh/ai-sw3-2 ~/.ssh/ai-sw3-2.pub
```

다음 날 루트로 Billing 화면을 확인합니다. DuckDNS의 이름도 지우거나, 주소를 연습용 `192.0.2.1`로 바꿉니다. 반납한 공인 IP는 다른 사람이 쓸 수 있기 때문입니다.
