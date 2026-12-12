# [1 network] 서버 IP 주소가 계속 바뀜
# [현상] IP 주소 변경으로 기존 SSH 접속 실패
# [확인 - 서버]
ip -br addr                            # 현재 IP 확인
ls /etc/netplan                        # 네트워크 설정 파일 확인
# [조치 - 서버]
sudo vi /etc/netplan/60-hostonly.yaml

# [60-hostonly.yaml 파일 내용]
# network:
#   version: 2
#   ethernets:
#     enp0s8:
#       dhcp4: false
#       addresses:
#         - 192.168.56.10/24

sudo chmod 600 /etc/netplan/60-hostonly.yaml
sudo netplan generate                  # 설정 문법 검사
sudo netplan try                       # 설정 적용 후 Enter
# [검증 - 서버]
ip -br addr show enp0s8                # 192.168.56.10/24 확인
# [검증 - PC]
ping -n 2 192.168.56.10                # ping 응답 확인
ssh hgd1234@192.168.56.10              # SSH 접속 확인


# [2 network] YAML 파일에 Tab 사용
# [현상] Invalid YAML ... tabs 오류 발생
# [확인 - 서버]
sudo netplan generate                  # 문법 오류 확인
# [조치 - 서버]
sudo vi /etc/netplan/60-hostonly.yaml
# :set list 입력하여 Tab 확인
# Tab 대신 공백 2칸씩 사용
sudo netplan generate                  # 문법 재검사
sudo netplan try                       # 설정 적용 후 Enter
# [검증 - 서버]
ip -br addr show enp0s8                # 고정 IP 적용 확인


# [3 network] YAML 콜론 뒤 공백 누락
# [현상] Invalid YAML ... expected ':' 오류 발생
# [확인 - 서버]
sudo netplan generate                  # 문법 오류 확인
# [조치 - 서버]
sudo vi /etc/netplan/60-hostonly.yaml
# dhcp4:false -> dhcp4: false
sudo netplan generate                  # 문법 재검사
sudo netplan try                       # 설정 적용 후 Enter
# [검증 - 서버]
ip -br addr show enp0s8                # 고정 IP 적용 확인


# [4 network] 고정 IP가 기존 IP로 돌아감
# [현상] netplan try 이후 주소가 .101로 돌아감
# [확인 - 서버]
ip -br addr show enp0s8                # 현재 IP 확인
# [조치 - 서버]
sudo netplan try                       # 설정 다시 적용
# 120초 이내에 Enter를 눌러 확정
# [검증 - 서버]
ip -br addr show enp0s8                # 192.168.56.10/24 확인
# [검증 - PC]
ping -n 2 192.168.56.10                # 연결 확인


# [5 network] netplan 설정 파일 권한 오류
# [현상] Permissions ... are too open 경고 발생
# [확인 - 서버]
ls -l /etc/netplan/60-hostonly.yaml    # 파일 권한 확인
# [조치 - 서버]
sudo chmod 600 /etc/netplan/60-hostonly.yaml
# [검증 - 서버]
ls -l /etc/netplan/60-hostonly.yaml    # -rw------- 확인
sudo netplan generate                  # 권한 경고가 없는지 확인


# [6 ssh] 접속할 때마다 비밀번호를 입력해야 함
# [현상] SSH 접속 시 매번 비밀번호를 요구함
# [확인 - PC]
ssh hgd1234@192.168.56.10              # password 요구 확인
# [조치 - PC]
ssh-keygen -t ed25519                  # 공개키 및 개인키 생성
# 교재 실습에서는 Enter 입력
# 기존 개인키가 있다면 덮어쓰지 않음
# [조치 - 서버]
mkdir -p ~/.ssh                        # SSH 폴더 생성
chmod 700 ~/.ssh                       # 폴더 권한 설정
touch ~/.ssh/authorized_keys           # 공개키 등록 파일 생성
chmod 600 ~/.ssh/authorized_keys       # 파일 권한 설정
# [조치 - PC]
type ~\.ssh\id_ed25519.pub | ssh hgd1234@192.168.56.10 "cat >> .ssh/authorized_keys"
# [검증 - 서버]
cat ~/.ssh/authorized_keys             # 공개키 등록 확인
# [검증 - PC]
ssh hgd1234@192.168.56.10              # 서버 비밀번호 없이 접속 확인


# [7 ssh] 공개키 등록 후에도 비밀번호를 요구함
# [현상] SSH 키 인증 실패
# [확인 - 서버]
ls -ld ~/.ssh                          # 폴더 권한 확인
ls -la ~/.ssh                          # 파일 이름 및 권한 확인
cat ~/.ssh/authorized_keys             # 공개키 등록 확인
# [조치 - 서버]
chmod 700 ~/.ssh                       # 폴더 권한 수정
chmod 600 ~/.ssh/authorized_keys       # 파일 권한 수정
# 파일 이름이 authorized_keys인지 확인
# [검증 - 서버]
ls -ld ~/.ssh                          # drwx------ 확인
ls -l ~/.ssh/authorized_keys           # -rw------- 확인
# [검증 - PC]
ssh hgd1234@192.168.56.10              # 비밀번호 없이 접속 확인


