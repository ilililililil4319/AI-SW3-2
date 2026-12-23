#!/usr/bin/env bash
# [CloudShell] 요구사항 2, 3: 보안 그룹과 EC2.  노트북의 scripts/local/01_prepare.sh가 알려 준 줄을 붙여 넣는다.
source "$(dirname "$0")/../lib.sh"
MYIP="${1:-}"; PUB="${2:-}"
[[ "$MYIP" =~ ^[0-9]+(\.[0-9]+){3}$ && "$PUB" =~ ^ssh-ed25519\ [A-Za-z0-9+/=]+$ ]] || stop "노트북에서 scripts/local/01_prepare.sh를 실행하고, 나온 줄을 그대로 붙여 넣으세요."
load_state
[ -z "${IID:-}" ] || stop "서버를 이미 만들었습니다: $IID"
start_log 02_server "보안 그룹과 서버 만들기"
R="--region $REGION"
section "1. 보안 그룹: 서버 앞 문지기"
if [ -z "${SG:-}" ]; then
  make SG "aws ec2 create-security-group $R --vpc-id $VPC --group-name $PROJECT-web --description web-and-my-ssh --tag-specifications $(tags security-group web) --query GroupId --output text"
  run "aws ec2 authorize-security-group-ingress $R --group-id $SG --protocol tcp --port 80 --cidr 0.0.0.0/0 --query Return" || stop "80번 규칙 실패"
  run "aws ec2 authorize-security-group-ingress $R --group-id $SG --protocol tcp --port 443 --cidr 0.0.0.0/0 --query Return" || stop "443번 규칙 실패"
  run "aws ec2 authorize-security-group-ingress $R --group-id $SG --protocol tcp --port 22 --cidr $MYIP/32 --query Return" || stop "22번 규칙 실패"
fi
run "aws ec2 describe-security-group-rules $R --filters Name=group-id,Values=$SG --query 'SecurityGroupRules[?IsEgress==\`false\`].{Port:FromPort,To:ToPort,Protocol:IpProtocol,Source:CidrIpv4}' --output table"
printf '%s\n' "$PUB" > "$HOME/.ai-sw3-2.pub"
section "2. 공개 키 등록 (비밀 키는 내 노트북에만 있음)"
[ -n "${KEYPAIR:-}" ] || make KEYPAIR "aws ec2 import-key-pair $R --key-name $PROJECT --public-key-material fileb://$HOME/.ai-sw3-2.pub --tag-specifications $(tags key-pair key) --query KeyPairId --output text"
section "3. Ubuntu 24.04 이미지 찾기 (만든 곳: Canonical 099720109477)"
make AMI "aws ec2 describe-images $R --owners 099720109477 --filters 'Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*' Name=state,Values=available --query 'sort_by(Images,&CreationDate)[-1].ImageId' --output text"
[[ "$AMI" == ami-* ]] || stop "이미지를 찾지 못했습니다: $AMI"
section "4. 서버 시작"
make IID "aws ec2 run-instances $R --image-id $AMI --instance-type t3.micro --count 1 --key-name $PROJECT --subnet-id $SUBNET --security-group-ids $SG --credit-specification CpuCredits=standard --metadata-options HttpTokens=required --block-device-mappings 'DeviceName=/dev/sda1,Ebs={VolumeSize=8,VolumeType=gp3,DeleteOnTermination=true}' --tag-specifications $(tags instance server) $(tags volume disk) --query 'Instances[0].InstanceId' --output text"
run "aws ec2 wait instance-status-ok $R --instance-ids $IID" || stop "서버가 아직 준비되지 않았습니다. 콘솔에서 상태를 확인하세요."
section "확인"
run "aws ec2 describe-instances $R --instance-ids $IID --query 'Reservations[].Instances[].{Id:InstanceId,Type:InstanceType,State:State.Name,PublicIp:PublicIpAddress,PrivateIp:PrivateIpAddress,Launch:LaunchTime}' --output table"
run "aws ec2 describe-volumes $R --filters Name=attachment.instance-id,Values=$IID --query 'Volumes[].{Id:VolumeId,GiB:Size,Type:VolumeType,Created:CreateTime}' --output table"
make VOL "aws ec2 describe-volumes $R --filters Name=attachment.instance-id,Values=$IID --query 'Volumes[0].VolumeId' --output text"
finish
