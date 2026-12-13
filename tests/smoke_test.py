"""Exercise the real HTTP API from inside the running application container."""
import json
import time
from urllib.error import HTTPError, URLError
from urllib.request import urlopen


def get_json(path):
    with urlopen("http://127.0.0.1:8000" + path, timeout=2) as response:
        assert response.status == 200, response.status
        return json.load(response)


deadline = time.monotonic() + 60
while True:
    try:
        assert get_json("/health") == {"status": "ok"}
        break
    except (URLError, TimeoutError, ConnectionError):
        if time.monotonic() >= deadline:
            raise RuntimeError("API did not become ready within 60 seconds")
        time.sleep(1)

for given, expected in [(21, 42), (0, 0), (-3, -6)]:
    actual = get_json(f"/predict?x={given}")
    assert actual == {"prediction": expected}, (given, actual)

for path in ["/predict?x=hello", "/predict"]:
    try:
        get_json(path)
    except HTTPError as exc:
        assert exc.code == 422, (path, exc.code)
    else:
        raise AssertionError(f"Expected HTTP 422 for {path}")

print("HTTP smoke tests passed: health, predictions, invalid and missing input")