# [8 ssh] 비밀번호 로그인을 차단해야 함
# [현상] SSH 키 인증 외에 비밀번호 로그인도 가능함
# [확인 - PC]
ssh hgd1234@192.168.56.10              # 키 인증 성공 확인
# [확인 - 서버]
sudo grep -r PasswordAuthentication /etc/ssh/sshd_config.d/  
# 드롭인 설정 파일 내 PasswordAuthentication 항목 재귀 검색
# [조치 - 서버]
echo "PasswordAuthentication no" | sudo tee /etc/ssh/sshd_config.d/10-key-only.conf  
# 비밀번호 인증 비활성화 설정 파일 생성
sudo sshd -t && sudo systemctl reload ssh  
# sshd 설정 문법 검사 후 통과 시 SSH 데몬 설정 반영
# [검증 - PC]
ssh hgd1234@192.168.56.10              # 키 인증 성공 확인
ssh -o PubkeyAuthentication=no hgd1234@192.168.56.10  
# 공개키 인증을 끄고 비밀번호/기타 인증 차단 여부 테스트
# Permission denied (publickey) 확인
# 반드시 키 인증 성공 후 비밀번호 로그인을 차단


# [9 ssh] 비밀번호 로그인 차단 설정을 복원해야 함
# [현상] 키 전용 로그인 설정을 취소해야 함
# [확인 - 서버]
cat /etc/ssh/sshd_config.d/10-key-only.conf
# [조치 - 서버]
sudo rm /etc/ssh/sshd_config.d/10-key-only.conf
sudo sshd -t && sudo systemctl reload ssh
# [검증 - 서버]
sudo sshd -T | grep passwordauthentication
# 기존 비밀번호 인증 설정 복원 확인


# [10 ssh] 서버 지문이 변경됨
# [현상] REMOTE HOST IDENTIFICATION HAS CHANGED
# [확인 - PC]
ssh-keygen -F 192.168.56.10            # 기존 서버 정보 확인
# [확인 - 서버]
sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
# 실제 서버 지문 확인
# [조치 - PC]
# 서버 재설치 등 정상적인 지문 변경임을 확인한 후
ssh-keygen -R 192.168.56.10            # 기존 서버 지문 삭제
# [검증 - PC]
ssh hgd1234@192.168.56.10              # 재접속
# 실제 서버 지문과 일치하면 yes 입력


# [11 scp] 서버의 백업 파일을 PC로 가져와야 함
# [현상] 백업 파일이 서버에만 존재함
# [확인 - 서버]
ls -lh /data/backup                    # 백업 파일 확인
# [조치 - PC]
cd ~\Downloads                         # 다운로드 폴더 이동
scp hgd1234@192.168.56.10:/data/backup/work_*.tar.gz .
# [검증 - PC]
dir work_*                             # 다운로드 파일 확인
# 전송 결과 100% 확인


# [12 scp] PC의 파일을 서버로 보내야 함
# [현상] PC의 memo.txt를 서버에서 사용해야 함
# [확인 - PC]
Set-Content memo.txt "hello from PC"   # 테스트 파일 생성
dir memo.txt                           # 파일 존재 확인
# [조치 - PC]
scp memo.txt hgd1234@192.168.56.10:
# [검증 - 서버]
cat ~/memo.txt                         # hello from PC 확인


# [13 scp] PC의 폴더 전체를 서버로 보내야 함
# [현상] 여러 파일이 포함된 폴더를 전송해야 함
# [확인 - PC]
dir .\work                             # 전송할 폴더 확인
# [조치 - PC]
scp -r .\work hgd1234@192.168.56.10:
# [검증 - 서버]
ls -lh ~/work                          # 복사된 폴더 및 파일 확인


# [14 scp] 서버 파일 경로가 잘못됨
# [현상] No such file or directory 오류 발생
# [확인 - 서버]
ls -lh /data/backup                    # 실제 파일 경로 확인
# [조치 - PC]
scp hgd1234@192.168.56.10:/data/backup/work_*.tar.gz .
# 올바른 경로로 수정하여 다시 전송
# [검증 - PC]
dir work_*                             # 다운로드 파일 확인


# [15 scp] 파일을 전송할 디렉터리의 권한 부족
# [현상] /etc로 파일 전송 시 Permission denied 발생
# [확인 - 서버]
ls -ld /etc                            # 대상 폴더 권한 확인
# [조치 - PC]
scp memo.txt hgd1234@192.168.56.10:
# 쓰기 가능한 사용자 홈으로 전송
# 또는 /tmp로 전송
# scp memo.txt hgd1234@192.168.56.10:/tmp/
# [검증 - 서버]
ls -l ~/memo.txt                       # 파일 생성 확인
cat ~/memo.txt                         # 파일 내용 확인


