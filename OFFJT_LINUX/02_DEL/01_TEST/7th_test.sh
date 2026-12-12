# [1 cron] crontab 경로가 잘못 됨
# [현상] backup.sh가 미실행 
# [확인]
crontab -l             # 예약 작업 확인
ls -l ~/bin/backup.sh  # 스크립트 존재 확인
# [조치]
crontab -e             # 예약 작업 수정
#backup.sh -> /home/hgd1234/bin/backup.sh 
# [검증]
crontab -l                          # 절대 경로 등록 확인
journalctl -u cron -n 3 --no-pager  # cron 실행 기록 확인
ls -lh /data/backup                 # 백업 파일 생성 확인


# [2 cron] backup.sh 실행 권한 없음
# [현상] cron CMD 기록은 있지만 백업 파일이 생성되지 않음
# [확인]
ls -l ~/bin/backup.sh               # 실행 권한(x) 확인
journalctl -u cron -n 3 --no-pager  # cron CMD 기록 확인
# [조치]
chmod u+x ~/bin/backup.sh           # 소유자에게 실행 권한 부여
# [검증]
ls -l ~/bin/backup.sh               # 실행 권한(x) 확인
~/bin/backup.sh                     # 스크립트 직접 실행
ls -lh /data/backup                 # 백업 파일 생성 확인
tail -1 /data/backup/backup.log     # 백업 완료 로그 확인


# [3 cron] crontab에서 % 문자를 그대로 사용
# [현상] %가 줄바꿈으로 처리되어 명령어가 잘리고 실행 실패
# [확인]
crontab -l                          # 예약 명령에 % 문자 확인
# [조치]
vi ~/bin/backup.sh                  # date 명령을 스크립트 내부에 작성
# stamp=$(date +%Y%m%d_%H%M)
crontab -e                          # 예약 작업 수정
# date 명령 대신 스크립트 실행으로 변경
# */2 * * * * /home/hgd1234/bin/backup.sh
# [검증]
bash -n ~/bin/backup.sh             # 스크립트 문법 검사
crontab -l                          # 예약 작업 수정 확인
journalctl -u cron -n 3 --no-pager  # cron 실행 기록 확인
ls -lh /data/backup                 # 백업 파일 생성 확인
tail -1 /data/backup/backup.log     # 백업 완료 로그 확인


# [4 cron] crontab -r 명령어 사용
# [현상] 확인 질문 없이 모든 예약 작업이 삭제됨
# [확인]
crontab -l                          # 예약 작업 목록 확인
# no crontab for hgd1234 : 등록된 crontab 없음
# [조치 - 삭제 전]
crontab -l > cron.bak               # 예약 작업 목록 백업
cat cron.bak                        # 백업 내용 확인
# [조치 - 삭제 후]
crontab cron.bak                    # 기존 백업 파일로 예약 작업 복원
# [검증]
crontab -l                          # 예약 작업 복원 확인
crontab -l | diff - cron.bak        # 출력이 없으면 백업 내용과 동일


# [5 apt] tree 프로그램 미설치
# [현상] tree 실행 시 Command not found 발생
# [확인]
tree                                # Command not found 확인
apt policy tree                     # Installed: (none) 확인
# [조치]
sudo apt update                     # 저장소 패키지 목록 갱신(Hit, Get 출력)
sudo apt install -y tree            # tree 설치(Setting up tree 출력)
# [검증]
dpkg -l tree                        # ii : 정상 설치 상태 확인
tree -L 1 ~                         # 홈 디렉터리 트리 구조 출력 확인


# [6 apt] 사용하지 않는 프로그램 및 설정 삭제
# [현상] 사용하지 않는 tree 프로그램과 설정 파일이 남아 있음
# [확인]
dpkg -l tree                        # ii 또는 rc 상태 확인 
# [조치]
sudo apt purge -y tree              # 프로그램 및 패키지 설정 파일 삭제
# 삭제 대상 목록에서 tree* 출력 확인
# [검증]
dpkg -l tree                        # ii, rc 상태가 남아 있지 않은지 확인
apt policy tree                     # Installed: (none) 확인
which tree                          # 실행 파일 경로가 출력되지 않는지 확인
# ii : 설치됨 
# rc : 프로그램은 삭제되었지만 설정 파일이 남아 있음


