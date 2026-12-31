# AI-SW3-2 · 내 웹사이트 공개하기

### 내가 만든 웹사이트를 인터넷에 올려 누구나 쓰게 하기

> VPC = Virtual Private Cloud, 클라우드 안에 울타리를 친 나만의 네트워크예요.
>
> IAM = Identity and Access Management, "누가 무엇을 할 수 있는지 정하는 곳"이에요.

AWS 서울 리전에 네트워크를 직접 만들고, 필요한 문만 열어 웹사이트를 공개한 뒤 모두 지운 기록입니다. 서버는 2026-12-31에 약 1시간 동안 있었습니다. 지금은 지웠기 때문에 아래 주소는 열리지 않습니다.

- 📦 GitHub 저장소: https://github.com/ilililililil4319/AI-SW3-2
- ☑ 요구사항과 보너스 한눈에 보기: [17장](#17-기능요구사항과-보너스-수행-결과)
- 🗺 아키텍처 다이어그램: [docs/architecture.png](docs/architecture.png)
- 🔧 트러블슈팅 보고서: [docs/troubleshooting.md](docs/troubleshooting.md)
- ✅ 정리 체크리스트: [docs/cleanup-checklist.md](docs/cleanup-checklist.md)
- 📝 실행 로그: [docs/logs](docs/logs)
- 🛠 실습 안내서: [docs/SETUP.md](docs/SETUP.md)

![구조도](docs/architecture.png)

## 목차

1. [프로젝트 소개](#1-프로젝트-소개)
2. [핵심 질문](#2-핵심-질문)
3. [프로젝트 개요 및 산출물 구성](#3-프로젝트-개요-및-산출물-구성)
4. [폴더 구조](#4-폴더-구조)
5. [용어 설명 (초보자를 위한 참고)](#5-용어-설명-초보자를-위한-참고)
6. [기술 스택 및 실행 환경](#6-기술-스택-및-실행-환경)
7. [사용 자료 및 출처](#7-사용-자료-및-출처)
8. [검증 방법 및 핵심 개념 요약](#8-검증-방법-및-핵심-개념-요약)
9. [전체 작업 순서 (STEP)](#9-전체-작업-순서-step)
10. [작업 흐름도](#10-작업-흐름도)
11. [구조도](#11-구조도)
12. [핵심 실습 결과](#12-핵심-실습-결과)
13. [실행 방법](#13-실행-방법)
14. [환경 변수 및 설정](#14-환경-변수-및-설정)
15. [실습 중 발생한 오류와 해결](#15-실습-중-발생한-오류와-해결)
16. [AI(Claude) 사용 로그 요약](#16-aiclaude-사용-로그-요약)
17. [기능요구사항과 보너스 수행 결과](#17-기능요구사항과-보너스-수행-결과)
18. [결론 및 한계점](#18-결론-및-한계점)
19. [보안 유의사항](#19-보안-유의사항)
20. [출처 및 라이선스 유의사항](#20-출처-및-라이선스-유의사항)
21. [기타](#21-기타)

---

## 1. 프로젝트 소개

미션 목표: 네트워크, 서버, 보안 규칙, 권한을 직접 구성해 누구나 볼 수 있는 웹사이트를 만들고, 막혔을 때 원인을 찾고, 다 쓴 뒤 깨끗이 지운다.

| 구분 | 내용 |
| --- | --- |
| 핵심 도구 | AWS VPC, EC2, IAM, CloudShell,<br>Nginx, Docker, Caddy, Let's Encrypt |
| 핵심 가치 | 필요한 길만, 필요한 문만,<br>필요한 권한만 |
| 결과 | 외부 접속 200, HTTPS 200,<br>정리 후 남은 자원 0개 |

### 외부 접속 검증 방식

방식 B를 골랐습니다. `GET http://13.125.7.27/health`가 `200 OK`와 고정 문구 `OK`를 돌려줍니다. 방식 A(브라우저로 첫 화면 열기)도 함께 확인했습니다.

| 방식 | 주소 | 결과 |
| --- | --- | --- |
| B (선택) | `http://13.125.7.27/health` | 200, `OK`<br>[로그](docs/logs/05_outside_nginx.md) |
| A (추가) | `http://13.125.7.27` | 페이지 표시<br>[화면](docs/screenshots/web-nginx.png) |

![방식 B: 브라우저로 연 /health](docs/screenshots/health-nginx.png)

## 2. 핵심 질문

### 2-1. 스스로 질문하고 설명하기

| 질문 | 한 줄 답 |
| --- | --- |
| VPC, 서브넷, 라우팅 표,<br>인터넷 게이트웨이의 역할은? | 땅, 땅의 한 구역, 길 안내판, 정문.<br>안내판이 "바깥은 정문으로"라고<br>알려 줘야 오갈 수 있다 |
| 보안 그룹과 IAM은<br>무엇이 다른가? | 보안 그룹은 서버로 오는 통신을,<br>IAM은 AWS에 내리는 명령을 막는다 |
| 최소 권한은 왜,<br>어떻게 적용하나? | 비밀번호가 새거나 실수해도 피해를 줄이려고.<br>쓰는 명령만 적고 서울과 `t3.micro`로 제한 |
| 외부 요청이 웹 서버에<br>닿으려면? | 게이트웨이로 가는 경로, 공인 IP,<br>80번 규칙, 켜진 웹 서버가 모두 필요하다 |
| 오류의 원인은<br>어떻게 찾나? | 증상으로 가설을 세우고, 안과 밖에서<br>하나씩 확인해 지워 나간다 |
| 비용은 무엇에서 나오고<br>어떤 순서로 지우나? | 서버, 디스크, 공인 IP.<br>서버부터 지우고 VPC를 마지막에 지운다 |

### 2-2. 동료평가 시 참고사항

기능 하나하나보다 "이 과제를 왜 하는가"를 묻는 질문과 짧은 답입니다. 답은 결론 → 이유 → 증거 순서입니다.

#### Q. 이 과제를 왜 냈을까?

- 결론: 웹사이트가 열리려면 서버 말고도 길, 문, 권한이 모두 맞아야 한다는 것을 익히게 하려는 과제입니다.
- 이유: AI-SW3-1에서는 서버 안에서만 웹 페이지를 봤습니다. 밖에서 보려면 네트워크와 보안 그룹을 직접 정해야 하고, 너무 넓게 열면 위험해집니다.
- 증거: [80번만 닫았을 때 안은 200, 밖은 시간 초과가 난 기록](docs/troubleshooting.md#1-밖에서-웹사이트가-열리지-않음)

#### Q. 앞으로 나의 업무(창업, 업무자동화 등)에 어떻게 활용할 것인가?

- 결론: 내 서비스를 처음 공개할 때 이 순서와 스크립트를 그대로 씁니다.

| 이번에 배운 것 | 업무, 창업에서 쓰는 곳 |
| --- | --- |
| VPC와 보안 그룹 | 손님용 문은 열고<br>관리자용 문은 사무실에서만 열기 |
| 최소 권한 정책 | 외주 개발자나 직원에게<br>필요한 권한만 주기 |
| 도메인과 HTTPS | 믿고 쓸 수 있는<br>서비스 주소 만들기 |
| Docker | 같은 서비스를 다른 서버에<br>그대로 옮기기 |
| 정리 스크립트 | 쓰지 않는 서버 비용 막기 |

- 증거: [scripts](scripts) 폴더와 [17장](#17-기능요구사항과-보너스-수행-결과)

#### Q. 왜 이 방식을 골랐나?

[18-1장](#18-1-설계-결정과-다른-선택지)에 고른 것과 고르지 않은 것, 이유를 표로 정리했습니다.

#### Q. 다음에 더 한다면?

지금은 서버가 하나라서 고장 나면 사이트도 멈춥니다. 서버를 두 대로 늘리고 앞에서 요청을 나눠 주는 구성을 해 보고 싶습니다.

## 3. 프로젝트 개요 및 산출물 구성

| 산출물 | 위치 |
| --- | --- |
| 아키텍처 다이어그램 | [docs/architecture.png](docs/architecture.png) |
| 외부 접속 증빙 | [1장](#외부-접속-검증-방식),<br>[health-nginx.png](docs/screenshots/health-nginx.png) |
| 트러블슈팅 보고서 | [docs/troubleshooting.md](docs/troubleshooting.md) |
| 리소스 정리 체크리스트 | [docs/cleanup-checklist.md](docs/cleanup-checklist.md) |

## 4. 폴더 구조

```text
AI-SW3-2/
├── iam/                 # sw3-user에 붙인 최소 권한 정책
├── scripts/
│   ├── lib.sh           # 명령과 출력 기록, 개인정보 가리기
│   ├── cloudshell/      # 네트워크, 서버, 문 닫고 열기, 정리
│   ├── local/           # 내 노트북: 키 만들기, 밖에서 접속 확인
│   └── server/          # 서버 안: Nginx, Docker
├── web/                 # 웹 페이지, Nginx와 Caddy 설정, Dockerfile
└── docs/
    ├── architecture.png # 아키텍처 다이어그램
    ├── logs/            # 실행 로그 15개 (번호 = 실행한 순서)
    └── screenshots/     # 실습 화면
```

## 5. 용어 설명 (초보자를 위한 참고)

이 과제에서 처음 나온 용어와 명령만 모았습니다. EC2, SSH, 키페어 같은 용어는 [AI-SW3-1 README 5장](https://github.com/ilililililil4319/AI-SW3-1#5-용어-설명-초보자를-위한-참고)에, Docker 기초는 [E1-1](https://github.com/ilililililil4319/E1-1)에 있습니다.

보는 법: `[ ]` 안은 읽는 법, 붉은 $`\color{red}{\vee}`$ = 띄어쓰기 한 칸

### 5-1. 네트워크

| 용어 | 뜻 |
| --- | --- |
| VPC<br>`[브이피시]` | 클라우드 안에 울타리를 친 내 땅 |
| 서브넷<br>`[서브넷]` | 땅을 나눈 한 구역.<br>정문으로 가는 길이 있으면 퍼블릭 서브넷 |
| 인터넷 게이트웨이<br>`[인터넷 게이트웨이]` | 땅과 인터넷을 잇는 정문 |
| 라우팅 표<br>`[라우팅]` | 어디로 가려면 어느 길인지 적은 안내판 |
| CIDR<br>`[사이더]` | 주소 범위를 적는 방법 |
| `0.0.0.0/0`<br>`[제로 슬래시 제로]` | 모든 IPv4 주소. "누구나"라는 뜻 |
| `10.0.0.0/16`<br>`[슬래시 십육]` | `10.0.`으로 시작하는 주소 모두 |
| 인바운드, 아웃바운드 | 들어오는 통신, 나가는 통신 |

### 5-2. 공개와 보안

| 용어 | 뜻 |
| --- | --- |
| 최소 권한<br>`[리스트 프리빌리지]` | 꼭 필요한 일만 할 수 있게 하기 |
| 도메인<br>`[도메인]` | 숫자 주소 대신 쓰는 이름 |
| DuckDNS<br>`[덕디엔에스]` | 무료로 이름을 빌려주는 서비스 |
| HTTPS<br>`[에이치티티피에스]` | 내용을 암호로 바꿔 주고받는 웹 통신.<br>443번 문을 씀 |
| 인증서<br>`[서티피케이트]` | 이 이름의 주인이 맞다는 증명서 |
| Let's Encrypt<br>`[레츠 인크립트]` | 인증서를 무료로 주는 곳 |
| Caddy<br>`[캐디]` | 인증서를 알아서 받아 오는 웹 서버 |
| 헬스 체크<br>`[헬스 체크]` | 서버가 살아 있는지 묻는 일.<br>여기서는 `/health` |

### 5-3. 이번 과제에서 새로 쓴 명령

| 명령 | 뜻 |
| --- | --- |
| `aws` $`\color{red}{\vee}`$ `ec2` $`\color{red}{\vee}`$ `create-vpc`<br>`[에이더블유에스 이시투 크리에이트 브이피시]` | 네트워크 만들기 |
| `aws` $`\color{red}{\vee}`$ `ec2` $`\color{red}{\vee}`$ `run-instances`<br>`[런 인스턴시스]` | 서버 만들기 |
| `aws` $`\color{red}{\vee}`$ `ec2` $`\color{red}{\vee}`$<br>`terminate-instances`<br>`[터미네이트 인스턴시스]` | 서버 지우기 |
| `ssh-keygen` $`\color{red}{\vee}`$ `-t` $`\color{red}{\vee}`$ `ed25519`<br>`[에스에스에이치 키젠 대시 티]` | SSH 열쇠 한 쌍 만들기 |
| `curl` $`\color{red}{\vee}`$ `-i` $`\color{red}{\vee}`$ `주소`<br>`[컬 대시 아이]` | 응답의 머리글과 내용 함께 보기 |
| `curl` $`\color{red}{\vee}`$ `-m` $`\color{red}{\vee}`$ `10` $`\color{red}{\vee}`$ `주소`<br>`[컬 대시 엠]` | 10초까지만 기다리기 |
| `docker` $`\color{red}{\vee}`$ `build` $`\color{red}{\vee}`$ `-t` $`\color{red}{\vee}`$<br>`이름` $`\color{red}{\vee}`$ `폴더`<br>`[도커 빌드 대시 티]` | 이미지 만들기 |
| `docker` $`\color{red}{\vee}`$ `run` $`\color{red}{\vee}`$ `-p` $`\color{red}{\vee}`$<br>`80:80` $`\color{red}{\vee}`$ `이름`<br>`[도커 런 대시 피]` | 서버의 80번을<br>컨테이너의 80번에 이어 실행 |

### 5-4. 헷갈리기 쉬운 것

| 비교 | 차이 |
| --- | --- |
| 보안 그룹<br>IAM | 서버로 오는 통신을 막음.<br>AWS에 내리는 명령을 막음 |
| 시간 초과(28)<br>연결 거부(7) | 답이 없음. 보안 그룹이나 길을 의심.<br>바로 거절됨. 웹 서버를 의심 |
| 퍼블릭 서브넷<br>프라이빗 서브넷 | 정문으로 가는 길이 있음.<br>없음 |
| 자동 할당 공인 IP<br>Elastic IP | 서버를 멈추면 반납됨.<br>직접 놓아줄 때까지 내 것 |
| `ssh-keygen`의 비밀 키<br>공개 키 | 노트북에만 두는 열쇠.<br>서버에 주는 자물쇠 |

## 6. 기술 스택 및 실행 환경

| 구분 | 버전 |
| --- | --- |
| 서버 | EC2 `t3.micro`, 디스크 8GiB `gp3` |
| 운영체제 | Ubuntu 24.04.5 LTS |
| 웹 서버 | Nginx 1.24.0 |
| 컨테이너 | Docker 29.1.3, `caddy:2.11.4` |
| 리전 | 서울 (`ap-northeast-2`) |
| 내 컴퓨터 | Windows, WSL2 Ubuntu |

## 7. 사용 자료 및 출처

| 자료 | 쓴 곳 |
| --- | --- |
| Ubuntu 24.04 이미지 (Canonical) | EC2 서버 |
| `caddy:2.11.4` (Docker Hub) | 보너스 컨테이너의 바탕 |
| DuckDNS | 무료 도메인 |
| Let's Encrypt | HTTPS 인증서 |

Caddy 이미지는 `latest` 대신 버전을 적어, 나중에 만들어도 같은 결과가 나오게 했습니다.

## 8. 검증 방법 및 핵심 개념 요약

원칙: 되어야 할 것은 되고, 안 되어야 할 것은 막히는지 둘 다 확인합니다.

| 확인할 것 | 방법 | 결과 |
| --- | --- | --- |
| 바깥 길이 있나 | 서버에서 `example.com` 호출 | 200<br>[로그](docs/logs/04_nginx.md) |
| 밖에서 열리나 | 노트북에서 `/health` 호출 | 200<br>[로그](docs/logs/05_outside_nginx.md) |
| 22번은 나만 되나 | 다른 곳(CloudShell)에서<br>22번 두드리기 | 답 없음<br>[로그](docs/logs/14_inventory.md) |
| 권한이 좁은가 | S3, RDS, 다른 리전,<br>IAM 조회 | 4개 모두 거절<br>[로그](docs/logs/01_iam_check.md) |
| 다 지웠나 | 자원별 다시 조회 | 모두 0개<br>[로그](docs/logs/15_cleanup.md) |

### 8-1. 200으로 알 수 있는 것과 알 수 없는 것

| 구분 | 내용 |
| --- | --- |
| 확인된 것 | 그 순간 노트북에서 서버까지 길, 80번 문,<br>웹 서버가 모두 정상이었다 |
| 확인되지 않은 것 | 앞으로도 계속 열리는지,<br>많은 사람이 한꺼번에 와도 버티는지 |
| 확인되지 않은 것 | 페이지 내용이 맞는지.<br>`/health`는 항상 `OK`만 답한다 |
| 확인되지 않은 것 | 안전한지. HTTP 200은<br>암호화를 뜻하지 않는다 |

그래서 첫 화면은 브라우저로, HTTPS는 [인증서 정보](docs/logs/13_outside_https.md)로 따로 확인했습니다. 부하 시험은 하지 않았습니다.

### 8-2. SSH 키를 잃어버리면

| 항목 | 영향 |
| --- | --- |
| 접속 | 비밀 키는 노트북에만 있어<br>AWS에서 다시 받을 수 없다. SSH 불가 |
| 웹사이트 | 계속 열린다. 웹은 키를 쓰지 않는다 |
| 요금 | 계속 나간다. 접속 못 해도 서버는 켜져 있다 |
| 복구 | 이 과제는 서버를 지우고 새 키로 다시 만든다.<br>스크립트가 있어 같은 구성이 나온다 |
| 남이 주웠다면 | 22번을 내 IP로 막아 두어 바로 못 들어온다.<br>그래도 키를 바꿔야 한다 |

## 9. 전체 작업 순서 (STEP)

| STEP | 작업 | 증빙 |
| --- | --- | --- |
| 1 | 최소 권한 정책을 붙이고 확인 | [로그 01](docs/logs/01_iam_check.md) |
| 2 | VPC, 서브넷, 게이트웨이, 라우팅 표 | [로그 02](docs/logs/02_network.md) |
| 3 | 보안 그룹, 키, EC2 | [로그 03](docs/logs/03_server.md) |
| 4 | Nginx 실행, 안과 밖에서 200 | [로그 04](docs/logs/04_nginx.md),<br>[로그 05](docs/logs/05_outside_nginx.md) |
| 5 | 80번을 닫고 원인 찾아 고치기 | [보고서](docs/troubleshooting.md) |
| 6 | Docker와 HTTPS (보너스) | [로그 10](docs/logs/10_docker.md),<br>[로그 12](docs/logs/12_https.md) |
| 7 | 모두 지우고 다시 조회 | [로그 15](docs/logs/15_cleanup.md) |

## 10. 작업 흐름도

```mermaid
%%{init: {'flowchart': {'htmlLabels': false, 'padding': 24}}}%%
flowchart TB
    subgraph R1["① 권한과 네트워크"]
        direction LR
        A["최소 권한<br/>정책"] --> B["VPC와<br/>서브넷"] --> C["게이트웨이<br/>라우팅 표"]
    end
    subgraph R2["② 서버와 공개"]
        direction LR
        D["보안 그룹<br/>EC2 서버"] --> E["Nginx<br/>외부 200"] --> F["문을 닫고<br/>원인 찾기"]
    end
    subgraph R3["③ 보너스와 정리"]
        direction LR
        G["Docker<br/>컨테이너"] --> H["도메인과<br/>HTTPS"] --> I["모두 지우고<br/>다시 조회"]
    end
    R1 --> R2 --> R3
```

## 11. 구조도

맨 위의 [아키텍처 다이어그램](docs/architecture.png)을 외부 요청이 지나는 순서로 적으면 이렇습니다.

| 순서 | 지나는 곳 | 여기서 막히면 |
| --- | --- | --- |
| 1 | 공인 IP `13.125.7.27` | 주소가 없어 찾아올 수 없음 |
| 2 | 인터넷 게이트웨이 | 정문이 없어 들어올 수 없음 |
| 3 | 라우팅 표<br>`0.0.0.0/0` → 게이트웨이 | 답장이 나갈 길이 없어 시간 초과 |
| 4 | 보안 그룹 80번 | 답이 없어 시간 초과 |
| 5 | 웹 서버 | 연결 거부 |

## 12. 핵심 실습 결과

아래는 스크립트가 남긴 로그에서 뽑은 것입니다. 전체 원문은 [docs/logs](docs/logs)에 있습니다.

### 12-1. 네트워크

```text
|  Destination |  State  |         Target          |
|  10.0.0.0/16 |  active |  local                  |
|  0.0.0.0/0   |  active |  igw-0d8668166f2177047  |
```

### 12-2. 보안 그룹

```text
| Port | Protocol   |      Source         | To   |
|  22  |  tcp       |  49.169.xxx.xxx/32  |  22  |
|  443 |  tcp       |  0.0.0.0/0          |  443 |
|  80  |  tcp       |  0.0.0.0/0          |  80  |
```

443번은 보너스 HTTPS에 필요해서 열었습니다. 전체 포트를 여는 규칙은 없습니다.

### 12-3. 최소 권한

```text
$ aws s3api list-buckets
aws: [ERROR]: An error occurred (AccessDenied) when calling the ListBuckets operation
```

| 바꾸기 전 | 바꾼 뒤 |
| --- | --- |
| 정책 4개.<br>`AmazonEC2FullAccess` 포함<br>[화면](docs/screenshots/iam-user-before.png) | `ai-sw3-2-policy` 하나<br>[화면](docs/screenshots/iam-user-after.png) |

### 12-4. 서버 안과 밖

```text
$ curl -sS -m 10 -o /dev/null -w '%{http_code}\n' https://example.com
200
$ curl -sSi http://localhost/health
HTTP/1.1 200 OK
```

첫 줄은 서버에서 인터넷으로 나가는 통신, 둘째는 서버 안의 웹 서버 확인입니다. 스크립트는 `http://localhost`의 첫 화면도 200인지 검사합니다.

### 12-5. 보너스: Docker 컨테이너

| 항목 | 값 |
| --- | --- |
| 이미지 | `ai-sw3-2-web:1.0`<br>(`caddy:2.11.4`로 직접 만듦) |
| 실행 방식 | `docker run -d`,<br>서버가 다시 켜지면 자동 실행 |
| 포트 매핑 | 80 → 80, 443 → 443 |
| 서버 안 확인 | `http://localhost/health` 200<br>[로그](docs/logs/10_docker.md) |
| 외부 확인 | `http://13.125.7.27/health` 200<br>[로그](docs/logs/11_outside_docker.md) |

실행한 명령입니다.

```bash
sudo docker run -d --name web --restart unless-stopped -p 80:80 -p 443:443 -v caddy_data:/data ai-sw3-2-web:1.0
```

컨테이너가 `Up`인 화면

![docker ps](docs/screenshots/docker-ps.png)

밖에서 접속한 화면. `Server`가 `nginx`에서 `Caddy`로 바뀌어 컨테이너가 답한 것을 알 수 있습니다.

![Docker 외부 접속](docs/screenshots/docker-outside.png)

### 12-6. 보너스: HTTPS

```text
*   subject: CN=haha-aisw32.duckdns.org
*   expire date: Mar 31 12:57:19 2027 GMT
*   issuer: C=US; O=Let's Encrypt; CN=YE2
```

![HTTPS로 연 웹사이트](docs/screenshots/https.png)

## 13. 실행 방법

[실습 안내서](docs/SETUP.md)를 순서대로 따라 하면 같은 구성을 다시 만들 수 있습니다. 세 곳에서 실행합니다.

| 곳 | 하는 일 | 스크립트 |
| --- | --- | --- |
| CloudShell | 자원 만들기와 지우기 | `scripts/cloudshell` |
| 내 노트북 | 키 만들기, 밖에서 확인 | `scripts/local` |
| 서버 | 웹 서버 실행 | `scripts/server` |

지우는 명령은 하나입니다. `delete`를 입력해야 지워지고, 이 과제에서 만든 것만 지웁니다.

```bash
bash scripts/cloudshell/90_cleanup.sh
```

## 14. 환경 변수 및 설정

| 이름 | 뜻 | 값 |
| --- | --- | --- |
| `REGION` | 만드는 지역 | `ap-northeast-2` |
| `PROJECT` | 모든 자원의 이름표 | `ai-sw3-2` |
| VPC 범위 | 내 네트워크의 주소 | `10.0.0.0/16` |
| 서브넷 범위 | 퍼블릭 서브넷의 주소 | `10.0.1.0/24` |
| `DOMAIN` | 컨테이너에 주는 이름.<br>있으면 HTTPS를 켬 | `haha-aisw32.`<br>`duckdns.org` |

## 15. 실습 중 발생한 오류와 해결

| 오류 | 원인 | 조치 |
| --- | --- | --- |
| 밖에서만 시간 초과<br>(일부러 재현) | 보안 그룹에<br>80번 규칙이 없음 | 80번 규칙만<br>다시 추가 |
| 스크립트를<br>찾지 못함 | 다른 폴더, 다른 창에서<br>실행함 | 줄 앞의 글자를 보고<br>맞는 곳에서 실행 |
| 기록에 계정 번호가<br>보임 | 가리기 규칙이<br>RDS 이름표를 놓침 | 규칙을 넓히고<br>다시 검사 |

증상부터 재발 방지까지의 과정은 [트러블슈팅 보고서](docs/troubleshooting.md)에 있습니다.

## 16. AI(Claude) 사용 로그 요약

| 맡긴 일 | 이유 | 검증 |
| --- | --- | --- |
| 스크립트, 정책,<br>문서 초안 | 비전공 초보라<br>예시가 필요함 | 내 AWS에서 직접 실행하고<br>로그로 확인 |
| 단계별 안내 | 창 세 곳을<br>오가는 실습이 처음 | 화면을 보며<br>직접 입력 |
| 오류 원인 찾기 | 가설을 세우는<br>방법 배우기 | 안과 밖에서 확인하고<br>고친 뒤 다시 실행 |
| 개인정보 가리기 | 사진과 로그 공개 | 올리기 전에<br>번호와 IP 검색 |

정책 붙이기, 자원 만들기와 지우기, 모든 명령 실행과 화면 캡처는 직접 했습니다.

## 17. 기능요구사항과 보너스 수행 결과

기능요구사항 6개와 보너스 2개를 모두 마쳤습니다. 시연할 때는 이 표를 위에서 아래로 보며 설명합니다.

| 구분 | 해야 할 것 | 결과 | 증거 |
| --- | --- | --- | --- |
| ☑ 1. 네트워크 | VPC 1개,<br>퍼블릭 서브넷 1개 | `10.0.0.0/16`,<br>`10.0.1.0/24` | [로그 02](docs/logs/02_network.md) |
| ☑ 1. 네트워크 | 게이트웨이 연결,<br>`0.0.0.0/0` 경로 | 경로 `active` | [로그 02](docs/logs/02_network.md) |
| ☑ 1. 네트워크 | 서버에서<br>인터넷으로 나가기 | `example.com` 200 | [로그 04](docs/logs/04_nginx.md) |
| ☑ 2. 서버 | EC2 1대, SSH 접속 | `t3.micro`, 접속 성공 | [로그 03](docs/logs/03_server.md),<br>[화면](docs/screenshots/inside-ok.png) |
| ☑ 2. 서버 | 웹 서버 실행,<br>안에서 200 | Nginx `active`, 200 | [로그 04](docs/logs/04_nginx.md) |
| ☑ 3. 접근 제어 | 80번은 누구나 | `0.0.0.0/0` | [로그 03](docs/logs/03_server.md) |
| ☑ 3. 접근 제어 | 22번은 내 IP만 | `/32` 하나,<br>다른 곳에서는 막힘 | [로그 14](docs/logs/14_inventory.md) |
| ☑ 3. 접근 제어 | 전체 포트<br>허용 규칙 없음 | 22, 80, 443만 | [로그 03](docs/logs/03_server.md) |
| ☑ 4. IAM | 필요한 권한만,<br>관리자 권한 없음 | 정책 1개,<br>4가지 모두 거절 | [정책](iam/ai-sw3-2-policy.json),<br>[로그 01](docs/logs/01_iam_check.md) |
| ☑ 5. 외부 접속 | 방식 B: `/health` | 200, `OK` | [로그 05](docs/logs/05_outside_nginx.md),<br>[화면](docs/screenshots/health-nginx.png) |
| ☑ 6. 정리 | EC2, EBS, Elastic IP,<br>게이트웨이, VPC | 모두 0개 | [체크리스트](docs/cleanup-checklist.md) |
| ☑ 보너스 1 | 도메인 연결,<br>HTTPS 인증서 | Let's Encrypt, 200 | [로그 13](docs/logs/13_outside_https.md),<br>[화면](docs/screenshots/https.png) |
| ☑ 보너스 2 | 컨테이너로 실행,<br>안에서 200 | `Up`, 200 | [로그 10](docs/logs/10_docker.md) |
| ☑ 보너스 2 | 밖에서 확인,<br>화면 2장 | 200 | [12-5장](#12-5-보너스-docker-컨테이너) |

### 17-1. 네이토 사전평가 결과

⏳ 아직 받지 않았습니다.

## 18. 결론 및 한계점

네트워크부터 HTTPS까지 직접 만들고, 막힌 원인을 찾아 고치고, 모두 지웠습니다.

| 한계 | 다음에 할 일 |
| --- | --- |
| 서버 1대라<br>고장 나면 멈춤 | 서버를 나누고<br>앞에서 요청을 나눠 주기 |
| 부하 시험을<br>하지 않음 | 요청을 늘려 가며<br>버티는 정도 재기 |
| 서버를 다시 만들면<br>공인 IP가 바뀜 | Elastic IP를 쓰거나<br>도메인 자동 갱신 |
| 와이파이가 바뀌면<br>SSH가 막힘 | 내 IP 규칙을<br>고치는 스크립트 |

### 18-1. 설계 결정과 다른 선택지

| 고른 것 | 안 고른 것 | 이유 |
| --- | --- | --- |
| 명령(스크립트) | 콘솔에서 클릭 | 똑같이 다시 만들 수 있고,<br>기록이 저절로 남음 |
| 자동 할당 공인 IP | Elastic IP | 잊고 남겨 두면<br>요금이 나갈 수 있음 |
| Caddy | Nginx와 Certbot | 인증서를 자동으로 받고<br>설정이 짧음 |
| DuckDNS | 도메인 구매 | 무료이고<br>실습이 짧음 |
| 퍼블릭 서브넷만 | NAT Gateway와<br>프라이빗 서브넷 | 서버가 1대이고<br>NAT Gateway는 요금이 큼 |

### 18-2. 요구가 바뀌면 고칠 곳

| 바뀐 요구 | 고칠 파일 |
| --- | --- |
| 다른 리전 | `scripts/lib.sh`, IAM 정책 |
| 더 큰 서버 | `02_server.sh`, IAM 정책 |
| 다른 문 열기 | `02_server.sh` |
| 웹 페이지 내용 | `web/index.html` |

## 19. 보안 유의사항

- `.gitignore`로 키 파일, `.env`, 자격 증명 파일을 올리지 않습니다.
- 비밀 키는 노트북에서 만들어 노트북 밖으로 내보내지 않았습니다. 서버에는 공개 키만 주었습니다.
- 계정 번호 가운데 4자리와 집 IP의 뒤 두 칸을 가렸습니다.
- 루트 사용자는 정책을 붙이고 플랜을 볼 때만 썼습니다. 자원은 모두 `sw3-user`로 만들었습니다.
- DuckDNS의 token은 화면과 기록에 남기지 않았습니다.

## 20. 출처 및 라이선스 유의사항

웹 페이지와 스크립트는 이 과제를 위해 새로 만들었습니다. 외부 이미지나 글꼴은 쓰지 않았습니다.

## 21. 기타

### 21-1. 커밋 규칙

- 한 커밋에는 한 가지 목적만 담고, 동작하는 상태로 올립니다.
- 기능은 `feature/network`, `feature/web` 브랜치에서 만들어 `main`에 병합했습니다.

| 종류 | 쓰는 때 | 실제 예 |
| --- | --- | --- |
| `Feat` | 기능 추가 | VPC, 서브넷, 인터넷<br>게이트웨이 만들기 |
| `Fix` | 잘못된 것 고치기 | 기록에 남는 명령에서도<br>내 IP 가리기 |
| `Docs` | 문서와 로그 | 자원을 모두 지운<br>결과 화면 추가 |

### 21-2. 참고 링크

- [Amazon VPC 사용 설명서](https://docs.aws.amazon.com/vpc/latest/userguide/)
- [IAM 모범 사례](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [Caddy 자동 HTTPS](https://caddyserver.com/docs/automatic-https)
- [Let's Encrypt 문서](https://letsencrypt.org/docs/)
