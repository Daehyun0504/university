# [1 samba] Windows에서 서버 폴더를 직접 사용하고 싶음
# [현상] 파일을 수정할 때마다 scp로 다운로드 및 업로드해야 함
# [확인 - 서버]
dpkg -l samba                           # Samba 설치 여부 확인
systemctl status smbd                   # Samba 서비스 상태 확인
# [조치 - 서버]
sudo apt update                         # 패키지 목록 갱신
sudo apt install -y samba               # Samba 설치
sudo mkdir -p /srv/share                # 공유 폴더 생성
sudo chown hgd1234:hgd1234 /srv/share   # 공유 폴더 소유자 변경
sudo vi /etc/samba/smb.conf             # Samba 설정 파일 수정

# [smb.conf 파일 맨 아래에 추가할 내용]
# [share]
#     path = /srv/share
#     read only = no
#     valid users = hgd1234

testparm -s                            # Samba 설정 검사
sudo systemctl restart smbd            # 변경된 설정 적용
sudo smbpasswd -a hgd1234              # Samba 전용 계정 및 암호 생성
sudo ufw allow Samba                   # Samba 방화벽 허용
# [검증 - 서버]
systemctl status smbd                  # active (running) 확인
sudo ss -tlnp | grep smbd              # 139, 445번 LISTEN 확인
sudo pdbedit -L                        # Samba 계정 목록 확인
sudo ufw status                        # Samba ALLOW 확인
# [검증 - PC]
# Windows 탐색기 주소창에 다음 주소 입력
# \\192.168.56.10\share
# 사용자 이름 : hgd1234
# 암호 : smbpasswd로 설정한 Samba 암호
# from-pc.txt 파일 생성
# [검증 - 서버]
ls -l /srv/share                       # from-pc.txt 생성 확인


# [2 samba] Samba 서비스가 꺼져 있음
# [현상] Windows 탐색기에서 공유 폴더에 접속할 수 없음
# [현상] 오류 코드 0x80070035
# [확인 - 서버]
systemctl status smbd                  # inactive (dead), disabled 확인
sudo journalctl -u smbd -n 3 --no-pager
                                       # 서비스 종료 기록 확인
sudo ss -tlnp | grep 445               # 445번 LISTEN 여부 확인
# [조치 - 서버]
sudo systemctl enable --now smbd       # 즉시 실행 및 부팅 시 자동 실행
# [검증 - 서버]
systemctl status smbd                  # active (running), enabled 확인
sudo ss -tlnp | grep 445               # 445번 LISTEN 확인
# [검증 - PC]
# \\192.168.56.10\share
# 공유 폴더 정상 접속 확인


# [3 samba] 방화벽 때문에 공유 폴더에 접속할 수 없음
# [현상] smbd는 정상 실행 중이지만 Windows에서 접속 실패
# [확인 - 서버]
systemctl status smbd                  # active (running) 확인
sudo ss -tlnp | grep 445               # 445번 LISTEN 확인
sudo ufw status                        # Samba 허용 규칙 없음 확인
# [조치 - 서버]
sudo ufw allow Samba                   # Samba 관련 포트 허용
# [검증 - 서버]
sudo ufw status                        # Samba ALLOW 확인
# [검증 - PC - PowerShell]
Test-NetConnection 192.168.56.10 -Port 445
                                       # TcpTestSucceeded : True 확인
# Windows 탐색기에서 접속 확인
# \\192.168.56.10\share


# [4 samba] 사용자 이름 또는 암호가 틀렸다는 오류 발생
# [현상] 리눅스 계정과 암호를 입력해도 Samba 로그인 실패
# [확인 - 서버]
id hgd1234                             # 리눅스 계정 존재 확인
sudo pdbedit -L                        # Samba 계정 등록 여부 확인
# [조치 - 서버]
sudo smbpasswd -a hgd1234              # Samba 계정 및 암호 생성
# New SMB password 입력
# Retype new SMB password 입력
# Added user hgd1234 확인
# [검증 - 서버]
sudo pdbedit -L                        # hgd1234 계정 확인
# [검증 - PC]
# \\192.168.56.10\share
# Samba 전용 암호로 로그인 확인
# Samba 암호는 리눅스 암호와 별도로 관리됨


# [5 samba] 공유 폴더는 열리지만 파일을 만들 수 없음
# [현상] Windows 탐색기에서 공유 폴더 읽기는 가능하지만 쓰기 실패
# [확인 - 서버]
ls -ld /srv/share                      # 공유 폴더 소유자 확인
testparm -s                            # 공유 폴더 설정 확인
grep -A 4 '^\[share\]' /etc/samba/smb.conf
                                       # [share] 설정 확인