# [7 apt] 설치된 패키지 목록 및 개수 확인
# [현상] 서버에 어떤 패키지가 몇 개 설치되어 있는지 모름
# [확인]
apt list --installed                    # 설치된 패키지 전체 목록 확인
# [조치]
apt list --installed 2>/dev/null | wc -l # 설치 목록의 줄 수 확인
# [검증]
apt list --installed 2>/dev/null | grep ^openssh
# [installed]           : 설치된 패키지
# [installed,automatic] : 의존성으로 자동 설치된 패키지
# wc -l 결과에는 목록 제목 줄이 포함될 수 있음


# [8 apt] ls 명령어가 어느 패키지에 속하는지 모름
# [현상] ls 명령어는 실행되지만 소속 패키지를 모름
# [확인]
which ls                               # /usr/bin/ls 출력 확인
# [조치]
dpkg -S /usr/bin/ls                    # 해당 파일의 소속 패키지 검색
# [검증]
dpkg -l coreutils                      # ii : 정상 설치 상태 확인
dpkg -L coreutils | grep /usr/bin/ls   # 패키지에 ls 파일이 포함되는지 확인
# coreutils: /usr/bin/ls


# [9 apt] sshd 실행 파일 위치를 모름
# [현상] openssh-server는 설치되어 있지만 실행 파일 위치를 모름
# [확인]
dpkg -l openssh-server | tail -1       # ii : 정상 설치 상태 확인
# [조치]
dpkg -L openssh-server | grep bin      # 패키지가 설치한 실행 파일 경로 검색
# [검증]
which sshd                             # /usr/sbin/sshd 출력 확인
dpkg -S /usr/sbin/sshd                 # openssh-server 소속 확인


# [10 apt] 패키지 캐시가 쌓여 디스크 용량 부족
# [현상] 다운로드한 .deb 파일이 /var/cache/apt에 쌓임
# [확인]
sudo du -sh /var/cache/apt             # 캐시 디렉터리 용량 확인
# [조치]
sudo apt clean                         # 다운로드한 패키지 캐시 삭제
# [검증]
sudo du -sh /var/cache/apt             # 캐시 용량 감소 확인
# 교재 예시: M 단위에서 K 단위로 감소


# [11 apt] 오래된 커널 및 불필요한 패키지가 남아 있음
# [현상] apt upgrade 후 no longer required 메시지 발생
# [확인]
sudo apt upgrade                       # 불필요한 패키지 안내 확인
df -h /boot                            # /boot 디스크 사용량 확인
uname -r                               # 현재 사용 중인 커널 버전 확인
# [조치]
sudo apt autoremove --purge            # 불필요한 패키지 및 설정 삭제
# [검증]
df -h /boot                            # /boot 사용량 감소 확인
sudo apt autoremove --dry-run          # 추가 삭제 대상이 없는지 확인


# [12 apt] 설치한 tree와 htop의 상태 및 파일 확인
# [현상] 패키지가 정상적으로 설치되었는지 확인 필요
# [확인]
dpkg -l tree htop | tail -2            # 두 패키지 모두 ii 상태 확인
# [조치]
dpkg -L tree | grep bin                # tree가 설치한 실행 파일 검색
dpkg -S /usr/bin/tree                  # 실행 파일의 소속 패키지 검색
# [검증]
which tree                             # /usr/bin/tree 출력 확인
which htop                             # htop 실행 파일 경로 확인
tree --version                         # tree 정상 실행 확인
htop --version                         # htop 정상 실행 확인


# [13 apt] 설치된 프로그램이 dpkg 목록에 나오지 않음
# [현상] hwctl이 설치되어 있지만 dpkg에서 검색되지 않음
# [확인]
dpkg -l | grep -c hwctl                # 0 출력 확인
# [조치]
snap list                              # snap으로 설치된 패키지 목록 확인
# [검증]
snap list | grep hwctl                 # hwctl이 snap으로 설치됐는지 확인
# apt와 snap은 서로 다른 패키지 관리 시스템


# [14 apt] 패키지 이름으로 실행 파일을 찾을 수 없음
# [현상] which openssh-server 실행 시 아무것도 출력되지 않음
# [확인]
which openssh-server                   # 출력 없음 확인
dpkg -l openssh-server | tail -1       # 패키지 설치 여부 확인
# [조치]
which sshd                             # 실제 명령어 이름으로 검색
dpkg -L openssh-server | grep bin      # 패키지가 설치한 실행 파일 검색
# [검증]
dpkg -S /usr/sbin/sshd                 # openssh-server 소속 확인
# 패키지 이름 : openssh-server
# 명령어 이름 : sshd
# 실행 파일   : /usr/sbin/sshd


