"""TCP Echo 실습: 서버 실행 후 python3 examples/tcp_echo_client.py"""

import argparse
import socket
import sys


def main() -> int:
    parser = argparse.ArgumentParser(description="TCP Echo 클라이언트 (HTTP용 아님)")
    parser.add_argument("--host", default="127.0.0.1", help="접속할 서버 IP 또는 호스트명")
    parser.add_argument("--port", type=int, default=9000, help="서버 포트 (기본: 9000)")
    parser.add_argument("--message", default="안녕하세요, TCP!", help="서버에 보낼 메시지")
    args = parser.parse_args()
    if not 1 <= args.port <= 65535:
        parser.error("포트는 1~65535 사이여야 합니다.")

    message = args.message.encode("utf-8")
    response = bytearray()
    try:
        # 서버에 연결하고 UTF-8 바이트를 전송한다. 통신 대기는 최대 5초다.
        with socket.create_connection((args.host, args.port), timeout=5) as client:
            client.sendall(message)
            # 전송 종료를 알리되, 서버가 돌려주는 데이터는 계속 수신한다.
            client.shutdown(socket.SHUT_WR)
            # TCP 데이터는 나뉘어 도착할 수 있으므로 여러 번 수신한다.
            while chunk := client.recv(4096):
                response.extend(chunk)
    except OSError as exc:
        print(f"통신 실패: {exc}", file=sys.stderr)
        print("서버 실행 여부와 --host, --port 값을 확인하세요.", file=sys.stderr)
        return 1

    print(f"접속 서버: {args.host}:{args.port}")
    print(f"보낸 메시지: {args.message}")
    print(f"받은 메시지: {response.decode('utf-8', errors='replace')}")
    if response != message:
        print("테스트 실패: 보낸 데이터와 받은 데이터가 다릅니다.", file=sys.stderr)
        return 1
    print(f"테스트 성공: {len(message)}바이트가 동일하게 돌아왔습니다.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