# read only = yes 또는 폴더 소유자가 root인지 확인
# [조치 - 서버]
sudo chown hgd1234:hgd1234 /srv/share   # 폴더 소유자 변경
sudo vi /etc/samba/smb.conf             # 공유 설정 수정

# [smb.conf 파일 내용]
# [share]
#     path = /srv/share
#     read only = no
#     valid users = hgd1234

testparm -s                            # 설정 검사
sudo systemctl restart smbd            # 변경된 설정 적용
# [검증 - 서버]
ls -ld /srv/share                      # hgd1234 소유 확인
testparm -s                            # read only = No 확인
# [검증 - PC]
# 공유 폴더에서 from-pc.txt 파일 생성
# [검증 - 서버]
ls -l /srv/share                       # from-pc.txt 생성 확인


# [6 samba] Samba 설정 파일에 오타가 있음
# [현상] testparm 실행 시 Unknown parameter 오류 발생
# [현상] 서비스는 정상 실행되지만 공유 폴더에 쓰기 불가능
# [확인 - 서버]
systemctl status smbd                  # active (running) 확인
testparm -s                            # 잘못된 설정 항목 확인
# Unknown parameter encountered: "read onyl"
# Ignoring unknown parameter "read onyl"
# Loaded services file OK.
# OK가 출력되어도 잘못된 설정은 무시될 수 있음
# [조치 - 서버]
sudo vi /etc/samba/smb.conf             # 설정 오타 수정
# read onyl = no -> read only = no
testparm -s                            # Unknown parameter 없어졌는지 확인
sudo systemctl restart smbd            # 수정된 설정 적용
# [검증 - 서버]
systemctl status smbd                  # active (running) 확인
testparm -s                            # read only = No 확인
# [검증 - PC]
# 공유 폴더에서 새 파일 생성 확인
# read only 기본값은 yes이므로 오타가 있으면 쓰기가 막힐 수 있음


# [7 samba] 잘못 수정한 Samba 설정을 복구해야 함
# [현상] smb.conf 수정 후 공유 폴더가 정상 동작하지 않음
# [설정 변경 전 백업]
sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bak
                                       # 기존 설정 파일 백업
# [확인 - 서버]
testparm -s                            # 설정 오류 확인
ls -l /etc/samba/smb.conf*              # 백업 파일 존재 확인
diff /etc/samba/smb.conf.bak /etc/samba/smb.conf
                                       # 변경된 내용 확인
# [조치 - 서버]
sudo cp /etc/samba/smb.conf.bak /etc/samba/smb.conf
                                       # 기존 설정 파일 복원
testparm -s                            # 복원된 설정 검사
sudo systemctl restart smbd            # 복원된 설정 적용
# [검증 - 서버]
systemctl status smbd                  # active (running) 확인
testparm -s                            # 설정 정상 확인
# [검증 - PC]
# \\192.168.56.10\share
# 공유 폴더 접속 및 파일 생성 확인


# ============================================================
# ② NFS - 리눅스끼리 파일 공유
# ============================================================

# [8 nfs] 여러 리눅스 서버에서 동일한 폴더를 사용해야 함
# [현상] 서버마다 파일을 복사하여 서로 다른 버전의 파일을 사용함
# [확인 - 서버]
dpkg -l nfs-kernel-server              # NFS 설치 여부 확인
systemctl status nfs-server            # NFS 서비스 상태 확인
# [조치 - 서버]
sudo apt install -y nfs-kernel-server  # NFS 서버 설치
sudo mkdir -p /srv/nfs                 # 공유할 폴더 생성
sudo chown hgd1234:hgd1234 /srv/nfs     # 폴더 소유자 변경
sudo vi /etc/exports                   # NFS 공유 설정 파일 수정

# [/etc/exports 파일 맨 아래에 추가할 내용]
# /srv/nfs 192.168.56.0/24(rw,sync,no_subtree_check)

sudo exportfs -ra                      # 변경된 공유 설정 적용
# [조치 - 클라이언트]
# 별도 리눅스 클라이언트라면 nfs-common 설치 필요
# sudo apt install -y nfs-common
sudo mkdir -p /mnt/nfs                 # 마운트할 폴더 생성
sudo mount 192.168.56.10:/srv/nfs /mnt/nfs
                                       # 서버 공유 폴더 마운트
