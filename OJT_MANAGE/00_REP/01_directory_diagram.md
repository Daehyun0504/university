```bash
PYTHON_SERVER/ # Root 
├── examples/              # TCP Echo 서버 실습 예제
│   ├── tcp_echo_client.py # Client 스크립트
│   └── tcp_echo_server.py # Server 스크립트
├── src/                # Python HTTP Sever 소스 코드
│   ├── mini_http/      # Python HTTP Sever 패키지 
│   │   ├── __init__.py # 패키지 선언 
│   │   ├── __main__.py # 실행 진입점 (시작 및 종료 처리)
│   │   ├── config.py   # IP, Port, Timeout, Option 등 설정 
│   │   ├── handler.py  # Requested URL을 정적 파일에 연결
│   │   ├── request.py  # HTTP Request 해석 
│   │   ├── response.py # HTTP Status, Header, Payload를 조립 
│   │   └── server.py   # TCP 연결, 요청, 수신, 처리 및 응답 전송
├── tests/                        # 테스트 코드 
│   ├── fixtures/                 # 테스트 입력 데이터 
│   │   ├── malformed_request.txt # 비정상 입력 데이터 (Host 헤더 콜론이 누락) 
│   │   └── valid_get.txt         # 정상 입력 데이터 
│   ├── integration/              # 통합 테스트
│   │   └── test_http_server.py   # HTTP 송수신·오류 응답·시간 및 크기 제한·CLI 실행 검증
│   └── unit/                     # 단위 테스트
│       ├── test_handler.py       # URL과 파일 연결·MIME 타입·접근 제한·오류 처리 검증
│       ├── test_request.py       # HTTP 요청 해석·헤더 처리·비정상 요청 거부 검증
│       └── test_response.py      # 응답 조립·본문 바이트 길이·HEAD 응답·추가 헤더 검증
├── www/                       # 웹사이트 리소스 
│   ├── assets/  
│   │   ├── css/                 
│   │   │   └── style.css      # 스타일 시트
│   │   └── images/              
│   │       └── connection.svg # 이미지 
│   ├── 404.html               # 에러 웹사이트
│   └── index.html             # 인덱스 웹사이트
```
