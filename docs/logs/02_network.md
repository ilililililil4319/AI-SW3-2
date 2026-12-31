# 네트워크 만들기

실행 시각: 2026-12-30 15:54:39 UTC (한국 시간은 +9시간)

## 1. VPC: 나만의 네트워크 땅

```text
$ aws ec2 create-vpc --region ap-northeast-2 --cidr-block 10.0.0.0/16 --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=ai-sw3-2-vpc},{Key=Project,Value=ai-sw3-2}]' --query Vpc.VpcId --output text
vpc-081f0f441df9a3176
```
```text
$ aws ec2 wait vpc-available --region ap-northeast-2 --vpc-ids vpc-081f0f441df9a3176
```

## 2. 퍼블릭 서브넷: 땅을 나눈 한 구역

```text
$ aws ec2 create-subnet --region ap-northeast-2 --vpc-id vpc-081f0f441df9a3176 --cidr-block 10.0.1.0/24 --availability-zone ap-northeast-2a --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=ai-sw3-2-public-subnet},{Key=Project,Value=ai-sw3-2}]' --query Subnet.SubnetId --output text
subnet-00b726cb9adc7993d
```
```text
$ aws ec2 modify-subnet-attribute --region ap-northeast-2 --subnet-id subnet-00b726cb9adc7993d --map-public-ip-on-launch
```

## 3. 인터넷 게이트웨이: 땅의 정문

```text
$ aws ec2 create-internet-gateway --region ap-northeast-2 --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Name,Value=ai-sw3-2-igw},{Key=Project,Value=ai-sw3-2}]' --query InternetGateway.InternetGatewayId --output text
igw-0d8668166f2177047
```
```text
$ aws ec2 attach-internet-gateway --region ap-northeast-2 --internet-gateway-id igw-0d8668166f2177047 --vpc-id vpc-081f0f441df9a3176
```

## 4. 라우팅 표: 바깥(0.0.0.0/0)으로 가려면 정문으로

```text
$ aws ec2 create-route-table --region ap-northeast-2 --vpc-id vpc-081f0f441df9a3176 --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=ai-sw3-2-public-rt},{Key=Project,Value=ai-sw3-2}]' --query RouteTable.RouteTableId --output text
rtb-030045cf7c1e1f501
```
```text
$ aws ec2 create-route --region ap-northeast-2 --route-table-id rtb-030045cf7c1e1f501 --destination-cidr-block 0.0.0.0/0 --gateway-id igw-0d8668166f2177047
{
    "Return": true
}
```
```text
$ aws ec2 associate-route-table --region ap-northeast-2 --route-table-id rtb-030045cf7c1e1f501 --subnet-id subnet-00b726cb9adc7993d --query AssociationId --output text
rtbassoc-04ad632e7baf5ffe0
```

## 확인

```text
$ aws ec2 describe-route-tables --region ap-northeast-2 --route-table-ids rtb-030045cf7c1e1f501 --query 'RouteTables[].Routes[].{Destination:DestinationCidrBlock,Target:GatewayId,State:State}' --output table
----------------------------------------------------
|                DescribeRouteTables               |
+--------------+---------+-------------------------+
|  Destination |  State  |         Target          |
+--------------+---------+-------------------------+
|  10.0.0.0/16 |  active |  local                  |
|  0.0.0.0/0   |  active |  igw-0d8668166f2177047  |
+--------------+---------+-------------------------+
```

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/01_network.md)
