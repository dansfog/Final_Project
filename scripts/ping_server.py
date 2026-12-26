"""Ask a Minecraft server for its status, like the in-game server list does.

Usage: python3 scripts/ping_server.py HOST [PORT]
Exits with 0 when the server answers, 1 when it does not.
"""
import json
import socket
import sys


def varint(number):
    """Encode a number the way the Minecraft protocol expects."""
    out = b""
    while True:
        byte = number & 0x7F
        number >>= 7
        if number == 0:
            return out + bytes([byte])
        out += bytes([byte | 0x80])


def read_varint(stream):
    number = 0
    for shift in range(0, 35, 7):
        data = stream.read(1)
        if not data:
            raise ConnectionError("the server closed the connection")
        number |= (data[0] & 0x7F) << shift
        if not data[0] & 0x80:
            return number
    raise ValueError("the answer is not from a Minecraft server")


def ping(host, port):
    name = host.encode()
    # Packet 0, any protocol version, address, port, next state 1 (status).
    handshake = (b"\x00" + varint(0) + varint(len(name)) + name
                 + port.to_bytes(2, "big") + b"\x01")
    with socket.create_connection((host, port), timeout=5) as connection:
        connection.sendall(varint(len(handshake)) + handshake + b"\x01\x00")
        stream = connection.makefile("rb")
        read_varint(stream)  # packet length
        read_varint(stream)  # packet id
        return json.loads(stream.read(read_varint(stream)))


if __name__ == "__main__":
    server_port = int(sys.argv[2]) if len(sys.argv) > 2 else 25565
    try:
        status = ping(sys.argv[1], server_port)
    except (OSError, ValueError) as error:
        sys.exit(f"No answer: {error}")
    players = status["players"]
    print(f"{status['version']['name']} is up, "
          f"{players['online']}/{players['max']} players")
