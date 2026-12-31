#!/usr/bin/env bash
# [CloudShell] 지우기 전 기록: 직접 만든 것과 따라 생긴 것을 나누어 조회하고, 22번이 다른 곳에서는 막히는지 본다.
source "$(dirname "$0")/../lib.sh"
load_state; [ -n "${IID:-}" ] || stop "서버가 없습니다. 02_server.sh부터 실행하세요."
start_log 04_inventory "지우기 전 자원 목록과 22번 제한 확인"
R="--region $REGION"; IN="--filters Name=vpc-id,Values=$VPC"
section "내 이름표(Project=$PROJECT)가 붙은 것: 직접 만듦"
run "aws ec2 describe-tags $R --filters Name=key,Values=Project Name=value,Values=$PROJECT --query 'Tags[].[ResourceType,ResourceId]' --output table"
section "VPC와 함께 따라 생긴 것"
run "aws ec2 describe-route-tables $R $IN Name=association.main,Values=true --query 'RouteTables[].RouteTableId' --output text"
run "aws ec2 describe-security-groups $R $IN Name=group-name,Values=default --query 'SecurityGroups[].[GroupId,GroupName]' --output text"
run "aws ec2 describe-network-acls $R $IN --query 'NetworkAcls[].[NetworkAclId,IsDefault]' --output text"
section "서버와 함께 따라 생긴 것 (네트워크 인터페이스와 공인 IP)"
run "aws ec2 describe-network-interfaces $R $IN --query 'NetworkInterfaces[].[NetworkInterfaceId,PrivateIpAddress,Association.PublicIp]' --output text"
section "CloudShell(내 노트북이 아닌 곳)에서 문 두드리기"
IP="$(aws ec2 describe-instances $R --instance-ids "$IID" --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)"
run "curl -sS -m 10 -o /dev/null -w '%{http_code}\n' http://$IP/health"
if run "timeout 5 bash -c '</dev/tcp/$IP/22'"; then say "❌ 22번이 다른 곳에도 열려 있습니다."
else say "✅ 22번은 다른 곳에서 열리지 않습니다. (124 = 5초 동안 답이 없음)"; fi
finish
