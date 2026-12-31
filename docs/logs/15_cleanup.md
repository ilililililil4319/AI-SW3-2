# 자원 정리

실행 시각: 2026-12-31 14:07:00 UTC (한국 시간은 +9시간)

## 1. 서버 종료 (디스크도 함께 삭제)

```text
$ aws ec2 terminate-instances --region ap-northeast-2 --instance-ids i-03324e6451818c84c --query 'TerminatingInstances[].CurrentState.Name' --output text
shutting-down
```
```text
$ aws ec2 wait instance-terminated --region ap-northeast-2 --instance-ids i-03324e6451818c84c
```

## 2. 키페어, 보안 그룹

```text
$ aws ec2 delete-key-pair --region ap-northeast-2 --key-name ai-sw3-2 --query Return
true
```
```text
$ aws ec2 delete-security-group --region ap-northeast-2 --group-id sg-0a40be96c8737fa5d --query Return
true
```

## 3. 인터넷 게이트웨이 떼고 삭제

```text
$ aws ec2 detach-internet-gateway --region ap-northeast-2 --internet-gateway-id igw-0d8668166f2177047 --vpc-id vpc-081f0f441df9a3176
```
```text
$ aws ec2 delete-internet-gateway --region ap-northeast-2 --internet-gateway-id igw-0d8668166f2177047
```

## 4. 서브넷, 라우팅 표, VPC

```text
$ aws ec2 disassociate-route-table --region ap-northeast-2 --association-id rtbassoc-04ad632e7baf5ffe0
```
```text
$ aws ec2 delete-subnet --region ap-northeast-2 --subnet-id subnet-00b726cb9adc7993d
```
```text
$ aws ec2 delete-route-table --region ap-northeast-2 --route-table-id rtb-030045cf7c1e1f501
```
```text
$ aws ec2 delete-vpc --region ap-northeast-2 --vpc-id vpc-081f0f441df9a3176
```

## 5. 다시 조회

```text
$ aws ec2 describe-instances --region ap-northeast-2 --filters Name=instance-id,Values=i-03324e6451818c84c --query 'Reservations[].Instances[].[InstanceId,State.Name]' --output text
i-03324e6451818c84c	terminated
```
```text
$ aws ec2 describe-instances --region ap-northeast-2 --filters Name=instance-state-name,Values=pending,running,stopping,stopped --query 'length(Reservations[].Instances[])'
0
```
✅ 꺼지지 않은 EC2: 0개
```text
$ aws ec2 describe-volumes --region ap-northeast-2 --query 'length(Volumes)'
0
```
✅ EBS 볼륨: 0개
```text
$ aws ec2 describe-addresses --region ap-northeast-2 --query 'length(Addresses)'
0
```
✅ Elastic IP: 0개
```text
$ aws ec2 describe-nat-gateways --region ap-northeast-2 --filter Name=state,Values=pending,available,deleting --query 'length(NatGateways)'
0
```
✅ NAT Gateway: 0개
```text
$ aws ec2 describe-key-pairs --region ap-northeast-2 --query 'length(KeyPairs)'
0
```
✅ 키페어: 0개
```text
$ aws ec2 describe-internet-gateways --region ap-northeast-2 --filters Name=tag:Project,Values=ai-sw3-2 --query 'length(InternetGateways)'
0
```
✅ 실습용 인터넷 게이트웨이: 0개
```text
$ aws ec2 describe-subnets --region ap-northeast-2 --filters Name=tag:Project,Values=ai-sw3-2 --query 'length(Subnets)'
0
```
✅ 실습용 서브넷: 0개
```text
$ aws ec2 describe-route-tables --region ap-northeast-2 --filters Name=tag:Project,Values=ai-sw3-2 --query 'length(RouteTables)'
0
```
✅ 실습용 라우팅 표: 0개
```text
$ aws ec2 describe-security-groups --region ap-northeast-2 --filters Name=tag:Project,Values=ai-sw3-2 --query 'length(SecurityGroups)'
0
```
✅ 실습용 보안 그룹: 0개
```text
$ aws ec2 describe-vpcs --region ap-northeast-2 --filters Name=tag:Project,Values=ai-sw3-2 --query 'length(Vpcs)'
0
```
✅ 실습용 VPC: 0개

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/90_cleanup.md)
