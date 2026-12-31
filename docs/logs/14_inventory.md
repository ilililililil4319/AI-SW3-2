# 지우기 전 자원 목록과 22번 제한 확인

실행 시각: 2026-12-31 14:00:44 UTC (한국 시간은 +9시간)

## 내 이름표(Project=ai-sw3-2)가 붙은 것: 직접 만듦

```text
$ aws ec2 describe-tags --region ap-northeast-2 --filters Name=key,Values=Project Name=value,Values=ai-sw3-2 --query 'Tags[].[ResourceType,ResourceId]' --output table
--------------------------------------------------
|                  DescribeTags                  |
+-------------------+----------------------------+
|  volume           |  vol-0bc4575437d82a968     |
|  security-group   |  sg-0a40be96c8737fa5d      |
|  subnet           |  subnet-00b726cb9adc7993d  |
|  route-table      |  rtb-030045cf7c1e1f501     |
|  internet-gateway |  igw-0d8668166f2177047     |
|  instance         |  i-03324e6451818c84c       |
|  key-pair         |  key-00ebd67a84ef11806     |
|  vpc              |  vpc-081f0f441df9a3176     |
+-------------------+----------------------------+
```

## VPC와 함께 따라 생긴 것

```text
$ aws ec2 describe-route-tables --region ap-northeast-2 --filters Name=vpc-id,Values=vpc-081f0f441df9a3176 Name=association.main,Values=true --query 'RouteTables[].RouteTableId' --output text
rtb-049ee8632fefb3151
```
```text
$ aws ec2 describe-security-groups --region ap-northeast-2 --filters Name=vpc-id,Values=vpc-081f0f441df9a3176 Name=group-name,Values=default --query 'SecurityGroups[].[GroupId,GroupName]' --output text
sg-034891883a0d45604	default
```
```text
$ aws ec2 describe-network-acls --region ap-northeast-2 --filters Name=vpc-id,Values=vpc-081f0f441df9a3176 --query 'NetworkAcls[].[NetworkAclId,IsDefault]' --output text
acl-0f891b46bfa5fb710	True
```

## 서버와 함께 따라 생긴 것 (네트워크 인터페이스와 공인 IP)

```text
$ aws ec2 describe-network-interfaces --region ap-northeast-2 --filters Name=vpc-id,Values=vpc-081f0f441df9a3176 --query 'NetworkInterfaces[].[NetworkInterfaceId,PrivateIpAddress,Association.PublicIp]' --output text
eni-0b66e6a12d6b3a913	10.0.1.142	13.125.7.27
```

## CloudShell(내 노트북이 아닌 곳)에서 문 두드리기

```text
$ curl -sS -m 10 -o /dev/null -w '%{http_code}\n' http://13.125.7.27/health
200
```
```text
$ timeout 5 bash -c '</dev/tcp/13.125.7.27/22'
[종료 코드 124]
```
✅ 22번은 다른 곳에서 열리지 않습니다. (124 = 5초 동안 답이 없음)

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/04_inventory.md)
