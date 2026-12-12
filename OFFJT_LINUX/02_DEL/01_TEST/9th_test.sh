# [1 apache] SSH 창을 닫으면 웹 서버가 종료됨
# [현상] Python 웹 서버가 SSH 창을 닫거나 재부팅하면 종료됨
# [확인 - 서버]
dpkg -l apache2                        # Apache 설치 여부 확인
systemctl status apache2               # 서비스 실행 여부 확인
# [조치 - 서버]
sudo apt update                        # 패키지 목록 갱신
sudo apt install -y apache2            # Apache 웹 서버 설치
sudo ufw allow Apache                  # HTTP 80번 포트 허용
# [검증 - 서버]
apache2 -v                             # Apache 버전 확인
systemctl status apache2               # active (running), enabled 확인
sudo ss -tlnp | grep :80               # 80번 포트 LISTEN 확인
sudo ufw status                        # Apache ALLOW 확인
curl -I http://localhost               # HTTP 200 OK 확인
# [검증 - PC 브라우저]
# http://192.168.56.10
# Apache2 Default Page (It works!) 확인


# [2 apache] PC 브라우저에서 웹 서버 접속 실패
# [현상] PC 브라우저에서 Connection timed out 발생
# [확인 - 서버]
systemctl status apache2               # Apache 실행 상태 확인
sudo ss -tlnp | grep :80               # 80번 포트 LISTEN 확인
curl -I http://localhost               # 서버 내부 HTTP 200 OK 확인
sudo ufw status                        # Apache 허용 규칙 없음 확인
# [조치 - 서버]
sudo ufw allow Apache                  # HTTP 80번 포트 허용
# [검증 - 서버]
sudo ufw status                        # Apache ALLOW 확인
# [검증 - PC]
curl.exe -I http://192.168.56.10        # HTTP 200 OK 확인


# [3 apache] Apache 서비스가 실행되지 않음
# [현상] Apache가 설치됐지만 웹 페이지 접속 실패
# [확인 - 서버]
systemctl status apache2               # inactive 또는 failed 확인
sudo ss -tlnp | grep :80               # 80번 포트 대기 여부 확인
# [조치 - 서버]
sudo apache2ctl configtest             # 설정 문법 검사
# Syntax OK 확인 후 진행
sudo systemctl start apache2           # Apache 서비스 시작
sudo systemctl enable apache2          # 부팅 시 자동 실행 등록
# [검증 - 서버]
systemctl status apache2               # active (running), enabled 확인
sudo ss -tlnp | grep :80               # 80번 포트 LISTEN 확인
curl -I http://localhost               # HTTP 200 OK 확인


# [4 apache] Apache 기본 페이지를 변경해야 함
# [현상] Apache2 Default Page 대신 직접 작성한 페이지를 표시해야 함
# [확인 - 서버]
cd /var/www/html                       # 기본 웹 문서 폴더 이동
ls -l                                  # index.html 존재 확인
curl http://localhost                  # 현재 웹 페이지 확인
# [조치 - 서버]
sudo cp index.html index.html.bak      # 기존 페이지 백업
echo "<h1>Hello from linux-01</h1>" | sudo tee index.html
                                       # 새로운 웹 페이지 작성
# [검증 - 서버]
cat index.html                         # 변경된 HTML 내용 확인
curl http://localhost                  # Hello from linux-01 확인
# [검증 - PC 브라우저]
# http://192.168.56.10
# F5 새로고침 후 Hello from linux-01 확인
# HTML 파일만 수정하면 reload 필요 없음


# [5 apache] 웹 문서 작성 시 권한 오류 발생
# [현상] sudo echo "내용" > index.html 실행 시 Permission denied
# [확인 - 서버]
ls -l /var/www/html/index.html         # 파일 소유자 root 확인
whoami                                 # 현재 사용자 확인
# [조치 - 서버]
echo "<h1>Hello from linux-01</h1>" | sudo tee /var/www/html/index.html
                                       # 관리자 권한으로 파일 작성
# [검증 - 서버]
cat /var/www/html/index.html           # 파일 내용 확인
curl http://localhost                  # 변경된 페이지 확인
# sudo echo를 사용해도 >는 일반 사용자 권한으로 실행됨
# sudo tee를 사용하면 관리자 권한으로 파일 작성 가능


