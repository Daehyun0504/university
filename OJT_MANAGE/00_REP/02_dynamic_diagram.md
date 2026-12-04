# HTTP 요청 처리 흐름

```python
server.py
    │ # recv()로 HTTP 요청 수신
    ▼
request.py → parse_request()
    │ # 요청 메서드(GET), 경로(/), HTTP 버전, 헤더 해석·검증
    ▼
handler.py → handle_request()
    │ # 요청 경로 /를 www/index.html에 연결
    │ # 파일을 읽고 Response 객체 생성
    ▼
response.py → Response.to_bytes()
    │ # 상태 줄 + 헤더 + 본문을 전송할 바이트로 조립
    ▼
server.py
    │ # sendall()로 클라이언트에 응답 전송
    │ # 해당 연결 닫기
    └── # 다음 클라이언트 연결 대기
```