# [15 apt] 다른 apt 작업으로 인해 패키지 설치 실패
# [현상] Could not get lock 오류 발생
# [확인]
ps -ef | grep -E 'apt|dpkg'            # 실행 중인 패키지 관리 작업 확인
# [조치]
sleep 60                               # 다른 apt 작업이 끝날 때까지 대기
sudo apt install -y htop               # 패키지 설치 재시도
# [검증]
dpkg -l htop                           # ii : 정상 설치 상태 확인
htop --version                         # 정상 실행 확인
# 주의: lock 파일을 강제로 삭제하지 않음


# [16 apt] 패키지 이름을 찾을 수 없음
# [현상] Unable to locate package nodejss 오류 발생
# [확인]
apt search --names-only ^nodejs        # 올바른 패키지 이름 검색
apt policy nodejs                      # 설치 후보 버전 확인
# [조치]
sudo apt update                        # 패키지 목록 갱신
sudo apt install -y nodejs             # 올바른 패키지 이름으로 설치
# [검증]
dpkg -l nodejs                         # ii : 정상 설치 상태 확인
node --version                         # 정상 실행 확인


# [17 apt] 과거 패키지 설치 및 삭제 기록을 모름
# [현상] 언제 어떤 패키지를 설치하거나 삭제했는지 확인 필요
# [확인]
ls -l /var/log/apt/history.log         # apt 기록 파일 존재 확인
# [조치]
cat /var/log/apt/history.log           # 전체 패키지 관리 기록 확인
grep Commandline /var/log/apt/history.log
                                       # 실행했던 apt 명령어 검색
# [검증]
grep Commandline /var/log/apt/history.log | tail -3
                                       # 최근 apt 명령어 3개 확인
tail -20 /var/log/apt/history.log      # 최근 설치 및 삭제 상세 기록 확인
# Start-Date  : 작업 시작 시간
# Commandline : 실행한 명령어
# Install     : 설치한 패키지
# Remove      : 삭제한 패키지
# Upgrade     : 업그레이드한 패키지
# End-Date    : 작업 종료 시간


# [18 apt] 다른 apt 작업으로 인해 패키지 설치 실패
# [현상] Could not get lock 오류 발생
# [확인]
sudo apt install -y htop                # lock 오류 확인
ps -ef | grep -E 'apt|dpkg'             # 실행 중인 apt 작업 확인
# unattended-upgr : 자동 보안 업데이트 진행 중
# [조치]
sleep 120                               # 2분 대기
sudo apt install -y htop                # 설치 재시도
# [검증]
dpkg -l htop                            # ii : 정상 설치 상태 확인
htop --version                          # 정상 실행 확인
# 주의: lock 파일을 강제로 삭제하지 않음
# 작업이 계속 진행 중이면 추가로 대기


# [19 apt] 패키지 이름을 찾을 수 없음
# [현상] Unable to locate package nodejss 오류 발생
# [확인]
sudo apt install -y nodejss             # 패키지 검색 실패 확인
apt search --names-only ^nodejs 2>/dev/null
                                        # 올바른 패키지 이름 검색
# [조치]
sudo apt update                         # 패키지 목록 갱신
sudo apt install -y nodejs              # 올바른 이름으로 설치
# [검증]
dpkg -l nodejs                          # ii : 정상 설치 상태 확인
node --version                          # 설치된 버전 확인
# 그래도 검색되지 않으면 저장소 설정 확인


# [20 apt] 인터넷이 없는 환경에서 패키지 설치 필요
# [현상] 인터넷이 연결되지 않아 apt로 패키지를 받을 수 없음
# [확인 - 인터넷 연결된 서버]
apt policy python3.8                    # 설치 후보 버전 확인
apt policy python3.8-venv               # venv 패키지 설치 후보 확인
# [조치 - 인터넷 연결된 서버]
sudo apt clean                          # 기존 패키지 캐시 삭제
sudo apt install --download-only -y python3.8 python3.8-venv
                                        # 본체 및 필요한 의존성 다운로드