# [검증 - 서버]
systemctl status nfs-server            # active (exited) 확인
sudo exportfs -v                       # 공유 폴더 및 허용 IP 확인
# [검증 - 클라이언트]
df -h | grep nfs                       # NFS 마운트 확인
touch /mnt/nfs/hello.txt               # 공유 폴더에 파일 생성
# [검증 - 서버]
ls -l /srv/nfs                         # hello.txt 생성 확인
# 교재에서는 동일한 VM이 서버와 클라이언트 역할을 모두 수행함
# nfs-server의 active (exited)는 정상 상태임


# [9 nfs] NFS 공유 폴더 마운트 시 접근 거부 발생
# [현상] mount.nfs: access denied by server
# [확인 - 서버]
systemctl status nfs-server            # NFS 서비스 상태 확인
sudo exportfs -v                       # 공유 허용 IP 확인
cat /etc/exports                       # 공유 설정 확인
# 잘못된 설정 : 192.168.65.0/24
# 올바른 설정 : 192.168.56.0/24
# [조치 - 서버]
sudo vi /etc/exports                   # 허용 IP 대역 수정

# [/etc/exports 파일 내용]
# /srv/nfs 192.168.56.0/24(rw,sync,no_subtree_check)

sudo exportfs -ra                      # 변경된 설정 적용
# [조치 - 클라이언트]
sudo mount 192.168.56.10:/srv/nfs /mnt/nfs
                                       # NFS 마운트 재시도
# [검증 - 서버]
sudo exportfs -v                       # 192.168.56.0/24 확인
# [검증 - 클라이언트]
df -h | grep nfs                       # NFS 마운트 성공 확인
# IP 주소와 옵션 괄호 사이에는 공백을 넣지 않음


# [10 nfs] 마운트할 폴더가 존재하지 않음
# [현상] mount point /mnt/nfs does not exist
# [확인 - 클라이언트]
ls -ld /mnt/nfs                        # 마운트할 폴더 존재 확인
# No such file or directory
# [조치 - 클라이언트]
sudo mkdir -p /mnt/nfs                 # 마운트할 폴더 생성
sudo mount 192.168.56.10:/srv/nfs /mnt/nfs
                                       # NFS 공유 폴더 마운트
# [검증 - 클라이언트]
df -h | grep nfs                       # 마운트 성공 확인
ls -l /mnt/nfs                         # 서버 공유 파일 확인


# [11 nfs] sudo로 파일을 생성해도 Permission denied 발생
# [현상] 일반 계정은 파일 생성 가능하지만 sudo 사용 시 실패
# [확인 - 클라이언트]
sudo touch /mnt/nfs/root.txt           # Permission denied 발생 확인
# [확인 - 서버]
sudo exportfs -v                       # root_squash 옵션 확인
ls -ld /srv/nfs                        # 공유 폴더 소유자 확인
# [조치 - 클라이언트]
touch /mnt/nfs/hello.txt               # sudo 없이 일반 계정으로 생성
# [검증 - 서버]
ls -l /srv/nfs                         # hello.txt 생성 확인
# root_squash는 정상적인 NFS 보안 기능임
# 클라이언트의 root 권한을 nobody 등의 익명 계정으로 변환함
# 일반 계정으로 파일을 생성할 수 있다면 고장이 아님
# 해결 목적으로 root_squash를 해제하지 않음


# [12 nfs] 일반 계정과 sudo 모두 파일 생성 불가능
# [현상] /mnt/nfs에 새 파일을 만들 수 없음
# [현상] touch 및 sudo touch 모두 Permission denied 발생
# [PDF 62~63페이지 시험 예시 문제]
# [확인 - 서버]
ls -ld /srv/nfs                        # 소유자가 root root인지 확인
sudo exportfs -v                       # rw 및 root_squash 확인
# [조치 - 서버]
sudo chown hgd1234:hgd1234 /srv/nfs     # 공유 폴더 소유자 변경
# [검증 - 클라이언트]
touch /mnt/nfs/a.txt                   # 일반 계정으로 파일 생성
# [검증 - 서버]
ls -ld /srv/nfs                        # hgd1234 소유 확인
ls -l /srv/nfs                         # a.txt 생성 확인
# root_squash는 그대로 유지함
# 서버와 클라이언트의 사용자 UID가 일치하는 교재 환경 기준


# [13 nfs] 재부팅하면 NFS 마운트가 해제됨
# [현상] 재부팅 후 /mnt/nfs에서 서버 파일을 볼 수 없음
# [확인 - 클라이언트]
df -h | grep nfs                       # NFS 마운트 상태 확인
cat /etc/fstab                         # 자동 마운트 설정 확인
# [조치 - 클라이언트]
sudo cp /etc/fstab /etc/fstab.bak      # 기존 설정 파일 백업
sudo vi /etc/fstab                     # 부팅 시 자동 마운트 설정

