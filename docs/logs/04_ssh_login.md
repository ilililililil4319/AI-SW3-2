# SSH로 서버에 접속

접속 시각: 2026-12-31 13:40:44 UTC (한국 시간은 +9시간). 노트북 터미널 화면의 글자를 옮겼습니다. 화면: [ssh-login.png](../screenshots/ssh-login.png)

노트북 이름과 내 IP의 뒤 두 칸은 가렸습니다.

## 노트북에서 서버로 들어가기

```text
노트북:~/codyssey/본과정/AI-SW3-2$ ssh -i ~/.ssh/ai-sw3-2 ubuntu@13.125.7.27
Welcome to Ubuntu 24.04.5 LTS (GNU/Linux 7.0.0-1021-aws x86_64)

 System information as of Thu Dec 31 13:40:44 UTC 2026
  Usage of /:   32.9% of 6.71GB   Users logged in:       1
  Memory usage: 27%               IPv4 address for ens5: 10.0.1.142

Last login: Thu Dec 31 13:25:05 2026 from 49.169.xxx.xxx
ubuntu@ip-10-0-1-142:~$ curl -i http://localhost/health
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)

OK
```

✅ SSH 접속 성공: 줄 앞이 노트북에서 `ubuntu@ip-10-0-1-142`(EC2의 사설 IP `10.0.1.142`)로 바뀌었습니다.

처음 접속한 때는 `Last login`에 나온 13:25:05 UTC입니다. 접속한 곳은 보안 그룹이 허용한 내 IP입니다. 다른 곳에서는 막혔습니다. ([14_inventory.md](14_inventory.md))
