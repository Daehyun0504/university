1페이지 (제목)
제목: Raw HTTP Server
제작자: 한국공학대학교 2026531046 윤대현
/home/yoondh/work/01_UNI/OJT_MANAGE/02_IMAGE/http_image.png




2페이지 (배경)
1. Python Server 제작 이유
- [프로젝트 관리]라는 주제에서 [네트워크] 관련 산출물을 선정했어야했다.
- 이전에 진행한 [Ethernet] Seminar의 연장선으로 [Web Server]를 구현한다
- [Embedded] 분야에서 근무 중이기 때문에 [Apache]와 같은 미들웨어를 사용하지 않고 로우레벨의 [Python]으로 구현한다.
2. Python Server 제작 목적
- Low Level Server를 이해한다
- Project Managment를 이해한다





3페이지 (이론)
3. Low Level Server
1) socket은 왜 있는가
- 유저 스페이스에 커널이 네트워크 하드웨어 자원을 제공
- 추상화된 네트워크 엔드포인트 인터페이스 제공

2) socket은 어떻게 구성됐는가
- 주요 데이터: protocol, local ip, local port, remote ip, remote port, send buffer, receive buffer,
- 기타 데이터: sequence number, timeout, ..

3) socket은 어떤 상태를 가지는가
- LISTEN - 서버가 클라이언트의 SYN 대기  
- SYN_SENT - 클라이언트가 SYN 보내고 SYN+ACK 대기
- ESTABLISHED - 3 way handshake 완료
- CLOSE_WAIT - FIN에 ACK로 응답 후 앱의 소켓 종료 대기 상태
- TIME_WAIT - FIN 전송, FIN 수신, ACK 응답 완료 후 ACK 응답 손실을 대비해 대기하는 상태

4. Apache Server .vs Python Server
Apache Server: Configuration File
Python Server: Python Code




4페이지 (정적 다이어그램)
/home/yoondh/work/01_UNI/OJT_MANAGE/00_REP/01_directory_diagram.md
/home/yoondh/work/01_UNI/OJT_MANAGE/02_IMAGE/http_image.png
/home/yoondh/work/01_UNI/OJT_MANAGE/02_IMAGE/http_404_image.png





5페이지 (동적 다이어그램)
/home/yoondh/work/01_UNI/OJT_MANAGE/00_REP/01_directory_diagram.md





6페이지 (테스트)
/home/yoondh/work/01_UNI/OJT_MANAGE/00_REP/08_test_results_combined.png





7페이지 (프로젝트 관리)
/home/yoondh/work/01_UNI/OJT_MANAGE/00_REP/09_project_management_table.png





위 내용 참고해서 보고서(pdf)와 PPT(.pptx) 아래 경로에 제작

/home/yoondh/work/01_UNI/OJT_MANAGE/04_FINAL