# [/etc/fstab 파일 맨 아래에 추가할 내용]
# 192.168.56.10:/srv/nfs /mnt/nfs nfs defaults,_netdev,nofail 0 0

sudo umount /mnt/nfs                   # 기존 마운트 해제
# 이미 마운트가 해제되어 있다면 umount 생략
sudo systemctl daemon-reload           # 변경된 fstab 설정 반영
sudo mount -a                          # fstab 설정으로 마운트
# [검증 - 클라이언트]
df -h | grep nfs                       # NFS 마운트 확인
ls -l /mnt/nfs                         # 공유 파일 확인
# mount -a 실행 시 오류 없이 종료되는지 확인
# _netdev : 네트워크가 필요한 파일시스템
# nofail  : 마운트 실패 시에도 부팅 진행


# [14 service] journalctl 실행 시 기록이 나오지 않음
# [현상] -- No entries -- 출력
# [확인 - 서버]
systemctl list-units --type=service --all # 실제 서비스 이름 확인
systemctl status smbd                     # 서비스 존재 및 상태 확인
# [조치 - 서버]
sudo journalctl -u smbd -n 20 --no-pager  # 올바른 서비스 이름으로 조회
sudo journalctl -u smbd --since today     # 오늘 발생한 기록 확인
# [검증 - 서버]
sudo journalctl -u smbd -n 3 --no-pager   # 올바른 서비스 이름으로 조회
# 서비스 이름 또는 조회 시간이 잘못되었는지 확인
# 실제 기록이 없는 경우에도 No entries가 출력될 수 있음


# [15 logrotate] 로그 파일이 계속 쌓여 저장 공간이 부족해짐
# [현상] access.log, error.log 등의 기록 파일 크기가 계속 증가함
# [확인 - 서버]
ls -lh /var/log/apache2                # 로그 파일 및 크기 확인
sudo du -sh /var/log/apache2           # 로그 폴더 전체 크기 확인
cat /etc/logrotate.d/apache2           # 로그 순환 설정 확인
# [조치 - 서버]
sudo vi /etc/logrotate.d/apache2       # 필요한 경우 순환 설정 수정

# [/etc/logrotate.d/apache2 주요 설정 내용]
# /var/log/apache2/*.log {
#     daily
#     rotate 14
#     compress
#     delaycompress
#     ...
# }

# ... 부분은 교재에서 생략한 기존 설정이므로 그대로 입력하지 않음
# 기존 설정의 나머지 항목은 유지함

sudo logrotate -d /etc/logrotate.conf  # 설정 검사 및 모의 실행
# [검증 - 서버]
ls -lh /var/log/apache2                # 순환된 로그 파일 확인
# access.log       : 현재 기록
# access.log.1     : 이전 기록
# access.log.2.gz  : 압축된 과거 기록
# daily            : 매일 로그 순환
# rotate 14        : 이전 로그 최대 14개 유지
# compress         : 과거 로그 압축
# delaycompress    : 가장 최근 순환 로그는 압축하지 않음
# 실제 로그 순환은 실행 조건이 충족된 후 발생함


# [16 smtp] mail 명령어가 존재하지 않음
# [현상] Command 'mail' not found
# [확인 - 서버]
which mail                             # mail 명령어 존재 확인
dpkg -l mailutils                      # mailutils 설치 여부 확인
# [조치 - 서버]
sudo apt install -y mailutils          # mail 명령어 설치
# [검증 - 서버]
which mail                             # mail 실행 파일 경로 확인
dpkg -l mailutils                      # ii 상태 확인
mail --version                         # mail 버전 확인
# mailutils : 메일 작성 및 전송 명령어 제공
# postfix   : 메일을 전달하는 서버 프로그램


# [17 smtp] 서버 계정끼리 메일을 주고받고 싶음
# [현상] 서버에 메일을 전달할 프로그램이 설치되지 않음
# [확인 - 서버]
dpkg -l postfix mailutils              # 패키지 설치 여부 확인
systemctl status postfix               # Postfix 서비스 상태 확인
# [조치 - 서버]
sudo apt install -y postfix mailutils  # 메일 서버 및 명령어 설치

# [Postfix 설치 중 설정 창]
# General mail configuration type : Internet Site
# System mail name                : linux-01
# 시스템 이름은 교재 환경의 기존 이름을 유지함

sudo adduser kim1234                   # 받는 사람 계정 생성
# 연습용 리눅스 암호 설정
echo "hi from hgd1234" | mail -s "hello" kim1234
                                       # 제목 hello로 메일 전송
