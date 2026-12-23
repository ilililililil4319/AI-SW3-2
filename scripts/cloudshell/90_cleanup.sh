#!/usr/bin/env bash
# [CloudShell] 요구사항 6: 만든 자원만 순서대로 지우고 다시 조회한다. 기록해 둔 식별자 말고는 지우지 않는다.
source "$(dirname "$0")/../lib.sh"
load_state; R="--region $REGION"
echo "지울 것: 서버 ${IID:-없음}, 키 ${KEYPAIR:-없음}, 보안 그룹 ${SG:-없음}, 게이트웨이 ${IGW:-없음}, 서브넷 ${SUBNET:-없음}, 라우팅 표 ${RTB:-없음}, VPC ${VPC:-없음}"
echo "되돌릴 수 없습니다. 캡처와 로그를 모두 옮겼나요?"
read -rp "지우려면 delete 를 입력하세요: " answer
[ "$answer" = delete ] || stop "아무것도 지우지 않았습니다."
start_log 90_cleanup "자원 정리"
gone() { # gone '명령': 지운다. 이미 없으면 넘어간다.
  run "$1" && return
  tail -4 "$LOG_FILE" | grep -q NotFound || stop "지우지 못했습니다. 오류를 읽고 다시 실행하세요. (이미 지운 것은 넘어갑니다)"
}
if [ -n "${IID:-}" ]; then
  section "1. 서버 종료 (디스크도 함께 삭제)"
  gone "aws ec2 terminate-instances $R --instance-ids $IID --query 'TerminatingInstances[].CurrentState.Name' --output text"
  run "aws ec2 wait instance-terminated $R --instance-ids $IID" || stop "아직 종료되지 않았습니다. 잠시 뒤 다시 실행하세요."
fi
section "2. 키페어, 보안 그룹"
[ -z "${KEYPAIR:-}" ] || gone "aws ec2 delete-key-pair $R --key-name $PROJECT --query Return"
[ -z "${SG:-}" ] || gone "aws ec2 delete-security-group $R --group-id $SG --query Return"
section "3. 인터넷 게이트웨이 떼고 삭제"
if [ -n "${IGW:-}" ]; then
  at="$(aws ec2 describe-internet-gateways $R --filters "Name=internet-gateway-id,Values=$IGW" --query 'InternetGateways[].Attachments[].VpcId' --output text)" || stop "조회 실패"
  [ -z "$at" ] || gone "aws ec2 detach-internet-gateway $R --internet-gateway-id $IGW --vpc-id $VPC"
  gone "aws ec2 delete-internet-gateway $R --internet-gateway-id $IGW"
fi
section "4. 서브넷, 라우팅 표, VPC"
[ -z "${ASSOC:-}" ] || gone "aws ec2 disassociate-route-table $R --association-id $ASSOC"
[ -z "${SUBNET:-}" ] || gone "aws ec2 delete-subnet $R --subnet-id $SUBNET"
[ -z "${RTB:-}" ] || gone "aws ec2 delete-route-table $R --route-table-id $RTB"
[ -z "${VPC:-}" ] || gone "aws ec2 delete-vpc $R --vpc-id $VPC"

section "5. 다시 조회"
left=0
zero() { # zero 이름 명령: 0이어야 정상
  local n; run "$2"; n="$(eval "$2" 2>/dev/null)"
  if [ "$n" = 0 ]; then say "✅ $1: 0개"; else say "❌ $1: ${n:-조회 실패}"; left=1; fi
}
if [ -n "${IID:-}" ]; then run "aws ec2 describe-instances $R --filters Name=instance-id,Values=$IID --query 'Reservations[].Instances[].[InstanceId,State.Name]' --output text"; fi
zero "꺼지지 않은 EC2" "aws ec2 describe-instances $R --filters Name=instance-state-name,Values=pending,running,stopping,stopped --query 'length(Reservations[].Instances[])'"
zero "EBS 볼륨" "aws ec2 describe-volumes $R --query 'length(Volumes)'"
zero "Elastic IP" "aws ec2 describe-addresses $R --query 'length(Addresses)'"
zero "NAT Gateway" "aws ec2 describe-nat-gateways $R --filter Name=state,Values=pending,available,deleting --query 'length(NatGateways)'"
zero "키페어" "aws ec2 describe-key-pairs $R --query 'length(KeyPairs)'"
for pair in "인터넷 게이트웨이:describe-internet-gateways:InternetGateways" "서브넷:describe-subnets:Subnets" "라우팅 표:describe-route-tables:RouteTables" "보안 그룹:describe-security-groups:SecurityGroups" "VPC:describe-vpcs:Vpcs"; do
  IFS=: read -r name cmd key <<<"$pair"
  zero "실습용 $name" "aws ec2 $cmd $R --filters Name=tag:Project,Values=$PROJECT --query 'length($key)'"
done
[ "$left" = 0 ] || stop "남은 것이 있습니다. ❌ 줄을 확인하세요."
mv "$STATE" "$STATE.deleted"
finish