# [6 apache] 변경한 웹 페이지를 원래대로 복원해야 함
# [현상] 변경한 index.html 대신 기존 페이지를 사용해야 함
# [확인 - 서버]
cd /var/www/html                       # 웹 문서 폴더 이동
ls -l index.html*                      # 원본 및 백업 파일 확인
# [조치 - 서버]
sudo cp index.html.bak index.html      # 기존 페이지 복원
# [검증 - 서버]
diff index.html index.html.bak         # 출력 없으면 내용 동일
curl http://localhost                  # 기존 웹 페이지 확인
# [검증 - PC 브라우저]
# http://192.168.56.10
# F5 새로고침 후 기존 페이지 확인


# [7 apache] 웹 문서 및 설정 파일 위치를 모름
# [현상] Apache의 웹 문서와 설정 파일을 어디서 수정할지 모름
# [확인 - 서버]
ls /var/www                            # 웹 문서 폴더 확인
ls /etc/apache2                        # Apache 설정 폴더 확인
# [조치 - 서버]
ls -l /etc/apache2/sites-enabled       # 현재 활성화된 사이트 확인
grep "^Listen" /etc/apache2/ports.conf # 사용하는 포트 확인
grep -v "#" /etc/apache2/sites-available/000-default.conf | grep .
                                       # 기본 사이트 설정 확인
# [검증 - 서버]
ls -l /var/www/html                    # 기본 웹 문서 확인
# Listen 80                  : HTTP 80번 포트
# DocumentRoot /var/www/html : 기본 웹 문서 위치
# 000-default.conf           : 기본 사이트 설정 파일
# sites-available            : 사용 가능한 사이트 설정
# sites-enabled              : 활성화된 사이트 설정 링크


# [8 apache] 설정 파일 수정 후 변경 내용이 적용되지 않음
# [현상] Apache 설정을 수정했지만 기존 설정으로 동작함
# [확인 - 서버]
sudo apache2ctl configtest             # 설정 문법 검사
# Syntax OK 확인
# [조치 - 서버]
sudo systemctl reload apache2          # 변경된 설정 다시 읽기
# [검증 - 서버]
systemctl status apache2 | grep Active # active (running) 확인
curl -I http://localhost               # HTTP 200 OK 확인
# 변경한 설정에 해당하는 웹 페이지도 확인
# reload  : 서비스 유지하면서 설정 다시 읽기
# restart : 서비스 종료 후 다시 시작


# [9 apache] Apache 설정 파일에 문법 오류 발생
# [현상] Syntax error on line N of ...conf 발생
# [확인 - 서버]
sudo apache2ctl configtest             # 오류 파일 및 줄 번호 확인
# [조치 - 서버]
sudo vi /etc/apache2/sites-available/shop.conf
                                       # 오류가 발생한 파일 수정
# ServerName, DocumentRoot 오타 확인
# <VirtualHost *:80> 시작 태그 확인
# </VirtualHost> 종료 태그 확인
sudo apache2ctl configtest             # 설정 문법 재검사
# Syntax OK 확인 후 진행
sudo systemctl reload apache2          # 수정된 설정 적용
# [검증 - 서버]
systemctl status apache2               # active (running) 확인
curl -I http://localhost               # HTTP 200 OK 확인


# [10 apache] AH00558 경고 메시지 발생
# [현상] Could not reliably determine the server's fully
#        qualified domain name 메시지 발생
# [확인 - 서버]
sudo apache2ctl configtest             # AH00558 및 Syntax OK 확인
# [조치 - 서버]
# AH00558은 서버 이름을 결정하지 못했다는 경고
# Syntax OK가 출력되면 교재 실습에서는 그대로 진행
sudo systemctl reload apache2          # 설정 적용
# [검증 - 서버]
systemctl status apache2 | grep Active # active (running) 확인
curl -I http://localhost               # HTTP 200 OK 확인


# [11 apache] 하나의 서버에서 여러 웹 사이트를 운영해야 함
# [현상] 하나의 IP와 80번 포트로 쇼핑몰과 블로그를 운영해야 함
# [확인 - 서버]
ls /var/www                            # 현재 웹 문서 폴더 확인
ls /etc/apache2/sites-enabled          # 활성화된 사이트 확인
# [조치 - 서버]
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

# [조치 - PC]
# 메모장을 관리자 권한으로 실행
# C:\Windows\System32\drivers\etc\hosts 파일 열기
# 다음 내용 추가 후 저장
# 192.168.56.10 shop.test blog.test

# [검증 - 서버]
ls /etc/apache2/sites-enabled          # shop.conf, blog.conf 확인
curl -H "Host: shop.test" http://localhost
                                       # <h1>SHOP</h1> 확인
curl -H "Host: blog.test" http://localhost
                                       # <h1>BLOG</h1> 확인