# [검증 - 서버]
systemctl status postfix               # Postfix 서비스 활성화 확인
sudo ss -tlnp | grep :25               # SMTP 25번 LISTEN 확인
sudo ls -l /var/mail                   # kim1234 우체통 생성 확인
sudo grep kim1234 /var/log/mail.log    # status=sent 확인
mailq                                  # Mail queue is empty 확인


# [18 smtp] Postfix 설치 중 파란 설정 창이 나타남
# [현상] apt install postfix 실행 중 설정 유형을 선택하라고 함
# [확인 - 서버]
# General mail configuration type 설정 창 확인
# 오류가 아니라 Postfix 초기 설정 과정임
# [조치 - 서버]
# Internet Site 선택
# System mail name : linux-01
# 기존 시스템 이름을 유지하고 Enter
# [검증 - 서버]
systemctl status postfix               # 서비스 활성화 확인
postconf myhostname mydestination      # 메일 서버 이름 및 목적지 확인
sudo ss -tlnp | grep :25               # 25번 LISTEN 확인
# myhostname = linux-01
# mydestination에 linux-01 및 localhost 포함 확인


# [19 smtp] SMTP 서버에 직접 접속하여 메일을 보내야 함
# [현상] mail 명령어 대신 SMTP 프로토콜을 직접 사용하고 싶음
# [확인 - 서버]
systemctl status postfix               # Postfix 실행 확인
sudo ss -tlnp | grep :25               # SMTP 포트 확인
id kim1234                             # 받는 사람 계정 확인
# [조치 - 서버]
nc -C localhost 25                     # SMTP 서버 직접 접속

# [nc 접속 후 다음 명령을 순서대로 직접 입력]
# EHLO linux-01
# MAIL FROM:<hgd1234@linux-01>
# RCPT TO:<kim1234@linux-01>
# DATA
# Subject: by hand
#
# hello from SMTP
# .
# QUIT

# [SMTP 응답 코드]
# 220 : SMTP 서버 접속 성공
# 250 : 명령 정상 처리
# 354 : 메일 데이터 입력 시작
# 250 2.0.0 Ok: queued as ... : 메일 큐에 등록
# 221 : 접속 종료

# [검증 - 서버]
sudo grep kim1234 /var/log/mail.log | tail -3
                                       # status=sent 확인
sudo ls -l /var/mail/kim1234           # 메일 파일 확인
mailq                                  # Mail queue is empty 확인
# DATA 입력 후 제목과 본문 사이에 빈 줄을 입력함
# 점(.)만 있는 줄로 메일 데이터 입력 종료


# [20 smtp] SMTP 명령어 입력 시 554 오류 발생
# [현상] nc로 SMTP 서버에 접속한 뒤 메일 전송이 거부됨
# [확인 - 서버]
nc -C localhost 25                     # SMTP 접속 확인
# 220 linux-01 ESMTP Postfix
# EHLO 없이 MAIL FROM부터 입력했는지 확인
# [조치 - nc 접속 상태]
# EHLO linux-01
# 250 응답 확인 후 다음 명령 입력
# MAIL FROM:<hgd1234@linux-01>
# RCPT TO:<kim1234@linux-01>
# DATA
# Subject: test
#
# hello
# .
# QUIT
# [검증 - 서버]
sudo grep kim1234 /var/log/mail.log | tail -3
                                       # status=sent 확인
mailq                                  # 메일 큐 확인
# 교재의 554 오류 사례는 EHLO 누락에 해당함
# 실제 554 오류는 다른 원인으로도 발생할 수 있음


# [21 smtp] 메일을 보냈지만 받는 사람에게 도착하지 않음
# [현상] status=bounced (unknown user: "kim123")
# [확인 - 서버]
sudo grep bounced /var/log/mail.log    # 전송 실패 기록 확인
id kim123                              # 잘못된 계정 존재 여부 확인
id kim1234                             # 올바른 계정 존재 여부 확인
# unknown user : 존재하지 않는 계정
# dsn=5.1.1    : 잘못된 수신자 주소
# [조치 - 서버]
echo "hi" | mail -s "test" kim1234     # 올바른 계정으로 다시 전송
# [검증 - 서버]
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # status=sent 확인
sudo ls -l /var/mail/kim1234           # 수신자 우체통 확인
mailq                                  # 메일 큐 확인
# bounced : 배달 실패 후 보낸 사람에게 반환
# bounced된 메일은 자동으로 다시 전송되지 않음


