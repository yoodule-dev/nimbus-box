#!/usr/bin/env python3
"""Return success only when the local VNC server sends a valid RFB greeting."""
import socket

try:
    with socket.create_connection(("127.0.0.1", 5900), timeout=4) as sock:
        sock.settimeout(4)
        greeting = sock.recv(12)
    raise SystemExit(0 if greeting == b"RFB 003.008\n" else 1)
except (OSError, TimeoutError):
    raise SystemExit(1)
