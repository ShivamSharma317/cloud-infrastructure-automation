import json
import subprocess
from io import BytesIO, StringIO
from unittest.mock import Mock, patch
from urllib.error import HTTPError, URLError

import pytest

from scripts import health_check as health


@pytest.mark.parametrize(
    ("state", "process", "body", "expected"),
    [
        ("running", "nginx", b"Portfolio Docker lab is healthy\n", 0),
        ("exited", "", b"Portfolio Docker lab is healthy\n", 1),
        ("running", "sh", b"Portfolio Docker lab is healthy\n", 1),
        ("running", "nginx", b"Unexpected site", 1),
    ],
)
def test_report(state, process, body, expected):
    reply = BytesIO(body)
    reply.status = 200
    with (
        patch.object(health.subprocess, "run", side_effect=[Mock(stdout=state), Mock(stdout=process)]),
        patch.object(health, "urlopen", return_value=reply),
        patch.object(health, "observer_metrics", return_value={}),
        patch("sys.stdout", new_callable=StringIO) as output,
    ):
        assert health.main([]) == expected
        report = json.loads(output.getvalue())
        assert report["healthy"] == (expected == 0)


@pytest.mark.parametrize("error", [FileNotFoundError(), subprocess.TimeoutExpired("docker", 3)])
def test_docker_probe_failure(error):
    with patch.object(health.subprocess, "run", side_effect=error):
        assert health.service_status("portfolio-p1-web", 3).startswith("probe-")


@pytest.mark.parametrize(
    ("error", "status"),
    [(URLError("connection refused"), None), (HTTPError("http://localhost", 503, "", {}, None), 503)],
)
def test_http_failure(error, status):
    with patch.object(health, "urlopen", side_effect=error):
        assert health.http_status("http://localhost", 3) == (status, False)
