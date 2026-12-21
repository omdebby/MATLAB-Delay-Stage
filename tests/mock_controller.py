import socket

HOST = "127.0.0.1"
PORT = 5000
position = 0
status = "IDLE"

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as server:

    server.bind((HOST, PORT))
    server.listen()

    print(f"Listening on {HOST}:{PORT}")

    conn, addr = server.accept()

    with conn, conn.makefile("r") as reader:
        print(f"Client connected: {addr}")

        for line in reader:
            command = line.strip()

            print(f"Received: {command}")

            if command == "PING":
                response = "PONG"
            elif command == "POSITION?":
                response = position
            elif command == "STATUS?":
                response = status
            elif command.startswith("MOVE "):
                targetPosition = float(command.split()[1])
                position = targetPosition
                response = "OK"
            else:
                response = "UNKNOWN COMMAND"

            conn.sendall((f"{response}" + "\n").encode())

            print(f"Sent: {response}")