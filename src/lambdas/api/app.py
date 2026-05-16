from __future__ import annotations

import json
from typing import Any


def lambda_handler(event: dict[str, Any], context: object) -> dict[str, Any]:
    path = event.get("rawPath") or event.get("path") or "/"
    method = _request_method(event)

    if method == "GET" and path == "/health":
        return _json_response(200, {"status": "ok"})

    return _json_response(404, {"message": "Not found"})


def _request_method(event: dict[str, Any]) -> str:
    request_context = event.get("requestContext", {})
    http_context = request_context.get("http", {})
    return http_context.get("method") or event.get("httpMethod", "GET")


def _json_response(status_code: int, body: dict[str, Any]) -> dict[str, Any]:
    return {
        "statusCode": status_code,
        "headers": {"content-type": "application/json"},
        "body": json.dumps(body),
    }


if __name__ == "__main__":
    sample_event = {
        "rawPath": "/health",
        "requestContext": {"http": {"method": "GET"}},
    }
    print(json.dumps(lambda_handler(sample_event, None), indent=2))
