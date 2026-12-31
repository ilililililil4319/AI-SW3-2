# 보안 그룹과 서버 만들기

실행 시각: 2026-12-31 13:06:18 UTC (한국 시간은 +9시간)

## 1. 보안 그룹: 서버 앞 문지기

```text
$ aws ec2 create-security-group --region ap-northeast-2 --vpc-id vpc-081f0f441df9a3176 --group-name ai-sw3-2-web --description web-and-my-ssh --tag-specifications 'ResourceType=security-group,Tags=[{Key=Name,Value=ai-sw3-2-web},{Key=Project,Value=ai-sw3-2}]' --query GroupId --output text
sg-0a40be96c8737fa5d
```
```text
$ aws ec2 authorize-security-group-ingress --region ap-northeast-2 --group-id sg-0a40be96c8737fa5d --protocol tcp --port 80 --cidr 0.0.0.0/0 --query Return
true
```
```text
$ aws ec2 authorize-security-group-ingress --region ap-northeast-2 --group-id sg-0a40be96c8737fa5d --protocol tcp --port 443 --cidr 0.0.0.0/0 --query Return
true
```
```text
$ aws ec2 authorize-security-group-ingress --region ap-northeast-2 --group-id sg-0a40be96c8737fa5d --protocol tcp --port 22 --cidr 49.169.xxx.xxx/32 --query Return
true
```
```text
$ aws ec2 describe-security-group-rules --region ap-northeast-2 --filters Name=group-id,Values=sg-0a40be96c8737fa5d --query 'SecurityGroupRules[?IsEgress==`false`].{Port:FromPort,To:ToPort,Protocol:IpProtocol,Source:CidrIpv4}' --output table
-------------------------------------------------
|          DescribeSecurityGroupRules           |
+------+------------+--------------------+------+
| Port | Protocol   |      Source        | To   |
+------+------------+--------------------+------+
|  22  |  tcp       |  49.169.xxx.xxx/32  |  22  |
|  443 |  tcp       |  0.0.0.0/0         |  443 |
|  80  |  tcp       |  0.0.0.0/0         |  80  |
+------+------------+--------------------+------+
```

## 2. 공개 키 등록 (비밀 키는 내 노트북에만 있음)

```text
$ aws ec2 import-key-pair --region ap-northeast-2 --key-name ai-sw3-2 --public-key-material fileb://~/.ai-sw3-2.pub --tag-specifications 'ResourceType=key-pair,Tags=[{Key=Name,Value=ai-sw3-2-key},{Key=Project,Value=ai-sw3-2}]' --query KeyPairId --output text
key-00ebd67a84ef11806
```

## 3. Ubuntu 24.04 이미지 찾기 (만든 곳: Canonical 099720109477)

```text
$ aws ec2 describe-images --region ap-northeast-2 --owners 099720109477 --filters 'Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*' Name=state,Values=available --query 'sort_by(Images,&CreationDate)[-1].ImageId' --output text
ami-0989d715481214803
```

## 4. 서버 시작

```text
$ aws ec2 run-instances --region ap-northeast-2 --image-id ami-0989d715481214803 --instance-type t3.micro --count 1 --key-name ai-sw3-2 --subnet-id subnet-00b726cb9adc7993d --security-group-ids sg-0a40be96c8737fa5d --credit-specification CpuCredits=standard --metadata-options HttpTokens=required --block-device-mappings 'DeviceName=/dev/sda1,Ebs={VolumeSize=8,VolumeType=gp3,DeleteOnTermination=true}' --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=ai-sw3-2-server},{Key=Project,Value=ai-sw3-2}]' 'ResourceType=volume,Tags=[{Key=Name,Value=ai-sw3-2-disk},{Key=Project,Value=ai-sw3-2}]' --query 'Instances[0].InstanceId' --output text
i-03324e6451818c84c
```
```text
$ aws ec2 wait instance-status-ok --region ap-northeast-2 --instance-ids i-03324e6451818c84c
```

## 확인

```text
$ aws ec2 describe-instances --region ap-northeast-2 --instance-ids i-03324e6451818c84c --query 'Reservations[].Instances[].{Id:InstanceId,Type:InstanceType,State:State.Name,PublicIp:PublicIpAddress,PrivateIp:PrivateIpAddress,Launch:LaunchTime}' --output table
--------------------------------------------
|             DescribeInstances            |
+------------+-----------------------------+
|  Id        |  i-03324e6451818c84c        |
|  Launch    |  2026-12-31T13:06:29+00:00  |
|  PrivateIp |  10.0.1.142                 |
|  PublicIp  |  13.125.7.27                |
|  State     |  running                    |
|  Type      |  t3.micro                   |
+------------+-----------------------------+
```
```text
$ aws ec2 describe-volumes --region ap-northeast-2 --filters Name=attachment.instance-id,Values=i-03324e6451818c84c --query 'Volumes[].{Id:VolumeId,GiB:Size,Type:VolumeType,Created:CreateTime}' --output table
------------------------------------------------------------------------------
|                               DescribeVolumes                              |
+-----------------------------------+------+-------------------------+-------+
|              Created              | GiB  |           Id            | Type  |
+-----------------------------------+------+-------------------------+-------+
|  2026-12-31T13:06:30.116000+00:00 |  8   |  vol-0bc4575437d82a968  |  gp3  |
+-----------------------------------+------+-------------------------+-------+
```
```text
$ aws ec2 describe-volumes --region ap-northeast-2 --filters Name=attachment.instance-id,Values=i-03324e6451818c84c --query 'Volumes[0].VolumeId' --output text
vol-0bc4575437d82a968
```

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/02_server.md)