# [22 smtp] 특정 메일의 전송 과정만 확인하고 싶음
# [현상] mail.log에 기록이 많아 특정 메일의 상태를 찾기 어려움
# [확인 - 서버]
sudo tail -20 /var/log/mail.log        # 최근 메일 기록 확인
sudo grep kim1234 /var/log/mail.log    # 수신자 관련 기록 확인
# [조치 - 서버]
sudo grep 1A80460BAF /var/log/mail.log
                                       # 동일한 큐 ID의 기록만 검색
# 1A80460BAF는 교재의 예시 큐 ID
# 실제 로그에서 확인한 큐 ID로 바꿔서 실행
# [검증 - 출력 내용]
# postfix/qmgr  : 메일 큐 관리
# postfix/local : 로컬 계정으로 메일 배달
# postfix/smtp  : 외부 메일 서버로 전달
# status=sent   : 배달 성공
# status=bounced : 배달 실패 및 반환
# status=deferred : 일시적 실패, 재시도 대기
# removed       : 해당 메일의 큐 처리 종료
# removed만으로 배달 성공 여부를 판단하지 않음


# [23 smtp] Postfix 서비스가 꺼져 메일이 전송되지 않음
# [현상] mailq 실행 시 mail system is down 발생
# [확인 - 서버]
mailq                                  # 메일 시스템 오류 확인
systemctl status postfix               # inactive (dead) 확인
# [조치 - 서버]
sudo systemctl start postfix           # Postfix 서비스 시작
# [검증 - 서버]
systemctl status postfix               # 서비스 활성화 확인
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # 기다리던 메일 status=sent 확인
mailq                                  # Mail queue is empty 확인
# Postfix가 중지된 동안 접수된 메일은 대기할 수 있음
# 서비스를 시작하면 대기 중인 메일을 처리함


# [24 smtp] 재부팅 이후 메일을 받을 수 없음
# [현상] 재부팅 후 Postfix가 실행되지 않음
# [현상] mailq 실행 시 mail system is down
# [PDF 66~67페이지 시험 예시 문제]
# [확인 - 서버]
systemctl status postfix               # inactive (dead), disabled 확인
mailq                                  # mail system is down 확인
# [조치 - 서버]
sudo systemctl enable --now postfix    # 즉시 실행 및 자동 실행 등록
# [검증 - 서버]
systemctl status postfix               # active, enabled 확인
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # status=sent 확인
mailq                                  # Mail queue is empty 확인
# start        : 현재 서비스만 실행
# enable --now : 현재 실행 + 부팅 시 자동 실행


# [25 smtp] PC에서 SMTP 서버에 접속할 수 없음
# [현상] 서버 내부에서는 SMTP 접속이 되지만 PC에서는 실패
# [확인 - 서버]
systemctl status postfix               # Postfix 서비스 상태 확인
sudo ss -tlnp | grep :25               # 25번 LISTEN 확인
sudo ufw status                        # 25/tcp 허용 규칙 확인
# [확인 - PC - PowerShell]
Test-NetConnection 192.168.56.10 -Port 25
                                       # TcpTestSucceeded : False 확인
# [조치 - 서버]
sudo ufw allow 25/tcp                  # SMTP 포트 허용
# [검증 - 서버]
sudo ufw status                        # 25/tcp ALLOW 확인
# [검증 - PC - PowerShell]
Test-NetConnection 192.168.56.10 -Port 25
                                       # TcpTestSucceeded : True 확인
# True는 TCP 접속 성공을 의미함
# 실제 메일 배달 성공은 mail.log에서 별도로 확인


# [26 smtp] 외부 메일로 보냈지만 답장을 받을 수 없음
# [현상] VM에서 외부 메일 서버로 보내더라도 답장이 오지 않음
# [확인 - 서버]
postconf myhostname mydestination      # 메일 서버 이름 및 목적지 확인
# myhostname = linux-01
# 사설 IP 및 VM 내부에서 사용하는 이름임
# [확인 - PC - PowerShell]
Resolve-DnsName tukorea.ac.kr -Type MX  # 학교 메일 서버 MX 확인
# 교재에서는 Google 메일 서버 주소가 출력됨
# [조치]
# 외부에서 메일을 받으려면 일반적으로 다음 조건이 필요함
# 1. 실제 도메인 이름
# 2. 외부에서 접근 가능한 공인 IP 또는 메일 서버
# 3. DNS에 MX 및 해당 서버 주소 등록
# 4. SMTP 서비스 및 네트워크 연결 허용
# 교재 실습에서는 외부 수신 환경을 구축하지 않음
# [검증 - VM 내부 메일]
echo "test" | mail -s "test" kim1234
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # 내부 메일 status=sent 확인
# MX : 해당 도메인의 메일을 받을 서버를 지정하는 DNS 레코드
# 외부 메일 발송은 교재에서 선생님 시연용임
# 학생은 VM 내부 계정끼리만 메일을 전송함


