"""Start the installed launcher and exercise both servers without a Penpot account."""

import json
import os
import subprocess
import time
from urllib.request import Request, urlopen

# Since 2.19.1 the REPL server is opt-in; the test uses its port as the
# readiness signal, so enable it explicitly.
env = dict(os.environ, PENPOT_MCP_SERVER_HOST="127.0.0.1", PENPOT_MCP_PLUGIN_PORT="14400",
           PENPOT_MCP_SERVER_PORT="14401", PENPOT_MCP_WEBSOCKET_PORT="14402",
           PENPOT_MCP_REPL_PORT="14403", PENPOT_MCP_REPL_ENABLE="true")
server = subprocess.Popen(["penpot-mcp"], env=env)
try:
    for attempt in range(100):
        if server.poll() is not None:
            raise RuntimeError(f"Launcher exited with status {server.returncode}")
        try:
            with urlopen("http://127.0.0.1:14403/", timeout=1):
                break
        except OSError:
            time.sleep(0.1)
    else:
        raise RuntimeError("REPL did not start")

    with urlopen("http://127.0.0.1:14400/manifest.json", timeout=3) as response:
        assert response.headers["Access-Control-Allow-Origin"] == "*"
        script = json.load(response)["code"]
    with urlopen(f"http://127.0.0.1:14400/{script}", timeout=3) as response:
        assert b"penpot" in response.read()

    message = {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {
        "protocolVersion": "2025-03-26", "capabilities": {},
        "clientInfo": {"name": "smoke", "version": "1"},
    }}
    request = Request("http://127.0.0.1:14401/mcp", data=json.dumps(message).encode(),
                      headers={"Content-Type": "application/json", "Accept": "application/json, text/event-stream"})
    with urlopen(request, timeout=5) as response:
        body = response.read().decode()
        if response.headers.get_content_type() == "text/event-stream":
            body = next(line[6:] for line in body.splitlines() if line.startswith("data: "))
        assert json.loads(body)["result"]["serverInfo"]["name"] == "penpot"
finally:
    server.terminate()
    server.wait(timeout=10)
