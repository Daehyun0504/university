# LINUX / OPEN BOOK — 07–10 TEST

[원본 PDF](test_paper.pdf)

- [7주차](#week-7) · cron · apt (25문항)
- [8주차](#week-8) · network · ssh · scp · ufw (22문항)
- [9주차](#week-9) · apache (21문항)
- [10주차](#week-10) · samba · nfs · service · logrotate · smtp · dovecot · pop3 · imap · cron (34문항)

<a id="week-7"></a>

## 7주차 · cron · apt

### 7-01 [cron] crontab 경로가 잘못 됨

**현상** backup.sh가 미실행

**확인**

~~~bash
crontab -l             # 예약 작업 확인
ls -l ~/bin/backup.sh  # 스크립트 존재 확인
~~~

**조치**

~~~bash
crontab -e             # 예약 작업 수정
#backup.sh -> /home/hgd1234/bin/backup.sh
~~~

**검증**

~~~bash
crontab -l                          # 절대 경로 등록 확인
journalctl -u cron -n 3 --no-pager  # cron 실행 기록 확인
ls -lh /data/backup                 # 백업 파일 생성 확인
~~~

### 7-02 [cron] backup.sh 실행 권한 없음

**현상** cron CMD 기록은 있지만 백업 파일이 생성되지 않음

**확인**

~~~bash
ls -l ~/bin/backup.sh               # 실행 권한(x) 확인
journalctl -u cron -n 3 --no-pager  # cron CMD 기록 확인
~~~

**조치**

~~~bash
chmod u+x ~/bin/backup.sh           # 소유자에게 실행 권한 부여
~~~

**검증**

~~~bash
ls -l ~/bin/backup.sh               # 실행 권한(x) 확인
~/bin/backup.sh                     # 스크립트 직접 실행
ls -lh /data/backup                 # 백업 파일 생성 확인
tail -1 /data/backup/backup.log     # 백업 완료 로그 확인
~~~

### 7-03 [cron] crontab에서 % 문자를 그대로 사용

**현상** %가 줄바꿈으로 처리되어 명령어가 잘리고 실행 실패

**확인**

~~~bash
crontab -l                          # 예약 명령에 % 문자 확인
~~~

**조치**

~~~bash
vi ~/bin/backup.sh                  # date 명령을 스크립트 내부에 작성
# stamp=$(date +%Y%m%d_%H%M)
crontab -e                          # 예약 작업 수정
# date 명령 대신 스크립트 실행으로 변경
# */2 * * * * /home/hgd1234/bin/backup.sh
~~~

**검증**

~~~bash
bash -n ~/bin/backup.sh             # 스크립트 문법 검사
crontab -l                          # 예약 작업 수정 확인
journalctl -u cron -n 3 --no-pager  # cron 실행 기록 확인
ls -lh /data/backup                 # 백업 파일 생성 확인
tail -1 /data/backup/backup.log     # 백업 완료 로그 확인
~~~

### 7-04 [cron] crontab -r 명령어 사용

**현상** 확인 질문 없이 모든 예약 작업이 삭제됨

**확인**

~~~bash
crontab -l                          # 예약 작업 목록 확인
# no crontab for hgd1234 : 등록된 crontab 없음
~~~

**조치 - 삭제 전**

~~~bash
crontab -l > cron.bak               # 예약 작업 목록 백업
cat cron.bak                        # 백업 내용 확인
~~~

**조치 - 삭제 후**

~~~bash
crontab cron.bak                    # 기존 백업 파일로 예약 작업 복원
~~~

**검증**

~~~bash
crontab -l                          # 예약 작업 복원 확인
crontab -l | diff - cron.bak        # 출력이 없으면 백업 내용과 동일
~~~

### 7-05 [apt] tree 프로그램 미설치

**현상** tree 실행 시 Command not found 발생

**확인**

~~~bash
tree                                # Command not found 확인
apt policy tree                     # Installed: (none) 확인
~~~

**조치**

~~~bash
sudo apt update                     # 저장소 패키지 목록 갱신(Hit, Get 출력)
sudo apt install -y tree            # tree 설치(Setting up tree 출력)
~~~

**검증**

~~~bash
dpkg -l tree                        # ii : 정상 설치 상태 확인
tree -L 1 ~                         # 홈 디렉터리 트리 구조 출력 확인
~~~

### 7-06 [apt] 사용하지 않는 프로그램 및 설정 삭제

**현상** 사용하지 않는 tree 프로그램과 설정 파일이 남아 있음

**확인**

~~~bash
dpkg -l tree                        # ii 또는 rc 상태 확인
~~~

**조치**

~~~bash
sudo apt purge -y tree              # 프로그램 및 패키지 설정 파일 삭제
# 삭제 대상 목록에서 tree* 출력 확인
~~~

**검증**

~~~bash
dpkg -l tree                        # ii, rc 상태가 남아 있지 않은지 확인
apt policy tree                     # Installed: (none) 확인
which tree                          # 실행 파일 경로가 출력되지 않는지 확인
# ii : 설치됨
# rc : 프로그램은 삭제되었지만 설정 파일이 남아 있음
~~~

### 7-07 [apt] 설치된 패키지 목록 및 개수 확인

**현상** 서버에 어떤 패키지가 몇 개 설치되어 있는지 모름

**확인**

~~~bash
apt list --installed                    # 설치된 패키지 전체 목록 확인
~~~

**조치**

~~~bash
apt list --installed 2>/dev/null | wc -l # 설치 목록의 줄 수 확인
~~~

**검증**

~~~bash
apt list --installed 2>/dev/null | grep ^openssh
# [installed]           : 설치된 패키지
# [installed,automatic] : 의존성으로 자동 설치된 패키지
# wc -l 결과에는 목록 제목 줄이 포함될 수 있음
~~~

### 7-08 [apt] ls 명령어가 어느 패키지에 속하는지 모름

**현상** ls 명령어는 실행되지만 소속 패키지를 모름

**확인**

~~~bash
which ls                               # /usr/bin/ls 출력 확인
~~~

**조치**

~~~bash
dpkg -S /usr/bin/ls                    # 해당 파일의 소속 패키지 검색
~~~

**검증**

~~~bash
dpkg -l coreutils                      # ii : 정상 설치 상태 확인
dpkg -L coreutils | grep /usr/bin/ls   # 패키지에 ls 파일이 포함되는지 확인
# coreutils: /usr/bin/ls
~~~

### 7-09 [apt] sshd 실행 파일 위치를 모름

**현상** openssh-server는 설치되어 있지만 실행 파일 위치를 모름

**확인**

~~~bash
dpkg -l openssh-server | tail -1       # ii : 정상 설치 상태 확인
~~~

**조치**

~~~bash
dpkg -L openssh-server | grep bin      # 패키지가 설치한 실행 파일 경로 검색
~~~

**검증**

~~~bash
which sshd                             # /usr/sbin/sshd 출력 확인
dpkg -S /usr/sbin/sshd                 # openssh-server 소속 확인
~~~

### 7-10 [apt] 패키지 캐시가 쌓여 디스크 용량 부족

**현상** 다운로드한 .deb 파일이 /var/cache/apt에 쌓임

**확인**

~~~bash
sudo du -sh /var/cache/apt             # 캐시 디렉터리 용량 확인
~~~

**조치**

~~~bash
sudo apt clean                         # 다운로드한 패키지 캐시 삭제
~~~

**검증**

~~~bash
sudo du -sh /var/cache/apt             # 캐시 용량 감소 확인
# 교재 예시: M 단위에서 K 단위로 감소
~~~

### 7-11 [apt] 오래된 커널 및 불필요한 패키지가 남아 있음

**현상** apt upgrade 후 no longer required 메시지 발생

**확인**

~~~bash
sudo apt upgrade                       # 불필요한 패키지 안내 확인
df -h /boot                            # /boot 디스크 사용량 확인
uname -r                               # 현재 사용 중인 커널 버전 확인
~~~

**조치**

~~~bash
sudo apt autoremove --purge            # 불필요한 패키지 및 설정 삭제
~~~

**검증**

~~~bash
df -h /boot                            # /boot 사용량 감소 확인
sudo apt autoremove --dry-run          # 추가 삭제 대상이 없는지 확인
~~~

### 7-12 [apt] 설치한 tree와 htop의 상태 및 파일 확인

**현상** 패키지가 정상적으로 설치되었는지 확인 필요

**확인**

~~~bash
dpkg -l tree htop | tail -2            # 두 패키지 모두 ii 상태 확인
~~~

**조치**

~~~bash
dpkg -L tree | grep bin                # tree가 설치한 실행 파일 검색
dpkg -S /usr/bin/tree                  # 실행 파일의 소속 패키지 검색
~~~

**검증**

~~~bash
which tree                             # /usr/bin/tree 출력 확인
which htop                             # htop 실행 파일 경로 확인
tree --version                         # tree 정상 실행 확인
htop --version                         # htop 정상 실행 확인
~~~

### 7-13 [apt] 설치된 프로그램이 dpkg 목록에 나오지 않음

**현상** hwctl이 설치되어 있지만 dpkg에서 검색되지 않음

**확인**

~~~bash
dpkg -l | grep -c hwctl                # 0 출력 확인
~~~

**조치**

~~~bash
snap list                              # snap으로 설치된 패키지 목록 확인
~~~

**검증**

~~~bash
snap list | grep hwctl                 # hwctl이 snap으로 설치됐는지 확인
# apt와 snap은 서로 다른 패키지 관리 시스템
~~~

### 7-14 [apt] 패키지 이름으로 실행 파일을 찾을 수 없음

**현상** which openssh-server 실행 시 아무것도 출력되지 않음

**확인**

~~~bash
which openssh-server                   # 출력 없음 확인
dpkg -l openssh-server | tail -1       # 패키지 설치 여부 확인
~~~

**조치**

~~~bash
which sshd                             # 실제 명령어 이름으로 검색
dpkg -L openssh-server | grep bin      # 패키지가 설치한 실행 파일 검색
~~~

**검증**

~~~bash
dpkg -S /usr/sbin/sshd                 # openssh-server 소속 확인
# 패키지 이름 : openssh-server
# 명령어 이름 : sshd
# 실행 파일   : /usr/sbin/sshd
~~~

### 7-15 [apt] 다른 apt 작업으로 인해 패키지 설치 실패

**현상** Could not get lock 오류 발생

**확인**

~~~bash
ps -ef | grep -E 'apt|dpkg'            # 실행 중인 패키지 관리 작업 확인
~~~

**조치**

~~~bash
sleep 60                               # 다른 apt 작업이 끝날 때까지 대기
sudo apt install -y htop               # 패키지 설치 재시도
~~~

**검증**

~~~bash
dpkg -l htop                           # ii : 정상 설치 상태 확인
htop --version                         # 정상 실행 확인
# 주의: lock 파일을 강제로 삭제하지 않음
~~~

### 7-16 [apt] 패키지 이름을 찾을 수 없음

**현상** Unable to locate package nodejss 오류 발생

**확인**

~~~bash
apt search --names-only ^nodejs        # 올바른 패키지 이름 검색
apt policy nodejs                      # 설치 후보 버전 확인
~~~

**조치**

~~~bash
sudo apt update                        # 패키지 목록 갱신
sudo apt install -y nodejs             # 올바른 패키지 이름으로 설치
~~~

**검증**

~~~bash
dpkg -l nodejs                         # ii : 정상 설치 상태 확인
node --version                         # 정상 실행 확인
~~~

### 7-17 [apt] 과거 패키지 설치 및 삭제 기록을 모름

**현상** 언제 어떤 패키지를 설치하거나 삭제했는지 확인 필요

**확인**

~~~bash
ls -l /var/log/apt/history.log         # apt 기록 파일 존재 확인
~~~

**조치**

~~~bash
cat /var/log/apt/history.log           # 전체 패키지 관리 기록 확인
grep Commandline /var/log/apt/history.log
                                       # 실행했던 apt 명령어 검색
~~~

**검증**

~~~bash
grep Commandline /var/log/apt/history.log | tail -3
                                       # 최근 apt 명령어 3개 확인
tail -20 /var/log/apt/history.log      # 최근 설치 및 삭제 상세 기록 확인
# Start-Date  : 작업 시작 시간
# Commandline : 실행한 명령어
# Install     : 설치한 패키지
# Remove      : 삭제한 패키지
# Upgrade     : 업그레이드한 패키지
# End-Date    : 작업 종료 시간
~~~

### 7-18 [apt] 다른 apt 작업으로 인해 패키지 설치 실패

**현상** Could not get lock 오류 발생

**확인**

~~~bash
sudo apt install -y htop                # lock 오류 확인
ps -ef | grep -E 'apt|dpkg'             # 실행 중인 apt 작업 확인
# unattended-upgr : 자동 보안 업데이트 진행 중
~~~

**조치**

~~~bash
sleep 120                               # 2분 대기
sudo apt install -y htop                # 설치 재시도
~~~

**검증**

~~~bash
dpkg -l htop                            # ii : 정상 설치 상태 확인
htop --version                          # 정상 실행 확인
# 주의: lock 파일을 강제로 삭제하지 않음
# 작업이 계속 진행 중이면 추가로 대기
~~~

### 7-19 [apt] 패키지 이름을 찾을 수 없음

**현상** Unable to locate package nodejss 오류 발생

**확인**

~~~bash
sudo apt install -y nodejss             # 패키지 검색 실패 확인
apt search --names-only ^nodejs 2>/dev/null
                                        # 올바른 패키지 이름 검색
~~~

**조치**

~~~bash
sudo apt update                         # 패키지 목록 갱신
sudo apt install -y nodejs              # 올바른 이름으로 설치
~~~

**검증**

~~~bash
dpkg -l nodejs                          # ii : 정상 설치 상태 확인
node --version                          # 설치된 버전 확인
# 그래도 검색되지 않으면 저장소 설정 확인
~~~

### 7-20 [apt] 인터넷이 없는 환경에서 패키지 설치 필요

**현상** 인터넷이 연결되지 않아 apt로 패키지를 받을 수 없음

**확인 - 인터넷 연결된 서버**

~~~bash
apt policy python3.8                    # 설치 후보 버전 확인
apt policy python3.8-venv               # venv 패키지 설치 후보 확인
~~~

**조치 - 인터넷 연결된 서버**

~~~bash
sudo apt clean                          # 기존 패키지 캐시 삭제
sudo apt install --download-only -y python3.8 python3.8-venv
                                        # 본체 및 필요한 의존성 다운로드
mkdir -p ~/offline                      # 오프라인 설치용 폴더 생성
cd ~/offline                            # 해당 폴더로 이동
cp /var/cache/apt/archives/*.deb .       # 다운로드한 .deb 파일 복사
~~~

**검증**

~~~bash
ls -lh ~/offline                        # 다운로드한 패키지 목록 확인
# python3.8_*.deb                       : Python 3.8 본체
# python3.8-venv_*.deb                  : 가상환경 패키지
# libpython3.8-minimal_*.deb             : 의존성 패키지
# libpython3.8-stdlib_*.deb              : 표준 라이브러리
# 이후 offline 폴더 전체를 USB 또는 scp로 이동
~~~

### 7-21 [apt] 다운로드한 .deb 파일로 오프라인 설치

**현상** 인터넷 없이 Python 3.8을 설치해야 함

**확인**

~~~bash
cd ~/offline                            # 패키지 파일이 있는 폴더 이동
ls -lh *.deb                            # 설치할 패키지 파일 확인
python3 --version                       # 기존 Python 버전 확인
~~~

**조치**

~~~bash
sudo apt install -y ./*.deb             # 폴더 내 모든 .deb 파일 설치
# Setting up python3.8 출력 확인
~~~

**검증**

~~~bash
dpkg -l python3.8 python3.8-venv        # ii : 정상 설치 상태 확인
python3 --version                       # 기존 Python 3.14.4 확인
python3.8 --version                     # 추가 설치한 Python 3.8.20 확인
# ./ : 현재 디렉터리의 파일임을 명시
# *.deb : 확장자가 .deb인 모든 파일
# Depends 오류 : 필요한 의존성 패키지가 부족함
~~~

### 7-22 [apt] Python 3.8 전용 가상환경 생성

**현상** 기본 Python은 유지하면서 Python 3.8 프로젝트를 실행해야 함

**확인**

~~~bash
python3 --version                       # 기본 Python 버전 확인
python3.8 --version                     # Python 3.8 설치 확인
dpkg -l python3.8-venv                  # 가상환경 패키지 설치 확인
~~~

**조치**

~~~bash
python3.8 -m venv ~/py38                # Python 3.8 가상환경 생성
source ~/py38/bin/activate              # 가상환경 활성화
~~~

**검증**

~~~bash
python --version                        # Python 3.8.20 출력 확인
which python                            # ~/py38/bin/python 경로 확인
deactivate                              # 가상환경 종료
python3 --version                       # 기본 Python 버전 유지 확인
~~~

### 7-23 [apt] 패키지 다운로드 속도가 느림

**현상** 해외 저장소에서 패키지를 다운로드할 때 속도가 느림

**확인**

~~~bash
F=/etc/apt/sources.list.d/ubuntu.sources
                                        # 저장소 설정 파일 경로 지정
grep URIs "$F"                          # 현재 저장소 주소 확인
~~~

**조치**

~~~bash
sudo cp "$F" ~/ubuntu.sources.bak       # 기존 저장소 설정 백업
sudo sed -i "s#//[a-z.]*archive.ubuntu.com#//mirror.kakao.com#" "$F"
                                        # 국내 카카오 미러로 변경
sudo apt update                         # 변경된 저장소 목록 갱신
~~~

**검증**

~~~bash
grep URIs "$F"                          # 변경된 저장소 주소 확인
# URIs: http://mirror.kakao.com/ubuntu/
# URIs: http://security.ubuntu.com/ubuntu/
# archive 주소만 변경하고 security 주소는 유지
# apt update에서 Hit, Get 출력 및 오류 여부 확인
~~~

### 7-24 [apt] 저장소 주소 변경 후 오류 발생

**현상** 저장소 주소 변경 후 apt update 실패

**확인**

~~~bash
F=/etc/apt/sources.list.d/ubuntu.sources
grep URIs "$F"                          # 현재 저장소 주소 확인
ls -l ~/ubuntu.sources.bak              # 기존 백업 파일 존재 확인
~~~

**조치**

~~~bash
sudo cp ~/ubuntu.sources.bak "$F"       # 기존 저장소 설정 복원
sudo apt update                         # 패키지 목록 다시 갱신
~~~

**검증**

~~~bash
grep URIs "$F"                          # 기존 저장소 주소 복원 확인
diff "$F" ~/ubuntu.sources.bak          # 백업 파일과 현재 설정 비교
# diff 출력이 없으면 두 파일의 내용이 동일함
# apt update에서 오류가 발생하지 않는지 확인
~~~

### 7-25 [apt] 과거 패키지 설치 및 삭제 기록을 모름

**현상** 언제 어떤 패키지를 설치하거나 삭제했는지 기억나지 않음

**확인**

~~~bash
ls -l /var/log/apt/history.log          # apt 기록 파일 존재 확인
~~~

**조치**

~~~bash
cat /var/log/apt/history.log            # 전체 패키지 관리 기록 확인
grep Commandline /var/log/apt/history.log
                                        # 실행한 apt 명령어 검색
~~~

**검증**

~~~bash
grep Commandline /var/log/apt/history.log | tail -3
                                        # 최근 apt 명령어 3개 확인
tail -20 /var/log/apt/history.log       # 최근 작업 상세 기록 확인
# Start-Date  : 작업 시작 시간
# Commandline : 실행한 명령어
# Install     : 설치한 패키지
# Remove      : 삭제한 패키지
# Purge       : 설정까지 삭제한 패키지
# Upgrade     : 업그레이드한 패키지
# End-Date    : 작업 종료 시간
~~~

<a id="week-8"></a>

## 8주차 · network · ssh · scp · ufw

### 8-01 [network] 서버 IP 주소가 계속 바뀜

**현상** IP 주소 변경으로 기존 SSH 접속 실패

**확인 - 서버**

~~~bash
ip -br addr                            # 현재 IP 확인
ls /etc/netplan                        # 네트워크 설정 파일 확인
~~~

**조치 - 서버**

~~~bash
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
~~~

**검증 - 서버**

~~~bash
ip -br addr show enp0s8                # 192.168.56.10/24 확인
~~~

**검증 - PC**

~~~bash
ping -n 2 192.168.56.10                # ping 응답 확인
ssh hgd1234@192.168.56.10              # SSH 접속 확인
~~~

### 8-02 [network] YAML 파일에 Tab 사용

**현상** Invalid YAML ... tabs 오류 발생

**확인 - 서버**

~~~bash
sudo netplan generate                  # 문법 오류 확인
~~~

**조치 - 서버**

~~~bash
sudo vi /etc/netplan/60-hostonly.yaml
# :set list 입력하여 Tab 확인
# Tab 대신 공백 2칸씩 사용
sudo netplan generate                  # 문법 재검사
sudo netplan try                       # 설정 적용 후 Enter
~~~

**검증 - 서버**

~~~bash
ip -br addr show enp0s8                # 고정 IP 적용 확인
~~~

### 8-03 [network] YAML 콜론 뒤 공백 누락

**현상** Invalid YAML ... expected ':' 오류 발생

**확인 - 서버**

~~~bash
sudo netplan generate                  # 문법 오류 확인
~~~

**조치 - 서버**

~~~bash
sudo vi /etc/netplan/60-hostonly.yaml
# dhcp4:false -> dhcp4: false
sudo netplan generate                  # 문법 재검사
sudo netplan try                       # 설정 적용 후 Enter
~~~

**검증 - 서버**

~~~bash
ip -br addr show enp0s8                # 고정 IP 적용 확인
~~~

### 8-04 [network] 고정 IP가 기존 IP로 돌아감

**현상** netplan try 이후 주소가 .101로 돌아감

**확인 - 서버**

~~~bash
ip -br addr show enp0s8                # 현재 IP 확인
~~~

**조치 - 서버**

~~~bash
sudo netplan try                       # 설정 다시 적용
# 120초 이내에 Enter를 눌러 확정
~~~

**검증 - 서버**

~~~bash
ip -br addr show enp0s8                # 192.168.56.10/24 확인
~~~

**검증 - PC**

~~~bash
ping -n 2 192.168.56.10                # 연결 확인
~~~

### 8-05 [network] netplan 설정 파일 권한 오류

**현상** Permissions ... are too open 경고 발생

**확인 - 서버**

~~~bash
ls -l /etc/netplan/60-hostonly.yaml    # 파일 권한 확인
~~~

**조치 - 서버**

~~~bash
sudo chmod 600 /etc/netplan/60-hostonly.yaml
~~~

**검증 - 서버**

~~~bash
ls -l /etc/netplan/60-hostonly.yaml    # -rw------- 확인
sudo netplan generate                  # 권한 경고가 없는지 확인
~~~

### 8-06 [ssh] 접속할 때마다 비밀번호를 입력해야 함

**현상** SSH 접속 시 매번 비밀번호를 요구함

**확인 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # password 요구 확인
~~~

**조치 - PC**

~~~bash
ssh-keygen -t ed25519                  # 공개키 및 개인키 생성
# 교재 실습에서는 Enter 입력
# 기존 개인키가 있다면 덮어쓰지 않음
~~~

**조치 - 서버**

~~~bash
mkdir -p ~/.ssh                        # SSH 폴더 생성
chmod 700 ~/.ssh                       # 폴더 권한 설정
touch ~/.ssh/authorized_keys           # 공개키 등록 파일 생성
chmod 600 ~/.ssh/authorized_keys       # 파일 권한 설정
~~~

**조치 - PC**

~~~bash
type ~\.ssh\id_ed25519.pub | ssh hgd1234@192.168.56.10 "cat >> .ssh/authorized_keys"
~~~

**검증 - 서버**

~~~bash
cat ~/.ssh/authorized_keys             # 공개키 등록 확인
~~~

**검증 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # 서버 비밀번호 없이 접속 확인
~~~

### 8-07 [ssh] 공개키 등록 후에도 비밀번호를 요구함

**현상** SSH 키 인증 실패

**확인 - 서버**

~~~bash
ls -ld ~/.ssh                          # 폴더 권한 확인
ls -la ~/.ssh                          # 파일 이름 및 권한 확인
cat ~/.ssh/authorized_keys             # 공개키 등록 확인
~~~

**조치 - 서버**

~~~bash
chmod 700 ~/.ssh                       # 폴더 권한 수정
chmod 600 ~/.ssh/authorized_keys       # 파일 권한 수정
# 파일 이름이 authorized_keys인지 확인
~~~

**검증 - 서버**

~~~bash
ls -ld ~/.ssh                          # drwx------ 확인
ls -l ~/.ssh/authorized_keys           # -rw------- 확인
~~~

**검증 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # 비밀번호 없이 접속 확인
~~~

### 8-08 [ssh] 비밀번호 로그인을 차단해야 함

**현상** SSH 키 인증 외에 비밀번호 로그인도 가능함

**확인 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # 키 인증 성공 확인
~~~

**확인 - 서버**

~~~bash
sudo grep -r PasswordAuthentication /etc/ssh/sshd_config.d/
# 드롭인 설정 파일 내 PasswordAuthentication 항목 재귀 검색
~~~

**조치 - 서버**

~~~bash
echo "PasswordAuthentication no" | sudo tee /etc/ssh/sshd_config.d/10-key-only.conf
# 비밀번호 인증 비활성화 설정 파일 생성
sudo sshd -t && sudo systemctl reload ssh
# sshd 설정 문법 검사 후 통과 시 SSH 데몬 설정 반영
~~~

**검증 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # 키 인증 성공 확인
ssh -o PubkeyAuthentication=no hgd1234@192.168.56.10
# 공개키 인증을 끄고 비밀번호/기타 인증 차단 여부 테스트
# Permission denied (publickey) 확인
# 반드시 키 인증 성공 후 비밀번호 로그인을 차단
~~~

### 8-09 [ssh] 비밀번호 로그인 차단 설정을 복원해야 함

**현상** 키 전용 로그인 설정을 취소해야 함

**확인 - 서버**

~~~bash
cat /etc/ssh/sshd_config.d/10-key-only.conf
~~~

**조치 - 서버**

~~~bash
sudo rm /etc/ssh/sshd_config.d/10-key-only.conf
sudo sshd -t && sudo systemctl reload ssh
~~~

**검증 - 서버**

~~~bash
sudo sshd -T | grep passwordauthentication
# 기존 비밀번호 인증 설정 복원 확인
~~~

### 8-10 [ssh] 서버 지문이 변경됨

**현상** REMOTE HOST IDENTIFICATION HAS CHANGED

**확인 - PC**

~~~bash
ssh-keygen -F 192.168.56.10            # 기존 서버 정보 확인
~~~

**확인 - 서버**

~~~bash
sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
# 실제 서버 지문 확인
~~~

**조치 - PC**

~~~bash
# 서버 재설치 등 정상적인 지문 변경임을 확인한 후
ssh-keygen -R 192.168.56.10            # 기존 서버 지문 삭제
~~~

**검증 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # 재접속
# 실제 서버 지문과 일치하면 yes 입력
~~~

### 8-11 [scp] 서버의 백업 파일을 PC로 가져와야 함

**현상** 백업 파일이 서버에만 존재함

**확인 - 서버**

~~~bash
ls -lh /data/backup                    # 백업 파일 확인
~~~

**조치 - PC**

~~~bash
cd ~\Downloads                         # 다운로드 폴더 이동
scp hgd1234@192.168.56.10:/data/backup/work_*.tar.gz .
~~~

**검증 - PC**

~~~bash
dir work_*                             # 다운로드 파일 확인
# 전송 결과 100% 확인
~~~

### 8-12 [scp] PC의 파일을 서버로 보내야 함

**현상** PC의 memo.txt를 서버에서 사용해야 함

**확인 - PC**

~~~bash
Set-Content memo.txt "hello from PC"   # 테스트 파일 생성
dir memo.txt                           # 파일 존재 확인
~~~

**조치 - PC**

~~~bash
scp memo.txt hgd1234@192.168.56.10:
~~~

**검증 - 서버**

~~~bash
cat ~/memo.txt                         # hello from PC 확인
~~~

### 8-13 [scp] PC의 폴더 전체를 서버로 보내야 함

**현상** 여러 파일이 포함된 폴더를 전송해야 함

**확인 - PC**

~~~bash
dir .\work                             # 전송할 폴더 확인
~~~

**조치 - PC**

~~~bash
scp -r .\work hgd1234@192.168.56.10:
~~~

**검증 - 서버**

~~~bash
ls -lh ~/work                          # 복사된 폴더 및 파일 확인
~~~

### 8-14 [scp] 서버 파일 경로가 잘못됨

**현상** No such file or directory 오류 발생

**확인 - 서버**

~~~bash
ls -lh /data/backup                    # 실제 파일 경로 확인
~~~

**조치 - PC**

~~~bash
scp hgd1234@192.168.56.10:/data/backup/work_*.tar.gz .
# 올바른 경로로 수정하여 다시 전송
~~~

**검증 - PC**

~~~bash
dir work_*                             # 다운로드 파일 확인
~~~

### 8-15 [scp] 파일을 전송할 디렉터리의 권한 부족

**현상** /etc로 파일 전송 시 Permission denied 발생

**확인 - 서버**

~~~bash
ls -ld /etc                            # 대상 폴더 권한 확인
~~~

**조치 - PC**

~~~bash
scp memo.txt hgd1234@192.168.56.10:
# 쓰기 가능한 사용자 홈으로 전송
# 또는 /tmp로 전송
# scp memo.txt hgd1234@192.168.56.10:/tmp/
~~~

**검증 - 서버**

~~~bash
ls -l ~/memo.txt                       # 파일 생성 확인
cat ~/memo.txt                         # 파일 내용 확인
~~~

### 8-16 [network] 서버에 열린 포트를 모름

**현상** 어떤 서비스가 연결을 기다리는지 모름

**확인 - 서버**

~~~bash
sudo ss -tulpn                         # 열린 포트 전체 확인
~~~

**조치 - 서버**

~~~bash
sudo ss -tulpn | grep LISTEN           # TCP 연결 대기 포트 검색
~~~

**검증 - 서버**

~~~bash
sudo ss -tulpn | grep ':22'            # SSH 포트 확인
sudo ss -tulpn | grep ':8080'          # 웹 서버 포트 확인
# LISTEN       : TCP 연결 대기
# 0.0.0.0:22   : 모든 IPv4 주소의 SSH 포트
# 0.0.0.0:8080 : 모든 IPv4 주소의 웹 서버 포트
# 127.0.0.54:53: 로컬 DNS 서비스
~~~

### 8-17 [ufw] 필요한 포트만 허용해야 함

**현상** 불필요한 포트에도 외부 접근이 가능함

**확인 - 서버**

~~~bash
sudo ss -tulpn                         # 열린 포트 확인
sudo ufw status                        # 방화벽 상태 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw allow OpenSSH                 # SSH 포트 먼저 허용
sudo ufw enable                        # 방화벽 활성화
# Proceed (y|n)? -> y 입력
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # active, OpenSSH ALLOW 확인
~~~

**검증 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # SSH 접속 확인
~~~

### 8-18 [ufw] 방화벽이 8080 포트를 차단하는지 확인

**현상** 허용하지 않은 포트의 차단 여부를 확인해야 함

**확인 - 서버**

~~~bash
sudo ufw status                        # 8080 허용 규칙 없음 확인
~~~

**조치 - 서버**

~~~bash
cd ~ && python3 -m http.server 8080
# 시험용 웹 서버 실행
~~~

**검증 - PC 브라우저**

~~~bash
# http://192.168.56.10:8080
# 연결 시간 초과 확인
~~~

**검증 - 서버 다른 창**

~~~bash
sudo tail -1 /var/log/ufw.log          # 방화벽 차단 기록 확인
# [UFW BLOCK], DPT=8080 확인
# 실습 환경에서만 홈 디렉터리 웹 서버 사용
~~~

### 8-19 [ufw] 차단된 8080 포트를 열어야 함

**현상** 웹 서버는 실행 중이지만 브라우저 접속 실패

**확인 - 서버**

~~~bash
sudo ss -tulpn | grep ':8080'          # 웹 서버 실행 확인
sudo ufw status                        # 8080 허용 여부 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw allow 8080/tcp                # 8080 포트 허용
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # 8080/tcp ALLOW 확인
~~~

**검증 - PC 브라우저**

~~~bash
# http://192.168.56.10:8080
# Directory listing 출력 확인
~~~

### 8-20 [ufw] 사용이 끝난 8080 포트를 닫아야 함

**현상** 불필요한 8080 포트가 허용되어 있음

**확인 - 서버**

~~~bash
sudo ufw status numbered               # 방화벽 허용 목록 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw delete allow 8080/tcp         # 허용 규칙 삭제
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # 8080 허용 규칙 제거 확인
~~~

**검증 - PC 브라우저**

~~~bash
# http://192.168.56.10:8080
# 다시 연결 시간 초과 확인
# 검증 후 웹 서버 실행 창에서 Ctrl+C로 종료
~~~

### 8-21 [ufw] 방화벽 활성화 후 SSH 접속 실패

**현상** SSH 접속 시 Connection timed out 발생

**확인 - VirtualBox 서버 창**

~~~bash
sudo ufw status                        # active, OpenSSH 규칙 없음
~~~

**조치 - VirtualBox 서버 창**

~~~bash
sudo ufw allow OpenSSH                 # SSH 포트 허용
# Rules updated 출력 확인
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # OpenSSH ALLOW 확인
~~~

**검증 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # SSH 로그인 성공 확인
~~~

### 8-22 [ufw] OpenSSH 프로필 이름이 잘못됨

**현상** Could not find a profile 오류 발생

**확인 - 서버**

~~~bash
sudo ufw app list                      # 사용 가능한 프로필 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw allow OpenSSH                 # 정확한 대소문자로 입력
# openssh -> OpenSSH
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # active 상태에서 OpenSSH ALLOW 확인
~~~

**검증 - PC**

~~~bash
ssh hgd1234@192.168.56.10              # SSH 접속 확인
~~~

<a id="week-9"></a>

## 9주차 · apache

### 9-01 [apache] SSH 창을 닫으면 웹 서버가 종료됨

**현상** Python 웹 서버가 SSH 창을 닫거나 재부팅하면 종료됨

**확인 - 서버**

~~~bash
dpkg -l apache2                        # Apache 설치 여부 확인
systemctl status apache2               # 서비스 실행 여부 확인
~~~

**조치 - 서버**

~~~bash
sudo apt update                        # 패키지 목록 갱신
sudo apt install -y apache2            # Apache 웹 서버 설치
sudo ufw allow Apache                  # HTTP 80번 포트 허용
~~~

**검증 - 서버**

~~~bash
apache2 -v                             # Apache 버전 확인
systemctl status apache2               # active (running), enabled 확인
sudo ss -tlnp | grep :80               # 80번 포트 LISTEN 확인
sudo ufw status                        # Apache ALLOW 확인
curl -I http://localhost               # HTTP 200 OK 확인
~~~

**검증 - PC 브라우저**

~~~bash
# http://192.168.56.10
# Apache2 Default Page (It works!) 확인
~~~

### 9-02 [apache] PC 브라우저에서 웹 서버 접속 실패

**현상** PC 브라우저에서 Connection timed out 발생

**확인 - 서버**

~~~bash
systemctl status apache2               # Apache 실행 상태 확인
sudo ss -tlnp | grep :80               # 80번 포트 LISTEN 확인
curl -I http://localhost               # 서버 내부 HTTP 200 OK 확인
sudo ufw status                        # Apache 허용 규칙 없음 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw allow Apache                  # HTTP 80번 포트 허용
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # Apache ALLOW 확인
~~~

**검증 - PC**

~~~bash
curl.exe -I http://192.168.56.10        # HTTP 200 OK 확인
~~~

### 9-03 [apache] Apache 서비스가 실행되지 않음

**현상** Apache가 설치됐지만 웹 페이지 접속 실패

**확인 - 서버**

~~~bash
systemctl status apache2               # inactive 또는 failed 확인
sudo ss -tlnp | grep :80               # 80번 포트 대기 여부 확인
~~~

**조치 - 서버**

~~~bash
sudo apache2ctl configtest             # 설정 문법 검사
# Syntax OK 확인 후 진행
sudo systemctl start apache2           # Apache 서비스 시작
sudo systemctl enable apache2          # 부팅 시 자동 실행 등록
~~~

**검증 - 서버**

~~~bash
systemctl status apache2               # active (running), enabled 확인
sudo ss -tlnp | grep :80               # 80번 포트 LISTEN 확인
curl -I http://localhost               # HTTP 200 OK 확인
~~~

### 9-04 [apache] Apache 기본 페이지를 변경해야 함

**현상** Apache2 Default Page 대신 직접 작성한 페이지를 표시해야 함

**확인 - 서버**

~~~bash
cd /var/www/html                       # 기본 웹 문서 폴더 이동
ls -l                                  # index.html 존재 확인
curl http://localhost                  # 현재 웹 페이지 확인
~~~

**조치 - 서버**

~~~bash
sudo cp index.html index.html.bak      # 기존 페이지 백업
echo "<h1>Hello from linux-01</h1>" | sudo tee index.html
                                       # 새로운 웹 페이지 작성
~~~

**검증 - 서버**

~~~bash
cat index.html                         # 변경된 HTML 내용 확인
curl http://localhost                  # Hello from linux-01 확인
~~~

**검증 - PC 브라우저**

~~~bash
# http://192.168.56.10
# F5 새로고침 후 Hello from linux-01 확인
# HTML 파일만 수정하면 reload 필요 없음
~~~

### 9-05 [apache] 웹 문서 작성 시 권한 오류 발생

**현상** sudo echo "내용" > index.html 실행 시 Permission denied

**확인 - 서버**

~~~bash
ls -l /var/www/html/index.html         # 파일 소유자 root 확인
whoami                                 # 현재 사용자 확인
~~~

**조치 - 서버**

~~~bash
echo "<h1>Hello from linux-01</h1>" | sudo tee /var/www/html/index.html
                                       # 관리자 권한으로 파일 작성
~~~

**검증 - 서버**

~~~bash
cat /var/www/html/index.html           # 파일 내용 확인
curl http://localhost                  # 변경된 페이지 확인
# sudo echo를 사용해도 >는 일반 사용자 권한으로 실행됨
# sudo tee를 사용하면 관리자 권한으로 파일 작성 가능
~~~

### 9-06 [apache] 변경한 웹 페이지를 원래대로 복원해야 함

**현상** 변경한 index.html 대신 기존 페이지를 사용해야 함

**확인 - 서버**

~~~bash
cd /var/www/html                       # 웹 문서 폴더 이동
ls -l index.html*                      # 원본 및 백업 파일 확인
~~~

**조치 - 서버**

~~~bash
sudo cp index.html.bak index.html      # 기존 페이지 복원
~~~

**검증 - 서버**

~~~bash
diff index.html index.html.bak         # 출력 없으면 내용 동일
curl http://localhost                  # 기존 웹 페이지 확인
~~~

**검증 - PC 브라우저**

~~~bash
# http://192.168.56.10
# F5 새로고침 후 기존 페이지 확인
~~~

### 9-07 [apache] 웹 문서 및 설정 파일 위치를 모름

**현상** Apache의 웹 문서와 설정 파일을 어디서 수정할지 모름

**확인 - 서버**

~~~bash
ls /var/www                            # 웹 문서 폴더 확인
ls /etc/apache2                        # Apache 설정 폴더 확인
~~~

**조치 - 서버**

~~~bash
ls -l /etc/apache2/sites-enabled       # 현재 활성화된 사이트 확인
grep "^Listen" /etc/apache2/ports.conf # 사용하는 포트 확인
grep -v "#" /etc/apache2/sites-available/000-default.conf | grep .
                                       # 기본 사이트 설정 확인
~~~

**검증 - 서버**

~~~bash
ls -l /var/www/html                    # 기본 웹 문서 확인
# Listen 80                  : HTTP 80번 포트
# DocumentRoot /var/www/html : 기본 웹 문서 위치
# 000-default.conf           : 기본 사이트 설정 파일
# sites-available            : 사용 가능한 사이트 설정
# sites-enabled              : 활성화된 사이트 설정 링크
~~~

### 9-08 [apache] 설정 파일 수정 후 변경 내용이 적용되지 않음

**현상** Apache 설정을 수정했지만 기존 설정으로 동작함

**확인 - 서버**

~~~bash
sudo apache2ctl configtest             # 설정 문법 검사
# Syntax OK 확인
~~~

**조치 - 서버**

~~~bash
sudo systemctl reload apache2          # 변경된 설정 다시 읽기
~~~

**검증 - 서버**

~~~bash
systemctl status apache2 | grep Active # active (running) 확인
curl -I http://localhost               # HTTP 200 OK 확인
# 변경한 설정에 해당하는 웹 페이지도 확인
# reload  : 서비스 유지하면서 설정 다시 읽기
# restart : 서비스 종료 후 다시 시작
~~~

### 9-09 [apache] Apache 설정 파일에 문법 오류 발생

**현상** Syntax error on line N of ...conf 발생

**확인 - 서버**

~~~bash
sudo apache2ctl configtest             # 오류 파일 및 줄 번호 확인
~~~

**조치 - 서버**

~~~bash
sudo vi /etc/apache2/sites-available/shop.conf
                                       # 오류가 발생한 파일 수정
# ServerName, DocumentRoot 오타 확인
# <VirtualHost *:80> 시작 태그 확인
# </VirtualHost> 종료 태그 확인
sudo apache2ctl configtest             # 설정 문법 재검사
# Syntax OK 확인 후 진행
sudo systemctl reload apache2          # 수정된 설정 적용
~~~

**검증 - 서버**

~~~bash
systemctl status apache2               # active (running) 확인
curl -I http://localhost               # HTTP 200 OK 확인
~~~

### 9-10 [apache] AH00558 경고 메시지 발생

**현상** Could not reliably determine the server's fully

~~~bash
#        qualified domain name 메시지 발생
~~~

**확인 - 서버**

~~~bash
sudo apache2ctl configtest             # AH00558 및 Syntax OK 확인
~~~

**조치 - 서버**

~~~bash
# AH00558은 서버 이름을 결정하지 못했다는 경고
# Syntax OK가 출력되면 교재 실습에서는 그대로 진행
sudo systemctl reload apache2          # 설정 적용
~~~

**검증 - 서버**

~~~bash
systemctl status apache2 | grep Active # active (running) 확인
curl -I http://localhost               # HTTP 200 OK 확인
~~~

### 9-11 [apache] 하나의 서버에서 여러 웹 사이트를 운영해야 함

**현상** 하나의 IP와 80번 포트로 쇼핑몰과 블로그를 운영해야 함

**확인 - 서버**

~~~bash
ls /var/www                            # 현재 웹 문서 폴더 확인
ls /etc/apache2/sites-enabled          # 활성화된 사이트 확인
~~~

**조치 - 서버**

~~~bash
sudo mkdir -p /var/www/shop /var/www/blog
                                       # 사이트별 문서 폴더 생성
echo "<h1>SHOP</h1>" | sudo tee /var/www/shop/index.html
                                       # 쇼핑몰 첫 화면 작성
echo "<h1>BLOG</h1>" | sudo tee /var/www/blog/index.html
                                       # 블로그 첫 화면 작성

sudo vi /etc/apache2/sites-available/shop.conf
                                       # 쇼핑몰 설정 파일 생성

# [shop.conf 파일 내용]
# <VirtualHost *:80>
#     ServerName shop.test
#     DocumentRoot /var/www/shop
#     ErrorLog ${APACHE_LOG_DIR}/shop_error.log
#     CustomLog ${APACHE_LOG_DIR}/shop_access.log combined
# </VirtualHost>

sudo vi /etc/apache2/sites-available/blog.conf
                                       # 블로그 설정 파일 생성

# [blog.conf 파일 내용]
# <VirtualHost *:80>
#     ServerName blog.test
#     DocumentRoot /var/www/blog
#     ErrorLog ${APACHE_LOG_DIR}/blog_error.log
#     CustomLog ${APACHE_LOG_DIR}/blog_access.log combined
# </VirtualHost>

sudo a2ensite shop blog                # 두 사이트 활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 설정 적용
~~~

**조치 - PC**

~~~bash
# 메모장을 관리자 권한으로 실행
# C:\Windows\System32\drivers\etc\hosts 파일 열기
# 다음 내용 추가 후 저장
# 192.168.56.10 shop.test blog.test
~~~

**검증 - 서버**

~~~bash
ls /etc/apache2/sites-enabled          # shop.conf, blog.conf 확인
curl -H "Host: shop.test" http://localhost
                                       # <h1>SHOP</h1> 확인
curl -H "Host: blog.test" http://localhost
                                       # <h1>BLOG</h1> 확인
curl http://localhost                  # 기본 사이트 확인
~~~

**검증 - PC**

~~~bash
curl.exe http://shop.test              # SHOP 출력 확인
curl.exe http://blog.test              # BLOG 출력 확인
# http://192.168.56.10 : 기본 사이트
# http://shop.test     : SHOP
# http://blog.test     : BLOG
~~~

### 9-12 [apache] 가상호스트 활성화 시 사이트가 없다는 오류

**현상** ERROR: Site shop does not exist! 발생

**확인 - 서버**

~~~bash
ls -l /etc/apache2/sites-available     # shop.conf 존재 여부 확인
~~~

**조치 - 서버**

~~~bash
sudo vi /etc/apache2/sites-available/shop.conf
                                       # 설정 파일 생성 또는 수정
# [shop.conf 파일 내용]
# <VirtualHost *:80>
#     ServerName shop.test
#     DocumentRoot /var/www/shop
#     ErrorLog ${APACHE_LOG_DIR}/shop_error.log
#     CustomLog ${APACHE_LOG_DIR}/shop_access.log combined
# </VirtualHost>
# 파일 이름 및 .conf 확장자 확인
sudo a2ensite shop                     # 쇼핑몰 사이트 활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 설정 적용
~~~

**검증 - 서버**

~~~bash
ls -l /etc/apache2/sites-enabled       # shop.conf 링크 확인
curl -H "Host: shop.test" http://localhost
                                       # <h1>SHOP</h1> 확인
# shop 문서 폴더와 index.html은 생성되어 있어야 함
~~~

### 9-13 [apache] 사이트 이름으로 접속하면 기본 페이지가 나옴

**현상** shop.test 접속 시 SHOP 대신 기본 페이지 출력

**확인 - 서버**

~~~bash
ls /etc/apache2/sites-enabled          # shop.conf 활성화 여부 확인
grep ServerName /etc/apache2/sites-available/shop.conf
                                       # ServerName shop.test 확인
sudo apache2ctl -S                     # 가상호스트 설정 확인
~~~

**조치 - 서버**

~~~bash
sudo vi /etc/apache2/sites-available/shop.conf
                                       # ServerName 오타가 있으면 수정
# ServerName shop.test
sudo a2ensite shop                     # 비활성 상태라면 활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 변경된 설정 적용
~~~

**검증 - 서버**

~~~bash
curl -H "Host: shop.test" http://localhost
                                       # <h1>SHOP</h1> 확인
~~~

**검증 - PC**

~~~bash
curl.exe http://shop.test              # SHOP 출력 확인
~~~

### 9-14 [apache] 사이트 주소를 찾을 수 없음

**현상** shop.test 접속 시 주소를 찾을 수 없다는 오류 발생

**확인 - 서버**

~~~bash
curl -H "Host: shop.test" http://localhost
                                       # 서버 내부에서 SHOP 출력 확인
~~~

**확인 - PC**

~~~bash
ping -n 2 shop.test                    # 이름을 IP로 변환하는지 확인
~~~

**조치 - PC**

~~~bash
# 메모장을 관리자 권한으로 실행
# C:\Windows\System32\drivers\etc\hosts 파일 열기
# 다음 내용 추가 후 저장
# 192.168.56.10 shop.test blog.test
~~~

**검증 - PC**

~~~bash
ping -n 2 shop.test                    # 192.168.56.10으로 변환 확인
curl.exe http://shop.test              # <h1>SHOP</h1> 확인
curl.exe http://blog.test              # <h1>BLOG</h1> 확인
# hosts : 해당 PC에서 사용하는 이름과 IP 매핑 파일
~~~

### 9-15 [apache] 특정 사이트만 운영을 중단해야 함

**현상** 블로그 사이트만 비활성화하고 다른 사이트는 유지해야 함

**확인 - 서버**

~~~bash
ls /etc/apache2/sites-enabled          # 활성화된 사이트 확인
~~~

**조치 - 서버**

~~~bash
sudo a2dissite blog                    # 블로그 사이트 비활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 설정 적용
~~~

**검증 - 서버**

~~~bash
ls /etc/apache2/sites-enabled          # blog.conf 링크 제거 확인
ls /etc/apache2/sites-available        # blog.conf 원본 유지 확인
curl -H "Host: shop.test" http://localhost
                                       # SHOP 정상 출력 확인
curl -H "Host: blog.test" http://localhost
                                       # 기본 사이트 출력 확인
# a2dissite는 설정 파일이나 웹 문서를 삭제하지 않음
# 기본 사이트가 활성화된 교재 환경을 기준으로 함
~~~

### 9-16 [apache] 웹 사이트에 누가 접속했는지 모름

**현상** 접속 IP, 시간, 요청 페이지 및 결과를 확인해야 함

**확인 - 서버**

~~~bash
ls /var/log/apache2                    # Apache 로그 파일 목록 확인
ls -l /var/log/apache2/shop_access.log # 로그 파일 권한 확인
~~~

**조치 - 서버**

~~~bash
sudo tail -3 /var/log/apache2/shop_access.log
                                       # 최근 접속 기록 3개 확인
~~~

**검증 - 서버**

~~~bash
sudo tail -f /var/log/apache2/shop_access.log
                                       # 실시간 접속 기록 확인
~~~

**검증 - PC**

~~~bash
curl.exe http://shop.test              # 새로운 웹 요청 발생
# 서버 tail -f 창에 GET / 및 200 출력 확인
# Ctrl+C : 실시간 로그 확인 종료

# [access.log 출력 예시]
# 192.168.56.1 - - [21/Nov/2026:10:15:32 +0900] "GET / HTTP/1.1" 200 ...
# 192.168.56.1  : 접속한 PC의 IP
# 날짜 및 시간 : 접속 시간
# GET /        : 요청한 페이지
# HTTP/1.1     : HTTP 프로토콜 버전
# 200          : 요청 처리 성공
~~~

### 9-17 [apache] 404 Not Found 오류 발생

**현상** shop.test/sale.html 접속 시 페이지를 찾을 수 없음

**확인 - 서버**

~~~bash
sudo grep '" 404 ' /var/log/apache2/shop_access.log
                                       # 404 오류 요청 기록 확인
ls -l /var/www/shop                    # 실제 웹 문서 목록 확인
ls -l /var/www/shop/sale.html          # 요청 파일 존재 여부 확인
~~~

**조치 - 서버**

~~~bash
# 파일 이름 또는 요청 경로가 잘못되었다면 올바르게 수정
# sale.html이 실제로 필요한 파일이라면 생성 또는 복원
echo "<h1>SALE</h1>" | sudo tee /var/www/shop/sale.html
                                       # 필요한 웹 문서 생성 예시
~~~

**검증 - PC**

~~~bash
curl.exe -I http://shop.test/sale.html # HTTP 200 OK 확인
~~~

**검증 - 서버**

~~~bash
sudo tail -3 /var/log/apache2/shop_access.log
                                       # sale.html 요청의 200 확인
# 404 : 요청한 파일 또는 경로를 찾을 수 없음
~~~

### 9-18 [apache] 403 Forbidden 오류 발생

**현상** secret.html 파일이 존재하지만 접근할 수 없음

**확인 - 서버**

~~~bash
sudo grep '" 403 ' /var/log/apache2/shop_access.log
                                       # 403 오류 요청 기록 확인
sudo tail -1 /var/log/apache2/shop_error.log
                                       # 오류 발생 원인 확인
ls -l /var/www/shop/secret.html        # -rw------- 권한 확인
# AH00132 : file permissions deny server access
# Permission denied : Apache가 파일을 읽을 수 없음
~~~

**조치 - 서버**

~~~bash
sudo chmod 644 /var/www/shop/secret.html
                                       # 공개용 파일의 읽기 권한 부여
~~~

**검증 - 서버**

~~~bash
ls -l /var/www/shop/secret.html        # -rw-r--r-- 확인
~~~

**검증 - PC**

~~~bash
curl.exe -I http://shop.test/secret.html
                                       # HTTP 200 OK 확인
~~~

**검증 - 서버**

~~~bash
sudo tail -3 /var/log/apache2/shop_access.log
                                       # secret.html 요청의 200 확인
# 600 : 소유자(root)만 읽기 및 쓰기 가능
# 644 : 다른 사용자(Apache)도 읽기 가능
# Apache는 일반적으로 www-data 계정으로 실행됨
# 실제 비공개 파일은 함부로 644로 변경하지 않음
~~~

### 9-19 [apache] 로그 파일을 읽을 수 없음

**현상** access.log 또는 error.log 읽기 시 Permission denied

**확인 - 서버**

~~~bash
ls -l /var/log/apache2/shop_access.log # 로그 파일 소유자 및 권한 확인
# -rw-r----- root adm
~~~

**조치 - 서버**

~~~bash
sudo tail -3 /var/log/apache2/shop_access.log
                                       # 관리자 권한으로 접속 로그 확인
sudo tail -3 /var/log/apache2/shop_error.log
                                       # 관리자 권한으로 오류 로그 확인
~~~

**검증 - 서버**

~~~bash
# Permission denied 없이 로그 내용 출력 확인
# 로그 파일 자체의 권한을 변경할 필요 없음
~~~

### 9-20 [apache] HTTP 오류 발생 횟수를 확인해야 함

**현상** 접속 기록이 많아 오류별 발생 횟수를 파악하기 어려움

**확인 - 서버**

~~~bash
sudo tail -3 /var/log/apache2/shop_access.log
                                       # 최근 요청 및 결과 번호 확인
~~~

**조치 - 서버**

~~~bash
sudo grep '" 404 ' /var/log/apache2/shop_access.log
                                       # 404 오류만 검색
sudo grep '" 403 ' /var/log/apache2/shop_access.log
                                       # 403 오류만 검색
sudo cut -d" " -f9 /var/log/apache2/shop_access.log | sort | uniq -c
                                       # HTTP 상태 코드별 발생 횟수 집계
~~~

**검증 - 출력 예시**

~~~bash
# 5 200 : 정상 요청 5회
# 1 403 : 접근 거부 1회
# 1 404 : 파일 없음 1회
# cut -d" " -f9 : 공백 기준 9번째 필드 추출
# sort          : 결과 정렬
# uniq -c       : 동일한 결과의 개수 출력
~~~

### 9-21 [apache] blog.test에서 BLOG 대신 기본 페이지 출력

**현상** blog.conf와 PC hosts는 작성했지만 기본 페이지가 나옴

~~~bash
# [PDF 38~39페이지 실제 시험 예시 문제]
~~~

**확인 - 서버**

~~~bash
ls /etc/apache2/sites-enabled          # blog.conf 없음 확인
~~~

**조치 - 서버**

~~~bash
sudo a2ensite blog                     # 블로그 사이트 활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 설정 적용
~~~

**검증 - PC**

~~~bash
curl.exe http://blog.test              # <h1>BLOG</h1> 출력 확인
~~~

<a id="week-10"></a>

## 10주차 · samba · nfs · service · logrotate · smtp · dovecot · pop3 · imap · cron

### 10-01 [samba] Windows에서 서버 폴더를 직접 사용하고 싶음

**현상** 파일을 수정할 때마다 scp로 다운로드 및 업로드해야 함

**확인 - 서버**

~~~bash
dpkg -l samba                           # Samba 설치 여부 확인
systemctl status smbd                   # Samba 서비스 상태 확인
~~~

**조치 - 서버**

~~~bash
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
~~~

**검증 - 서버**

~~~bash
systemctl status smbd                  # active (running) 확인
sudo ss -tlnp | grep smbd              # 139, 445번 LISTEN 확인
sudo pdbedit -L                        # Samba 계정 목록 확인
sudo ufw status                        # Samba ALLOW 확인
~~~

**검증 - PC**

~~~bash
# Windows 탐색기 주소창에 다음 주소 입력
# \\192.168.56.10\share
# 사용자 이름 : hgd1234
# 암호 : smbpasswd로 설정한 Samba 암호
# from-pc.txt 파일 생성
~~~

**검증 - 서버**

~~~bash
ls -l /srv/share                       # from-pc.txt 생성 확인
~~~

### 10-02 [samba] Samba 서비스가 꺼져 있음

**현상** Windows 탐색기에서 공유 폴더에 접속할 수 없음

**현상** 오류 코드 0x80070035

**확인 - 서버**

~~~bash
systemctl status smbd                  # inactive (dead), disabled 확인
sudo journalctl -u smbd -n 3 --no-pager
                                       # 서비스 종료 기록 확인
sudo ss -tlnp | grep 445               # 445번 LISTEN 여부 확인
~~~

**조치 - 서버**

~~~bash
sudo systemctl enable --now smbd       # 즉시 실행 및 부팅 시 자동 실행
~~~

**검증 - 서버**

~~~bash
systemctl status smbd                  # active (running), enabled 확인
sudo ss -tlnp | grep 445               # 445번 LISTEN 확인
~~~

**검증 - PC**

~~~bash
# \\192.168.56.10\share
# 공유 폴더 정상 접속 확인
~~~

### 10-03 [samba] 방화벽 때문에 공유 폴더에 접속할 수 없음

**현상** smbd는 정상 실행 중이지만 Windows에서 접속 실패

**확인 - 서버**

~~~bash
systemctl status smbd                  # active (running) 확인
sudo ss -tlnp | grep 445               # 445번 LISTEN 확인
sudo ufw status                        # Samba 허용 규칙 없음 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw allow Samba                   # Samba 관련 포트 허용
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # Samba ALLOW 확인
~~~

**검증 - PC - PowerShell**

~~~bash
Test-NetConnection 192.168.56.10 -Port 445
                                       # TcpTestSucceeded : True 확인
# Windows 탐색기에서 접속 확인
# \\192.168.56.10\share
~~~

### 10-04 [samba] 사용자 이름 또는 암호가 틀렸다는 오류 발생

**현상** 리눅스 계정과 암호를 입력해도 Samba 로그인 실패

**확인 - 서버**

~~~bash
id hgd1234                             # 리눅스 계정 존재 확인
sudo pdbedit -L                        # Samba 계정 등록 여부 확인
~~~

**조치 - 서버**

~~~bash
sudo smbpasswd -a hgd1234              # Samba 계정 및 암호 생성
# New SMB password 입력
# Retype new SMB password 입력
# Added user hgd1234 확인
~~~

**검증 - 서버**

~~~bash
sudo pdbedit -L                        # hgd1234 계정 확인
~~~

**검증 - PC**

~~~bash
# \\192.168.56.10\share
# Samba 전용 암호로 로그인 확인
# Samba 암호는 리눅스 암호와 별도로 관리됨
~~~

### 10-05 [samba] 공유 폴더는 열리지만 파일을 만들 수 없음

**현상** Windows 탐색기에서 공유 폴더 읽기는 가능하지만 쓰기 실패

**확인 - 서버**

~~~bash
ls -ld /srv/share                      # 공유 폴더 소유자 확인
testparm -s                            # 공유 폴더 설정 확인
grep -A 4 '^\[share\]' /etc/samba/smb.conf
                                       # [share] 설정 확인
# read only = yes 또는 폴더 소유자가 root인지 확인
~~~

**조치 - 서버**

~~~bash
sudo chown hgd1234:hgd1234 /srv/share   # 폴더 소유자 변경
sudo vi /etc/samba/smb.conf             # 공유 설정 수정

# [smb.conf 파일 내용]
# [share]
#     path = /srv/share
#     read only = no
#     valid users = hgd1234

testparm -s                            # 설정 검사
sudo systemctl restart smbd            # 변경된 설정 적용
~~~

**검증 - 서버**

~~~bash
ls -ld /srv/share                      # hgd1234 소유 확인
testparm -s                            # read only = No 확인
~~~

**검증 - PC**

~~~bash
# 공유 폴더에서 from-pc.txt 파일 생성
~~~

**검증 - 서버**

~~~bash
ls -l /srv/share                       # from-pc.txt 생성 확인
~~~

### 10-06 [samba] Samba 설정 파일에 오타가 있음

**현상** testparm 실행 시 Unknown parameter 오류 발생

**현상** 서비스는 정상 실행되지만 공유 폴더에 쓰기 불가능

**확인 - 서버**

~~~bash
systemctl status smbd                  # active (running) 확인
testparm -s                            # 잘못된 설정 항목 확인
# Unknown parameter encountered: "read onyl"
# Ignoring unknown parameter "read onyl"
# Loaded services file OK.
# OK가 출력되어도 잘못된 설정은 무시될 수 있음
~~~

**조치 - 서버**

~~~bash
sudo vi /etc/samba/smb.conf             # 설정 오타 수정
# read onyl = no -> read only = no
testparm -s                            # Unknown parameter 없어졌는지 확인
sudo systemctl restart smbd            # 수정된 설정 적용
~~~

**검증 - 서버**

~~~bash
systemctl status smbd                  # active (running) 확인
testparm -s                            # read only = No 확인
~~~

**검증 - PC**

~~~bash
# 공유 폴더에서 새 파일 생성 확인
# read only 기본값은 yes이므로 오타가 있으면 쓰기가 막힐 수 있음
~~~

### 10-07 [samba] 잘못 수정한 Samba 설정을 복구해야 함

**현상** smb.conf 수정 후 공유 폴더가 정상 동작하지 않음

~~~bash
# [설정 변경 전 백업]
sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bak
                                       # 기존 설정 파일 백업
~~~

**확인 - 서버**

~~~bash
testparm -s                            # 설정 오류 확인
ls -l /etc/samba/smb.conf*              # 백업 파일 존재 확인
diff /etc/samba/smb.conf.bak /etc/samba/smb.conf
                                       # 변경된 내용 확인
~~~

**조치 - 서버**

~~~bash
sudo cp /etc/samba/smb.conf.bak /etc/samba/smb.conf
                                       # 기존 설정 파일 복원
testparm -s                            # 복원된 설정 검사
sudo systemctl restart smbd            # 복원된 설정 적용
~~~

**검증 - 서버**

~~~bash
systemctl status smbd                  # active (running) 확인
testparm -s                            # 설정 정상 확인
~~~

**검증 - PC**

~~~bash
# \\192.168.56.10\share
# 공유 폴더 접속 및 파일 생성 확인


# ============================================================
# ② NFS - 리눅스끼리 파일 공유
# ============================================================
~~~

### 10-08 [nfs] 여러 리눅스 서버에서 동일한 폴더를 사용해야 함

**현상** 서버마다 파일을 복사하여 서로 다른 버전의 파일을 사용함

**확인 - 서버**

~~~bash
dpkg -l nfs-kernel-server              # NFS 설치 여부 확인
systemctl status nfs-server            # NFS 서비스 상태 확인
~~~

**조치 - 서버**

~~~bash
sudo apt install -y nfs-kernel-server  # NFS 서버 설치
sudo mkdir -p /srv/nfs                 # 공유할 폴더 생성
sudo chown hgd1234:hgd1234 /srv/nfs     # 폴더 소유자 변경
sudo vi /etc/exports                   # NFS 공유 설정 파일 수정

# [/etc/exports 파일 맨 아래에 추가할 내용]
# /srv/nfs 192.168.56.0/24(rw,sync,no_subtree_check)

sudo exportfs -ra                      # 변경된 공유 설정 적용
~~~

**조치 - 클라이언트**

~~~bash
# 별도 리눅스 클라이언트라면 nfs-common 설치 필요
# sudo apt install -y nfs-common
sudo mkdir -p /mnt/nfs                 # 마운트할 폴더 생성
sudo mount 192.168.56.10:/srv/nfs /mnt/nfs
                                       # 서버 공유 폴더 마운트
~~~

**검증 - 서버**

~~~bash
systemctl status nfs-server            # active (exited) 확인
sudo exportfs -v                       # 공유 폴더 및 허용 IP 확인
~~~

**검증 - 클라이언트**

~~~bash
df -h | grep nfs                       # NFS 마운트 확인
touch /mnt/nfs/hello.txt               # 공유 폴더에 파일 생성
~~~

**검증 - 서버**

~~~bash
ls -l /srv/nfs                         # hello.txt 생성 확인
# 교재에서는 동일한 VM이 서버와 클라이언트 역할을 모두 수행함
# nfs-server의 active (exited)는 정상 상태임
~~~

### 10-09 [nfs] NFS 공유 폴더 마운트 시 접근 거부 발생

**현상** mount.nfs: access denied by server

**확인 - 서버**

~~~bash
systemctl status nfs-server            # NFS 서비스 상태 확인
sudo exportfs -v                       # 공유 허용 IP 확인
cat /etc/exports                       # 공유 설정 확인
# 잘못된 설정 : 192.168.65.0/24
# 올바른 설정 : 192.168.56.0/24
~~~

**조치 - 서버**

~~~bash
sudo vi /etc/exports                   # 허용 IP 대역 수정

# [/etc/exports 파일 내용]
# /srv/nfs 192.168.56.0/24(rw,sync,no_subtree_check)

sudo exportfs -ra                      # 변경된 설정 적용
~~~

**조치 - 클라이언트**

~~~bash
sudo mount 192.168.56.10:/srv/nfs /mnt/nfs
                                       # NFS 마운트 재시도
~~~

**검증 - 서버**

~~~bash
sudo exportfs -v                       # 192.168.56.0/24 확인
~~~

**검증 - 클라이언트**

~~~bash
df -h | grep nfs                       # NFS 마운트 성공 확인
# IP 주소와 옵션 괄호 사이에는 공백을 넣지 않음
~~~

### 10-10 [nfs] 마운트할 폴더가 존재하지 않음

**현상** mount point /mnt/nfs does not exist

**확인 - 클라이언트**

~~~bash
ls -ld /mnt/nfs                        # 마운트할 폴더 존재 확인
# No such file or directory
~~~

**조치 - 클라이언트**

~~~bash
sudo mkdir -p /mnt/nfs                 # 마운트할 폴더 생성
sudo mount 192.168.56.10:/srv/nfs /mnt/nfs
                                       # NFS 공유 폴더 마운트
~~~

**검증 - 클라이언트**

~~~bash
df -h | grep nfs                       # 마운트 성공 확인
ls -l /mnt/nfs                         # 서버 공유 파일 확인
~~~

### 10-11 [nfs] sudo로 파일을 생성해도 Permission denied 발생

**현상** 일반 계정은 파일 생성 가능하지만 sudo 사용 시 실패

**확인 - 클라이언트**

~~~bash
sudo touch /mnt/nfs/root.txt           # Permission denied 발생 확인
~~~

**확인 - 서버**

~~~bash
sudo exportfs -v                       # root_squash 옵션 확인
ls -ld /srv/nfs                        # 공유 폴더 소유자 확인
~~~

**조치 - 클라이언트**

~~~bash
touch /mnt/nfs/hello.txt               # sudo 없이 일반 계정으로 생성
~~~

**검증 - 서버**

~~~bash
ls -l /srv/nfs                         # hello.txt 생성 확인
# root_squash는 정상적인 NFS 보안 기능임
# 클라이언트의 root 권한을 nobody 등의 익명 계정으로 변환함
# 일반 계정으로 파일을 생성할 수 있다면 고장이 아님
# 해결 목적으로 root_squash를 해제하지 않음
~~~

### 10-12 [nfs] 일반 계정과 sudo 모두 파일 생성 불가능

**현상** /mnt/nfs에 새 파일을 만들 수 없음

**현상** touch 및 sudo touch 모두 Permission denied 발생

~~~bash
# [PDF 62~63페이지 시험 예시 문제]
~~~

**확인 - 서버**

~~~bash
ls -ld /srv/nfs                        # 소유자가 root root인지 확인
sudo exportfs -v                       # rw 및 root_squash 확인
~~~

**조치 - 서버**

~~~bash
sudo chown hgd1234:hgd1234 /srv/nfs     # 공유 폴더 소유자 변경
~~~

**검증 - 클라이언트**

~~~bash
touch /mnt/nfs/a.txt                   # 일반 계정으로 파일 생성
~~~

**검증 - 서버**

~~~bash
ls -ld /srv/nfs                        # hgd1234 소유 확인
ls -l /srv/nfs                         # a.txt 생성 확인
# root_squash는 그대로 유지함
# 서버와 클라이언트의 사용자 UID가 일치하는 교재 환경 기준
~~~

### 10-13 [nfs] 재부팅하면 NFS 마운트가 해제됨

**현상** 재부팅 후 /mnt/nfs에서 서버 파일을 볼 수 없음

**확인 - 클라이언트**

~~~bash
df -h | grep nfs                       # NFS 마운트 상태 확인
cat /etc/fstab                         # 자동 마운트 설정 확인
~~~

**조치 - 클라이언트**

~~~bash
sudo cp /etc/fstab /etc/fstab.bak      # 기존 설정 파일 백업
sudo vi /etc/fstab                     # 부팅 시 자동 마운트 설정

# [/etc/fstab 파일 맨 아래에 추가할 내용]
# 192.168.56.10:/srv/nfs /mnt/nfs nfs defaults,_netdev,nofail 0 0

sudo umount /mnt/nfs                   # 기존 마운트 해제
# 이미 마운트가 해제되어 있다면 umount 생략
sudo systemctl daemon-reload           # 변경된 fstab 설정 반영
sudo mount -a                          # fstab 설정으로 마운트
~~~

**검증 - 클라이언트**

~~~bash
df -h | grep nfs                       # NFS 마운트 확인
ls -l /mnt/nfs                         # 공유 파일 확인
# mount -a 실행 시 오류 없이 종료되는지 확인
# _netdev : 네트워크가 필요한 파일시스템
# nofail  : 마운트 실패 시에도 부팅 진행
~~~

### 10-14 [service] journalctl 실행 시 기록이 나오지 않음

**현상** -- No entries -- 출력

**확인 - 서버**

~~~bash
systemctl list-units --type=service --all # 실제 서비스 이름 확인
systemctl status smbd                     # 서비스 존재 및 상태 확인
~~~

**조치 - 서버**

~~~bash
sudo journalctl -u smbd -n 20 --no-pager  # 올바른 서비스 이름으로 조회
sudo journalctl -u smbd --since today     # 오늘 발생한 기록 확인
~~~

**검증 - 서버**

~~~bash
sudo journalctl -u smbd -n 3 --no-pager   # 올바른 서비스 이름으로 조회
# 서비스 이름 또는 조회 시간이 잘못되었는지 확인
# 실제 기록이 없는 경우에도 No entries가 출력될 수 있음
~~~

### 10-15 [logrotate] 로그 파일이 계속 쌓여 저장 공간이 부족해짐

**현상** access.log, error.log 등의 기록 파일 크기가 계속 증가함

**확인 - 서버**

~~~bash
ls -lh /var/log/apache2                # 로그 파일 및 크기 확인
sudo du -sh /var/log/apache2           # 로그 폴더 전체 크기 확인
cat /etc/logrotate.d/apache2           # 로그 순환 설정 확인
~~~

**조치 - 서버**

~~~bash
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
~~~

**검증 - 서버**

~~~bash
ls -lh /var/log/apache2                # 순환된 로그 파일 확인
# access.log       : 현재 기록
# access.log.1     : 이전 기록
# access.log.2.gz  : 압축된 과거 기록
# daily            : 매일 로그 순환
# rotate 14        : 이전 로그 최대 14개 유지
# compress         : 과거 로그 압축
# delaycompress    : 가장 최근 순환 로그는 압축하지 않음
# 실제 로그 순환은 실행 조건이 충족된 후 발생함
~~~

### 10-16 [smtp] mail 명령어가 존재하지 않음

**현상** Command 'mail' not found

**확인 - 서버**

~~~bash
which mail                             # mail 명령어 존재 확인
dpkg -l mailutils                      # mailutils 설치 여부 확인
~~~

**조치 - 서버**

~~~bash
sudo apt install -y mailutils          # mail 명령어 설치
~~~

**검증 - 서버**

~~~bash
which mail                             # mail 실행 파일 경로 확인
dpkg -l mailutils                      # ii 상태 확인
mail --version                         # mail 버전 확인
# mailutils : 메일 작성 및 전송 명령어 제공
# postfix   : 메일을 전달하는 서버 프로그램
~~~

### 10-17 [smtp] 서버 계정끼리 메일을 주고받고 싶음

**현상** 서버에 메일을 전달할 프로그램이 설치되지 않음

**확인 - 서버**

~~~bash
dpkg -l postfix mailutils              # 패키지 설치 여부 확인
systemctl status postfix               # Postfix 서비스 상태 확인
~~~

**조치 - 서버**

~~~bash
sudo apt install -y postfix mailutils  # 메일 서버 및 명령어 설치

# [Postfix 설치 중 설정 창]
# General mail configuration type : Internet Site
# System mail name                : linux-01
# 시스템 이름은 교재 환경의 기존 이름을 유지함

sudo adduser kim1234                   # 받는 사람 계정 생성
# 연습용 리눅스 암호 설정
echo "hi from hgd1234" | mail -s "hello" kim1234
                                       # 제목 hello로 메일 전송
~~~

**검증 - 서버**

~~~bash
systemctl status postfix               # Postfix 서비스 활성화 확인
sudo ss -tlnp | grep :25               # SMTP 25번 LISTEN 확인
sudo ls -l /var/mail                   # kim1234 우체통 생성 확인
sudo grep kim1234 /var/log/mail.log    # status=sent 확인
mailq                                  # Mail queue is empty 확인
~~~

### 10-18 [smtp] Postfix 설치 중 파란 설정 창이 나타남

**현상** apt install postfix 실행 중 설정 유형을 선택하라고 함

**확인 - 서버**

~~~bash
# General mail configuration type 설정 창 확인
# 오류가 아니라 Postfix 초기 설정 과정임
~~~

**조치 - 서버**

~~~bash
# Internet Site 선택
# System mail name : linux-01
# 기존 시스템 이름을 유지하고 Enter
~~~

**검증 - 서버**

~~~bash
systemctl status postfix               # 서비스 활성화 확인
postconf myhostname mydestination      # 메일 서버 이름 및 목적지 확인
sudo ss -tlnp | grep :25               # 25번 LISTEN 확인
# myhostname = linux-01
# mydestination에 linux-01 및 localhost 포함 확인
~~~

### 10-19 [smtp] SMTP 서버에 직접 접속하여 메일을 보내야 함

**현상** mail 명령어 대신 SMTP 프로토콜을 직접 사용하고 싶음

**확인 - 서버**

~~~bash
systemctl status postfix               # Postfix 실행 확인
sudo ss -tlnp | grep :25               # SMTP 포트 확인
id kim1234                             # 받는 사람 계정 확인
~~~

**조치 - 서버**

~~~bash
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
~~~

**검증 - 서버**

~~~bash
sudo grep kim1234 /var/log/mail.log | tail -3
                                       # status=sent 확인
sudo ls -l /var/mail/kim1234           # 메일 파일 확인
mailq                                  # Mail queue is empty 확인
# DATA 입력 후 제목과 본문 사이에 빈 줄을 입력함
# 점(.)만 있는 줄로 메일 데이터 입력 종료
~~~

### 10-20 [smtp] SMTP 명령어 입력 시 554 오류 발생

**현상** nc로 SMTP 서버에 접속한 뒤 메일 전송이 거부됨

**확인 - 서버**

~~~bash
nc -C localhost 25                     # SMTP 접속 확인
# 220 linux-01 ESMTP Postfix
# EHLO 없이 MAIL FROM부터 입력했는지 확인
~~~

**조치 - nc 접속 상태**

~~~bash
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
~~~

**검증 - 서버**

~~~bash
sudo grep kim1234 /var/log/mail.log | tail -3
                                       # status=sent 확인
mailq                                  # 메일 큐 확인
# 교재의 554 오류 사례는 EHLO 누락에 해당함
# 실제 554 오류는 다른 원인으로도 발생할 수 있음
~~~

### 10-21 [smtp] 메일을 보냈지만 받는 사람에게 도착하지 않음

**현상** status=bounced (unknown user: "kim123")

**확인 - 서버**

~~~bash
sudo grep bounced /var/log/mail.log    # 전송 실패 기록 확인
id kim123                              # 잘못된 계정 존재 여부 확인
id kim1234                             # 올바른 계정 존재 여부 확인
# unknown user : 존재하지 않는 계정
# dsn=5.1.1    : 잘못된 수신자 주소
~~~

**조치 - 서버**

~~~bash
echo "hi" | mail -s "test" kim1234     # 올바른 계정으로 다시 전송
~~~

**검증 - 서버**

~~~bash
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # status=sent 확인
sudo ls -l /var/mail/kim1234           # 수신자 우체통 확인
mailq                                  # 메일 큐 확인
# bounced : 배달 실패 후 보낸 사람에게 반환
# bounced된 메일은 자동으로 다시 전송되지 않음
~~~

### 10-22 [smtp] 특정 메일의 전송 과정만 확인하고 싶음

**현상** mail.log에 기록이 많아 특정 메일의 상태를 찾기 어려움

**확인 - 서버**

~~~bash
sudo tail -20 /var/log/mail.log        # 최근 메일 기록 확인
sudo grep kim1234 /var/log/mail.log    # 수신자 관련 기록 확인
~~~

**조치 - 서버**

~~~bash
sudo grep 1A80460BAF /var/log/mail.log
                                       # 동일한 큐 ID의 기록만 검색
# 1A80460BAF는 교재의 예시 큐 ID
# 실제 로그에서 확인한 큐 ID로 바꿔서 실행
~~~

**검증 - 출력 내용**

~~~bash
# postfix/qmgr  : 메일 큐 관리
# postfix/local : 로컬 계정으로 메일 배달
# postfix/smtp  : 외부 메일 서버로 전달
# status=sent   : 배달 성공
# status=bounced : 배달 실패 및 반환
# status=deferred : 일시적 실패, 재시도 대기
# removed       : 해당 메일의 큐 처리 종료
# removed만으로 배달 성공 여부를 판단하지 않음
~~~

### 10-23 [smtp] Postfix 서비스가 꺼져 메일이 전송되지 않음

**현상** mailq 실행 시 mail system is down 발생

**확인 - 서버**

~~~bash
mailq                                  # 메일 시스템 오류 확인
systemctl status postfix               # inactive (dead) 확인
~~~

**조치 - 서버**

~~~bash
sudo systemctl start postfix           # Postfix 서비스 시작
~~~

**검증 - 서버**

~~~bash
systemctl status postfix               # 서비스 활성화 확인
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # 기다리던 메일 status=sent 확인
mailq                                  # Mail queue is empty 확인
# Postfix가 중지된 동안 접수된 메일은 대기할 수 있음
# 서비스를 시작하면 대기 중인 메일을 처리함
~~~

### 10-24 [smtp] 재부팅 이후 메일을 받을 수 없음

**현상** 재부팅 후 Postfix가 실행되지 않음

**현상** mailq 실행 시 mail system is down

~~~bash
# [PDF 66~67페이지 시험 예시 문제]
~~~

**확인 - 서버**

~~~bash
systemctl status postfix               # inactive (dead), disabled 확인
mailq                                  # mail system is down 확인
~~~

**조치 - 서버**

~~~bash
sudo systemctl enable --now postfix    # 즉시 실행 및 자동 실행 등록
~~~

**검증 - 서버**

~~~bash
systemctl status postfix               # active, enabled 확인
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # status=sent 확인
mailq                                  # Mail queue is empty 확인
# start        : 현재 서비스만 실행
# enable --now : 현재 실행 + 부팅 시 자동 실행
~~~

### 10-25 [smtp] PC에서 SMTP 서버에 접속할 수 없음

**현상** 서버 내부에서는 SMTP 접속이 되지만 PC에서는 실패

**확인 - 서버**

~~~bash
systemctl status postfix               # Postfix 서비스 상태 확인
sudo ss -tlnp | grep :25               # 25번 LISTEN 확인
sudo ufw status                        # 25/tcp 허용 규칙 확인
~~~

**확인 - PC - PowerShell**

~~~bash
Test-NetConnection 192.168.56.10 -Port 25
                                       # TcpTestSucceeded : False 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw allow 25/tcp                  # SMTP 포트 허용
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # 25/tcp ALLOW 확인
~~~

**검증 - PC - PowerShell**

~~~bash
Test-NetConnection 192.168.56.10 -Port 25
                                       # TcpTestSucceeded : True 확인
# True는 TCP 접속 성공을 의미함
# 실제 메일 배달 성공은 mail.log에서 별도로 확인
~~~

### 10-26 [smtp] 외부 메일로 보냈지만 답장을 받을 수 없음

**현상** VM에서 외부 메일 서버로 보내더라도 답장이 오지 않음

**확인 - 서버**

~~~bash
postconf myhostname mydestination      # 메일 서버 이름 및 목적지 확인
# myhostname = linux-01
# 사설 IP 및 VM 내부에서 사용하는 이름임
~~~

**확인 - PC - PowerShell**

~~~bash
Resolve-DnsName tukorea.ac.kr -Type MX  # 학교 메일 서버 MX 확인
# 교재에서는 Google 메일 서버 주소가 출력됨
~~~

**조치**

~~~bash
# 외부에서 메일을 받으려면 일반적으로 다음 조건이 필요함
# 1. 실제 도메인 이름
# 2. 외부에서 접근 가능한 공인 IP 또는 메일 서버
# 3. DNS에 MX 및 해당 서버 주소 등록
# 4. SMTP 서비스 및 네트워크 연결 허용
# 교재 실습에서는 외부 수신 환경을 구축하지 않음
~~~

**검증 - VM 내부 메일**

~~~bash
echo "test" | mail -s "test" kim1234
sudo grep kim1234 /var/log/mail.log | tail -1
                                       # 내부 메일 status=sent 확인
# MX : 해당 도메인의 메일을 받을 서버를 지정하는 DNS 레코드
# 외부 메일 발송은 교재에서 선생님 시연용임
# 학생은 VM 내부 계정끼리만 메일을 전송함
~~~

### 10-27 [dovecot] 메일 프로그램으로 메일을 받을 수 없음

**현상** SSH로 서버에 접속해야만 메일을 확인할 수 있음

**확인 - 서버**

~~~bash
dpkg -l dovecot-pop3d dovecot-imapd    # 설치 여부 확인
systemctl status dovecot               # Dovecot 서비스 상태 확인
sudo ss -tlnp | grep dovecot           # 메일 수신 포트 확인
~~~

**조치 - 서버**

~~~bash
sudo apt install -y dovecot-pop3d dovecot-imapd
                                       # POP3 및 IMAP 서버 설치
~~~

**검증 - 서버**

~~~bash
systemctl status dovecot               # active (running) 확인
sudo ss -tlnp | grep dovecot           # 110, 143번 LISTEN 확인
# 110 : POP3
# 143 : IMAP
# 993 : IMAPS
# 995 : POP3S
~~~

### 10-28 [pop3] POP3를 이용하여 받은 메일을 확인해야 함

**현상** kim1234 계정의 우체통에 저장된 메일을 읽고 싶음

**확인 - 서버**

~~~bash
systemctl status dovecot               # Dovecot 서비스 상태 확인
sudo ss -tlnp | grep :110              # POP3 포트 확인
sudo ls -l /var/mail/kim1234           # 수신자 메일 파일 확인
~~~

**조치 - 서버**

~~~bash
nc -C localhost 110                    # POP3 서버 접속

# [nc 접속 후 다음 명령을 순서대로 직접 입력]
# USER kim1234
# PASS 실제_연습용_리눅스_암호
# STAT
# RETR 1
# QUIT
~~~

**검증 - POP3 응답**

~~~bash
# +OK Dovecot ready. : 서버 접속 성공
# +OK Logged in.    : 로그인 성공
# +OK 2 ...         : 메일 2통 존재
# Subject: hello    : 첫 번째 메일 제목 확인
# -ERR              : 명령 또는 인증 실패
# POP3의 RETR 명령 자체는 메일을 삭제하지 않음
# 교재에서는 mail과 nc로 보낸 메일 2통을 확인함
~~~

### 10-29 [imap] IMAP을 이용하여 받은 메일을 확인해야 함

**현상** 서버에 메일을 유지하면서 원하는 메일을 확인하고 싶음

**확인 - 서버**

~~~bash
systemctl status dovecot               # Dovecot 서비스 상태 확인
sudo ss -tlnp | grep :143              # IMAP 포트 확인
~~~

**조치 - 서버**

~~~bash
nc -C localhost 143                    # IMAP 서버 접속

# [nc 접속 후 다음 명령을 순서대로 직접 입력]
# a1 LOGIN kim1234 실제_연습용_리눅스_암호
# a2 SELECT INBOX
# a3 FETCH 1 BODY[HEADER.FIELDS (SUBJECT)]
# a4 LOGOUT
~~~

**검증 - IMAP 응답**

~~~bash
# * OK Dovecot ready. : 서버 접속 성공
# a1 OK              : 로그인 성공
# * 2 EXISTS         : 메일 2통 존재
# Subject: hello     : 첫 번째 메일 제목 확인
# a4 OK              : 로그아웃 성공
# a1, a2, a3, a4는 명령과 응답을 구분하는 태그임
~~~

### 10-30 [mail] nc로 메일 서버에 접속할 수 없음

**현상** nc: Connection refused

**확인 - 서버**

~~~bash
systemctl status postfix               # SMTP 서비스 확인
systemctl status dovecot               # POP3 및 IMAP 서비스 확인
sudo ss -tlnp | grep -E ':(25|110|143)[[:space:]]'
                                       # 메일 관련 LISTEN 포트 확인
~~~

**조치 - 서버**

~~~bash
# SMTP 서비스가 꺼져 있다면
sudo systemctl start postfix           # SMTP 서비스 시작
# POP3 또는 IMAP 서비스가 꺼져 있다면
sudo systemctl start dovecot           # 메일 수신 서비스 시작
~~~

**검증 - 서버**

~~~bash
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
~~~

### 10-31 [dovecot] POP3 또는 IMAP 로그인 실패

**현상** -ERR [AUTH] Authentication failed.

**확인 - 서버**

~~~bash
id kim1234                             # 리눅스 계정 존재 확인
sudo grep "auth failed" /var/log/mail.log | tail -1
                                       # 인증 실패 기록 확인
# user=<kim1234> 확인
~~~

**조치 - 서버**

~~~bash
# 계정 이름 및 입력한 암호가 맞는지 먼저 확인
# 암호를 잊었다면 연습용 계정의 암호 재설정
sudo passwd kim1234                    # 리눅스 계정 암호 변경
# password updated successfully 확인
~~~

**검증 - 서버**

~~~bash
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
~~~

### 10-32 [dovecot] PC에서 POP3 및 IMAP 서버에 접속할 수 없음

**현상** 서버 내부에서는 접속되지만 PC에서는 접속 실패

**확인 - 서버**

~~~bash
systemctl status dovecot               # active (running) 확인
sudo ss -tlnp | grep dovecot           # 110, 143번 LISTEN 확인
sudo ufw status                        # 방화벽 허용 여부 확인
~~~

**확인 - PC - PowerShell**

~~~bash
Test-NetConnection 192.168.56.10 -Port 110
                                       # POP3 접속 확인
Test-NetConnection 192.168.56.10 -Port 143
                                       # IMAP 접속 확인
# TcpTestSucceeded : False 확인
~~~

**조치 - 서버**

~~~bash
sudo ufw allow 110/tcp                 # POP3 포트 허용
sudo ufw allow 143/tcp                 # IMAP 포트 허용
# 실제 필요한 포트만 허용함
~~~

**검증 - 서버**

~~~bash
sudo ufw status                        # 110/tcp, 143/tcp ALLOW 확인
~~~

**검증 - PC - PowerShell**

~~~bash
Test-NetConnection 192.168.56.10 -Port 110
Test-NetConnection 192.168.56.10 -Port 143
                                       # TcpTestSucceeded : True 확인
# 교재의 실습 네트워크 기준
# 실제 운영 환경에서는 TLS를 사용한 암호화 접속 권장
~~~

### 10-33 [cron] 서버 상태를 메일로 받고 싶음

**현상** cron 작업 결과 및 디스크 상태를 메일로 받고 싶음

**확인 - 서버**

~~~bash
systemctl status cron                  # cron 서비스 상태 확인
systemctl status postfix               # 메일 전송 서비스 확인
crontab -l                             # 현재 예약 작업 확인
~~~

**조치 - 서버**

~~~bash
crontab -e                             # 예약 작업 수정

# [crontab에 추가할 내용]
# MAILTO=hgd1234
# */2 * * * * df -h /

# MAILTO : cron 실행 결과를 받을 계정
# */2    : 2분마다 실행
# df -h / : 루트 파일시스템 사용량 확인
~~~

**검증 - 서버**

~~~bash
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
~~~

### 10-34 [cron] 2분마다 메일이 계속 도착함

**현상** 디스크 사용량 메일이 2분마다 반복적으로 수신됨

**확인 - 서버**

~~~bash
crontab -l                             # 반복 예약 작업 확인
sudo grep hgd1234 /var/log/mail.log | tail -5
                                       # 반복 메일 전송 기록 확인
~~~

**조치 - 서버**

~~~bash
crontab -l > ~/cron.bak                # 기존 예약 작업 백업
crontab -e                             # 예약 작업 수정

# 다음 테스트용 예약 작업 삭제
# */2 * * * * df -h /
# MAILTO=hgd1234도 실습용으로만 추가했다면 삭제
# 다른 예약 작업에 필요한 MAILTO 설정은 유지함
~~~

**검증 - 서버**

~~~bash
crontab -l                             # 테스트 예약 작업 삭제 확인
# 2분 이상 기다린 뒤 확인
sudo tail -5 /var/log/mail.log         # 테스트 메일 추가 전송 여부 확인
# crontab -r은 모든 예약 작업을 삭제하므로 사용하지 않음
~~~
