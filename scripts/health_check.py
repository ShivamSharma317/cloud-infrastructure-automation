"""Report local portfolio service health from its Ubuntu WSL observer."""
import argparse
import json
import shutil
import socket
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import urlopen


def cpu_ticks():
    # Linux includes guest time in user/nice. Use only the first eight counters.
    ticks = list(map(int, Path("/proc/stat").read_text().splitlines()[0].split()[1:9]))
    return sum(ticks), ticks[3] + ticks[4]


def observer_metrics():
    total_before, idle_before = cpu_ticks()
    time.sleep(0.2)
    total_after, idle_after = cpu_ticks()
    elapsed = total_after - total_before
    memory = {}
    for line in Path("/proc/meminfo").read_text().splitlines():
        name, value = line.split(":", 1)
        if name in {"MemAvailable", "MemTotal"}:
            memory[name] = int(value.split()[0]) // 1024
    disk = shutil.disk_usage("/")
    return {
        "hostname": socket.gethostname(),
        "root_disk_used_pct": round(100 * disk.used / disk.total, 2),
        "memory_total_mib": memory["MemTotal"],
        "memory_available_mib": memory["MemAvailable"],
        "cpu_busy_pct": round(100 * (1 - (idle_after - idle_before) / elapsed), 2)
        if elapsed > 0 else None,
    }


def service_status(container, timeout):
    def docker(*args):
        return subprocess.run(
            ["docker", *args], capture_output=True, text=True, timeout=timeout, check=True
        ).stdout.strip()

    try:
        state = docker("inspect", "--format", "{{.State.Status}}", container)
        if state != "running":
            return state
        process = docker("exec", container, "cat", "/proc/1/comm")
        return "active" if process == "nginx" else "nginx-inactive"
    except subprocess.TimeoutExpired:
        return "probe-timeout"
    except (OSError, subprocess.CalledProcessError):
        return "probe-error"


def http_status(url, timeout):
    try:
        with urlopen(url, timeout=timeout) as response:
            return response.status, response.read(128).strip() == b"Portfolio Docker lab is healthy"
    except HTTPError as error:
        error.close()
        return error.code, False
    except (OSError, URLError):
        return None, False


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--container", default="portfolio-p1-web")
    parser.add_argument("--url", default="http://127.0.0.1:18081/")
    parser.add_argument("--timeout", type=int, default=3, choices=range(1, 31), metavar="1..30")
    args = parser.parse_args(argv)
    service = service_status(args.container, args.timeout)
    status, greeting = http_status(args.url, args.timeout)
    healthy = service == "active" and status == 200 and greeting
    report = {
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "observer": observer_metrics(),
        "container": args.container,
        "service_status": service,
        "http_status": status,
        "expected_greeting": greeting,
        "healthy": healthy,
    }
    print(json.dumps(report, indent=2))
    return 0 if healthy else 1


if __name__ == "__main__":
    sys.exit(main())
