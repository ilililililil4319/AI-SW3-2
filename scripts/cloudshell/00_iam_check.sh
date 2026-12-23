#!/usr/bin/env bash
# [CloudShell] 요구사항 4: 최소 권한 확인. 되어야 할 것은 되고, 안 되어야 할 것은 거절되는지 본다.
source "$(dirname "$0")/../lib.sh"
start_log 00_iam_check "IAM 최소 권한 확인"
section "지금 접속한 사용자"
run 'aws sts get-caller-identity' || stop "로그인 정보를 확인하지 못했습니다."
[[ "$(aws sts get-caller-identity --query Arn --output text)" == *:user/* ]] || stop "IAM 사용자로 로그인하세요."
section "허용: 서울 리전의 EC2와 VPC 조회"
run "aws ec2 describe-vpcs --region $REGION --query 'length(Vpcs)'" || stop "실습에 필요한 권한이 없습니다. 정책을 확인하세요."
wide=0
deny() {
  section "거절되어야 정상: $1"
  if run "$2"; then say "❌ 허용되었습니다. 권한이 너무 넓습니다."; wide=1; return; fi
  if tail -5 "$LOG_FILE" | grep -Eq 'AccessDenied|UnauthorizedOperation|not authorized'; then say "✅ 권한이 없어서 거절되었습니다."
  else say "❌ 권한이 아닌 다른 이유로 실패했습니다."; wide=1; fi
}
deny "S3" 'aws s3api list-buckets'
deny "RDS" "aws rds describe-db-instances --region $REGION"
deny "다른 리전(버지니아)" 'aws ec2 describe-vpcs --region us-east-1'
deny "IAM 사용자 목록" 'aws iam list-users'
[ "$wide" = 0 ] || stop "❌ 줄을 확인하세요."
finish
