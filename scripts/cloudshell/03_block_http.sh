#!/usr/bin/env bash
# [CloudShell] 트러블슈팅 실습: 80번 문을 일부러 닫았다가(close) 다시 연다(open).
source "$(dirname "$0")/../lib.sh"
load_state; [ -n "${SG:-}" ] || stop "보안 그룹이 없습니다. 02_server.sh부터 실행하세요."; R="--region $REGION"
case "${1:-}" in
  close) verb=revoke; word="닫기" ;;
  open) verb=authorize; word="열기" ;;
  *) stop "뒤에 close 또는 open을 적으세요." ;;
esac
start_log "03_block_http_$1" "80번 규칙 $word"
section "규칙 바꾸기"
run "aws ec2 $verb-security-group-ingress $R --group-id $SG --protocol tcp --port 80 --cidr 0.0.0.0/0 --query Return" || stop "바꾸지 못했습니다."
section "지금 열린 문"
run "aws ec2 describe-security-group-rules $R --filters Name=group-id,Values=$SG --query 'SecurityGroupRules[?IsEgress==\`false\`].{Port:FromPort,Source:CidrIpv4}' --output table"
finish