curl http://localhost                  # 기본 사이트 확인
# [검증 - PC]
curl.exe http://shop.test              # SHOP 출력 확인
curl.exe http://blog.test              # BLOG 출력 확인
# http://192.168.56.10 : 기본 사이트
# http://shop.test     : SHOP
# http://blog.test     : BLOG


# [12 apache] 가상호스트 활성화 시 사이트가 없다는 오류
# [현상] ERROR: Site shop does not exist! 발생
# [확인 - 서버]
ls -l /etc/apache2/sites-available     # shop.conf 존재 여부 확인
# [조치 - 서버]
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
# [검증 - 서버]
ls -l /etc/apache2/sites-enabled       # shop.conf 링크 확인
curl -H "Host: shop.test" http://localhost
                                       # <h1>SHOP</h1> 확인
# shop 문서 폴더와 index.html은 생성되어 있어야 함


# [13 apache] 사이트 이름으로 접속하면 기본 페이지가 나옴
# [현상] shop.test 접속 시 SHOP 대신 기본 페이지 출력
# [확인 - 서버]
ls /etc/apache2/sites-enabled          # shop.conf 활성화 여부 확인
grep ServerName /etc/apache2/sites-available/shop.conf
                                       # ServerName shop.test 확인
sudo apache2ctl -S                     # 가상호스트 설정 확인
# [조치 - 서버]
sudo vi /etc/apache2/sites-available/shop.conf
                                       # ServerName 오타가 있으면 수정
# ServerName shop.test
sudo a2ensite shop                     # 비활성 상태라면 활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 변경된 설정 적용
# [검증 - 서버]
curl -H "Host: shop.test" http://localhost
                                       # <h1>SHOP</h1> 확인
# [검증 - PC]
curl.exe http://shop.test              # SHOP 출력 확인


# [14 apache] 사이트 주소를 찾을 수 없음
# [현상] shop.test 접속 시 주소를 찾을 수 없다는 오류 발생
# [확인 - 서버]
curl -H "Host: shop.test" http://localhost
                                       # 서버 내부에서 SHOP 출력 확인
# [확인 - PC]
ping -n 2 shop.test                    # 이름을 IP로 변환하는지 확인
# [조치 - PC]
# 메모장을 관리자 권한으로 실행
# C:\Windows\System32\drivers\etc\hosts 파일 열기
# 다음 내용 추가 후 저장
# 192.168.56.10 shop.test blog.test
# [검증 - PC]
ping -n 2 shop.test                    # 192.168.56.10으로 변환 확인
curl.exe http://shop.test              # <h1>SHOP</h1> 확인
curl.exe http://blog.test              # <h1>BLOG</h1> 확인
# hosts : 해당 PC에서 사용하는 이름과 IP 매핑 파일


# [15 apache] 특정 사이트만 운영을 중단해야 함
# [현상] 블로그 사이트만 비활성화하고 다른 사이트는 유지해야 함
# [확인 - 서버]
ls /etc/apache2/sites-enabled          # 활성화된 사이트 확인
# [조치 - 서버]
sudo a2dissite blog                    # 블로그 사이트 비활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 설정 적용
# [검증 - 서버]
ls /etc/apache2/sites-enabled          # blog.conf 링크 제거 확인
ls /etc/apache2/sites-available        # blog.conf 원본 유지 확인
curl -H "Host: shop.test" http://localhost
                                       # SHOP 정상 출력 확인
curl -H "Host: blog.test" http://localhost
                                       # 기본 사이트 출력 확인
# a2dissite는 설정 파일이나 웹 문서를 삭제하지 않음
# 기본 사이트가 활성화된 교재 환경을 기준으로 함


# [16 apache] 웹 사이트에 누가 접속했는지 모름
# [현상] 접속 IP, 시간, 요청 페이지 및 결과를 확인해야 함
# [확인 - 서버]
ls /var/log/apache2                    # Apache 로그 파일 목록 확인
ls -l /var/log/apache2/shop_access.log # 로그 파일 권한 확인
# [조치 - 서버]
sudo tail -3 /var/log/apache2/shop_access.log
                                       # 최근 접속 기록 3개 확인
# [검증 - 서버]
sudo tail -f /var/log/apache2/shop_access.log
                                       # 실시간 접속 기록 확인
# [검증 - PC]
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


# [17 apache] 404 Not Found 오류 발생
# [현상] shop.test/sale.html 접속 시 페이지를 찾을 수 없음
# [확인 - 서버]
sudo grep '" 404 ' /var/log/apache2/shop_access.log
                                       # 404 오류 요청 기록 확인
