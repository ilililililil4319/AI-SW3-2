# IAM 최소 권한 확인

실행 시각: 2026-12-30 15:51:28 UTC (한국 시간은 +9시간)

## 지금 접속한 사용자

```text
$ aws sts get-caller-identity
{
    "UserId": "AIDA****",
    "Account": "4149****4825",
    "Arn": "arn:aws:iam::4149****4825:user/sw3-user"
}
```

## 허용: 서울 리전의 EC2와 VPC 조회

```text
$ aws ec2 describe-vpcs --region ap-northeast-2 --query 'length(Vpcs)'
1
```

## 거절되어야 정상: S3

```text
$ aws s3api list-buckets

aws: [ERROR]: An error occurred (AccessDenied) when calling the ListBuckets operation: User: arn:aws:iam::4149****4825:user/sw3-user is not authorized to perform: s3:ListAllMyBuckets because no identity-based policy allows the s3:ListAllMyBuckets action
[종료 코드 254]
```
✅ 권한이 없어서 거절되었습니다.

## 거절되어야 정상: RDS

```text
$ aws rds describe-db-instances --region ap-northeast-2

aws: [ERROR]: An error occurred (AccessDenied) when calling the DescribeDBInstances operation: User: arn:aws:iam::4149****4825:user/sw3-user is not authorized to perform: rds:DescribeDBInstances on resource: arn:aws:rds:ap-northeast-2:4149****4825:db:* because no identity-based policy allows the rds:DescribeDBInstances action
[종료 코드 254]
```
✅ 권한이 없어서 거절되었습니다.

## 거절되어야 정상: 다른 리전(버지니아)

```text
$ aws ec2 describe-vpcs --region us-east-1

aws: [ERROR]: An error occurred (UnauthorizedOperation) when calling the DescribeVpcs operation: You are not authorized to perform this operation. User: arn:aws:iam::4149****4825:user/sw3-user is not authorized to perform: ec2:DescribeVpcs because no identity-based policy allows the ec2:DescribeVpcs action. Go to https://us-east-1.console.aws.amazon.com/iam/home?region=us-east-1#/authorization-details/**** for complete details, or call the GetRequestAuthorizationDetails API with the following authorization id: ****
[종료 코드 254]
```
✅ 권한이 없어서 거절되었습니다.

## 거절되어야 정상: IAM 사용자 목록

```text
$ aws iam list-users

aws: [ERROR]: An error occurred (AccessDenied) when calling the ListUsers operation: User: arn:aws:iam::4149****4825:user/sw3-user is not authorized to perform: iam:ListUsers on resource: arn:aws:iam::4149****4825:user/ because no identity-based policy allows the iam:ListUsers action. Go to https://us-east-1.console.aws.amazon.com/iam/home?region=us-east-1#/authorization-details/**** for complete details, or call the GetRequestAuthorizationDetails API with the following authorization id: ****
[종료 코드 254]
```
✅ 권한이 없어서 거절되었습니다.

완료! 이 화면을 복사해서 전달하세요. (저장 위치: ~/sw3-2-logs/00_iam_check.md)
