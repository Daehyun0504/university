# package management
# 설치: app store - apt - dpkg
# 패키지: 프로그램, 설정, 설명서 (.deb)
# 자주하는실수: Could not get lock, Unable to locate
# 패키지 파일: history.log
# apt: update, install, upgrade, remove, purge, clean, search, policy, list (--installed, --upgradable), clean
# apt-mark: hold, unhold, showhold
# dpkg: -l, -L, -S
# command: which, add-apt-repository 
# package file: /var/run/reboot-required, /var/log/apt/history.log

# package install
sudo apt update
sudo apt install -y tree htop vnstat jq ncdu
sudo apt purge -y tree
sudo apt remove -y vnstat
apt search --names-only ^jq 2>/dev/null
apt policy jq 2>/dev/null
dpkg -l vnstat | tail -1
tree -L 1 ~
ncdu /var/log

# package upgrade 
sudo apt update
apt list --upgradable 2>/dev/null | grep ^snapd
sudo apt-mark hold snapd
apt-mark showhold
sudo apt upgrade -y
sudo apt install --only-upgrade htop
sudo apt-mark unhold snapd
ls /var/run/reboot-required

# package specific install 
python3 --version
sudo add-apt-repository -y ppa:deadsnakes/ppa
apt policy python3.8

# packacge info
dpkg -l openssh-server | tail -1
dpkg -L openssh-server | grep bin
dpkg -S /usr/bin/ls
dpkg -S /usr/sbin/sshd
which ls
which sshd
apt list --installed 2>/dev/null | wc -l
apt list --installed 2>/dev/null | grep ^openssh
snap list 
dpkg -l | grep -c hwctl
grep Commandline /var/log/apt/history.log

# apt cache clean
sudo du -sh /var/cache/apt 
sudo apt clean
sudo du -sh /var/cache/apt 

# internet
sudo apt install --download-only -y python3.8 python3.8-venv
mkdir ~/offline 
cd ~/offline
cp /var/cache/apt/archives/*.deb .
sudo apt install -y ./*.deb
python3 --version 
python3.8 --version
python3.8 -m venv ~/py38

# mirror server
F=/etc/apt/sources.list.d/ubuntu.sources
sudo cp $F ~/ubuntu.sources.bak
sudo sed -i "s#//[a-z.]*archive.ubuntu.com#//mirror.kakao.com#" $F
grep URIs $F

# 문제#1: tree 설치 확인 - 설치 - 검증 단계
apt policy tree
sudo apt update
sudo apt install -y tree
dpkg -l tree
tree -L 1 ~