ls -l /var/www/shop                    # 실제 웹 문서 목록 확인
ls -l /var/www/shop/sale.html          # 요청 파일 존재 여부 확인
# [조치 - 서버]
# 파일 이름 또는 요청 경로가 잘못되었다면 올바르게 수정
# sale.html이 실제로 필요한 파일이라면 생성 또는 복원
echo "<h1>SALE</h1>" | sudo tee /var/www/shop/sale.html
                                       # 필요한 웹 문서 생성 예시
# [검증 - PC]
curl.exe -I http://shop.test/sale.html # HTTP 200 OK 확인
# [검증 - 서버]
sudo tail -3 /var/log/apache2/shop_access.log
                                       # sale.html 요청의 200 확인
# 404 : 요청한 파일 또는 경로를 찾을 수 없음


# [18 apache] 403 Forbidden 오류 발생
# [현상] secret.html 파일이 존재하지만 접근할 수 없음
# [확인 - 서버]
sudo grep '" 403 ' /var/log/apache2/shop_access.log
                                       # 403 오류 요청 기록 확인
sudo tail -1 /var/log/apache2/shop_error.log
                                       # 오류 발생 원인 확인
ls -l /var/www/shop/secret.html        # -rw------- 권한 확인
# AH00132 : file permissions deny server access
# Permission denied : Apache가 파일을 읽을 수 없음
# [조치 - 서버]
sudo chmod 644 /var/www/shop/secret.html
                                       # 공개용 파일의 읽기 권한 부여
# [검증 - 서버]
ls -l /var/www/shop/secret.html        # -rw-r--r-- 확인
# [검증 - PC]
curl.exe -I http://shop.test/secret.html
                                       # HTTP 200 OK 확인
# [검증 - 서버]
sudo tail -3 /var/log/apache2/shop_access.log
                                       # secret.html 요청의 200 확인
# 600 : 소유자(root)만 읽기 및 쓰기 가능
# 644 : 다른 사용자(Apache)도 읽기 가능
# Apache는 일반적으로 www-data 계정으로 실행됨
# 실제 비공개 파일은 함부로 644로 변경하지 않음


# [19 apache] 로그 파일을 읽을 수 없음
# [현상] access.log 또는 error.log 읽기 시 Permission denied
# [확인 - 서버]
ls -l /var/log/apache2/shop_access.log # 로그 파일 소유자 및 권한 확인
# -rw-r----- root adm
# [조치 - 서버]
sudo tail -3 /var/log/apache2/shop_access.log
                                       # 관리자 권한으로 접속 로그 확인
sudo tail -3 /var/log/apache2/shop_error.log
                                       # 관리자 권한으로 오류 로그 확인
# [검증 - 서버]
# Permission denied 없이 로그 내용 출력 확인
# 로그 파일 자체의 권한을 변경할 필요 없음


# [20 apache] HTTP 오류 발생 횟수를 확인해야 함
# [현상] 접속 기록이 많아 오류별 발생 횟수를 파악하기 어려움
# [확인 - 서버]
sudo tail -3 /var/log/apache2/shop_access.log
                                       # 최근 요청 및 결과 번호 확인
# [조치 - 서버]
sudo grep '" 404 ' /var/log/apache2/shop_access.log
                                       # 404 오류만 검색
sudo grep '" 403 ' /var/log/apache2/shop_access.log
                                       # 403 오류만 검색
sudo cut -d" " -f9 /var/log/apache2/shop_access.log | sort | uniq -c
                                       # HTTP 상태 코드별 발생 횟수 집계
# [검증 - 출력 예시]
# 5 200 : 정상 요청 5회
# 1 403 : 접근 거부 1회
# 1 404 : 파일 없음 1회
# cut -d" " -f9 : 공백 기준 9번째 필드 추출
# sort          : 결과 정렬
# uniq -c       : 동일한 결과의 개수 출력


# [21 apache] blog.test에서 BLOG 대신 기본 페이지 출력
# [현상] blog.conf와 PC hosts는 작성했지만 기본 페이지가 나옴
# [PDF 38~39페이지 실제 시험 예시 문제]
# [확인 - 서버]
ls /etc/apache2/sites-enabled          # blog.conf 없음 확인
# [조치 - 서버]
sudo a2ensite blog                     # 블로그 사이트 활성화
sudo apache2ctl configtest             # Syntax OK 확인
sudo systemctl reload apache2          # 설정 적용
# [검증 - PC]
curl.exe http://blog.test              # <h1>BLOG</h1> 출력 확인