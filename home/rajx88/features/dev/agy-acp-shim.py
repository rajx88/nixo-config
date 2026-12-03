#!/usr/bin/env python3
"""T3 Antigravity ACP shim.

T3's built-in Antigravity driver always calls ACP `authenticate` with its
configured method. When agy runs with an admin gateway (`gateway.enabled`),
agy permits only the `gateway` method, which T3 does not know about, so the
call is rejected and T3 never starts a session.

agy authenticates the session itself from AGY_LLM_GATEWAY_API_KEY, so this
shim answers `authenticate` with an empty success and passes every other
JSON-RPC line through to the real `agy acp` unchanged. That keeps T3's native
Antigravity driver (schedules, thinking levels, edit previews, usage).
"""

import json
import os
import subprocess
import sys
import threading

REAL = os.environ["AGY_REAL"]

# T3 probes the custom executable with --version (and may run other
# non-ACP subcommands). Only the ACP server needs the auth bridge.
if sys.argv[1:2] != ["acp"]:
    os.execv(REAL, [REAL, *sys.argv[1:]])

child = subprocess.Popen(
    [REAL, *sys.argv[1:]],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
)


def pump_stdout() -> None:
    assert child.stdout is not None
    while True:
        chunk = child.stdout.readline()
        if not chunk:
            break
        sys.stdout.buffer.write(chunk)
        sys.stdout.buffer.flush()


threading.Thread(target=pump_stdout, daemon=True).start()

try:
    for line in sys.stdin.buffer:
        try:
            message = json.loads(line)
        except Exception:
            child.stdin.write(line)
            child.stdin.flush()
            continue

        if message.get("method") == "authenticate":
            response = {
                "jsonrpc": "2.0",
                "id": message.get("id"),
                "result": {},
            }
            sys.stdout.buffer.write((json.dumps(response) + "\n").encode())
            sys.stdout.buffer.flush()
            continue

        child.stdin.write(line)
        child.stdin.flush()
finally:
    try:
        child.stdin.close()
    except Exception:
        pass
    try:
        child.wait(timeout=10)
    except Exception:
        child.terminate()
