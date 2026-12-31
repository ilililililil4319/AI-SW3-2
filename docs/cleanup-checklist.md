# 리소스 정리 체크리스트

2026-12-31 23:07에 `90_cleanup.sh`로 지우고 다시 조회했습니다. 원문은 [정리 로그](logs/15_cleanup.md), 화면은 [cleanup.png](screenshots/cleanup.png)입니다.

## 1. 종료, 삭제 완료 확인

- [x] EC2 인스턴스 terminated 확인
- [x] EBS 볼륨 0개 (서울 리전 전체)
- [x] Elastic IP 0개 (만들지 않음)
- [x] Internet Gateway 분리하고 삭제
- [x] 서브넷, 라우팅 표, 보안 그룹 삭제
- [x] VPC 삭제
- [x] 키페어 0개
- [x] NAT Gateway 0개 (만들지 않음)
- [x] ELB, RDS 만들지 않음 (IAM 정책에 만들 권한이 없음)
- [ ] 노트북의 키 파일 삭제
- [ ] 며칠 뒤 Billing 화면 확인 (권장 항목)

## 2. 삭제 근거

| 자원 | 식별자 | 다시 조회한 결과 |
| --- | --- | --- |
| EC2 | `i-03324e6451818c84c` | `terminated` |
| EBS | `vol-0bc4575437d82a968` | 볼륨 0개 |
| 키페어 | `key-00ebd67a84ef11806` | 0개 |
| 보안 그룹 | `sg-0a40be96c8737fa5d` | 0개 |
| Internet Gateway | `igw-0d8668166f2177047` | 0개 |
| 서브넷 | `subnet-00b726cb9adc7993d` | 0개 |
| 라우팅 표 | `rtb-030045cf7c1e1f501` | 0개 |
| VPC | `vpc-081f0f441df9a3176` | 0개 |

```text
$ aws ec2 describe-instances --region ap-northeast-2 --filters Name=instance-id,Values=i-03324e6451818c84c --query 'Reservations[].Instances[].[InstanceId,State.Name]' --output text
i-03324e6451818c84c	terminated
$ aws ec2 describe-volumes --region ap-northeast-2 --query 'length(Volumes)'
0
$ aws ec2 describe-addresses --region ap-northeast-2 --query 'length(Addresses)'
0
$ aws ec2 describe-internet-gateways --region ap-northeast-2 --filters Name=tag:Project,Values=ai-sw3-2 --query 'length(InternetGateways)'
0
$ aws ec2 describe-vpcs --region ap-northeast-2 --filters Name=tag:Project,Values=ai-sw3-2 --query 'length(Vpcs)'
0
```

처음부터 있던 기본 VPC는 만든 것이 아니라서 지우지 않았습니다. IAM 사용자와 정책은 무료이고, 다시 실습할 때 쓰려고 남겼습니다.

## 3. 직접 만든 것과 따라 생긴 것

| 구분 | 자원 | 생긴 까닭 | 없어지는 때 |
| --- | --- | --- | --- |
| 직접 생성 | VPC, 서브넷,<br>인터넷 게이트웨이,<br>라우팅 표 | `01_network.sh` | 직접 삭제 |
| 직접 생성 | 보안 그룹, 키페어,<br>EC2 | `02_server.sh` | 직접 삭제 |
| 부수 생성 | EBS 볼륨 | 서버의 디스크 | 서버와 함께 삭제<br>(`DeleteOnTermination`) |
| 부수 생성 | 네트워크 인터페이스<br>`eni-0b66e6a12d6b3a913` | 서버를 네트워크에 연결 | 서버와 함께 삭제 |
| 부수 생성 | 공인 IP<br>`13.125.7.27` | 서브넷의<br>자동 할당 설정 | 서버를 끄면 반납 |
| 부수 생성 | 기본 라우팅 표<br>`rtb-049ee8632fefb3151` | VPC를 만들 때 | VPC와 함께 삭제 |
| 부수 생성 | `default` 보안 그룹<br>`sg-034891883a0d45604` | VPC를 만들 때 | VPC와 함께 삭제 |
| 부수 생성 | 네트워크 ACL<br>`acl-0f891b46bfa5fb710` | VPC를 만들 때 | VPC와 함께 삭제 |

지우기 전 목록은 [자원 목록 로그](logs/14_inventory.md)에 있습니다. 따라 생긴 것 중 디스크와 공인 IP는 요금이 나가므로, 서버를 지운 뒤에도 볼륨이 0개인지 따로 확인했습니다.

## 4. 지우는 순서와 이유

| 순서 | 자원 | 이유 |
| --- | --- | --- |
| 1 | EC2, EBS | 요금이 나가고,<br>보안 그룹과 서브넷을 쓰고 있음 |
| 2 | 키페어, 보안 그룹 | 보안 그룹은 쓰는 서버가<br>없어야 지워짐 |
| 3 | Internet Gateway | VPC에서 뗀 뒤 삭제 |
| 4 | 서브넷, 라우팅 표 | VPC 안에 있음 |
| 5 | VPC | 안이 비어야 지워짐 |

만든 순서의 거의 반대입니다. 남이 쓰고 있는 것은 지워지지 않기 때문입니다.

## 5. 요금이 나가는 것

| 자원 | 서울 리전 요금 | 서버를 멈추기만 하면 |
| --- | --- | --- |
| EC2 `t3.micro` | 시간당 0.013달러 | 안 나감 |
| EBS `gp3` 8GiB | 한 달 약 0.73달러 | 계속 나감 |
| 공인 IPv4 | 시간당 0.005달러 | 자동 할당 주소는<br>반납되어 안 나감 |
| VPC, 서브넷,<br>게이트웨이, 보안 그룹 | 무료 | 무료 |

셋을 더하면 한 시간에 약 0.02달러입니다. 서버는 22:06에 만들어 23:07에 지웠으므로 약 1시간입니다. 무료 플랜이라 크레딧에서 빠집니다. ([플랜 화면](screenshots/plan.png))

요금 출처는 AI-SW3-1의 [조사 기록](https://github.com/ilililililil4319/AI-SW3-1/blob/main/docs/cleanup-checklist.md#2-자원별-비용-2026-12-23-조사)입니다.
