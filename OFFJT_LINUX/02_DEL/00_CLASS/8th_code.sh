# IP 용어: ipv4, ipv6, 네트워크 주소, 호스트 주소, 서브넷 마스크, 게이트웨이, DNS, NAT, 포트, 방화벽
# IP 표현: 10.0.2.15/24
# IP 가상 환경: Adapter1은 Network, Adapter2는 Host로 구성
# key: private key, public key
# key path: C:/Users/이름/.ssh
# key file: id_ed25519, id_ed25519.pub

# overview
sudo poweroff
ip -br addr
sudo vi /etc/netplan/60-hostonly.yaml
sudo netplan try
ping -n 2 192.168.56.10

# gateway, dns
ip route
resolvectl dns
ping -c 2 ubuntu.com

# /etc/netplan/
ls /etc/netplan
sudo cat /etc/netplan/00-installer-config.yaml
sudo vi /etc/netplan/60-hostonly.yaml
sudo chmod 600 /etc/netplan/60-hostonly.yaml
sudo netplan generate
sudo netplan try
ip -br addr show enp0s8
ping -n 2 192.168.56.10
ssh yoondh@192.168.56.10

# 60-hostonly.yaml
network:
    version: 2
    ethernets:
        enp0s8:
            dhcp4: false
            addresses:
                - 192.168.56.10/24

# key login - linux
sudo grep "Failed password" \

# key login - powershell
ssh-keygen -t ed25519

# key login - linux
mkdir -p ~/.ssh 
chmod 700 ~/.ssh 
cd ~/.ssh
touch authorized_keys 
chmod 600 authorized_keys

# key login - powershell
type ~\.ssh\id_ed25519.pub | ssh yoondh@192.168.56.10 "cat >> .ssh/authorized_keys"

# key login - linux
cat ~/.ssh/authorized_keys

# key login - powershell
ssh yoondh@192.168.56.10

# scp - linux
scp hgd1234@192.168.56.10:/data/backup/work_20261024_1040.tar.gz .

# scp - powershell
Set-Content memo.txt "hello from PC"
scp memo.txt hgd1234@192.168.56.10:

# ufw - open    
python3 -m http.server 8080 # linux
http://192.168.56.10:8080 # window

# ufw - close
sudo ss -tulpn # linux
sudo ufw allow OpenSSH # linux
sudo ufw enable # linux
sudo ufw status # linux
python3 -m http.server 8080 # linux
http://192.168.56.10:8080 # window
sudo tail -1 /var/log/ufw.log

# ufw - open
sudo ufw allow 8080/tcp
sudo ufw status numbered
http://192.168.56.10:8080 # window
sudo ufw delete allow 8080/tcp
http://192.168.56.10:8080 # window
















