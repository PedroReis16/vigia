from unittest.mock import MagicMock, patch

from worker import clips
from worker.http_headers import USER_AGENT, api_headers


def test_api_headers_never_use_urllib_default_user_agent():
    headers = api_headers("application/json")
    assert headers["Content-Type"] == "application/json"
    assert headers["User-Agent"] == USER_AGENT
    assert "urllib" not in headers["User-Agent"].lower()


def test_clip_session_request_sends_worker_user_agent():
    response = MagicMock()
    response.status = 202
    response.__enter__.return_value = response

    with patch.object(clips, "urlopen", return_value=response) as urlopen:
        clips._http_json("https://api.example/vigia/devices/x/clips", b"{}", "application/json")

    request = urlopen.call_args.args[0]
    assert request.get_header("User-agent") == USER_AGENT
    assert request.get_header("Content-type") == "application/json"
