# tar (c, t, x, z, f, C)
# crontab 파일: (분, 시, 일, 월, 요일, 명령어)
# crontab (-e, -l, -r)

# tar 
stamp=$(date +%Y%m%d_%H%M)
tar -czf /data/backup/work_$stamp.tar.gz -C $HOME work
ls -lh /data/backup
tar -tzf /data/backup/work_20261024_1040.tar.gz | head -3
tar -xzf /data/backup/work_20261024_1040.tar.gz -C /tmp
ls /tmp/work
cd ~; tar -xzf /data/backup/work_20261024_1040.tar.gz

# ~/bin/backup.sh
#!/bin/bash
home=/home/hgd1234
dst=/data/backup
stamp=$(date +%Y%m%d_%H%M)
tar -czf "$dst/work_$stamp.tar.gz" -C "$home" work || exit 1
find "$dst" -name "work_*.tar.gz" -mtime +7 -delete
n=$(ls "$dst"/work_*.tar.gz | wc -l)
echo "$(date '+%F %T') 백업 완료 work_$stamp (${n}개)" \
>> "$dst/backup.log"

ls ~/work
vi ~/bin/backup.sh
chmod u+x ~/bin/backup.sh
ls -l ~/bin/backup.sh
bash -n ~/bin/backup.sh
backup.sh
ls -lh /data/backup/*.tar.gz
tar -tzf /data/backup/work_20261024_1105.tar.gz | head -3
clear; ls -lh /data/backup/*.tar.gz
tail -2 /data/backup/backup.log

crontab -e
*/2 * * * * /home/본인계정/bin/backup.sh
crontab -l
watch -n 30 ls /data/backup
crontab -l
ls /data/backup
journalctl -u cron -n 3 --no-pager

#crontab
timedatectl | grep zone

#crontab expression
*
*/2
1-5
1,15

#crontab examples
*/2 * * * *
0 * * * *
30 2 * * *
0 9 * * 1
*/10 9-18 * * 1-5
0 0 1 * *
@reboot

# case
#!/bin/bash
case "$1" in
    start)   sudo systemctl start cron ;;
    stop)    sudo systemctl stop cron ;;
    status)  systemctl is-active cron ;;
    *)  echo "사용법: $0 start|stop|status"; exit 1 ;;
esac

# systemd timer
# /etc/systemd/system/backup.service
[Service]
Type=oneshot
User=hgd1234
ExecStart=/home/hgd1234/bin/backup.sh
# /etc/systemd/system/backup.timer
[Timer]
OnCalendar=*:0/2
Persistent=true
[Install]
WantedBy=timers.target
sudo systemctl daemon-reload
sudo systemctl enable --now backup.timer
systemctl list-timers backup.timer

Q4.  crontab 줄 30 2 * * 1-5 /home/hgd1234/bin/backup.sh  이 실행되는 때는?
① 매일2시30분 ② 월~ 금요일2시30분 ③ 매달1 ~ 5일2시30분 ④ 월~ 금요일30시2분 ⑤ 2분30초마다

Q5.  "/data/backup 에서 이름이 work_ 로 시작하는 .tar.gz 중 수정한 지 7일이 넘은 것만 지운다."
① find /data/backup -name "work_*.tar.gz" -mtime +7 -delete
② find /data/backup -name "work_*.tar.gz" -mtime -7 -delete
③ rm /data/backup/work_*.tar.gz -mtime +7
④ find /data/backup -name "work_*.tar.gz" -mtime +7
⑤ ls /data/backup/work_*.tar.gz | rm -mtime +7

Q6.  "홈의 work 폴더를 날짜 · 시각이 든 이름으로 /data/backup 에 gzip 으로 묶는다. 백업 안의 경로는 work/ 
로시작한다."
① tar -xzf /data/backup/work_$(date +%Y%m%d_%H%M).tar.gz -C $HOME work
② tar -czf /data/backup/work_$(date +%Y%m%d_%H%M).tar.gz -C $HOME work
③ tar -czf /data/backup/work_$(date +%Y%m%d_%H%M).tar.gz $HOME/work
④ tar -cfz /data/backup/work_$(date +%Y%m%d_%H%M).tar.gz -C $HOME work
⑤ tar -tzf /data/backup/work_$(date +%Y%m%d_%H%M).tar.gz -C $HOME work

보기
ㄱ chmod u+x
ㄹ source
ㅅ crontab -l
ㄴ bash -n
ㅁ tar -tzf
ㅇ crontab -r
ㄷ bash -x
ㅂ tar -xzf
ㅈ journalctl -u cron
Q13.  백업 파일을 풀지않고안의목록만봄 (   )
Q14.  cron 이 스크립트를 실제로 실행했는지 CMD 기록으로 확인 (  )