# [27 dovecot] 메일 프로그램으로 메일을 받을 수 없음
# [현상] SSH로 서버에 접속해야만 메일을 확인할 수 있음
# [확인 - 서버]
dpkg -l dovecot-pop3d dovecot-imapd    # 설치 여부 확인
systemctl status dovecot               # Dovecot 서비스 상태 확인
sudo ss -tlnp | grep dovecot           # 메일 수신 포트 확인
# [조치 - 서버]
sudo apt install -y dovecot-pop3d dovecot-imapd
                                       # POP3 및 IMAP 서버 설치
# [검증 - 서버]
systemctl status dovecot               # active (running) 확인
sudo ss -tlnp | grep dovecot           # 110, 143번 LISTEN 확인
# 110 : POP3
# 143 : IMAP
# 993 : IMAPS
# 995 : POP3S


# [28 pop3] POP3를 이용하여 받은 메일을 확인해야 함
# [현상] kim1234 계정의 우체통에 저장된 메일을 읽고 싶음
# [확인 - 서버]
systemctl status dovecot               # Dovecot 서비스 상태 확인
sudo ss -tlnp | grep :110              # POP3 포트 확인
sudo ls -l /var/mail/kim1234           # 수신자 메일 파일 확인
# [조치 - 서버]
nc -C localhost 110                    # POP3 서버 접속

# [nc 접속 후 다음 명령을 순서대로 직접 입력]
# USER kim1234
# PASS 실제_연습용_리눅스_암호
# STAT
# RETR 1
# QUIT

# [검증 - POP3 응답]
# +OK Dovecot ready. : 서버 접속 성공
# +OK Logged in.    : 로그인 성공
# +OK 2 ...         : 메일 2통 존재
# Subject: hello    : 첫 번째 메일 제목 확인
# -ERR              : 명령 또는 인증 실패
# POP3의 RETR 명령 자체는 메일을 삭제하지 않음
# 교재에서는 mail과 nc로 보낸 메일 2통을 확인함


# [29 imap] IMAP을 이용하여 받은 메일을 확인해야 함
# [현상] 서버에 메일을 유지하면서 원하는 메일을 확인하고 싶음
# [확인 - 서버]
systemctl status dovecot               # Dovecot 서비스 상태 확인
sudo ss -tlnp | grep :143              # IMAP 포트 확인
# [조치 - 서버]
nc -C localhost 143                    # IMAP 서버 접속

# [nc 접속 후 다음 명령을 순서대로 직접 입력]
# a1 LOGIN kim1234 실제_연습용_리눅스_암호
# a2 SELECT INBOX
# a3 FETCH 1 BODY[HEADER.FIELDS (SUBJECT)]
# a4 LOGOUT

# [검증 - IMAP 응답]
# * OK Dovecot ready. : 서버 접속 성공
# a1 OK              : 로그인 성공
# * 2 EXISTS         : 메일 2통 존재
# Subject: hello     : 첫 번째 메일 제목 확인
# a4 OK              : 로그아웃 성공
# a1, a2, a3, a4는 명령과 응답을 구분하는 태그임


# [30 mail] nc로 메일 서버에 접속할 수 없음
# [현상] nc: Connection refused
# [확인 - 서버]
systemctl status postfix               # SMTP 서비스 확인
systemctl status dovecot               # POP3 및 IMAP 서비스 확인
sudo ss -tlnp | grep -E ':(25|110|143)[[:space:]]'
                                       # 메일 관련 LISTEN 포트 확인
# [조치 - 서버]
# SMTP 서비스가 꺼져 있다면
sudo systemctl start postfix           # SMTP 서비스 시작
# POP3 또는 IMAP 서비스가 꺼져 있다면
sudo systemctl start dovecot           # 메일 수신 서비스 시작
# [검증 - 서버]
nc -C localhost 25                     # SMTP 220 응답 확인
# QUIT 입력 후 종료
nc -C localhost 110                    # POP3 +OK 응답 확인
# QUIT 입력 후 종료
nc -C localhost 143                    # IMAP * OK 응답 확인
# a1 LOGOUT 입력 후 종료
# SMTP : 25
# POP3 : 110
# IMAP : 143
# 접속할 포트 번호가 잘못되지 않았는지도 확인