# [16 network] 서버에 열린 포트를 모름
# [현상] 어떤 서비스가 연결을 기다리는지 모름
# [확인 - 서버]
sudo ss -tulpn                         # 열린 포트 전체 확인
# [조치 - 서버]
sudo ss -tulpn | grep LISTEN           # TCP 연결 대기 포트 검색
# [검증 - 서버]
sudo ss -tulpn | grep ':22'            # SSH 포트 확인
sudo ss -tulpn | grep ':8080'          # 웹 서버 포트 확인
# LISTEN       : TCP 연결 대기
# 0.0.0.0:22   : 모든 IPv4 주소의 SSH 포트
# 0.0.0.0:8080 : 모든 IPv4 주소의 웹 서버 포트
# 127.0.0.54:53: 로컬 DNS 서비스


# [17 ufw] 필요한 포트만 허용해야 함
# [현상] 불필요한 포트에도 외부 접근이 가능함
# [확인 - 서버]
sudo ss -tulpn                         # 열린 포트 확인
sudo ufw status                        # 방화벽 상태 확인
# [조치 - 서버]
sudo ufw allow OpenSSH                 # SSH 포트 먼저 허용
sudo ufw enable                        # 방화벽 활성화
# Proceed (y|n)? -> y 입력
# [검증 - 서버]
sudo ufw status                        # active, OpenSSH ALLOW 확인
# [검증 - PC]
ssh hgd1234@192.168.56.10              # SSH 접속 확인


# [18 ufw] 방화벽이 8080 포트를 차단하는지 확인
# [현상] 허용하지 않은 포트의 차단 여부를 확인해야 함
# [확인 - 서버]
sudo ufw status                        # 8080 허용 규칙 없음 확인
# [조치 - 서버]
cd ~ && python3 -m http.server 8080
# 시험용 웹 서버 실행
# [검증 - PC 브라우저]
# http://192.168.56.10:8080
# 연결 시간 초과 확인
# [검증 - 서버 다른 창]
sudo tail -1 /var/log/ufw.log          # 방화벽 차단 기록 확인
# [UFW BLOCK], DPT=8080 확인
# 실습 환경에서만 홈 디렉터리 웹 서버 사용


# [19 ufw] 차단된 8080 포트를 열어야 함
# [현상] 웹 서버는 실행 중이지만 브라우저 접속 실패
# [확인 - 서버]
sudo ss -tulpn | grep ':8080'          # 웹 서버 실행 확인
sudo ufw status                        # 8080 허용 여부 확인
# [조치 - 서버]
sudo ufw allow 8080/tcp                # 8080 포트 허용
# [검증 - 서버]
sudo ufw status                        # 8080/tcp ALLOW 확인
# [검증 - PC 브라우저]
# http://192.168.56.10:8080
# Directory listing 출력 확인


# [20 ufw] 사용이 끝난 8080 포트를 닫아야 함
# [현상] 불필요한 8080 포트가 허용되어 있음
# [확인 - 서버]
sudo ufw status numbered               # 방화벽 허용 목록 확인
# [조치 - 서버]
sudo ufw delete allow 8080/tcp         # 허용 규칙 삭제
# [검증 - 서버]
sudo ufw status                        # 8080 허용 규칙 제거 확인
# [검증 - PC 브라우저]
# http://192.168.56.10:8080
# 다시 연결 시간 초과 확인
# 검증 후 웹 서버 실행 창에서 Ctrl+C로 종료


# [21 ufw] 방화벽 활성화 후 SSH 접속 실패
# [현상] SSH 접속 시 Connection timed out 발생
# [확인 - VirtualBox 서버 창]
sudo ufw status                        # active, OpenSSH 규칙 없음
# [조치 - VirtualBox 서버 창]
sudo ufw allow OpenSSH                 # SSH 포트 허용
# Rules updated 출력 확인
# [검증 - 서버]
sudo ufw status                        # OpenSSH ALLOW 확인
# [검증 - PC]
ssh hgd1234@192.168.56.10              # SSH 로그인 성공 확인


# [22 ufw] OpenSSH 프로필 이름이 잘못됨
# [현상] Could not find a profile 오류 발생
# [확인 - 서버]
sudo ufw app list                      # 사용 가능한 프로필 확인
# [조치 - 서버]
sudo ufw allow OpenSSH                 # 정확한 대소문자로 입력
# openssh -> OpenSSH
# [검증 - 서버]
sudo ufw status                        # active 상태에서 OpenSSH ALLOW 확인
# [검증 - PC]
ssh hgd1234@192.168.56.10              # SSH 접속 확인