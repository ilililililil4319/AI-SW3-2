# 80번 규칙 열기

실행 시각: 2026-12-31 13:42:24 UTC (한국 시간은 +9시간)

## 규칙 바꾸기

```text
$ aws ec2 authorize-security-group-ingress --region ap-northeast-2 --group-id sg-0a40be96c8737fa5d --protocol tcp --port 80 --cidr 0.0.0.0/0 --query Return
true
```

## 지금 열린 문

```text
$ aws ec2 describe-security-group-rules --region ap-northeast-2 --filters Name=group-id,Values=sg-0a40be96c8737fa5d --query 'SecurityGroupRules[?IsEgress==`false`].{Port:FromPort,Source:CidrIpv4}' --output table
------------------------------
| DescribeSecurityGroupRules |
+-------+--------------------+
| Port  |      Source        |
+-------+--------------------+
|  80   |  0.0.0.0/0         |
|  22   |  49.169.xxx.xxx/32  |
|  443  |  0.0.0.0/0         |
+-------+--------------------+
```

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/03_block_http_open.md)