# [31 dovecot] POP3 또는 IMAP 로그인 실패
# [현상] -ERR [AUTH] Authentication failed.
# [확인 - 서버]
id kim1234                             # 리눅스 계정 존재 확인
sudo grep "auth failed" /var/log/mail.log | tail -1
                                       # 인증 실패 기록 확인
# user=<kim1234> 확인
# [조치 - 서버]
# 계정 이름 및 입력한 암호가 맞는지 먼저 확인
# 암호를 잊었다면 연습용 계정의 암호 재설정
sudo passwd kim1234                    # 리눅스 계정 암호 변경
# password updated successfully 확인
# [검증 - 서버]
nc -C localhost 110                    # POP3 접속

# [nc 접속 후 입력]
# USER kim1234
# PASS 새로_설정한_암호
# STAT
# QUIT

# +OK Logged in. 확인
# +OK 메일개수 크기 확인
# Dovecot은 리눅스 계정 및 암호를 사용함
# Samba처럼 별도의 암호를 만들지 않음


# [32 dovecot] PC에서 POP3 및 IMAP 서버에 접속할 수 없음
# [현상] 서버 내부에서는 접속되지만 PC에서는 접속 실패
# [확인 - 서버]
systemctl status dovecot               # active (running) 확인
sudo ss -tlnp | grep dovecot           # 110, 143번 LISTEN 확인
sudo ufw status                        # 방화벽 허용 여부 확인
# [확인 - PC - PowerShell]
Test-NetConnection 192.168.56.10 -Port 110
                                       # POP3 접속 확인
Test-NetConnection 192.168.56.10 -Port 143
                                       # IMAP 접속 확인
# TcpTestSucceeded : False 확인
# [조치 - 서버]
sudo ufw allow 110/tcp                 # POP3 포트 허용
sudo ufw allow 143/tcp                 # IMAP 포트 허용
# 실제 필요한 포트만 허용함
# [검증 - 서버]
sudo ufw status                        # 110/tcp, 143/tcp ALLOW 확인
# [검증 - PC - PowerShell]
Test-NetConnection 192.168.56.10 -Port 110
Test-NetConnection 192.168.56.10 -Port 143
                                       # TcpTestSucceeded : True 확인
# 교재의 실습 네트워크 기준
# 실제 운영 환경에서는 TLS를 사용한 암호화 접속 권장


# [33 cron] 서버 상태를 메일로 받고 싶음
# [현상] cron 작업 결과 및 디스크 상태를 메일로 받고 싶음
# [확인 - 서버]
systemctl status cron                  # cron 서비스 상태 확인
systemctl status postfix               # 메일 전송 서비스 확인
crontab -l                             # 현재 예약 작업 확인
# [조치 - 서버]
crontab -e                             # 예약 작업 수정

# [crontab에 추가할 내용]
# MAILTO=hgd1234
# */2 * * * * df -h /

# MAILTO : cron 실행 결과를 받을 계정
# */2    : 2분마다 실행
# df -h / : 루트 파일시스템 사용량 확인

# [검증 - 서버]
crontab -l                             # 예약 작업 등록 확인
# 최대 약 2분 기다린 뒤 확인
sudo tail -2 /var/log/mail.log         # status=sent 확인
sudo ls -l /var/mail/hgd1234           # 내 우체통 확인
nc -C localhost 110                    # POP3 접속

# [nc 접속 후 입력]
# USER hgd1234
# PASS 실제_연습용_리눅스_암호
# STAT
# QUIT

# +OK 메일개수 크기 확인
# cron은 작업의 표준 출력 및 오류 출력이 있으면 메일로 전달 가능
# 실습 확인 후 테스트 예약 작업 삭제


# [34 cron] 2분마다 메일이 계속 도착함
# [현상] 디스크 사용량 메일이 2분마다 반복적으로 수신됨
# [확인 - 서버]
crontab -l                             # 반복 예약 작업 확인
sudo grep hgd1234 /var/log/mail.log | tail -5
                                       # 반복 메일 전송 기록 확인
# [조치 - 서버]
crontab -l > ~/cron.bak                # 기존 예약 작업 백업
crontab -e                             # 예약 작업 수정

# 다음 테스트용 예약 작업 삭제
# */2 * * * * df -h /
# MAILTO=hgd1234도 실습용으로만 추가했다면 삭제
# 다른 예약 작업에 필요한 MAILTO 설정은 유지함

# [검증 - 서버]
crontab -l                             # 테스트 예약 작업 삭제 확인
# 2분 이상 기다린 뒤 확인
sudo tail -5 /var/log/mail.log         # 테스트 메일 추가 전송 여부 확인
# crontab -r은 모든 예약 작업을 삭제하므로 사용하지 않음