mkdir -p ~/offline                      # 오프라인 설치용 폴더 생성
cd ~/offline                            # 해당 폴더로 이동
cp /var/cache/apt/archives/*.deb .       # 다운로드한 .deb 파일 복사
# [검증]
ls -lh ~/offline                        # 다운로드한 패키지 목록 확인
# python3.8_*.deb                       : Python 3.8 본체
# python3.8-venv_*.deb                  : 가상환경 패키지
# libpython3.8-minimal_*.deb             : 의존성 패키지
# libpython3.8-stdlib_*.deb              : 표준 라이브러리
# 이후 offline 폴더 전체를 USB 또는 scp로 이동


# [21 apt] 다운로드한 .deb 파일로 오프라인 설치
# [현상] 인터넷 없이 Python 3.8을 설치해야 함
# [확인]
cd ~/offline                            # 패키지 파일이 있는 폴더 이동
ls -lh *.deb                            # 설치할 패키지 파일 확인
python3 --version                       # 기존 Python 버전 확인
# [조치]
sudo apt install -y ./*.deb             # 폴더 내 모든 .deb 파일 설치
# Setting up python3.8 출력 확인
# [검증]
dpkg -l python3.8 python3.8-venv        # ii : 정상 설치 상태 확인
python3 --version                       # 기존 Python 3.14.4 확인
python3.8 --version                     # 추가 설치한 Python 3.8.20 확인
# ./ : 현재 디렉터리의 파일임을 명시
# *.deb : 확장자가 .deb인 모든 파일
# Depends 오류 : 필요한 의존성 패키지가 부족함


# [22 apt] Python 3.8 전용 가상환경 생성
# [현상] 기본 Python은 유지하면서 Python 3.8 프로젝트를 실행해야 함
# [확인]
python3 --version                       # 기본 Python 버전 확인
python3.8 --version                     # Python 3.8 설치 확인
dpkg -l python3.8-venv                  # 가상환경 패키지 설치 확인
# [조치]
python3.8 -m venv ~/py38                # Python 3.8 가상환경 생성
source ~/py38/bin/activate              # 가상환경 활성화
# [검증]
python --version                        # Python 3.8.20 출력 확인
which python                            # ~/py38/bin/python 경로 확인
deactivate                              # 가상환경 종료
python3 --version                       # 기본 Python 버전 유지 확인


# [23 apt] 패키지 다운로드 속도가 느림
# [현상] 해외 저장소에서 패키지를 다운로드할 때 속도가 느림
# [확인]
F=/etc/apt/sources.list.d/ubuntu.sources
                                        # 저장소 설정 파일 경로 지정
grep URIs "$F"                          # 현재 저장소 주소 확인
# [조치]
sudo cp "$F" ~/ubuntu.sources.bak       # 기존 저장소 설정 백업
sudo sed -i "s#//[a-z.]*archive.ubuntu.com#//mirror.kakao.com#" "$F"
                                        # 국내 카카오 미러로 변경
sudo apt update                         # 변경된 저장소 목록 갱신
# [검증]
grep URIs "$F"                          # 변경된 저장소 주소 확인
# URIs: http://mirror.kakao.com/ubuntu/
# URIs: http://security.ubuntu.com/ubuntu/
# archive 주소만 변경하고 security 주소는 유지
# apt update에서 Hit, Get 출력 및 오류 여부 확인


# [24 apt] 저장소 주소 변경 후 오류 발생
# [현상] 저장소 주소 변경 후 apt update 실패
# [확인]
F=/etc/apt/sources.list.d/ubuntu.sources
grep URIs "$F"                          # 현재 저장소 주소 확인
ls -l ~/ubuntu.sources.bak              # 기존 백업 파일 존재 확인
# [조치]
sudo cp ~/ubuntu.sources.bak "$F"       # 기존 저장소 설정 복원
sudo apt update                         # 패키지 목록 다시 갱신
# [검증]
grep URIs "$F"                          # 기존 저장소 주소 복원 확인
diff "$F" ~/ubuntu.sources.bak          # 백업 파일과 현재 설정 비교
# diff 출력이 없으면 두 파일의 내용이 동일함
# apt update에서 오류가 발생하지 않는지 확인


# [25 apt] 과거 패키지 설치 및 삭제 기록을 모름
# [현상] 언제 어떤 패키지를 설치하거나 삭제했는지 기억나지 않음
# [확인]
ls -l /var/log/apt/history.log          # apt 기록 파일 존재 확인
# [조치]
cat /var/log/apt/history.log            # 전체 패키지 관리 기록 확인
grep Commandline /var/log/apt/history.log
                                        # 실행한 apt 명령어 검색
# [검증]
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